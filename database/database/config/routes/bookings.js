const router = require('express').Router();
const { sql, query } = require('../db');
const { requireAuth } = require('../middleware/auth');

function generateBookingReference() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    let result = '';
    for (let i = 0; i < 8; i++) {
        result += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return result;
}

// POST /api/bookings  (used by booking.html)
router.post('/', requireAuth, async (req, res) => {
    const {
        car_id,
        driver_first_name,
        driver_last_name,
        driver_license,
        start_date,
        end_date,
        delivery_method,
        delivery_address,
        payment_method
    } = req.body;

    if (!car_id || !start_date || !end_date || !payment_method) {
        return res.status(400).json({ success: false, message: 'Missing required booking information' });
    }

    try {
        const carCheck = await query(
            'SELECT CarID, PricePerDay, PricePerMonth, Status FROM Car WHERE CarID = @car_id',
            { car_id: { type: sql.Int, value: car_id } }
        );

        if (carCheck.recordset.length === 0) {
            return res.status(404).json({ success: false, message: 'Car not found' });
        }

        const car = carCheck.recordset[0];

        if (car.Status !== 'Available') {
            return res.status(409).json({ success: false, message: 'Car is not available for booking' });
        }

        const start = new Date(start_date);
        const end = new Date(end_date);
        const days = Math.ceil((end - start) / (1000 * 60 * 60 * 24));
        const totalPrice = car.PricePerDay * days;

        const conflictCheck = await query(
            `SELECT COUNT(*) AS ConflictCount
       FROM Rental
       WHERE CarID = @car_id
         AND Status IN ('active', 'confirmed')
         AND (StartDate <= @end_date AND EndDate >= @start_date)`,
            {
                car_id: { type: sql.Int, value: car_id },
                start_date: { type: sql.Date, value: start_date },
                end_date: { type: sql.Date, value: end_date }
            }
        );

        if (conflictCheck.recordset[0].ConflictCount > 0) {
            return res.status(409).json({ success: false, message: 'Car is already booked for these dates' });
        }

        let bookingRef = generateBookingReference();
        let refExists = true;
        while (refExists) {
            const check = await query(
                'SELECT COUNT(*) AS Count FROM Rental WHERE BookingReference = @ref',
                { ref: { type: sql.NVarChar(50), value: bookingRef } }
            );
            if (check.recordset[0].Count === 0) {
                refExists = false;
            } else {
                bookingRef = generateBookingReference();
            }
        }

        const driverResult = await query(
            `INSERT INTO Driver (FirstName, LastName, LicenseNumber)
       OUTPUT INSERTED.DriverID
       VALUES (@first, @last, @license)`,
            {
                first: { type: sql.NVarChar(100), value: driver_first_name || 'TBD' },
                last: { type: sql.NVarChar(100), value: driver_last_name || 'TBD' },
                license: { type: sql.NVarChar(100), value: driver_license || 'PENDING' }
            }
        );

        const driverId = driverResult.recordset[0].DriverID;

        let deliveryId = null;
        if (delivery_method === 'home' && delivery_address) {
            const deliveryResult = await query(
                `INSERT INTO Delivery (Address, DeliveryDate, Status)
         OUTPUT INSERTED.DeliveryID
         VALUES (@address, @date, 'pending')`,
                {
                    address: { type: sql.NVarChar(500), value: delivery_address },
                    date: { type: sql.Date, value: start_date }
                }
            );
            deliveryId = deliveryResult.recordset[0].DeliveryID;
        }

        const rentalResult = await query(
            `INSERT INTO Rental (
        CarID, CustomerID, DriverID, DeliveryID, StartDate, EndDate,
        TotalPrice, Status, BookingReference, CreatedAt
       )
       OUTPUT INSERTED.RentalID
       VALUES (
        @car_id, @customer_id, @driver_id, @delivery_id, @start_date, @end_date,
        @total_price, 'confirmed', @booking_ref, GETDATE()
       )`,
            {
                car_id: { type: sql.Int, value: car_id },
                customer_id: { type: sql.Int, value: req.user.id },
                driver_id: { type: sql.Int, value: driverId },
                delivery_id: { type: sql.Int, value: deliveryId },
                start_date: { type: sql.Date, value: start_date },
                end_date: { type: sql.Date, value: end_date },
                total_price: { type: sql.Decimal(10, 2), value: totalPrice },
                booking_ref: { type: sql.NVarChar(50), value: bookingRef }
            }
        );

        const rentalId = rentalResult.recordset[0].RentalID;

        await query(
            `INSERT INTO Payment (RentalID, Amount, PaymentMethod, Status, PaymentDate)
       VALUES (@rental_id, @amount, @method, 'pending', GETDATE())`,
            {
                rental_id: { type: sql.Int, value: rentalId },
                amount: { type: sql.Decimal(10, 2), value: totalPrice },
                method: { type: sql.NVarChar(50), value: payment_method }
            }
        );

        await query(
            'UPDATE Car SET Status = @status WHERE CarID = @car_id',
            {
                status: { type: sql.NVarChar(50), value: 'Reserved' },
                car_id: { type: sql.Int, value: car_id }
            }
        );

        res.status(201).json({
            success: true,
            message: 'Booking created successfully',
            booking: {
                booking_reference: bookingRef,
                rental_id: rentalId,
                total_price: totalPrice,
                days: days,
                start_date: start_date,
                end_date: end_date
            }
        });

    } catch (err) {
        console.error('Booking error:', err);
        res.status(500).json({ success: false, message: 'Server error', error: err.message });
    }
});

module.exports = router;

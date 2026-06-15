const router = require('express').Router();
const { sql, query } = require('../db');

// GET /api/cars  (used by carpage.html with ?dealership_id=)
router.get('/', async (req, res) => {
    const { dealership_id, status, min_price, max_price } = req.query;

    let sqlQuery = `
    SELECT c.CarID, c.Brand, c.Model, c.Year, c.PricePerDay, c.PricePerMonth,
           c.Status, c.ImageURL,
           d.Name AS DealershipName, d.Location AS DealershipLocation
    FROM Car c
    JOIN Dealership d ON d.DealershipID = c.DealershipID
    WHERE 1=1
  `;

    const params = {};

    if (dealership_id) {
        sqlQuery += ` AND c.DealershipID = @dealership_id`;
        params.dealership_id = { type: sql.Int, value: dealership_id };
    }

    if (status) {
        sqlQuery += ` AND c.Status = @status`;
        params.status = { type: sql.NVarChar(50), value: status };
    }

    if (min_price) {
        sqlQuery += ` AND c.PricePerDay >= @min_price`;
        params.min_price = { type: sql.Decimal(10, 2), value: parseFloat(min_price) };
    }

    if (max_price) {
        sqlQuery += ` AND c.PricePerDay <= @max_price`;
        params.max_price = { type: sql.Decimal(10, 2), value: parseFloat(max_price) };
    }

    sqlQuery += ` ORDER BY c.Brand, c.Model`;

    try {
        const result = await query(sqlQuery, params);
        res.json({ success: true, cars: result.recordset });
    } catch (err) {
        console.error('Error fetching cars:', err);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

// GET /api/cars/:id  (used by booking.html)
router.get('/:id', async (req, res) => {
    try {
        const result = await query(
            `SELECT c.CarID, c.Brand, c.Model, c.Year, c.PricePerDay, c.PricePerMonth,
              c.Status, c.ImageURL,
              d.Name AS DealershipName, d.Location AS DealershipLocation, d.Phone AS DealershipPhone
       FROM Car c
       JOIN Dealership d ON d.DealershipID = c.DealershipID
       WHERE c.CarID = @id`,
            { id: { type: sql.Int, value: req.params.id } }
        );

        if (result.recordset.length === 0) {
            return res.status(404).json({ success: false, message: 'Car not found' });
        }

        res.json({ success: true, car: result.recordset[0] });
    } catch (err) {
        console.error('Error fetching car:', err);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

module.exports = router;

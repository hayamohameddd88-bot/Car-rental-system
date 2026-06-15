const router = require('express').Router();
const { query } = require('../db');

// GET /api/dealerships  (used by carpage.html)
router.get('/', async (req, res) => {
    try {
        const result = await query(`
      SELECT DealershipID, Name, Location, Phone
      FROM Dealership
      ORDER BY Name
    `);

        res.json({ success: true, dealerships: result.recordset });
    } catch (err) {
        console.error('Error fetching dealerships:', err);
        res.status(500).json({ success: false, message: 'Server error' });
    }
});

module.exports = router;

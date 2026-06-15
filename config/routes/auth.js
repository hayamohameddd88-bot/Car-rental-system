const router = require('express').Router();
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { sql, query } = require('../db');

const JWT_SECRET = process.env.JWT_SECRET || 'rentcar_secret';
const SALT_ROUNDS = 10;

// POST /api/auth/register
router.post('/register', async (req, res) => {
    const { name, email, phone, password } = req.body;

    if (!name || !email || !phone || !password) {
        return res.status(400).json({ success: false, message: 'All fields are required.' });
    }
    if (password.length < 6) {
        return res.status(400).json({ success: false, message: 'Password must be at least 6 characters.' });
    }

    try {
        const existing = await query(
            'SELECT CustomerID FROM Customer WHERE Email = @email',
            { email: { type: sql.NVarChar, value: email } }
        );
        if (existing.recordset.length > 0) {
            return res.status(409).json({ success: false, message: 'An account with this email already exists.' });
        }

        const hashedPassword = await bcrypt.hash(password, SALT_ROUNDS);

        const result = await query(
            `INSERT INTO Customer (Name, Email, PhoneNumber, PasswordHash, Role, CreatedAt)
       OUTPUT INSERTED.CustomerID
       VALUES (@name, @email, @phone, @pwd, 'customer', GETDATE())`,
            {
                name: { type: sql.NVarChar(255), value: name },
                email: { type: sql.NVarChar(255), value: email },
                phone: { type: sql.NVarChar(50), value: phone },
                pwd: { type: sql.NVarChar(255), value: hashedPassword },
            }
        );

        const customerId = result.recordset[0].CustomerID;

        const token = jwt.sign(
            { id: customerId, email, name, role: 'customer' },
            JWT_SECRET,
            { expiresIn: '7d' }
        );

        return res.status(201).json({
            success: true,
            message: 'Account created successfully!',
            token,
            user: { id: customerId, name, email, phone, role: 'customer' },
        });
    } catch (err) {
        console.error('Register error:', err);
        return res.status(500).json({ success: false, message: 'Server error. Please try again.' });
    }
});

// POST /api/auth/login
router.post('/login', async (req, res) => {
    const { email, password } = req.body;

    if (!email || !password) {
        return res.status(400).json({ success: false, message: 'Email and password are required.' });
    }

    try {
        const result = await query(
            'SELECT CustomerID, Name, Email, PhoneNumber, PasswordHash, Role FROM Customer WHERE Email = @email',
            { email: { type: sql.NVarChar, value: email } }
        );

        if (result.recordset.length === 0) {
            return res.status(401).json({ success: false, message: 'Invalid email or password.' });
        }

        const user = result.recordset[0];
        const match = await bcrypt.compare(password, user.PasswordHash);
        if (!match) {
            return res.status(401).json({ success: false, message: 'Invalid email or password.' });
        }

        const token = jwt.sign(
            { id: user.CustomerID, email: user.Email, name: user.Name, role: user.Role },
            JWT_SECRET,
            { expiresIn: '7d' }
        );

        return res.json({
            success: true,
            message: 'Signed in successfully!',
            token,
            user: {
                id: user.CustomerID,
                name: user.Name,
                email: user.Email,
                phone: user.PhoneNumber,
                role: user.Role,
            },
        });
    } catch (err) {
        console.error('Login error:', err);
        return res.status(500).json({ success: false, message: 'Server error. Please try again.' });
    }
});

module.exports = router;

const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'rentcar_secret';

function requireAuth(req, res, next) {
    const header = req.headers.authorization || req.headers.Authorization;

    if (!header) {
        return res.status(401).json({ success: false, message: 'Authentication required.' });
    }

    // Accept both "Bearer <token>" and a raw token (booking.html sends "Bearer <token>")
    const token = header.startsWith('Bearer ') ? header.slice(7).trim() : header.trim();

    if (!token) {
        return res.status(401).json({ success: false, message: 'Authentication token missing.' });
    }

    try {
        const decoded = jwt.verify(token, JWT_SECRET);
        req.user = decoded;
        return next();
    } catch (err) {
        return res.status(401).json({ success: false, message: 'Invalid or expired token.' });
    }
}

module.exports = { requireAuth };

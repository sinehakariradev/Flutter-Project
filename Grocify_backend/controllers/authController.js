// controllers/authController.js
const bcrypt = require('bcryptjs');
const jwt    = require('jsonwebtoken');
const crypto = require('crypto');
const db     = require('../config/db');

const generateToken = (id) =>
  jwt.sign({ id }, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN || '7d' });

// ── Register ──────────────────────────────────────────────────────────────────
exports.register = async (req, res) => {
  try {
    const { name, email, password, phone } = req.body;
    if (!name || !email || !password)
      return res.status(400).json({ success: false, message: 'name, email, and password are required.' });

    const [existing] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length)
      return res.status(409).json({ success: false, message: 'Email already registered.' });

    const hash = await bcrypt.hash(password, 12);
    const [result] = await db.query(
      'INSERT INTO users (name, email, password_hash, phone) VALUES (?, ?, ?, ?)',
      [name, email, hash, phone || null]
    );

    const token = generateToken(result.insertId);
    const [user] = await db.query(
      'SELECT id, name, email, phone, avatar_url, address FROM users WHERE id = ?',
      [result.insertId]
    );

    res.status(201).json({ success: true, message: 'Registration successful.', token, user: user[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Login ─────────────────────────────────────────────────────────────────────
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password)
      return res.status(400).json({ success: false, message: 'Email and password are required.' });

    const [rows] = await db.query('SELECT * FROM users WHERE email = ? AND is_active = 1', [email]);
    if (!rows.length)
      return res.status(401).json({ success: false, message: 'Invalid credentials.' });

    const user = rows[0];
    const match = await bcrypt.compare(password, user.password_hash);
    if (!match)
      return res.status(401).json({ success: false, message: 'Invalid credentials.' });

    const token = generateToken(user.id);
    delete user.password_hash;

    res.json({ success: true, message: 'Login successful.', token, user });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Get profile ───────────────────────────────────────────────────────────────
exports.getProfile = async (req, res) => {
  res.json({ success: true, user: req.user });
};

// ── Update profile (CRUD on user) ─────────────────────────────────────────────
exports.updateProfile = async (req, res) => {
  try {
    const { name, phone, address, avatar_url } = req.body;
    await db.query(
      'UPDATE users SET name=?, phone=?, address=?, avatar_url=? WHERE id=?',
      [name || req.user.name, phone || req.user.phone, address || req.user.address,
       avatar_url || req.user.avatar_url, req.user.id]
    );
    const [updated] = await db.query(
      'SELECT id, name, email, phone, avatar_url, address FROM users WHERE id=?',
      [req.user.id]
    );
    res.json({ success: true, message: 'Profile updated.', user: updated[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Change password ───────────────────────────────────────────────────────────
exports.changePassword = async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    const [rows] = await db.query('SELECT password_hash FROM users WHERE id=?', [req.user.id]);
    const match  = await bcrypt.compare(currentPassword, rows[0].password_hash);
    if (!match)
      return res.status(400).json({ success: false, message: 'Current password is incorrect.' });

    const hash = await bcrypt.hash(newPassword, 12);
    await db.query('UPDATE users SET password_hash=? WHERE id=?', [hash, req.user.id]);
    res.json({ success: true, message: 'Password changed successfully.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Forgot password (sends token) ─────────────────────────────────────────────
exports.forgotPassword = async (req, res) => {
  try {
    const { email } = req.body;
    const [rows] = await db.query('SELECT id FROM users WHERE email=? AND is_active=1', [email]);
    if (!rows.length)
      return res.status(404).json({ success: false, message: 'No account with that email.' });

    const token   = crypto.randomBytes(32).toString('hex');
    const expires = new Date(Date.now() + 60 * 60 * 1000); // 1 hour

    await db.query(
      'INSERT INTO password_reset_tokens (user_id, token, expires_at) VALUES (?,?,?)',
      [rows[0].id, token, expires]
    );

    // In production send via email. Here we return the token for testing.
    res.json({ success: true, message: 'Reset token generated.', reset_token: token });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Reset password ────────────────────────────────────────────────────────────
exports.resetPassword = async (req, res) => {
  try {
    const { token, newPassword } = req.body;
    const [rows] = await db.query(
      'SELECT * FROM password_reset_tokens WHERE token=? AND used=0 AND expires_at > NOW()',
      [token]
    );
    if (!rows.length)
      return res.status(400).json({ success: false, message: 'Invalid or expired reset token.' });

    const hash = await bcrypt.hash(newPassword, 12);
    await db.query('UPDATE users SET password_hash=? WHERE id=?', [hash, rows[0].user_id]);
    await db.query('UPDATE password_reset_tokens SET used=1 WHERE id=?', [rows[0].id]);

    res.json({ success: true, message: 'Password reset successful.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Delete account ────────────────────────────────────────────────────────────
exports.deleteAccount = async (req, res) => {
  try {
    await db.query('UPDATE users SET is_active=0 WHERE id=?', [req.user.id]);
    res.json({ success: true, message: 'Account deactivated.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

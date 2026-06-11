// controllers/productController.js
const db = require('../config/db');

// ── All products with optional search / category filter ───────────────────────
exports.getProducts = async (req, res) => {
  try {
    const { search, category_id, featured, limit = 50, offset = 0 } = req.query;
    let sql    = `SELECT p.*, c.name AS category_name, c.color_hex
                  FROM products p
                  JOIN categories c ON c.id = p.category_id
                  WHERE p.is_active = 1`;
    const vals = [];

    if (search) {
      sql += ' AND (p.name LIKE ? OR p.description LIKE ?)';
      vals.push(`%${search}%`, `%${search}%`);
    }
    if (category_id) { sql += ' AND p.category_id = ?'; vals.push(category_id); }
    if (featured    ) { sql += ' AND p.is_featured = 1'; }

    sql += ' ORDER BY p.is_featured DESC, p.created_at DESC LIMIT ? OFFSET ?';
    vals.push(Number(limit), Number(offset));

    const [rows] = await db.query(sql, vals);
    res.json({ success: true, count: rows.length, products: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Single product ─────────────────────────────────────────────────────────────
exports.getProduct = async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT p.*, c.name AS category_name, c.color_hex
       FROM products p JOIN categories c ON c.id = p.category_id
       WHERE p.id = ? AND p.is_active = 1`,
      [req.params.id]
    );
    if (!rows.length)
      return res.status(404).json({ success: false, message: 'Product not found.' });
    res.json({ success: true, product: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── All categories ─────────────────────────────────────────────────────────────
exports.getCategories = async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM categories WHERE is_active=1 ORDER BY sort_order ASC'
    );
    res.json({ success: true, categories: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Products by category ───────────────────────────────────────────────────────
exports.getProductsByCategory = async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT p.*, c.name AS category_name, c.color_hex
       FROM products p JOIN categories c ON c.id = p.category_id
       WHERE p.category_id = ? AND p.is_active = 1
       ORDER BY p.created_at DESC`,
      [req.params.id]
    );
    res.json({ success: true, count: rows.length, products: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

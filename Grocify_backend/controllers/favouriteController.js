// controllers/favouriteController.js
const db = require('../config/db');

exports.getFavourites = async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT f.id as fav_id, p.*, c.name AS category_name
       FROM favourites f
       JOIN products p ON p.id = f.product_id
       JOIN categories c ON c.id = p.category_id
       WHERE f.user_id = ? AND p.is_active = 1
       ORDER BY f.created_at DESC`,
      [req.user.id]
    );
    res.json({ success: true, favourites: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.addFavourite = async (req, res) => {
  try {
    const { product_id } = req.body;
    if (!product_id)
      return res.status(400).json({ success: false, message: 'product_id is required.' });

    await db.query(
      'INSERT IGNORE INTO favourites (user_id, product_id) VALUES (?,?)',
      [req.user.id, product_id]
    );
    res.json({ success: true, message: 'Added to favourites.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.removeFavourite = async (req, res) => {
  try {
    await db.query(
      'DELETE FROM favourites WHERE user_id=? AND product_id=?',
      [req.user.id, req.params.productId]
    );
    res.json({ success: true, message: 'Removed from favourites.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.checkFavourite = async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT id FROM favourites WHERE user_id=? AND product_id=?',
      [req.user.id, req.params.productId]
    );
    res.json({ success: true, is_favourite: rows.length > 0 });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

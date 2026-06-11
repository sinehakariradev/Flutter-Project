// controllers/cartController.js
const db = require('../config/db');

const cartQuery = (userId) => db.query(
  `SELECT ci.id, ci.quantity, ci.product_id,
          p.name, p.price, p.image_url, p.unit, p.stock_qty,
          (ci.quantity * p.price) AS subtotal
   FROM cart_items ci
   JOIN products p ON p.id = ci.product_id
   WHERE ci.user_id = ?
   ORDER BY ci.created_at DESC`,
  [userId]
);

// ── Get cart ──────────────────────────────────────────────────────────────────
exports.getCart = async (req, res) => {
  try {
    const [items] = await cartQuery(req.user.id);
    const total   = items.reduce((s, i) => s + Number(i.subtotal), 0);
    res.json({ success: true, items, total: total.toFixed(2) });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Add to cart ───────────────────────────────────────────────────────────────
exports.addToCart = async (req, res) => {
  try {
    const { product_id, quantity = 1 } = req.body;
    if (!product_id)
      return res.status(400).json({ success: false, message: 'product_id is required.' });

    const [product] = await db.query('SELECT * FROM products WHERE id=? AND is_active=1', [product_id]);
    if (!product.length)
      return res.status(404).json({ success: false, message: 'Product not found.' });

    await db.query(
      `INSERT INTO cart_items (user_id, product_id, quantity)
       VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity)`,
      [req.user.id, product_id, quantity]
    );

    const [items] = await cartQuery(req.user.id);
    const total   = items.reduce((s, i) => s + Number(i.subtotal), 0);
    res.json({ success: true, message: 'Added to cart.', items, total: total.toFixed(2) });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Update cart item quantity ──────────────────────────────────────────────────
exports.updateCartItem = async (req, res) => {
  try {
    const { quantity } = req.body;
    if (!quantity || quantity < 1)
      return res.status(400).json({ success: false, message: 'Quantity must be at least 1.' });

    const [check] = await db.query(
      'SELECT id FROM cart_items WHERE id=? AND user_id=?',
      [req.params.id, req.user.id]
    );
    if (!check.length)
      return res.status(404).json({ success: false, message: 'Cart item not found.' });

    await db.query('UPDATE cart_items SET quantity=? WHERE id=?', [quantity, req.params.id]);

    const [items] = await cartQuery(req.user.id);
    const total   = items.reduce((s, i) => s + Number(i.subtotal), 0);
    res.json({ success: true, message: 'Cart updated.', items, total: total.toFixed(2) });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Delete cart item ──────────────────────────────────────────────────────────
exports.removeFromCart = async (req, res) => {
  try {
    const [check] = await db.query(
      'SELECT id FROM cart_items WHERE id=? AND user_id=?',
      [req.params.id, req.user.id]
    );
    if (!check.length)
      return res.status(404).json({ success: false, message: 'Cart item not found.' });

    await db.query('DELETE FROM cart_items WHERE id=?', [req.params.id]);

    const [items] = await cartQuery(req.user.id);
    const total   = items.reduce((s, i) => s + Number(i.subtotal), 0);
    res.json({ success: true, message: 'Item removed.', items, total: total.toFixed(2) });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Clear cart ────────────────────────────────────────────────────────────────
exports.clearCart = async (req, res) => {
  try {
    await db.query('DELETE FROM cart_items WHERE user_id=?', [req.user.id]);
    res.json({ success: true, message: 'Cart cleared.', items: [], total: '0.00' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

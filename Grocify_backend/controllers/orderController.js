// controllers/orderController.js
const db = require('../config/db');

// ── Place order (checkout) ────────────────────────────────────────────────────
exports.placeOrder = async (req, res) => {
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const { delivery_address, payment_method = 'cod', notes } = req.body;
    if (!delivery_address)
      return res.status(400).json({ success: false, message: 'delivery_address is required.' });

    // Fetch cart
    const [cartItems] = await conn.query(
      `SELECT ci.*, p.price, p.name, p.stock_qty
       FROM cart_items ci JOIN products p ON p.id = ci.product_id
       WHERE ci.user_id = ?`,
      [req.user.id]
    );
    if (!cartItems.length) {
      await conn.rollback();
      return res.status(400).json({ success: false, message: 'Cart is empty.' });
    }

    // Check stock
    for (const item of cartItems) {
      if (item.stock_qty < item.quantity) {
        await conn.rollback();
        return res.status(400).json({
          success: false,
          message: `Insufficient stock for ${item.name}.`
        });
      }
    }

    const totalAmount   = cartItems.reduce((s, i) => s + (i.price * i.quantity), 0);
    const deliveryCharge = totalAmount >= 500 ? 0 : 50;
    const finalAmount    = totalAmount + deliveryCharge;

    // Create order
    const [order] = await conn.query(
      `INSERT INTO orders
         (user_id, total_amount, delivery_charge, final_amount, delivery_address, payment_method, notes)
       VALUES (?,?,?,?,?,?,?)`,
      [req.user.id, totalAmount, deliveryCharge, finalAmount, delivery_address, payment_method, notes || null]
    );

    // Insert order items & decrement stock
    for (const item of cartItems) {
      await conn.query(
        `INSERT INTO order_items (order_id, product_id, product_name, unit_price, quantity, subtotal)
         VALUES (?,?,?,?,?,?)`,
        [order.insertId, item.product_id, item.name, item.price, item.quantity, item.price * item.quantity]
      );
      await conn.query(
        'UPDATE products SET stock_qty = stock_qty - ? WHERE id=?',
        [item.quantity, item.product_id]
      );
    }

    // Clear cart
    await conn.query('DELETE FROM cart_items WHERE user_id=?', [req.user.id]);

    await conn.commit();

    const [newOrder] = await conn.query('SELECT * FROM orders WHERE id=?', [order.insertId]);
    res.status(201).json({ success: true, message: 'Order placed successfully.', order: newOrder[0] });
  } catch (err) {
    await conn.rollback();
    res.status(500).json({ success: false, message: err.message });
  } finally {
    conn.release();
  }
};

// ── Get orders ────────────────────────────────────────────────────────────────
exports.getOrders = async (req, res) => {
  try {
    const [orders] = await db.query(
      'SELECT * FROM orders WHERE user_id=? ORDER BY created_at DESC',
      [req.user.id]
    );
    res.json({ success: true, orders });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Get single order with items ───────────────────────────────────────────────
exports.getOrder = async (req, res) => {
  try {
    const [orders] = await db.query(
      'SELECT * FROM orders WHERE id=? AND user_id=?',
      [req.params.id, req.user.id]
    );
    if (!orders.length)
      return res.status(404).json({ success: false, message: 'Order not found.' });

    const [items] = await db.query(
      `SELECT oi.*, p.image_url FROM order_items oi
       LEFT JOIN products p ON p.id = oi.product_id
       WHERE oi.order_id=?`,
      [req.params.id]
    );
    res.json({ success: true, order: { ...orders[0], items } });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// ── Cancel order ──────────────────────────────────────────────────────────────
exports.cancelOrder = async (req, res) => {
  try {
    const [orders] = await db.query(
      "SELECT * FROM orders WHERE id=? AND user_id=? AND status='placed'",
      [req.params.id, req.user.id]
    );
    if (!orders.length)
      return res.status(400).json({ success: false, message: 'Order cannot be cancelled.' });

    await db.query("UPDATE orders SET status='cancelled' WHERE id=?", [req.params.id]);
    res.json({ success: true, message: 'Order cancelled.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// routes/cart.js
const router = require('express').Router();
const ctrl   = require('../controllers/cartController');
const { authenticate } = require('../middleware/auth');

router.get   ('/',       authenticate, ctrl.getCart);
router.post  ('/',       authenticate, ctrl.addToCart);
router.put   ('/:id',    authenticate, ctrl.updateCartItem);
router.delete('/:id',    authenticate, ctrl.removeFromCart);
router.delete('/',       authenticate, ctrl.clearCart);

module.exports = router;

// ─────────────────────────────────────────────────────────────────────────────

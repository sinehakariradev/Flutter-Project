// routes/orders.js
const router = require('express').Router();
const ctrl   = require('../controllers/orderController');
const { authenticate } = require('../middleware/auth');

router.get   ('/',         authenticate, ctrl.getOrders);
router.post  ('/',         authenticate, ctrl.placeOrder);
router.get   ('/:id',      authenticate, ctrl.getOrder);
router.patch ('/:id/cancel', authenticate, ctrl.cancelOrder);

module.exports = router;

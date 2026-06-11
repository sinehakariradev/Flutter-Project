// routes/auth.js
const router     = require('express').Router();
const ctrl       = require('../controllers/authController');
const { authenticate } = require('../middleware/auth');

router.post('/register',         ctrl.register);
router.post('/login',            ctrl.login);
router.post('/forgot-password',  ctrl.forgotPassword);
router.post('/reset-password',   ctrl.resetPassword);
router.get ('/profile',          authenticate, ctrl.getProfile);
router.put ('/profile',          authenticate, ctrl.updateProfile);
router.put ('/change-password',  authenticate, ctrl.changePassword);
router.delete('/account',        authenticate, ctrl.deleteAccount);

module.exports = router;

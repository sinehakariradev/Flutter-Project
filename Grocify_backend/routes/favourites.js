// routes/favourites.js
const router = require('express').Router();
const ctrl   = require('../controllers/favouriteController');
const { authenticate } = require('../middleware/auth');

router.get   ('/',                   authenticate, ctrl.getFavourites);
router.post  ('/',                   authenticate, ctrl.addFavourite);
router.get   ('/:productId/check',   authenticate, ctrl.checkFavourite);
router.delete('/:productId',         authenticate, ctrl.removeFavourite);

module.exports = router;

const express = require('express');
const { asyncHandler } = require('../utils/http');
const { requireAuth } = require('../middleware/auth');
const auth = require('../controllers/authController');
const api = require('../controllers/resourceController');

const router = express.Router();
const wrap = (handler) => asyncHandler(handler);

router.get('/health', (req, res) => {
  res.json({ ok: true, service: 'glow-diet-api' });
});

router.post('/auth/register', wrap(auth.register));
router.post('/auth/login', wrap(auth.login));
router.post('/auth/forgot-password', wrap(auth.forgotPassword));
router.post('/auth/reset-password', wrap(auth.resetPassword));
router.get('/auth/me', requireAuth, wrap(auth.me));

router.get('/reference', wrap(api.reference));

router.get('/profile', requireAuth, wrap(api.profile));
router.put('/profile', requireAuth, wrap(api.updateProfile));
router.put('/settings', requireAuth, wrap(api.settings));

router.get('/goals', requireAuth, wrap(api.goals));
router.post('/goals', requireAuth, wrap(api.postGoal));
router.put('/goals/:id', requireAuth, wrap(api.putGoal));

router.get('/meals', requireAuth, wrap(api.meals));
router.get('/foods', requireAuth, wrap(api.foods));
router.post('/meal-logs', requireAuth, wrap(api.postMealLog));
router.get('/meal-logs', requireAuth, wrap(api.mealLogs));
router.delete('/meal-logs/:id', requireAuth, wrap(api.removeMealLog));

router.get('/workouts', requireAuth, wrap(api.workouts));
router.get('/workouts/:id', requireAuth, wrap(api.workout));
router.post('/workout-logs', requireAuth, wrap(api.postWorkoutLog));
router.get('/workout-logs', requireAuth, wrap(api.workoutLogs));

router.get('/progress', requireAuth, wrap(api.progressSummary));
router.post('/weight-logs', requireAuth, wrap(api.postWeight));
router.get('/weight-logs', requireAuth, wrap(api.weights));
router.post('/step-logs', requireAuth, wrap(api.postSteps));

router.get('/subscription', requireAuth, wrap(api.subscription));
router.post('/subscription/demo-checkout', requireAuth, wrap(api.demoCheckout));

router.get('/dashboard', requireAuth, wrap(api.dashboard));
router.get('/coach/messages', requireAuth, wrap(api.coachHistory));
router.post('/coach/chat', requireAuth, wrap(api.coachChat));
router.post('/scanner/demo', requireAuth, wrap(api.scanDemo));

module.exports = router;

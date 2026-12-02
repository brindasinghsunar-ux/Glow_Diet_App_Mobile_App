const path = require('path');
const dotenv = require('dotenv');

dotenv.config({ path: path.join(__dirname, '../../.env') });

function env() {
  const nodeEnv = process.env.NODE_ENV || 'development';
  const jwtSecret = process.env.JWT_SECRET || (nodeEnv === 'production' ? '' : 'glow-diet-dev-secret-change-me');
  if (!jwtSecret) {
    throw new Error('JWT_SECRET is required in production.');
  }
  return {
    nodeEnv,
    port: Number(process.env.PORT || 3000),
    jwtSecret,
    dbPath: process.env.DB_PATH
      ? path.resolve(process.env.DB_PATH)
      : path.join(__dirname, '../../database/glow_diet.db'),
    demoPasswordReset: nodeEnv !== 'production' && process.env.DEMO_PASSWORD_RESET !== 'false',
    monthlyPrice: Number(process.env.SUBSCRIPTION_MONTHLY_PRICE || 4.99),
    trialDays: Number(process.env.SUBSCRIPTION_TRIAL_DAYS || 14),
    foodVisionUrl: process.env.FOOD_VISION_API_URL || '',
    foodVisionKey: process.env.FOOD_VISION_API_KEY || '',
    coachApiUrl: process.env.COACH_API_URL || '',
    coachApiKey: process.env.COACH_API_KEY || '',
  };
}

module.exports = { env };

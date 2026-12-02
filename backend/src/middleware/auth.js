const jwt = require('jsonwebtoken');
const { env } = require('../config/env');
const { HttpError } = require('../utils/http');

function signToken(userId) {
  return jwt.sign({ sub: userId }, env().jwtSecret, { expiresIn: '7d' });
}

function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) {
    next(new HttpError(401, 'Please sign in to continue.'));
    return;
  }
  try {
    const payload = jwt.verify(token, env().jwtSecret);
    req.userId = Number(payload.sub);
    if (!req.userId) throw new Error('missing subject');
    next();
  } catch (error) {
    next(new HttpError(401, 'Your session has expired. Please sign in again.'));
  }
}

module.exports = { signToken, requireAuth };

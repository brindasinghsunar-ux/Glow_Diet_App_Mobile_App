const bcrypt = require('bcryptjs');
const crypto = require('crypto');
const { get, run } = require('../db/database');
const { HttpError } = require('../utils/http');
const { nowIso } = require('../utils/dates');
const { env } = require('../config/env');
const { signToken } = require('../middleware/auth');
const { loadProfile, presentProfile } = require('../services/profileService');

function publicUser(db, userId) {
  return presentProfile(loadProfile(db, userId));
}

function register(req, res) {
  const db = req.app.get('db');
  const email = String(req.body.email || '').trim().toLowerCase();
  const password = String(req.body.password || '');
  const fullName = String(req.body.fullName || '').trim();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    throw new HttpError(400, 'Enter a valid email address.');
  }
  if (fullName.length < 2 || fullName.length > 80) {
    throw new HttpError(400, 'Enter your name (2–80 characters).');
  }
  if (password.length < 8 || !/[A-Za-z]/.test(password) || !/\d/.test(password)) {
    throw new HttpError(400, 'Use a password with at least 8 characters, including a letter and a number.');
  }
  if (get(db, 'SELECT id FROM users WHERE email = ?', [email])) {
    throw new HttpError(409, 'An account with this email already exists.');
  }
  const stamp = nowIso();
  const passwordHash = bcrypt.hashSync(password, 10);
  const created = run(
    db,
    'INSERT INTO users (email, password_hash, full_name, created_at, updated_at) VALUES (?, ?, ?, ?, ?)',
    [email, passwordHash, fullName, stamp, stamp]
  );
  run(
    db,
    `INSERT INTO health_profiles (user_id, dietary_preference, budget_preference, health_conditions, other_allergies, other_injuries, created_at, updated_at)
     VALUES (?, 'no_preference', 'flexible', '', '', '', ?, ?)`,
    [created.id, stamp, stamp]
  );
  run(
    db,
    `INSERT INTO user_settings (user_id, notify_meals, notify_workouts, notify_motivation, share_analytics, updated_at)
     VALUES (?, 1, 1, 1, 0, ?)`,
    [created.id, stamp]
  );
  res.status(201).json({ token: signToken(created.id), user: publicUser(db, created.id) });
}

function login(req, res) {
  const db = req.app.get('db');
  const email = String(req.body.email || '').trim().toLowerCase();
  const password = String(req.body.password || '');
  const user = get(db, 'SELECT * FROM users WHERE email = ?', [email]);
  if (!user || !bcrypt.compareSync(password, user.password_hash)) {
    throw new HttpError(401, 'Email or password is incorrect.');
  }
  res.json({ token: signToken(user.id), user: publicUser(db, user.id) });
}

function me(req, res) {
  res.json({ user: publicUser(req.app.get('db'), req.userId) });
}

function forgotPassword(req, res) {
  const db = req.app.get('db');
  const email = String(req.body.email || '').trim().toLowerCase();
  const user = get(db, 'SELECT id FROM users WHERE email = ?', [email]);
  const payload = {
    message: 'If an account exists for that email, a reset code has been created. Email delivery is not configured in this build.',
  };
  if (user && env().demoPasswordReset) {
    const code = String(crypto.randomInt(100000, 999999));
    const tokenHash = crypto.createHash('sha256').update(code).digest('hex');
    const expires = new Date(Date.now() + 15 * 60 * 1000).toISOString();
    run(
      db,
      'INSERT INTO password_resets (user_id, token_hash, expires_at, used, created_at) VALUES (?, ?, ?, 0, ?)',
      [user.id, tokenHash, expires, nowIso()]
    );
    payload.demoResetCode = code;
    payload.demoNote = 'Development only: this code is shown because email is not connected. It expires in 15 minutes.';
  }
  res.json(payload);
}

function resetPassword(req, res) {
  const db = req.app.get('db');
  const email = String(req.body.email || '').trim().toLowerCase();
  const code = String(req.body.code || '').trim();
  const password = String(req.body.password || '');
  if (password.length < 8 || !/[A-Za-z]/.test(password) || !/\d/.test(password)) {
    throw new HttpError(400, 'Use a password with at least 8 characters, including a letter and a number.');
  }
  const user = get(db, 'SELECT id FROM users WHERE email = ?', [email]);
  if (!user) throw new HttpError(400, 'That reset code is invalid or has expired.');
  const tokenHash = crypto.createHash('sha256').update(code).digest('hex');
  const reset = get(
    db,
    `SELECT * FROM password_resets
     WHERE user_id = ? AND token_hash = ? AND used = 0
     ORDER BY id DESC LIMIT 1`,
    [user.id, tokenHash]
  );
  if (!reset || reset.expires_at < nowIso()) {
    throw new HttpError(400, 'That reset code is invalid or has expired.');
  }
  run(db, 'UPDATE users SET password_hash = ?, updated_at = ? WHERE id = ?', [bcrypt.hashSync(password, 10), nowIso(), user.id]);
  run(db, 'UPDATE password_resets SET used = 1 WHERE id = ?', [reset.id]);
  res.json({ message: 'Password updated. You can sign in with the new password.' });
}

module.exports = { register, login, me, forgotPassword, resetPassword };

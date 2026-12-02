function isoDate(date = new Date()) {
  const z = (n) => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${z(date.getMonth() + 1)}-${z(date.getDate())}`;
}

function nowIso() {
  return new Date().toISOString();
}

function isIsoDate(value) {
  return typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value);
}

function assertLogDate(value) {
  const day = value || isoDate();
  if (!isIsoDate(day)) {
    const { HttpError } = require('./http');
    throw new HttpError(400, 'Please use a valid date (YYYY-MM-DD).');
  }
  if (day > isoDate()) {
    const { HttpError } = require('./http');
    throw new HttpError(400, 'A log date cannot be in the future.');
  }
  return day;
}

module.exports = { isoDate, nowIso, isIsoDate, assertLogDate };

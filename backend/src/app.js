const express = require('express');
const cors = require('cors');
const routes = require('./routes');
const { sendError, HttpError } = require('./utils/http');

function createApp(db) {
  const app = express();
  app.set('db', db);
  app.disable('x-powered-by');
  app.use(cors());
  app.use(express.json({ limit: '1mb' }));
  app.use('/api', routes);
  app.use((req, res, next) => next(new HttpError(404, 'That route does not exist.')));
  app.use(sendError);
  return app;
}

module.exports = { createApp };

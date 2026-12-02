const http = require('http');
const { env } = require('../backend/src/config/env');

const { port } = env();
let handled = false;

function startBackend() {
  if (handled) return;
  handled = true;
  require('../backend/src/server');
}

function reportPortConflict() {
  if (handled) return;
  handled = true;
  console.error(
    `Port ${port} is in use, but it did not respond as the Glow Diet API. ` +
      'Stop the other service or configure a different PORT.',
  );
  process.exitCode = 1;
}

const request = http.get(
  {
    hostname: '127.0.0.1',
    port,
    path: '/api/health',
  },
  (response) => {
    let body = '';
    response.setEncoding('utf8');
    response.on('data', (chunk) => {
      body += chunk;
    });
    response.on('end', () => {
      try {
        const health = JSON.parse(body);
        if (
          response.statusCode === 200 &&
          health.ok === true &&
          health.service === 'glow-diet-api'
        ) {
          handled = true;
          console.log(`Glow Diet API is already running on port ${port}.`);
          return;
        }
      } catch {
        reportPortConflict();
        return;
      }

      reportPortConflict();
    });
  },
);

request.setTimeout(1000, () => {
  reportPortConflict();
  request.destroy();
});

request.on('error', (error) => {
  if (handled) return;
  if (error.code === 'ECONNREFUSED') {
    startBackend();
    return;
  }

  console.error(`Could not check port ${port}: ${error.message}`);
  process.exitCode = 1;
});

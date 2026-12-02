const { createApp } = require('./app');
const { env } = require('./config/env');
const { openDatabase } = require('./db/database');
const { migrate } = require('./db/seed');

const config = env();
const db = openDatabase(config.dbPath);
migrate(db);
const app = createApp(db);

const server = app.listen(config.port, () => {
  console.log(`Glow Diet API listening on http://localhost:${config.port}`);
});

server.on('error', (error) => {
 if (error.code === 'EADDRINUSE') {
   console.error(
     `Port ${config.port} is already in use. If Glow Diet API is running, keep using it; otherwise stop the other service or configure a different PORT.`,
   );
   process.exitCode = 1;
   return;
 }

 console.error('Unable to start Glow Diet API:', error);
 process.exitCode = 1;
});

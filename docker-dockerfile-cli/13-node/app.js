const express = require('express');

const app = express();
const port = 3000;

app.get('/', (_request, response) => {
  response.send('Hello from Node.js in Docker! 🐳');
});

app.listen(port, '0.0.0.0', () => {
  console.log(`Listening on port ${port}`);
});

const express = require('express');
const app = express();
const PORT = process.env.PORT || 8980;

app.get('/', (req, res) => {
  res.send('Hello, World!');
});

app.get('/hello-whale', (req, res) => {
  res.type('text').send(
    [
      'Hello, Whale!',
      '',
      '     __',
      ' ___( o)>',
      ' \\ <_. )',
      "  `---'",
      '',
      'In honor of Docker.',
      '',
    ].join('\n')
  );
});

app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

app.get('/hello-codex', (req, res) => {
  res.type('text').send('Hello, Codex!');
});

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Server is running on http://localhost:${PORT}`);
  });
}

module.exports = { app };

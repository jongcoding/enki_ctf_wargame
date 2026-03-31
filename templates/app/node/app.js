const express = require('express');
const crypto = require('crypto');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;
const FLAG = process.env.FLAG || 'FLAG{placeholder_flag}';
const INTERNAL_URL = process.env.INTERNAL_URL || 'http://internal:5000';

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, 'public')));

// Session store (in-memory for CTF)
const sessions = new Map();

function generateToken() {
  return crypto.randomBytes(32).toString('hex');
}

// --- Routes ---

app.get('/', (req, res) => {
  res.send(`<!DOCTYPE html>
<html>
<head><title>Challenge</title></head>
<body>
  <h1>Welcome</h1>
  <!-- CHALLENGE: Modify this template -->
</body>
</html>`);
});

// Report URL to admin bot
app.post('/report', async (req, res) => {
  const { url } = req.body;
  if (!url || typeof url !== 'string') {
    return res.status(400).json({ error: 'URL required' });
  }
  try {
    const botUrl = process.env.BOT_URL || 'http://bot:8080';
    await fetch(`${botUrl}/visit`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ url }),
    });
    res.json({ success: true, message: 'Admin will visit your URL' });
  } catch (e) {
    res.status(500).json({ error: 'Bot service unavailable' });
  }
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on port ${PORT}`);
});

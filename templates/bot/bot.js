const express = require('express');
const puppeteer = require('puppeteer');

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 8080;
const APP_URL = process.env.APP_URL || 'http://app:3000';
const ADMIN_TOKEN = process.env.ADMIN_TOKEN || 'admin-secret-token';
const FLAG = process.env.FLAG || 'FLAG{placeholder_flag}';

// Rate limiter
const visits = new Map();
const RATE_LIMIT = 10_000; // 10 seconds between visits

async function visitUrl(url) {
  const browser = await puppeteer.launch({
    headless: 'new',
    args: [
      '--no-sandbox',
      '--disable-setuid-sandbox',
      '--disable-dev-shm-usage',
      '--disable-gpu',
    ],
  });

  try {
    const page = await browser.newPage();

    // Set admin cookies/auth before visiting
    await page.setCookie({
      name: 'session',
      value: ADMIN_TOKEN,
      domain: new URL(APP_URL).hostname,
      path: '/',
      httpOnly: true,
      sameSite: 'Lax',
    });

    // Visit the app first (establish session)
    await page.goto(APP_URL, { waitUntil: 'networkidle2', timeout: 5000 });

    // Then visit the submitted URL
    await page.goto(url, { waitUntil: 'networkidle2', timeout: 10000 });

    // Wait for any async operations
    await new Promise(r => setTimeout(r, 3000));

  } catch (e) {
    console.error('Visit error:', e.message);
  } finally {
    await browser.close();
  }
}

app.post('/visit', async (req, res) => {
  const { url } = req.body;
  if (!url) return res.status(400).json({ error: 'URL required' });

  // Rate limit by IP
  const ip = req.ip;
  const last = visits.get(ip) || 0;
  if (Date.now() - last < RATE_LIMIT) {
    return res.status(429).json({ error: 'Rate limited' });
  }
  visits.set(ip, Date.now());

  res.json({ success: true });

  // Visit asynchronously
  visitUrl(url).catch(e => console.error('Async visit error:', e.message));
});

app.get('/health', (req, res) => res.json({ status: 'ok' }));

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Bot listening on port ${PORT}`);
});

from flask import Flask, request, jsonify, render_template_string
import os
import secrets
import httpx

app = Flask(__name__)
PORT = int(os.environ.get('PORT', 3000))
FLAG = os.environ.get('FLAG', 'FLAG{placeholder_flag}')
INTERNAL_URL = os.environ.get('INTERNAL_URL', 'http://internal:5000')

# Session store (in-memory for CTF)
sessions = {}

def generate_token():
    return secrets.token_hex(32)

# --- Routes ---

@app.route('/')
def index():
    return render_template_string('''<!DOCTYPE html>
<html>
<head><title>Challenge</title></head>
<body>
  <h1>Welcome</h1>
  <!-- CHALLENGE: Modify this template -->
</body>
</html>''')

@app.route('/report', methods=['POST'])
def report():
    data = request.get_json(silent=True) or request.form
    url = data.get('url', '')
    if not url or not isinstance(url, str):
        return jsonify(error='URL required'), 400
    try:
        bot_url = os.environ.get('BOT_URL', 'http://bot:8080')
        httpx.post(f'{bot_url}/visit', json={'url': url}, timeout=5)
        return jsonify(success=True, message='Admin will visit your URL')
    except Exception:
        return jsonify(error='Bot service unavailable'), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=PORT)

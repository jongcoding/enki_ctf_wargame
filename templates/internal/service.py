from flask import Flask, request, jsonify
import os

app = Flask(__name__)
PORT = int(os.environ.get('PORT', 5000))
FLAG = os.environ.get('FLAG', 'FLAG{placeholder_flag}')
INTERNAL_SECRET = os.environ.get('INTERNAL_SECRET', 'internal-secret-key')

@app.route('/')
def index():
    return jsonify(service='internal', status='running')

@app.route('/flag', methods=['GET'])
def get_flag():
    # Only accessible from trusted services via internal network
    auth = request.headers.get('X-Internal-Auth', '')
    if auth != INTERNAL_SECRET:
        return jsonify(error='Unauthorized'), 403
    return jsonify(flag=FLAG)

@app.route('/health')
def health():
    return jsonify(status='ok')

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=PORT)

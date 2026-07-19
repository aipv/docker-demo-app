from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import os
from datetime import datetime, timezone

APP_NAME = os.getenv("APP_NAME", "Docker Demo App")
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")
PORT = int(os.getenv("PORT", "8080"))

class Handler(BaseHTTPRequestHandler):
    def _send(self, status, body, content_type="application/json"):
        data = body.encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path == "/health":
            payload = {
                "status": "ok",
                "app": APP_NAME,
                "version": APP_VERSION,
                "time": datetime.now(timezone.utc).isoformat()
            }
            self._send(200, json.dumps(payload))
            return

        if self.path == "/":
            html = f"""<!doctype html>
<html>
<head><meta charset="utf-8"><title>{APP_NAME}</title></head>
<body>
  <h1>{APP_NAME}</h1>
  <p>Version: {APP_VERSION}</p>
  <p>Docker application is running.</p>
  <p><a href="/health">Health check</a></p>
</body>
</html>"""
            self._send(200, html, "text/html; charset=utf-8")
            return

        self._send(404, json.dumps({"error": "not found"}))

    def log_message(self, fmt, *args):
        print(f"{self.address_string()} - {fmt % args}")

if __name__ == "__main__":
    server = HTTPServer(("0.0.0.0", PORT), Handler)
    print(f"{APP_NAME} {APP_VERSION} listening on port {PORT}")
    server.serve_forever()

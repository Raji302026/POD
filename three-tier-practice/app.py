import socket
from http.server import BaseHTTPRequestHandler, HTTPServer
import time

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/slow":
            time.sleep(10)
        try:
            socket.create_connection(("db", 5432), timeout=2).close()
            code, body = 200, b"app ok, db reachable\n"
        except OSError:
            code, body = 500, b"app up, db NOT reachable\n"
        self.send_response(code)
        self.end_headers()
        self.wfile.write(body)

HTTPServer(("0.0.0.0", 8000), Handler).serve_forever()

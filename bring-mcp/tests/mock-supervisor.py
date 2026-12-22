"""Verify the actual app startup announcement over a local socket in Linux CI."""
import http.server
import json
from pathlib import Path
import socketserver
import sys

directory = Path(sys.argv[1])


class Discovery(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        message = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        if self.path != '/discovery' or 'Authorization' in self.headers or message != {
            'service': 'mcp', 'config': {'url': 'http://test-bring-mcp:8080/mcp'}
        }:
            self.send_error(400)
            return
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b'{"result":"ok","data":{"uuid":"0123456789abcdef0123456789abcdef"}}')
        (directory / 'registered').touch()


with socketserver.UnixStreamServer(str(directory / 'supervisor.sock'), Discovery) as server:
    server.serve_forever()

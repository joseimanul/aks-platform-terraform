import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from os import getenv


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/healthz":
            self._send_json({"status": "ok"})
            return

        if self.path == "/":
            self._send_json(
                {
                    "app": "aks-hello",
                    "message": "Hello from AKS, ACR, and Helm",
                    "version": getenv("APP_VERSION", "dev"),
                }
            )
            return

        self.send_error(404, "Not Found")

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args), flush=True)

    def _send_json(self, payload):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    port = int(getenv("PORT", "8080"))
    server = ThreadingHTTPServer(("0.0.0.0", port), Handler)
    print(f"Listening on port {port}", flush=True)
    server.serve_forever()

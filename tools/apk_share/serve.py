"""Servidor HTTP local solo para descargar los APKs en la red Wi-Fi."""
import functools
import http.server
import mimetypes
from pathlib import Path

SHARE_DIR = Path(r"i:\___IA_mobile\vascos-azutan\tools\apk_share")
mimetypes.add_type("application/vnd.android.package-archive", ".apk")


class Handler(http.server.SimpleHTTPRequestHandler):
    def list_directory(self, path):
        self.send_error(403, "Directory listing disabled")
        return None


if __name__ == "__main__":
    handler = functools.partial(Handler, directory=str(SHARE_DIR))
    server = http.server.ThreadingHTTPServer(("0.0.0.0", 8765), handler)
    print("Serving APKs on http://0.0.0.0:8765 (LAN: http://192.168.1.36:8765/)", flush=True)
    server.serve_forever()

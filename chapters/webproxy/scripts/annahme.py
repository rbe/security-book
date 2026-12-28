#!/usr/bin/env python3
"""Receives documents from strangers: checks size and type, scans, stores under a new name."""
import os, secrets, subprocess, tempfile
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

FOLDER = "/srv/belege"
LIMIT = 5_000_000
TYPES = {b"%PDF-": ".pdf", b"\x89PNG\r\n": ".png", b"\xff\xd8\xff": ".jpg"}

class Receiver(BaseHTTPRequestHandler):
    def answer(self, code, text):
        self.send_response(code)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.end_headers()
        self.wfile.write((text + "\n").encode())

    def do_GET(self):
        self.answer(200, f"Angemeldet als: {self.headers.get('X-User', 'niemand')}")

    def do_POST(self):
        size = int(self.headers.get("Content-Length", 0))
        if not 0 < size <= LIMIT:
            return self.answer(413, "zu groß oder leer")
        data = self.rfile.read(size)
        ending = next((e for start, e in TYPES.items() if data.startswith(start)), None)
        if ending is None:
            return self.answer(415, "nur PDF, PNG und JPEG")
        with tempfile.NamedTemporaryFile(dir=FOLDER, prefix="pruefung-") as temp:
            temp.write(data)
            temp.flush()
            scan = subprocess.run(["clamdscan", "--stream", "--no-summary", temp.name],
                                  capture_output=True, text=True)
            print(self.headers.get("X-User"), scan.stdout.strip(), flush=True)
            if scan.returncode == 1:
                return self.answer(422, "vom Virenscanner abgelehnt")
            if scan.returncode != 0:
                return self.answer(503, "Virenscanner antwortet nicht")
            name = secrets.token_hex(16) + ending
            os.link(temp.name, os.path.join(FOLDER, name))
        self.answer(201, f"gespeichert als {name}")

ThreadingHTTPServer(("127.0.0.1", 8090), Receiver).serve_forever()

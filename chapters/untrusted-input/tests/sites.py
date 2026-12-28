"""Three small HTTPS sites for the tests of this chapter: the shop, the blog on a sister address and
a foreign site. Every page has one property that a table of the chapter talks about.

usage: sites.py CERTIFICATE KEY "CSP HEADER OF THE CHAPTER"
"""
import html
import ssl
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CERTIFICATE, KEY, POLICY = sys.argv[1:]
RUN = "document.title='fremd'"
SCRIPT = f"<script>{RUN}</script>"

# The rows of the table "Auf die Stelle kommt es an", in the same order
PLACES = [
    f"<p>{SCRIPT}</p>",
    f"<p>{html.escape(SCRIPT)}</p>",
    f'<input value="{html.escape(chr(34) + " autofocus onfocus=" + RUN)}">',
    f"<input value={html.escape('x autofocus onfocus=' + RUN)}>",
    f'<a href="{html.escape("javascript:void(" + RUN + ")")}">Link</a>',
    f"<script>var name = '{html.escape(chr(39) + ';' + RUN + ';' + chr(39), quote=False)}'</script>",
    "<p id=x></p><script>x.innerHTML = decodeURIComponent(location.hash.slice(1))</script>",
    "<p id=x></p><script>x.textContent = decodeURIComponent(location.hash.slice(1))</script>",
]


class Site(BaseHTTPRequestHandler):
    def reply(self, text, *headers):
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        for name, value in headers:
            self.send_header(name, value)
        self.end_headers()
        self.wfile.write(f"<!DOCTYPE html><title>Seite</title>{text}".encode())

    def order(self):
        """An order that changes something: cookie, then the origin if the address asks for it."""
        if "sitzung=chefin" not in self.headers.get("Cookie", ""):
            return self.reply("gesperrt")
        if self.path.endswith("pruefen") and self.headers.get("Sec-Fetch-Site") != "same-origin":
            return self.reply("gesperrt")
        return self.reply("ausgeführt")

    def do_GET(self):
        path, _, value = self.path.partition("?")
        if path == "/cookie":  # sets the cookie from the query
            return self.reply("gesetzt", ("Set-Cookie", value.replace("%20", " ")))
        if path.startswith("/auftrag"):
            return self.order()
        if path == "/ausloeser":  # a form and a link to an order in the shop
            order = f"https://shop.buero.example/auftrag{value}"
            return self.reply(f"<form method=post action={order}><button>Los</button></form><a href={order}>Los</a>")
        if path == "/rahmen":
            return self.reply(f"<iframe src=https://shop.buero.example/{value}></iframe>")
        if path == "/csp":
            return self.reply(PLACES[0] + "inhalt", ("Content-Security-Policy", POLICY))
        if path == "/self":
            return self.reply("inhalt", ("Content-Security-Policy", "frame-ancestors 'self'"))
        if path.startswith("/stelle"):
            return self.reply(PLACES[int(path[-1])])
        return self.reply(f"inhalt {self.headers.get('Cookie', '')}")

    def do_POST(self):
        self.order()


server = ThreadingHTTPServer(("", 443), Site)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(CERTIFICATE, KEY)
server.socket = context.wrap_socket(server.socket, server_side=True)
server.serve_forever()

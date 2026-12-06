import http.server
import socketserver
import threading
import unittest

from scripts.application_health import check


class TestApplicationHealth(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        class Handler(http.server.BaseHTTPRequestHandler):
            def do_GET(self):
                if self.path == "/ok":
                    self.send_response(200)
                    self.end_headers()
                    self.wfile.write(b"ok")
                elif self.path == "/notfound":
                    self.send_response(404)
                    self.end_headers()
                elif self.path == "/error":
                    self.send_response(500)
                    self.end_headers()
                elif self.path == "/slow":
                    import time
                    time.sleep(2)
                    self.send_response(200)
                    self.end_headers()
                else:
                    self.send_response(404)
                    self.end_headers()

            def log_message(self, *args):
                pass

        socketserver.TCPServer.allow_reuse_address = True
        cls.server = socketserver.TCPServer(("127.0.0.1", 0), Handler)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()
        cls.thread.join(timeout=5)

    def url(self, path):
        return "http://127.0.0.1:{}/{}".format(self.port, path.lstrip("/"))

    def test_ok(self):
        ok, status, _ = check(self.url("/ok"), 200, 5)
        self.assertTrue(ok)
        self.assertEqual(status, 200)

    def test_not_found(self):
        ok, status, _ = check(self.url("/notfound"), 200, 5)
        self.assertFalse(ok)
        self.assertEqual(status, 404)

    def test_server_error(self):
        ok, status, _ = check(self.url("/error"), 200, 5)
        self.assertFalse(ok)
        self.assertEqual(status, 500)

    def test_timeout(self):
        ok, status, reason = check(self.url("/slow"), 200, 1)
        self.assertFalse(ok)
        self.assertIsNone(status)
        self.assertIn("timed out", reason.lower())

    def test_invalid_url(self):
        ok, status, reason = check("not-a-url", 200, 5)
        self.assertFalse(ok)
        self.assertIsNone(status)
        self.assertIn("invalid url", reason.lower())

    def test_connection_refused(self):
        ok, status, _ = check("http://127.0.0.1:65530/", 200, 2)
        self.assertFalse(ok)
        self.assertIsNone(status)


if __name__ == "__main__":
    unittest.main()

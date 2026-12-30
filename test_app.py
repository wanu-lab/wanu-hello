import threading
import urllib.error
import urllib.request
from http.server import ThreadingHTTPServer

import pytest

import app


@pytest.fixture
def url():
    server = ThreadingHTTPServer(("127.0.0.1", 0), app.Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    yield f"http://127.0.0.1:{server.server_port}"
    server.shutdown()
    server.server_close()


def test_message(url):
    with urllib.request.urlopen(url + "/") as r:
        assert r.status == 200
        assert r.read().decode() == app.MESSAGE + "\n"


def test_healthz(url):
    with urllib.request.urlopen(url + "/healthz") as r:
        assert (r.status, r.read()) == (200, b"ok\n")


def test_other_path_is_404(url):
    with pytest.raises(urllib.error.HTTPError) as e:
        urllib.request.urlopen(url + "/none")
    assert e.value.code == 404


def test_message_is_one_line():
    assert app.MESSAGE.strip() and "\n" not in app.MESSAGE

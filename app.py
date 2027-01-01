"""글자 한 줄과 상태 확인 주소만 있는 아주 작은 웹 앱. 파이썬에 들어 있는 것만 쓴다."""

import signal
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

# 연습: 따옴표 안의 글자만 바꾼다
MESSAGE = "wanu-hello: 세 번째 글자"

PORT = 8080


class Handler(BaseHTTPRequestHandler):
    # 연결만 해 두고 말이 없는 손님을 오래 기다리지 않는다
    timeout = 10

    def do_GET(self):
        if self.path == "/":
            self.reply(200, MESSAGE)
        elif self.path == "/healthz":
            self.reply(200, "ok")
        else:
            self.reply(404, "not found")

    def reply(self, status, text):
        body = f"{text}\n".encode()
        self.send_response(status)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def version_string(self):
        return "wanu-hello"

    def log_message(self, format, *args):
        # 상태 확인은 몇 초마다 온다. 기록에 남기지 않는다
        if getattr(self, "path", "") != "/healthz":
            super().log_message(format, *args)


def main():
    # 끄라는 신호를 받으면 바로 끝낸다. 없으면 쿠버네티스가 30초를 기다린다
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    ThreadingHTTPServer(("", PORT), Handler).serve_forever()


if __name__ == "__main__":
    main()

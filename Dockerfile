# 파이썬만 들어 있는 작은 이미지. 태그가 바뀌어도 digest 가 같은 것만 받는다
FROM python:3.13-alpine@sha256:2dafa4c95926379dcc636436837cce19e084c7c42cf65f141e011529febca06e
COPY app.py /app/app.py
# root 가 아닌 번호. 이름은 필요 없다
USER 10001:10001
EXPOSE 8080
# -B: 실행하면서 파일을 만들지 않는다 (디스크가 읽기 전용이다). -u: 기록을 바로 내보낸다
CMD ["python", "-B", "-u", "/app/app.py"]

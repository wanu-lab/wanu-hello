# wanu-hello

글자 한 줄을 보여 주는 아주 작은 웹 앱. 「merge 하면 이미지가 되고, 그 이미지를 배포한다」를 연습하려고 만들었다.

| 주소 | 답 |
|---|---|
| `/` | 글자 한 줄 (`app.py` 의 `MESSAGE`) |
| `/healthz` | `ok` |

- 파이썬에 들어 있는 것만 쓴다. 데이터베이스와 비밀값이 없다.
- PR 에서는 이미지를 만들어 켜 보기만 한다. `main` 에 merge 하면 `ghcr.io/wanu-lab/wanu-hello:sha-<커밋 12자>` 로 올린다. `latest` 는 쓰지 않는다.
- root 가 아닌 사용자로, 읽기 전용 디스크에서 돈다.

노트북에서 켜 보기: `python app.py` 를 실행하고 http://localhost:8080 을 연다. 끌 때는 Ctrl+C.

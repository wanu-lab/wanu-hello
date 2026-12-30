#!/usr/bin/env bash
# 이미지를 만들고 올린다. GitHub 의 컴퓨터에서만 돈다.
#   image.sh build   만들어서 서버와 같은 조건으로 켜 본다
#   image.sh push    방금 만든 것을 GHCR 에 올린다. 같은 태그가 이미 있으면 올리지 않는다
set -euo pipefail
cd "$(dirname "$0")/.."
SOURCE=https://github.com/wanu-lab/wanu-hello
[[ "${GITHUB_SHA:-}" =~ ^[0-9a-f]{40}$ ]] || { echo '::error::GITHUB_SHA 가 커밋 번호가 아닙니다'; exit 1; }
REF="ghcr.io/wanu-lab/wanu-hello:sha-${GITHUB_SHA:0:12}"

build() {
  docker build --pull --provenance=false --sbom=false \
    --label "org.opencontainers.image.source=$SOURCE" \
    --label "org.opencontainers.image.revision=$GITHUB_SHA" \
    -t "$REF" .
  # 서버와 같은 조건: 읽기 전용 디스크, 특별 권한 없음, 메모리 상한
  docker run -d --name try --read-only --cap-drop ALL --security-opt no-new-privileges --memory 96m \
    -p 127.0.0.1:8080:8080 "$REF" > /dev/null
  local ok='' user
  for _ in $(seq 20); do
    if curl -fsS --max-time 2 http://127.0.0.1:8080/healthz > /dev/null 2>&1; then ok=1; break; fi
    sleep 1
  done
  [ -n "$ok" ] || { docker logs try; echo '::error::앱이 20초 안에 켜지지 않았습니다'; exit 1; }
  echo "화면의 글자: $(curl -fsS --max-time 5 http://127.0.0.1:8080/)"
  user=$(docker exec try id -u)
  [ "$user" != 0 ] || { echo '::error::앱이 root 로 돌고 있습니다'; exit 1; }
  docker rm -f try > /dev/null
}
push() {
  # 태그 하나는 이미지 하나만 가리킨다. 다시 돌려도 덮어쓰지 않는다
  if docker manifest inspect "$REF" > /dev/null 2>&1; then echo "이미 올라가 있습니다: $REF"; return 0; fi
  docker push "$REF"
  echo "올림: $(docker inspect --format '{{index .RepoDigests 0}}' "$REF") (태그 ${REF##*:})" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
}

case "${1:-}" in
  build|push) "$1" ;;
  *) sed -n '2,4p' "$0"; exit 2 ;;
esac

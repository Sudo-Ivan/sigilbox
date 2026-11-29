#!/bin/sh
set -eu

apk=${1:?apk path}
key=${MOBSF_API_KEY:-sigilbox-ci}
mkdir -p dist
docker rm -f sigilbox-mobsf >/dev/null 2>&1 || true
docker run -d --name sigilbox-mobsf -p 8000:8000 -e MOBSF_API_KEY="$key" opensecurity/mobile-security-framework-mobsf:latest
ready=0
i=0
while [ "$i" -lt 60 ]; do
  if curl -fsS -H "Authorization: $key" http://127.0.0.1:8000/api/v1/scans >/dev/null; then
    ready=1
    break
  fi
  i=$((i + 1))
  sleep 10
done
if [ "$ready" -ne 1 ]; then
  docker logs sigilbox-mobsf
  exit 1
fi
scan=$(curl -fsS -H "Authorization: $key" -F "file=@$apk" http://127.0.0.1:8000/api/v1/upload)
hash=$(printf '%s' "$scan" | python3 -c 'import json,sys; print(json.load(sys.stdin)["hash"])')
curl -fsS -H "Authorization: $key" -F "hash=$hash" http://127.0.0.1:8000/api/v1/scan -o dist/mobsf-scan.json
curl -fsS -H "Authorization: $key" -F "hash=$hash" http://127.0.0.1:8000/api/v1/report_json -o dist/mobsf-report.json
python3 - << 'PY'
import json
from pathlib import Path
report = json.loads(Path("dist/mobsf-report.json").read_text())
print("mobsf score", report.get("security_score") or report.get("appsec", {}).get("security_score"))
PY

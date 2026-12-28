#!/bin/bash
# 서버를 처음 만들 때 '시작 스크립트(launch script)' 칸에 붙여 넣는 내용.
# 깃허브에서 업데이트 파일을 받아 서명을 확인한 뒤에만 설치한다.
set -eu
# 첫 설정 코드: 처음 접속해서 비밀번호를 정할 때 이 숫자를 넣어야 한다.
export SETUP_CODE="${SETUP_CODE:-}"
exec >/var/log/orderhub-setup.log 2>&1
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y python3-venv unzip curl caddy
mkdir -p /opt/orderhub
cd /opt/orderhub
python3 -m venv venv
venv/bin/pip install -q cryptography
curl -fsSL https://raw.githubusercontent.com/tmddn1973-hue/orderhub-updates/main/orderhub_update.zip -o update.zip
venv/bin/python - <<'PY'
import io, zipfile
from cryptography.hazmat.primitives.serialization import load_pem_public_key
K = b"""-----BEGIN PUBLIC KEY-----
MCowBQYDK2VwAyEAyGwtmYvqBNQafqXkhDEOYpfbu5CILxPZopsAcgt+pA4=
-----END PUBLIC KEY-----
"""
o = zipfile.ZipFile("update.zip")
p = o.read("payload.zip")
load_pem_public_key(K).verify(o.read("payload.sig"), p)  # 서명이 틀리면 여기서 멈춘다
zipfile.ZipFile(io.BytesIO(p)).extractall("program")
PY
rm -f update.zip
bash program/app/server/install.sh

#!/usr/bin/env bash
# Codespaces node bootstrap — run INSIDE a GitHub Codespace, from this repo root.
# Starts xray (renamed svc) as VLESS+WS on :8080, path /ws, with a fresh UUID.
# Prints the UUID and the public forwarded URL at the end.
# After it runs: set port 8080 visibility to PUBLIC in the VS Code PORTS panel,
# otherwise external requests get 401 (pf-signin).
set -u
cd "$(dirname "$0")"

if [ ! -x ./svc ]; then
  ver=$(curl -s https://api.github.com/repos/XTLS/Xray-core/releases/latest \
        | grep -o '"tag_name": *"[^"]*"' | head -1 | cut -d'"' -f4)
  echo "xray version: ${ver}"
  curl -sL -o /tmp/xray.zip \
    "https://github.com/XTLS/Xray-core/releases/download/${ver}/Xray-linux-64.zip"
  rm -rf /tmp/xray-bin && mkdir -p /tmp/xray-bin
  unzip -o -q /tmp/xray.zip xray -d /tmp/xray-bin
  cp /tmp/xray-bin/xray ./svc
  chmod +x ./svc
fi

UUID=$(cat /proc/sys/kernel/random/uuid)
cat > /tmp/cs-config.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "port": 8080, "listen": "0.0.0.0", "protocol": "vless",
    "settings": {"clients": [{"id": "${UUID}"}], "decryption": "none"},
    "streamSettings": {"network": "ws", "wsSettings": {"path": "/ws"}}
  }],
  "outbounds": [{"protocol": "freedom"}]
}
EOF

pkill -f "svc run -config /tmp/cs-config.json" 2>/dev/null || true
nohup ./svc run -config /tmp/cs-config.json > /tmp/svc.log 2>&1 &
sleep 2

echo "================ RESULT ================"
echo "UUID=${UUID}"
echo "LOCAL_WS_HTTP=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/ws)  (400 = xray listening, expected)"
echo "PUBLIC_URL=https://${CODESPACE_NAME}-8080.app.github.dev"
echo "NEXT: PORTS panel -> port 8080 -> Port Visibility -> Public"
echo "========================================"

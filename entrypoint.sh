#!/bin/sh
set -eu

LISTEN_PORT="${PORT:-8080}"
CLIENT_UUID="${UUID:-${uuid:-}}"
RAW_PATH="${XHTTP_PATH:-${xhttp_path:-${xhttp-path:-/xhttp}}}"
CONFIG_PATH="/tmp/config.json"

# 去除可能存在的首尾空白或 CR 字符
CLIENT_UUID="$(printf '%s' "$CLIENT_UUID" | tr -d '\r' | xargs)"
RAW_PATH="$(printf '%s' "$RAW_PATH" | tr -d '\r' | xargs)"

if [ -z "$CLIENT_UUID" ]; then
  echo "Error: UUID environment variable is required. Set UUID in service Variables and redeploy." >&2
  exit 1
fi

case "$RAW_PATH" in
  /*) XHTTP_PATH="$RAW_PATH" ;;
  *) XHTTP_PATH="/$RAW_PATH" ;;
esac

cat > "$CONFIG_PATH" <<EOF
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "listen": "0.0.0.0",
      "port": ${LISTEN_PORT},
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "${CLIENT_UUID}"
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "xhttp",
        "xhttpSettings": {
          "path": "${XHTTP_PATH}",
          "mode": "auto"
        }
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "tag": "direct"
    }
  ]
}
EOF

xray run -test -c "$CONFIG_PATH"
echo "Starting xray on 0.0.0.0:${LISTEN_PORT} with path ${XHTTP_PATH}..."
exec xray run -c "$CONFIG_PATH"

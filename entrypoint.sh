#!/bin/sh
set -eu

LISTEN_PORT="${PORT:-8080}"
CLIENT_UUID="${UUID:-}"
XHTTP_PATH="${XHTTP_PATH:-/xhttp}"
CONFIG_PATH="/tmp/config.json"

if [ -z "$CLIENT_UUID" ]; then
  echo "Error: UUID environment variable is required." >&2
  exit 1
fi

case "$XHTTP_PATH" in
  /*) ;;
  *) XHTTP_PATH="/$XHTTP_PATH" ;;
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

echo "Starting xray on 0.0.0.0:${LISTEN_PORT} with path ${XHTTP_PATH}..."
exec xray run -c "$CONFIG_PATH"

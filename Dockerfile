FROM alpine:3.21

ARG XRAY_VERSION=26.11.9

RUN apk add --no-cache ca-certificates curl unzip \
    && ARCH=$(uname -m) \
    && case "$ARCH" in \
         x86_64) XRAY_ARCH="64" ;; \
         aarch64) XRAY_ARCH="arm64-v8a" ;; \
         *) echo "Unsupported architecture: $ARCH" && exit 1 ;; \
       esac \
    && curl -fsSL "https://github.com/XTLS/Xray-core/releases/download/v${XRAY_VERSION}/Xray-linux-${XRAY_ARCH}.zip" -o /tmp/xray.zip \
    && unzip -q /tmp/xray.zip -d /usr/local/bin xray \
    && chmod +x /usr/local/bin/xray \
    && rm -rf /tmp/xray.zip \
    && apk del unzip

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

#!/bin/sh
set -e
: "${UUID:?UUID env required}"
: "${WSPATH:=/ws}"
export UUID WSPATH PORT
envsubst < /usr/local/xray/config.template.json > /usr/local/xray/config.json
exec /usr/local/xray/xray run -config /usr/local/xray/config.json

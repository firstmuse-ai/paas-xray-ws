#!/bin/sh
set -e
: "${UUID:?UUID env required}"
: "${WSPATH:=/ws}"
: "${PORT:=8080}"
export UUID WSPATH PORT
sed -e "s|\${UUID}|$UUID|g" -e "s|\${WSPATH}|$WSPATH|g" -e "s|\${PORT}|$PORT|g" /usr/local/xray/config.template.json > /usr/local/xray/config.json
exec /usr/local/xray/xray run -config /usr/local/xray/config.json

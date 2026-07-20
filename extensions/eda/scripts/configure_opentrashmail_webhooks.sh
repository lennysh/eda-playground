#!/usr/bin/env bash
# Configure OpenTrashmail per-address webhooks for the Support Assist EDA demo.
# Usage:
#   ./configure_opentrashmail_webhooks.sh \
#     --otm-url http://trashmail.example:8080 \
#     --eda-url https://eda.example:5001/endpoint \
#     [--domain demo.example] [--secret 'hmac-secret']
set -euo pipefail

OTM_URL=""
EDA_URL=""
DOMAIN="demo.example"
SECRET=""
PASSWORD=""

usage() {
  sed -n '2,8p' "$0" | tr -d '#'
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --otm-url) OTM_URL="${2:-}"; shift 2 ;;
    --eda-url) EDA_URL="${2:-}"; shift 2 ;;
    --domain) DOMAIN="${2:-}"; shift 2 ;;
    --secret) SECRET="${2:-}"; shift 2 ;;
    --password) PASSWORD="${2:-}"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "Unknown arg: $1" >&2; usage ;;
  esac
done

[[ -n "$OTM_URL" && -n "$EDA_URL" ]] || usage

OTM_URL="${OTM_URL%/}"
PAYLOAD='{"to":"{{to}}","from":"{{from}}","subject":"{{subject}}","body":"{{body}}"}'
ADDRS=(
  "support@${DOMAIN}"
  "aap-diag@${DOMAIN}"
  "case-update@${DOMAIN}"
)

CURL_AUTH=()
if [[ -n "$PASSWORD" ]]; then
  CURL_AUTH=(-H "PWD: ${PASSWORD}")
fi

for addr in "${ADDRS[@]}"; do
  echo "Configuring webhook for ${addr} → ${EDA_URL}"
  args=(
    -sS -X POST "${OTM_URL}/api/webhook/save/${addr}"
    "${CURL_AUTH[@]}"
    -d "enabled=true"
    -d "webhook_url=${EDA_URL}"
    -d "payload_template=${PAYLOAD}"
    -d "max_attempts=5"
  )
  if [[ -n "$SECRET" ]]; then
    args+=(-d "secret_key=${SECRET}")
  fi
  curl "${args[@]}"
  echo
done

echo "Done. Demo addresses: support@${DOMAIN}, aap-diag@${DOMAIN}, case-update@${DOMAIN}"

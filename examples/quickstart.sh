#!/bin/sh
# The Megido HTTP API quickstart with curl: calls without a key, a key through a link, calls
# with it. curl and a POSIX shell; the answers are printed as the API sends them, in JSON.
#
# Run:
#   sh quickstart.sh             # calls without a key; with MEGIDO_API_KEY set, calls with it too
#   sh quickstart.sh --get-key   # also asks your user for a key through a link
#
# The steps are explained at https://megido.io/docs/api/quickstart?utm_source=github-examples&utm_medium=referral

set -eu

API="${MEGIDO_API_URL:-https://api.megido.io/v1}"

# Calls a tool with a JSON body, and a key when one is given.
call() {
  if [ -n "${3:-}" ]; then
    curl -sS -X POST "$API/tools/$1" -H "Authorization: Bearer $3" \
      -H "Content-Type: application/json" -d "$2"
  else
    curl -sS -X POST "$API/tools/$1" -H "Content-Type: application/json" -d "$2"
  fi
  echo
}

# A string field of a JSON answer, by its name.
field() {
  sed -n "s/.*\"$1\":\"\([^\"]*\)\".*/\1/p"
}

KEY="${MEGIDO_API_KEY:-}"

if [ -z "$KEY" ]; then
  # Past the free quota of your network, the answer is a refusal that says a key is the way on.
  echo "1. Without a key, within a free quota of your network"
  call usage '{}'
  call search_cohorts '{"text": "invoicing for freelancers", "limit": 3}'
fi

if [ -z "$KEY" ] && [ "${1:-}" = "--get-key" ]; then
  echo "2. A key through a link"
  REQUEST=$(curl -sS -X POST "$API/keys/request" -H "Content-Type: application/json" \
    -d '{"client_name": "Megido quickstart example"}')
  echo "Open $(echo "$REQUEST" | field link) and check that it shows the code $(echo "$REQUEST" | field code)."
  DEVICE=$(echo "$REQUEST" | field device_code)
  INTERVAL=$(echo "$REQUEST" | sed -n 's/.*"interval":\([0-9]*\).*/\1/p')
  while [ -z "$KEY" ]; do
    sleep "${INTERVAL:-5}"
    TOKEN=$(curl -sS -X POST "$API/keys/token" -H "Content-Type: application/json" \
      -d "{\"device_code\": \"$DEVICE\"}")
    case "$TOKEN" in
      *'"key":'*) KEY=$(echo "$TOKEN" | field key) ;;
      *authorization_pending* | *slow_down*) ;;
      *) echo "$TOKEN" >&2; exit 1 ;;
    esac
  done
  echo "Your key, shown once: $KEY"
  echo "Keep it on your server, for example in MEGIDO_API_KEY."
fi

if [ -n "$KEY" ]; then
  echo "3. With the key: an estimate, which is free; its quote_token would run the call"
  call usage '{}' "$KEY"
  call search_projects '{"text": "invoicing for freelancers", "limit": 5, "estimate": true}' "$KEY"
fi

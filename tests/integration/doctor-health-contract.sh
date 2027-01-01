#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "${SCRIPT_DIR}/lib/doctor.sh"

APP_DOMAIN=app.example.test
HOOK_DOMAIN=hook.example.test
BOT_HTTP_PORT=18080
WEB_API_DEFAULT_TOKEN=synthetic-test-api-key
CABINET_VERSION_REF="$(printf '%040d' 1)"
CURRENT_RELEASE_BUNDLE_IDENTITY="$(printf '%064d' 2)"
CURRENT_CABINET_ARTIFACT_SHA256="$(printf '%064d' 3)"

FIXTURE_PUBLIC_HEALTH='{"status":"ok"}'
FIXTURE_PRIVATE_HEALTH='{"status":"ok","web_api_enabled":true,"remnawave_webhook":{"enabled":true,"path":"/remnawave-webhook"}}'
FIXTURE_PUBLIC_WEBHOOK='{"status":"ok","service":"remnawave_webhook","enabled":true}'
expected_private_header="X-API-Key: ${WEB_API_DEFAULT_TOKEN}"

# Simulate the transport boundary using the responses of v5.4 and v5.3.
# Only localhost is allowed to receive the synthetic API key.
curl_with_timeouts() {
  local header=''
  if [[ "$*" == *'--header @-'* ]]; then
    IFS= read -r header
    [[ "${header}" == "${expected_private_header}" ]] || return 1
    [[ "${*: -1}" == "http://127.0.0.1:${BOT_HTTP_PORT}/health/unified" ]] || return 1
    printf '%s\n' "${FIXTURE_PRIVATE_HEALTH}"
    return
  fi
  [[ "$*" != *'synthetic-test-api-key'* ]] || return 1
  case "${*: -1}" in
    "https://${APP_DOMAIN}/api/cabinet/branding") printf '%s\n' '{}' ;;
    "https://${APP_DOMAIN}/health/unified") printf '%s\n' "${FIXTURE_PUBLIC_HEALTH}" ;;
    "https://${HOOK_DOMAIN}/remnawave-webhook") printf '%s\n' "${FIXTURE_PUBLIC_WEBHOOK}" ;;
    "http://127.0.0.1:${BOT_HTTP_PORT}/health/unified") printf '%s\n' "${FIXTURE_PUBLIC_HEALTH}" ;;
    *) return 1 ;;
  esac
}
curl_with_retries() { curl_with_timeouts "$@"; }

expect_fail() {
  if "$@"; then printf 'Unexpected successful check: %s\n' "$1" >&2; exit 1; fi
}

check_cabinet_runtime_contract || { echo 'Bot v5.4 Cabinet contract failed'; exit 1; }
check_remnawave_webhook_runtime || { echo 'Bot v5.4 Remnawave contract failed'; exit 1; }

# Older public response still works, while failures of the actual checks fail closed.
FIXTURE_PUBLIC_HEALTH="${FIXTURE_PRIVATE_HEALTH}"
check_cabinet_runtime_contract
check_remnawave_webhook_runtime
FIXTURE_PUBLIC_HEALTH='{"status":"unhealthy"}'
expect_fail check_cabinet_runtime_contract
FIXTURE_PUBLIC_HEALTH='{"status":"ok"}'
FIXTURE_PRIVATE_HEALTH='{"status":"ok"}'
expect_fail check_cabinet_runtime_contract
expect_fail check_remnawave_webhook_runtime
FIXTURE_PRIVATE_HEALTH='{"status":"ok","web_api_enabled":false,"remnawave_webhook":{"enabled":false,"path":"/remnawave-webhook"}}'
expect_fail check_cabinet_runtime_contract
expect_fail check_remnawave_webhook_runtime
FIXTURE_PRIVATE_HEALTH='{"status":"ok","web_api_enabled":true,"remnawave_webhook":{"enabled":true,"path":"/remnawave-webhook"}}'
FIXTURE_PUBLIC_WEBHOOK='{"status":"ok","service":"unexpected","enabled":true}'
expect_fail check_remnawave_webhook_runtime
unset WEB_API_DEFAULT_TOKEN
expect_fail check_cabinet_runtime_contract
expect_fail check_remnawave_webhook_runtime
printf '%s\n' 'Doctor health contract harness passed.'

#!/usr/bin/env bash
# Copyright (c) 2026, Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at
# https://oss.oracle.com/licenses/upl.
set -euo pipefail

log() { printf 'oauth2 redirect regression: %s\n' "$*" >&2; }
suite_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
printf 'apiVersion: v1\n' > "$scratch/kubeconfig"
export REDIRECT_FIXTURE_CALLS="$scratch/curl-calls"

ocne() {
  local pattern
  case "$1 $2" in
    'catalog search')
      pattern=${!#}
      pattern=${pattern#^}
      printf 'APPLICATION VERSION\n%s 1.0.0\n' "${pattern%\$}"
      ;;
    'application show') return 1 ;;
    'application install') return 0 ;;
    *) log "Unexpected OCNE command $1 $2"; return 1 ;;
  esac
}

kubectl() {
  case " $* " in
    *' get nodes '*) printf 'control-plane Ready\nworker-1 Ready\nworker-2 Ready\nworker-3 Ready\n' ;;
    *' get service ingress-nginx-controller '*) printf '192.0.2.10\n' ;;
    *' get ingress nginx '*) printf 'ingress.networking.k8s.io/nginx\n' ;;
    *' rollout status '*|*' apply -f '*) return 0 ;;
    *) log "Unexpected kubectl command $*"; return 1 ;;
  esac
}

curl() {
  local attempt=1
  if [[ -s "$REDIRECT_FIXTURE_CALLS" ]]; then
    read -r attempt < "$REDIRECT_FIXTURE_CALLS"
    attempt=$((attempt + 1))
  fi
  printf '%s\n' "$attempt" > "$REDIRECT_FIXTURE_CALLS"
  case "$REDIRECT_FIXTURE_SCENARIO:$attempt" in
    'recover:1') printf '503 \n' ;;
    recover:*) printf '302 http://nginx.oauth2-proxy.test/oauth2/start?rd=%%2F\n' ;;
    wrong:*) printf '302 http://nginx.oauth2-proxy.test/wrong\n' ;;
    *) log "Unknown HTTP fixture scenario $REDIRECT_FIXTURE_SCENARIO"; return 1 ;;
  esac
}

# Advance the suite's Bash clock without waiting for the full live deadline.
sleep() { SECONDS=$((SECONDS + 10)); }
export -f log ocne kubectl curl sleep
export OCNE_BIN=ocne KUBECTL_BIN=kubectl CATALOG_TEST_NAME=redirect-regression
suite=("$suite_dir/test.sh" --kubeconfig "$scratch/kubeconfig" --metallb-address-pool 192.0.2.10/32)

log 'Checking that the suite retries HTTP 503 and accepts the expected HTTP 302'
REDIRECT_FIXTURE_SCENARIO=recover "${suite[@]}" > "$scratch/recover.log" 2>&1 || {
  cat "$scratch/recover.log" >&2
  exit 1
}
grep -F 'Waiting for redirect; HTTP status 503, Location <missing>' "$scratch/recover.log"
grep -F 'received HTTP 302 and redirects to http://nginx.oauth2-proxy.test/oauth2/start' "$scratch/recover.log"

log 'Checking that a persistent wrong redirect fails and reports the last response'
: > "$REDIRECT_FIXTURE_CALLS"
if REDIRECT_FIXTURE_SCENARIO=wrong "${suite[@]}" > "$scratch/wrong.log" 2>&1; then
  log 'The suite accepted a redirect to the wrong path'
  exit 1
fi
grep -F 'timed out after 60s waiting for the OAuth2 redirect; last HTTP status 302, Location http://nginx.oauth2-proxy.test/wrong' "$scratch/wrong.log"
log 'PASS. Verified retry, redirect validation, and deadline diagnostics.'

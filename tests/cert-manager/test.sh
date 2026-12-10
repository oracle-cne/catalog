#!/usr/bin/env bash
# Copyright (c) 2026, Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at
# https://oss.oracle.com/licenses/upl.
set -euo pipefail

OCNE_BIN="${OCNE_BIN:-ocne}"
KUBECTL_BIN="${KUBECTL_BIN:-kubectl}"

KUBECONFIG_PATH="${KUBECONFIG:-}"
CATALOG_NAME="${CATALOG_TEST_NAME:-}"
CERT_MANAGER_VERSION="${CERT_MANAGER_VERSION:-}"
CERT_MANAGER_NAMESPACE="cert-manager"
CERT_MANAGER_RELEASE="cert-manager"
NODE_TIMEOUT=1200
ROLLOUT_TIMEOUT=600
TEST_TIMEOUT=300
CHECK_ONLY=false
KEEP_TEST_ARTIFACTS=false
TEST_NAMESPACE=""
INSTALL_STARTED=false
TEST_DNS_NAME="cert-manager-smoke.example.test"

usage() {
  cat <<USAGE
Usage: ${CERT_MANAGER_TEST_COMMAND:-${0##*/}} --kubeconfig PATH [options]

Installs cert-manager from the candidate catalog and verifies self-signed
certificate issuance in the cluster supplied by the resource wrapper.
Run tests/runner/run-tests.sh cert-manager for provisioning and cleanup.
The smoke-test namespace is removed on success and kept on failure for diagnosis.

Catalog and test options:
  --kubeconfig PATH                Default: KUBECONFIG environment
  --cert-manager-version VERSION   Default: catalog default
  --cert-manager-namespace NAME    Default: ${CERT_MANAGER_NAMESPACE}
  --cert-manager-release NAME      Default: ${CERT_MANAGER_RELEASE}
  --node-ready-timeout SECONDS     Default: ${NODE_TIMEOUT}
  --rollout-timeout SECONDS        Timeout per install or rollout check.
                                   Default: ${ROLLOUT_TIMEOUT}
  --test-timeout SECONDS           Timeout per Issuer or Certificate wait.
                                   Default: ${TEST_TIMEOUT}
  --keep-test-artifacts            Keep the smoke-test namespace on success
  --check-only                     Validate local inputs and tools
  --help                           Show this help

The resource wrapper supplies CATALOG_TEST_NAME. OCNE_BIN and KUBECTL_BIN
override the CLI paths. CERT_MANAGER_VERSION overrides the chart version default.
USAGE
}

log() {
  printf '[%s] %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$*" >&2
}

die() {
  log "ERROR: $*"
  exit 1
}

run() {
  printf '[%s] Running:' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >&2
  printf ' %q' "$@" >&2
  printf '\n' >&2
  "$@"
}

kube() {
  run "$KUBECTL_BIN" --kubeconfig "$KUBECONFIG_PATH" "$@"
}

run_ocne() {
  run "$OCNE_BIN" "$@" --kubeconfig "$KUBECONFIG_PATH"
}

parse_args() {
  local flag value
  while (( $# > 0 )); do
    case "$1" in
      --help|-h) usage; exit 0 ;;
      --keep-test-artifacts) KEEP_TEST_ARTIFACTS=true; shift; continue ;;
      --check-only) CHECK_ONLY=true; shift; continue ;;
      --*=*) flag="${1%%=*}"; value="${1#*=}"; shift ;;
      --*) flag="$1"; value="${2:-}"; shift
           [[ -n "$value" && "$value" != --* ]] || die "$flag requires a value"
           shift ;;
      *) die "Unknown argument: $1" ;;
    esac
    [[ -n "$value" && "$value" != *$'\n'* ]] || die "$flag requires a single-line value"
    case "$flag" in
      --kubeconfig) KUBECONFIG_PATH="$value" ;;
      --cert-manager-version) CERT_MANAGER_VERSION="$value" ;;
      --cert-manager-namespace) CERT_MANAGER_NAMESPACE="$value" ;;
      --cert-manager-release) CERT_MANAGER_RELEASE="$value" ;;
      --node-ready-timeout) NODE_TIMEOUT="$value" ;;
      --rollout-timeout) ROLLOUT_TIMEOUT="$value" ;;
      --test-timeout) TEST_TIMEOUT="$value" ;;
      *) die "Unknown option: $flag" ;;
    esac
  done
}

validate_inputs() {
  log "Validating options and local tools"
  local name tool value
  [[ -n "$CATALOG_NAME" ]] || die "CATALOG_TEST_NAME is required. Run tests/runner/run-tests.sh cert-manager"
  for name in "$CATALOG_NAME" "$CERT_MANAGER_NAMESPACE" "$CERT_MANAGER_RELEASE"; do
    [[ ${#name} -le 63 && "$name" =~ ^[a-z0-9]([-a-z0-9]*[a-z0-9])?$ ]] || die "Invalid DNS label: $name"
  done
  [[ ${#CERT_MANAGER_RELEASE} -le 53 ]] || die "--cert-manager-release must be at most 53 characters"
  for value in "$NODE_TIMEOUT" "$ROLLOUT_TIMEOUT" "$TEST_TIMEOUT"; do
    [[ "$value" =~ ^[1-9][0-9]{0,8}$ ]] || die "Invalid timeout in seconds: $value"
  done
  [[ "$CERT_MANAGER_VERSION" != *$'\n'* ]] || die "Chart version must be a single-line value"
  [[ -f "$KUBECONFIG_PATH" && -r "$KUBECONFIG_PATH" && -s "$KUBECONFIG_PATH" ]] ||
    die "Set KUBECONFIG or --kubeconfig to an existing, readable, nonempty file"
  for tool in "$OCNE_BIN" "$KUBECTL_BIN" openssl base64 awk timeout; do
    command -v -- "$tool" >/dev/null || die "Required executable not found: $tool"
  done
}

wait_for_nodes() {
  log "Waiting for all nodes in $KUBECONFIG_PATH to become Ready"
  kube wait nodes --all --for=condition=Ready --timeout="${NODE_TIMEOUT}s"
  kube get nodes -o wide
}

install_cert_manager() {
  local entries releases installed_chart operation
  local args=(--catalog "$CATALOG_NAME" --release "$CERT_MANAGER_RELEASE" --namespace "$CERT_MANAGER_NAMESPACE")
  log "Checking $CATALOG_NAME for cert-manager"
  entries="$(run_ocne catalog search --name "$CATALOG_NAME" --pattern '^cert-manager$')"
  printf '%s\n' "$entries" >&2
  awk -v version="$CERT_MANAGER_VERSION" '$1 == "cert-manager" && (version == "" || $2 == version) { found=1 } END { exit !found }' <<<"$entries" ||
    die "cert-manager ${CERT_MANAGER_VERSION:-} is unavailable in catalog $CATALOG_NAME for this cluster"
  [[ -z "$CERT_MANAGER_VERSION" ]] || args+=(--version "$CERT_MANAGER_VERSION")

  releases="$(run_ocne application list --all)"
  installed_chart="$(awk -v ns="$CERT_MANAGER_NAMESPACE" -v release="$CERT_MANAGER_RELEASE" '$1 == release && $2 == ns { print $3 }' <<<"$releases")"
  if [[ -n "$installed_chart" ]]; then
    [[ "$installed_chart" == cert-manager ]] ||
      die "Release $CERT_MANAGER_NAMESPACE/$CERT_MANAGER_RELEASE already uses chart $installed_chart"
    log "Updating existing release $CERT_MANAGER_NAMESPACE/$CERT_MANAGER_RELEASE"
    operation=update
    args+=(--reset-values)
  else
    log "Installing cert-manager from $CATALOG_NAME"
    operation=install
    args+=(--name cert-manager)
  fi
  INSTALL_STARTED=true
  run timeout "${ROLLOUT_TIMEOUT}s" "$OCNE_BIN" application "$operation" \
    "${args[@]}" --kubeconfig "$KUBECONFIG_PATH"
}

wait_for_cert_manager() {
  log "Waiting for cert-manager CRDs to be established"
  kube wait --for=condition=Established crd/issuers.cert-manager.io \
    crd/certificates.cert-manager.io crd/certificaterequests.cert-manager.io --timeout="${ROLLOUT_TIMEOUT}s"

  local component deployment
  for component in controller cainjector webhook; do
    log "Waiting for the cert-manager $component deployment"
    deployment="$(kube -n "$CERT_MANAGER_NAMESPACE" get deployments -o name \
      -l "app.kubernetes.io/instance=$CERT_MANAGER_RELEASE,app.kubernetes.io/component=$component")"
    [[ -n "$deployment" && "$deployment" != *$'\n'* ]] ||
      die "Expected one $component deployment for release $CERT_MANAGER_RELEASE"
    kube -n "$CERT_MANAGER_NAMESPACE" rollout status "$deployment" --timeout="${ROLLOUT_TIMEOUT}s"
  done
}

issue_test_certificate() {
  log "Creating an isolated smoke-test namespace"
  TEST_NAMESPACE="$(kube create -f - -o jsonpath='{.metadata.name}' <<'YAML'
apiVersion: v1
kind: Namespace
metadata:
  generateName: cert-manager-smoke-
YAML
)"
  [[ -n "$TEST_NAMESPACE" ]] || die "Could not determine the smoke-test namespace"

  log "Creating self-signed Issuer and Certificate in $TEST_NAMESPACE"
  kube -n "$TEST_NAMESPACE" create -f - <<YAML
apiVersion: cert-manager.io/v1
kind: Issuer
metadata:
  name: smoke-selfsigned
spec:
  selfSigned: {}
---
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: smoke-certificate
spec:
  commonName: $TEST_DNS_NAME
  dnsNames:
    - $TEST_DNS_NAME
  secretName: smoke-tls
  issuerRef:
    name: smoke-selfsigned
    kind: Issuer
YAML
  log "Waiting for the Issuer and Certificate to become Ready"
  kube -n "$TEST_NAMESPACE" wait --for=condition=Ready issuer/smoke-selfsigned --timeout="${TEST_TIMEOUT}s"
  kube -n "$TEST_NAMESPACE" wait --for=condition=Ready certificate/smoke-certificate --timeout="${TEST_TIMEOUT}s"
}

verify_tls_secret() {
  local secret_type certificate certificate_public_key private_public_key
  log "Verifying the issued TLS Secret, hostname, and matching key"
  secret_type="$(kube -n "$TEST_NAMESPACE" get secret smoke-tls -o jsonpath='{.type}')"
  [[ "$secret_type" == kubernetes.io/tls ]] || die "smoke-tls has unexpected type: $secret_type"
  certificate="$(kube -n "$TEST_NAMESPACE" get secret smoke-tls -o jsonpath='{.data.tls\.crt}' | base64 --decode)"
  run openssl verify -check_ss_sig -verify_hostname "$TEST_DNS_NAME" \
    -CAfile <(printf '%s\n' "$certificate") <<<"$certificate"
  certificate_public_key="$(run openssl x509 -noout -pubkey <<<"$certificate")"
  private_public_key="$(kube -n "$TEST_NAMESPACE" get secret smoke-tls -o jsonpath='{.data.tls\.key}' |
    base64 --decode | run openssl pkey -pubout)"
  [[ -n "$certificate_public_key" && "$certificate_public_key" == "$private_public_key" ]] ||
    die "The certificate and private key in smoke-tls do not match"
}

finish() {
  local status=$?
  if (( status != 0 )); then
    log "Cert-manager cluster test failed with exit status $status"
    if [[ "$INSTALL_STARTED" == true && -z "$TEST_NAMESPACE" ]]; then
      kube --request-timeout=5s -n "$CERT_MANAGER_NAMESPACE" get pods,jobs \
        -l "app.kubernetes.io/instance=$CERT_MANAGER_RELEASE" -o wide || true
    fi
    if [[ -n "$TEST_NAMESPACE" ]]; then
      log "Keeping smoke-test namespace $TEST_NAMESPACE for diagnosis"
      kube --request-timeout=5s -n "$TEST_NAMESPACE" get issuers,certificates,certificaterequests -o wide || true
      kube --request-timeout=5s -n "$TEST_NAMESPACE" get events --sort-by=.metadata.creationTimestamp || true
    fi
  fi
}

main() {
  parse_args "$@"
  validate_inputs
  if [[ "$CHECK_ONLY" == true ]]; then
    log "Local validation passed"
    return
  fi

  trap finish EXIT
  wait_for_nodes
  install_cert_manager
  wait_for_cert_manager
  issue_test_certificate
  verify_tls_secret
  if [[ "$KEEP_TEST_ARTIFACTS" == true ]]; then
    log "Keeping smoke-test namespace $TEST_NAMESPACE"
  else
    log "Deleting smoke-test namespace $TEST_NAMESPACE"
    kube delete namespace "$TEST_NAMESPACE" --wait=false
  fi
  log "Cert-manager catalog test passed. Cluster kubeconfig: $KUBECONFIG_PATH"
}

main "$@"

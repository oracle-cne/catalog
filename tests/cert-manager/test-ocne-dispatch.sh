#!/usr/bin/env bash
# Copyright (c) 2026, Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at
# https://oss.oracle.com/licenses/upl.
set -euo pipefail

log() { printf 'cert-manager OCNE dispatch: %s\n' "$*" >&2; }

# Invoked as ocne through PATH to check the suite's default command resolution.
if [[ ${0##*/} == ocne ]]; then
  log "Checking CLI arguments for $1 $2"
  trailing_args=("${@: -2}")
  if [[ ${trailing_args[0]} != --kubeconfig || ${trailing_args[1]} != "$EXPECTED_KUBECONFIG" ]]; then
    log 'Expected the selected kubeconfig at the end of the command'
    exit 1
  fi
  for arg in "${@:1:$#-2}"; do
    if [[ $arg == --kubeconfig ]]; then
      log 'Found a duplicate kubeconfig flag'
      exit 1
    fi
  done
  case "$1 $2" in
    'catalog search') printf 'cert-manager 1.20.2\n' ;;
    'application list') ;;
    'application install')
      log 'Reached OCNE application install. Returning status 42 before cluster operations.'
      exit 42
      ;;
    *) log "Unexpected OCNE operation $1 $2"; exit 1 ;;
  esac
  exit 0
fi

suite_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
scratch=$(mktemp -d)
cleanup() {
  log 'Removing the local CLI fixture'
  rm -f -- "$scratch/ocne" "$scratch/selected config"
  rmdir -- "$scratch"
}
trap cleanup EXIT

log 'Preparing the local CLI fixture and kubeconfig path'
ln -s "$suite_dir/test-ocne-dispatch.sh" "$scratch/ocne"
printf 'apiVersion: v1\n' > "$scratch/selected config"
export EXPECTED_KUBECONFIG="$scratch/selected config"

log 'Running the cert-manager suite with the default OCNE executable name'
status=0
env -u OCNE_BIN PATH="$scratch:$PATH" FUNCNEST=25 \
  KUBECTL_BIN=true CATALOG_TEST_NAME=catalog-dispatch-test \
  timeout 10s "$suite_dir/test.sh" --kubeconfig "$EXPECTED_KUBECONFIG" \
  --cert-manager-version 1.20.2 || status=$?
if (( status != 42 )); then
  log "Expected the OCNE install fixture's exit status 42, got $status"
  exit 1
fi
log 'PASS. The suite reached the OCNE CLI and propagated its exit status.'

#!/usr/bin/env bash
# Prism contract test runner
# Requires: @stoplight/prism-cli (npm install -g @stoplight/prism-cli)
#           curl

set -euo pipefail

PRISM_PORT=4010
PRISM_HOST="http://localhost:${PRISM_PORT}"
SPEC="openapi.yaml"
PASS=0
FAIL=0

start_prism() {
  echo "Starting Prism mock server on port ${PRISM_PORT}..."
  npx @stoplight/prism-cli mock "${SPEC}" --port "${PRISM_PORT}" &
  PRISM_PID=$!
  sleep 2
}

stop_prism() {
  echo "Stopping Prism mock server..."
  kill "${PRISM_PID}" 2>/dev/null || true
}

assert_status() {
  local label="$1"
  local expected="$2"
  local actual="$3"
  if [ "${actual}" -eq "${expected}" ]; then
    echo "  PASS: ${label} (HTTP ${actual})"
    PASS=$((PASS + 1))
  else
    echo "  FAIL: ${label} — expected HTTP ${expected}, got HTTP ${actual}"
    FAIL=$((FAIL + 1))
  fi
}

run_tests() {
  echo ""
  echo "Running contract tests against ${PRISM_HOST}..."
  echo ""

  # GET /users — expect 200
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    -H "Accept: application/json" \
    "${PRISM_HOST}/users")
  assert_status "GET /users returns 200" 200 "${STATUS}"

  # POST /users with valid body — expect 201
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    -X POST \
    -H "Content-Type: application/json" \
    -H "Accept: application/json" \
    -d '{"name":"Charlie","email":"charlie@example.com"}' \
    "${PRISM_HOST}/users")
  assert_status "POST /users with valid body returns 201" 201 "${STATUS}"

  # POST /users with missing field — expect 400
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    -X POST \
    -H "Content-Type: application/json" \
    -H "Accept: application/json" \
    -d '{"name":"NoEmail"}' \
    "${PRISM_HOST}/users")
  assert_status "POST /users missing email returns 400" 400 "${STATUS}"

  # GET /users/1 — expect 200
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    -H "Accept: application/json" \
    "${PRISM_HOST}/users/1")
  assert_status "GET /users/1 returns 200" 200 "${STATUS}"

  echo ""
  echo "Results: ${PASS} passed, ${FAIL} failed"
  if [ "${FAIL}" -gt 0 ]; then
    exit 1
  fi
}

trap stop_prism EXIT

start_prism
run_tests

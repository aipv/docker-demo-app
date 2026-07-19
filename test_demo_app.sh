#!/usr/bin/env bash

set -Eeuo pipefail

IMAGE="docker-demo-app:1.0.0"
CONTAINER="docker-demo-app"
HOST_PORT="${HOST_PORT:-8080}"
CONTAINER_PORT="8080"
ARCHIVE="docker-demo-app-1.0.0.tar"
MAX_WAIT_SECONDS=40

cleanup() {
    echo
    echo "[cleanup] Removing test container and image..."

    docker rm -f "${CONTAINER}" >/dev/null 2>&1 || true
    docker image rm "${IMAGE}" >/dev/null 2>&1 || true
    rm -f "${ARCHIVE}"
}

show_failure_details() {
    echo
    echo "Container status:"
    docker ps -a --filter "name=^/${CONTAINER}$" || true

    echo
    echo "Container logs:"
    docker logs "${CONTAINER}" 2>&1 || true

    echo
    echo "Docker health information:"
    docker inspect "${CONTAINER}" \
        --format='{{json .State.Health}}' 2>/dev/null || true
}

on_error() {
    exit_code=$?

    echo
    echo "=================================================="
    echo "FAIL: test exited with code ${exit_code}"
    echo "=================================================="

    show_failure_details
    cleanup

    exit "${exit_code}"
}

trap on_error ERR
trap cleanup EXIT

echo "=================================================="
echo "Docker Demo App Smoke Test"
echo "=================================================="

echo "[1/7] Cleaning old resources..."

docker rm -f "${CONTAINER}" >/dev/null 2>&1 || true
docker image rm "${IMAGE}" >/dev/null 2>&1 || true
rm -f "${ARCHIVE}"

echo "[2/7] Building Docker image..."

docker build \
    -t "${IMAGE}" \
    .

echo "[3/7] Starting container..."

docker run -d \
    --name "${CONTAINER}" \
    -p "${HOST_PORT}:${CONTAINER_PORT}" \
    -e APP_NAME="OTA Platform Demo" \
    -e APP_VERSION="1.0.0" \
    "${IMAGE}"

echo "[4/7] Waiting for HTTP server..."

server_ready=false

for second in $(seq 1 "${MAX_WAIT_SECONDS}"); do
    if ! docker inspect "${CONTAINER}" >/dev/null 2>&1; then
        echo "Container no longer exists."
        exit 1
    fi

    container_running="$(
        docker inspect \
            --format='{{.State.Running}}' \
            "${CONTAINER}"
    )"

    if [ "${container_running}" != "true" ]; then
        echo "Container stopped unexpectedly."
        exit 1
    fi

    if curl \
        --silent \
        --show-error \
        --fail \
        --max-time 2 \
        "http://127.0.0.1:${HOST_PORT}/health" \
        >/dev/null 2>&1; then
        server_ready=true
        echo "HTTP server is ready after ${second} second(s)."
        break
    fi

    printf "Waiting... %d/%d seconds\r" \
        "${second}" \
        "${MAX_WAIT_SECONDS}"

    sleep 1
done

echo

if [ "${server_ready}" != "true" ]; then
    echo "HTTP server did not become ready within ${MAX_WAIT_SECONDS} seconds."
    exit 1
fi

echo "[5/7] Testing home page..."

home_response="$(
    curl \
        --silent \
        --show-error \
        --fail \
        --max-time 5 \
        "http://127.0.0.1:${HOST_PORT}/"
)"

echo "${home_response}" | grep -q "Docker application is running."

echo "Home page test passed."

echo "[6/7] Testing health endpoint..."

health_response="$(
    curl \
        --silent \
        --show-error \
        --fail \
        --max-time 5 \
        "http://127.0.0.1:${HOST_PORT}/health"
)"

echo "${health_response}" | python3 -m json.tool

echo "${health_response}" |
    python3 -c '
import json
import sys

payload = json.load(sys.stdin)

assert payload["status"] == "ok"
assert payload["app"] == "OTA Platform Demo"
assert payload["version"] == "1.0.0"
assert "time" in payload
'

echo "Health endpoint test passed."

echo "[7/7] Exporting Docker image..."

docker save \
    -o "${ARCHIVE}" \
    "${IMAGE}"

test -s "${ARCHIVE}"

ls -lh "${ARCHIVE}"

echo
echo "Docker health status:"
docker inspect "${CONTAINER}" \
    --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}not-configured{{end}}'

echo
echo "=================================================="
echo "PASS"
echo "=================================================="

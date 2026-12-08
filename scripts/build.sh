#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
IMAGE=${IMAGE:-vega-forge:local}
JOBS=${JOBS:-8}
docker build --build-arg "JOBS=$JOBS" -f docker/Dockerfile -t "$IMAGE" .

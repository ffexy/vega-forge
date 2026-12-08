#!/usr/bin/env bash
set -Eeuo pipefail

IMAGE=${IMAGE:-vega-forge:local}
MODEL=${MODEL:?Set MODEL to the Heretic Q4_K_M GGUF path}
MTP_FILE=${MTP_FILE:?Set MTP_FILE to the Heretic Q8_0 MTP GGUF path}
LLAMA_API_KEY=${LLAMA_API_KEY:?Set LLAMA_API_KEY before starting the service}
VEGA_HOST=${VEGA_HOST:-127.0.0.1}
PORT=${PORT:-18090}
CTX=${CTX:-98304}
BATCH=${BATCH:-2048}
UBATCH=${UBATCH:-1024}
CACHE_RAM=${CACHE_RAM:-2048}

[ -f "$MODEL" ] && [ -f "$MTP_FILE" ] || { echo 'Model or MTP file not found' >&2; exit 2; }
RENDER=$(getent group render | cut -d: -f3)
[ -n "$RENDER" ] || { echo 'render group not found' >&2; exit 2; }

exec docker run --rm --name vega-forge-qwen4-service \
    --user "$(id -u):$(id -g)" \
    --device=/dev/kfd --device=/dev/dri \
    --group-add video --group-add "$RENDER" \
    --ipc=host --security-opt seccomp=unconfined --ulimit core=0 \
    --network host \
    -e HOME=/tmp -e GGML_SCHED_TIME=1 \
    -e LLAMA_LAZY_PREFETCH=1 -e TURBOPREFILL=0 \
    -e "LLAMA_API_KEY=$LLAMA_API_KEY" \
    -v "$(dirname "$MODEL"):/models:ro" \
    "$IMAGE" \
    -m "/models/$(basename "$MODEL")" \
    -ngl 99 -fa on -sm layer \
    -dev ROCm0,ROCm1 -ot per_layer_token_embd=CPU \
    -c "$CTX" -b "$BATCH" -ub "$UBATCH" -np 1 \
    --cache-ram "$CACHE_RAM" --jinja --alias qwen4-heretic --metrics \
    --host "$VEGA_HOST" --port "$PORT" \
    -md "/models/$(basename "$MTP_FILE")" \
    --spec-type draft-mtp --spec-draft-n-max 1 --spec-draft-p-min 0

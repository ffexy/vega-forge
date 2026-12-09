#!/usr/bin/env bash
set -Eeuo pipefail

IMAGE=${IMAGE:-vega-forge:local}
MODEL=${MODEL:?Set MODEL to the Heretic Q4_K_M GGUF path}
DFLASH2_FILE=${DFLASH2_FILE:?Set DFLASH2_FILE to the Qwen4 DFlash2 GGUF path}
LORA_FILE=${LORA_FILE:-}
DRAFT_DEVICE=${DRAFT_DEVICE:-ROCm1}
DFLASH2_N_MAX=${DFLASH2_N_MAX:-3}
DFLASH2_P_MIN=${DFLASH2_P_MIN:-0}
LLAMA_API_KEY=${LLAMA_API_KEY:?Set LLAMA_API_KEY before starting the service}
VEGA_HOST=${VEGA_HOST:-127.0.0.1}
PORT=${PORT:-18090}
CTX=${CTX:-139392}
BATCH=${BATCH:-2048}
UBATCH=${UBATCH:-1024}
CACHE_RAM=${CACHE_RAM:-2048}

[ -f "$MODEL" ] && [ -f "$DFLASH2_FILE" ] || { echo 'Model or DFlash2 file not found' >&2; exit 2; }
[ "$(dirname "$MODEL")" = "$(dirname "$DFLASH2_FILE")" ] || { echo 'MODEL and DFLASH2_FILE must be in the same directory' >&2; exit 2; }
if [ -n "$LORA_FILE" ]; then
    [ -f "$LORA_FILE" ] || { echo 'LoRA file not found' >&2; exit 2; }
    [ "$(dirname "$MODEL")" = "$(dirname "$LORA_FILE")" ] || { echo 'MODEL and LORA_FILE must be in the same directory' >&2; exit 2; }
fi
lora_args=()
if [ -n "$LORA_FILE" ]; then
    lora_args=(--lora "/models/$(basename "$LORA_FILE")")
fi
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
    -e LLAMA_SPEC_NO_ADAPTIVE=1 \
    -e "LLAMA_API_KEY=$LLAMA_API_KEY" \
    -v "$(dirname "$MODEL"):/models:ro" \
    "$IMAGE" \
    -m "/models/$(basename "$MODEL")" \
    -ngl 99 -fa on -sm layer \
    -dev ROCm0,ROCm1 -ot per_layer_token_embd=CPU \
    -c "$CTX" -b "$BATCH" -ub "$UBATCH" -np 1 \
    --cache-ram "$CACHE_RAM" --jinja --alias qwen4-heretic --metrics \
    --host "$VEGA_HOST" --port "$PORT" \
    -md "/models/$(basename "$DFLASH2_FILE")" -ngld 99 -devd "$DRAFT_DEVICE" \
    --spec-type draft-dflash2 --spec-draft-n-max "$DFLASH2_N_MAX" --spec-draft-p-min "$DFLASH2_P_MIN" "${lora_args[@]}"

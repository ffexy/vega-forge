# VEGA FORGE

Experimental dual-MI50 / Vega 20 inference build for Qwen4-35B-A3B.

This repository contains the `sixvolts/llamacpp-gfx906-furnace` source at upstream commit `9e48825174260fe90190fbfeb80db46e024bcfe9`, plus the VEGA FORGE PLE pipeline patch, reproducible build files, launch configuration, and public benchmark links.

## Deploy Qwen4 on 2x AMD MI50

Start here for a dual-MI50 deployment on gfx906: build the Furnace engine with Docker, run the Web UI and OpenAI-compatible API, then validate performance against the published evidence.

- [Engine source and deployment files](https://github.com/ffexy/vega-forge)
- [Benchmarks and deployment evidence](https://github.com/ffexy/vega-forge-results)
- [Full Qwen4 Furnace benchmark report](https://github.com/ffexy/vega-forge-results/blob/main/docs/VEGA-FORGE-QWEN4-FURNACE-2026-12-08.md)

## Current verified configuration

- 2 × AMD Instinct MI50 / Radeon Pro VII, gfx906, 16 GiB VRAM each.
- Qwen4-35B-A3B Heretic Q4_K_M with an external Heretic Q8_0 MTP draft.
- Layer split, both ROCm devices, Flash Attention, F16 KV, one slot.
- PLE table on CPU: `-ot per_layer_token_embd=CPU`.
- Batch 2048, microbatch 1024, 96K context for MTP1 service.
- Built-in Web UI, OpenAI-compatible API, and `/metrics`.

Plain 128K CLI is verified. A nearly full 128K prompt with MTP1 reaches ROCm OOM on device 1, so 96K + MTP1 is the selected service profile.

Benchmark evidence is published separately in [VEGA FORGE results](https://github.com/ffexy/vega-forge-results).

## Build

Requirements: Docker, AMD kernel drivers, `/dev/kfd`, and `/dev/dri`.

```bash
scripts/build.sh
```

The Dockerfile uses the public ROCm gfx906 image pinned by digest and builds `llama-server`, `llama-cli`, `llama-bench`, and `llama-perplexity` from this source tree. No compiled binaries are committed.

## Run

Set model paths and an API key:

```bash
export MODEL=/absolute/path/Qwen4-35B-A3B-heretic-Q4_K_M.gguf
export MTP_FILE=/absolute/path/mtp-Qwen4-35B-A3B-heretic-Q8_0.gguf
export LLAMA_API_KEY='replace-with-a-long-random-key'
scripts/run-qwen4.sh
```

Defaults:

- `VEGA_HOST=127.0.0.1`
- `PORT=18090`
- `CTX=98304`
- `BATCH=2048`
- `UBATCH=1024`
- `CACHE_RAM=2048`
- `IMAGE=vega-forge:local`

Open `http://127.0.0.1:18090/` and use `http://127.0.0.1:18090/v1` as the OpenAI base URL. Model alias: `qwen4-heretic`.

For a private overlay address, set `VEGA_HOST` explicitly and keep it out of public configuration. The launcher requires `LLAMA_API_KEY`; do not expose an unauthenticated listener.

## Systemd

`systemd/vega-forge-qwen.service.example` is a user-service example. Adapt the launcher path and `EnvironmentFile` location to the host, then enable it with `systemctl --user`. Boot-before-login requires `loginctl enable-linger <user>`.

## Source and license

Upstream source is MIT-licensed. Preserve upstream copyright and license notices. VEGA FORGE additions are also provided under MIT; see [NOTICE.md](NOTICE.md).

Model files, API keys, private addresses, compiled binaries, and raw logs are intentionally excluded.

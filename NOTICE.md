# Provenance and notices

## Upstream engine

This repository is based on `sixvolts/llamacpp-gfx906-furnace`, base commit `9e48825174260fe90190fbfeb80db46e024bcfe9`.

Upstream: https://github.com/sixvolts/llamacpp-gfx906-furnace

The upstream project and its underlying `ggml-org/llama.cpp` source are distributed under the MIT License. Preserve the upstream LICENSE file and the following notice where applicable:

```text
Copyright (c) 2023-2026 The ggml authors
```

## VEGA FORGE additions

Original VEGA FORGE build files, launchers, configuration examples, and documentation are copyright (c) 2026 ffexy and provided under the MIT License.

The PLE pipeline change modifies `src/llama-model.h`, `src/llama-model.cpp`, and `src/llama-context.cpp`. A standalone copy is available at https://github.com/ffexy/vega-forge-results/blob/main/patches/furnace-ple-pipeline.patch.

## Models and runtime

Model files are not included or relicensed. Qwen4 is based on Qwen/Qwen4-35B-A3B; the Heretic GGUF and its metadata are identified at https://huggingface.co/aimeri/Qwen4-35B-A3B-heretic-GGUF.

The ROCm image `mixa3607/rocm-gfx906:7.14-complete` and its dependencies are not redistributed in this repository.

## Evidence

Benchmark reports, CSV data, and the standalone PLE patch are published at https://github.com/ffexy/vega-forge-results. They are experimental measurements on 2×MI50 16 GB, not general performance guarantees.

## Qwen4 DFlash2

The DFlash2 target-layer capture is based on `ggml-org/llama.cpp` PR #33695: https://github.com/ggml-org/llama.cpp/pull/33695. The underlying source remains MIT-licensed.

The draft architecture and weights are identified at https://huggingface.co/RadixArk/Qwen4-35B-A3B-Dflash2. The BF16 GGUF conversion used for local Q8_0 quantization is identified at https://huggingface.co/ponzles/Qwen4-35B-A3B-DFlash2-FP4-GGUF. No DFlash2 weights are redistributed in this repository.

## Russian Fix LoRA

The optional adapter is identified at https://huggingface.co/0xHgageface/Qwen4-35B-A3B-Russian-Fix-LoRA and is Apache-2.0. It derives from `LPFchan/Qwen4-35B-A3B-Multilingual-Fix-LoRA` and related Cyrillic research. The adapter is not redistributed in this repository, and its reported results are not treated as VEGA FORGE measurements.

FROM mixa3607/rocm-gfx906:7.14-complete@sha256:2dfc7673bc16a68ad1b3b72d4e9ec9304f335f8a41c037143e58f1541538b3ae AS build

ARG JOBS=8
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential ca-certificates ccache cmake git ninja-build \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . /src
RUN cmake -B build-vega -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DGGML_HIP=ON \
        -DAMDGPU_TARGETS=gfx906 \
        -DGGML_HIP_GRAPHS=ON \
        -DGGML_CUDA_NO_PEER_COPY=ON \
        -DLLAMA_CURL=OFF \
        -DLLAMA_BUILD_TESTS=OFF \
        -DCMAKE_C_COMPILER=/opt/rocm/llvm/bin/clang \
        -DCMAKE_CXX_COMPILER=/opt/rocm/llvm/bin/clang++ \
        -DCMAKE_HIP_COMPILER=/opt/rocm/llvm/bin/clang++ \
        -DCMAKE_PREFIX_PATH=/opt/rocm \
    && cmake --build build-vega -j "$JOBS" \
        --target llama-bench llama-cli llama-server llama-perplexity

FROM mixa3607/rocm-gfx906:7.14-complete@sha256:2dfc7673bc16a68ad1b3b72d4e9ec9304f335f8a41c037143e58f1541538b3ae
COPY --from=build /src/build-vega/bin /opt/vega/bin
ENV LD_LIBRARY_PATH=/opt/vega/bin
WORKDIR /models
ENTRYPOINT ["/opt/vega/bin/llama-server"]

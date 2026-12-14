# RustingStrata for GTX 16xx cards, built from the PedroRossi/RustingStrata fork (branch deploy/ai-lab): upstream
# github.com/RustingStudio/RustingStrata main at ea248e2 (1.8.4). It has the int8 __dp4a prefill GEMM and f16x2 prefill
# attention for Turing cards without tensor cores (TU116/TU117, #152: about twice the prompt-reading speed on a GTX
# 1660 SUPER), IQ2_XS and IQ2_S on that int8 GEMM (#169: prefill +24% to +41% on Qwen3.6-35B-A3B UD-Q2_K_XL, whose
# experts are mostly IQ2_XS), the IQ2_XXS lookups in shared memory (#320), MTP drafting that pauses only when the
# head's drafts collapse (#366), a CPU expert worker that no longer hangs the server after a failed forward (#370) and
# CUDA graphs that run a forward without one when they find no device memory, instead of failing the request (#383).
# The CUDA kernels compile at run time with NVRTC, so the image carries the CUDA 12.4 NVRTC library; the driver
# comes from the NVIDIA container runtime. To update: change RS_COMMIT and bump the image tag in docker-compose.yaml.
ARG RS_REPO=https://github.com/PedroRossi/RustingStrata.git
ARG RS_COMMIT=ea248e2a7dfd41cace487639f9b270fa32245344

FROM rust:1-bookworm AS build
ARG RS_REPO
ARG RS_COMMIT
WORKDIR /src
RUN git init -q . && git remote add origin "$RS_REPO" \
 && git fetch -q --depth 1 origin "$RS_COMMIT" && git checkout -q FETCH_HEAD
RUN cargo build --release && strip target/release/rustingstrata

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates wget \
 && wget -q https://developer.download.nvidia.com/compute/cuda/repos/debian12/x86_64/cuda-keyring_1.1-1_all.deb \
 && dpkg -i cuda-keyring_1.1-1_all.deb && rm cuda-keyring_1.1-1_all.deb \
 && apt-get update && apt-get install -y --no-install-recommends cuda-nvrtc-12-4 \
 && apt-get purge -y wget && apt-get autoremove -y && rm -rf /var/lib/apt/lists/* \
 && echo /usr/local/cuda-12.4/targets/x86_64-linux/lib > /etc/ld.so.conf.d/cuda-nvrtc.conf && ldconfig
ENV NVIDIA_VISIBLE_DEVICES=all NVIDIA_DRIVER_CAPABILITIES=compute,utility
COPY --from=build /src/target/release/rustingstrata /usr/local/bin/rustingstrata
ENTRYPOINT ["rustingstrata"]
CMD ["serve", "--help"]

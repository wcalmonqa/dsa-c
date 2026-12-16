# ubuntu:24.04, pinned by index digest (multi-arch: amd64 + arm64)
FROM ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential clang libclang-rt-18-dev llvm-18 gdb valgrind make python3 git ca-certificates \
      strace ltrace lsof tcpdump iproute2 linux-tools-generic \
 # -m32 support only exists on x86-64
 && if [ "$(dpkg --print-architecture)" = amd64 ]; then apt-get install -y --no-install-recommends gcc-multilib; fi \
 && rm -rf /var/lib/apt/lists/*

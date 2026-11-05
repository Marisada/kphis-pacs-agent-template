# syntax=docker/dockerfile:1
ARG BINARY_NAME_DEFAULT=kphis-pacs-agent
ARG BASE_IMAGE=clux/muslrust:stable

# Mapping ARM64 / AMD64 naming
FROM ${BASE_IMAGE} AS base-amd64
ENV DOCKER_TARGET_ARCH=x86_64
FROM ${BASE_IMAGE} AS base-arm64
ENV DOCKER_TARGET_ARCH=aarch64

FROM base-${TARGETARCH} AS builder
ARG BINARY_NAME_DEFAULT
ENV BINARY_NAME=$BINARY_NAME_DEFAULT
ENV RUSTFLAGS="--cfg unsound_local_offset"
RUN apt-get update && \
    apt-get install -yq tzdata && \
    ln -fs /usr/share/zoneinfo/Asia/Bankok /etc/localtime && \
    dpkg-reconfigure -f noninteractive tzdata

# Install OpenSSL
RUN apt-get install -y pkg-config clang wget build-essential musl-tools \
    libssl-dev build-essential wget lsb-release software-properties-common && \
    wget https://apt.llvm.org/llvm.sh && \
    chmod +x /volume/llvm.sh && \
    /volume/llvm.sh 20 && \
    apt-get install -y libclang-20-dev

# Set up a prefix for musl build libraries, make the linker's job of finding them easier
# Primarily for the benefit of postgres.
# Lastly, link some linux-headers for openssl 1.1 (not used herein)
RUN echo "$PREFIX/lib" >> /etc/ld-musl-x86_64.path && \
    ln -s /usr/include/x86_64-linux-gnu/asm /usr/include/x86_64-linux-musl/asm && \
    ln -s /usr/include/asm-generic /usr/include/x86_64-linux-musl/asm-generic && \
    ln -s /usr/include/linux /usr/include/x86_64-linux-musl/linux

# Build openssl (used in pq)
# Would like to use zlib here, but can't seem to get it to work properly
ENV SSL_VER="1.1.1w"
RUN curl -sSL https://www.openssl.org/source/openssl-$SSL_VER.tar.gz | tar xz

WORKDIR /volume/openssl-$SSL_VER
RUN /volume/openssl-$SSL_VER/Configure no-zlib no-shared -fPIC --prefix=$PREFIX --openssldir=$PREFIX/ssl linux-x86_64 && \
    env C_INCLUDE_PATH=$PREFIX/include make depend 2> /dev/null && \
    make -j$(nproc) && \
    make all install_sw

WORKDIR /volume
RUN rm -rf openssl-$SSL_VER

RUN groupadd -g 10001 -r dockergrp && useradd -r -g dockergrp -u 10001 dockeruser

COPY Cargo.toml ./
COPY src ./src
RUN set -x && cargo build --target $DOCKER_TARGET_ARCH-unknown-linux-musl --release
RUN mkdir -p /build-out
RUN set -x && cp target/$DOCKER_TARGET_ARCH-unknown-linux-musl/release/$BINARY_NAME /build-out/

# Create a minimal docker image
FROM scratch
COPY --from=builder /etc/passwd /etc/passwd
USER dockeruser
ARG BINARY_NAME_DEFAULT
ENV BINARY_NAME=$BINARY_NAME_DEFAULT
ENV TZ=Asia/Bangkok
COPY --from=builder /build-out/$BINARY_NAME /
COPY --from=builder /usr/share/zoneinfo /usr/share/zoneinfo
COPY --from=builder /usr/share/zoneinfo/Asia/Bangkok /etc/localtime
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
# Start with an execution list (there is no sh in a scratch image)
# No shell => no variable expansion, |, <, >, etc
# Hard coded start command
ENTRYPOINT ["/kphis-pacs-agent"]

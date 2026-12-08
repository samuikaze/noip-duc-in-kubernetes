FROM alpine:3.24.4 AS builder

WORKDIR /src

RUN apk update \
    && apk add --no-cache \
        wget \
        tar \
        make \
        gcc \
        curl \
        libc-dev \
    # To update the DUC client, just change the url to newer version
    && wget https://dmej8g5cpdyqd.cloudfront.net/downloads/noip-duc_3.3.0.tar.gz \
    && tar xf noip-duc_3.3.0.tar.gz \
    # To change directory to noip directory,
    # we need to delete zip file first
    && rm -f noip-duc_3.3.0.tar.gz \
    # Due to version are named in folder name,
    # we need to get folder name first then change to that folder
    && cd "$(ls ./| grep noip)" \
    # Installing Cargo by passing `-y` argument can ignore for the prompt
    # Rust version is pinned to avoid new releases breaking the build
    && curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain 1.100.1 \
    # Build noip-DUC
    && ~/.cargo/bin/cargo build --release \
    # Make a directory and put built binary in the folder.
    # We'll copy the binary from the directory later.
    && mkdir /noip_build \
    && mv target/release/noip-duc /noip_build

FROM alpine:3.24.4

WORKDIR /noip_scripts

# tini runs as PID 1 and forwards signals, so the container can stop immediately
RUN apk add --no-cache tini

COPY --from=builder /noip_build/noip-duc /usr/local/bin
COPY scripts/ .

RUN chmod +x ./start_noip2.sh

ENTRYPOINT ["/sbin/tini", "--"]

CMD ["ash", "./start_noip2.sh"]

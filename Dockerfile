# ---------- Builder ----------
FROM debian:bookworm-slim AS builder

RUN apt-get update && apt-get install -y \
    git cmake build-essential pkg-config \
    libjson-c-dev zlib1g-dev libwebsockets-dev libuv1-dev \
    && rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/tsl0922/ttyd.git /tmp/ttyd && \
    cd /tmp/ttyd && \
    mkdir build && cd build && \
    cmake .. -DCMAKE_BUILD_TYPE=Release && \
    make -j"$(nproc)" && \
    make install


FROM hackinglab/debian-base-hl:3.2
LABEL maintainer="Ivan Buetler <ivan.buetler@hacking-lab.com>"

RUN apt-get update && apt-get install -y \
    hydra \
    nmap \
    curl \
    ca-certificates \
    gnupg \
    libjson-c5 \
    zlib1g \
    libuv1 \
    libwebsockets17 \
    libwebsockets-evlib-uv \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local/bin/ttyd /usr/local/bin/ttyd

ADD root /

EXPOSE 7681



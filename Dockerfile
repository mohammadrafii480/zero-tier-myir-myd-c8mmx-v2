FROM --platform=linux/arm64 debian:buster

# Buster is EOL: repoint sources to the archive mirror
RUN sed -i \
    -e 's|deb.debian.org/debian|archive.debian.org/debian|g' \
    -e 's|security.debian.org/debian-security|archive.debian.org/debian-security|g' \
    -e '/buster-updates/d' \
    /etc/apt/sources.list \
    && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until

RUN apt-get update && apt-get install -y \
    build-essential \
    pkg-config \
    libssl-dev \
    curl \
    git \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ARG ZT_VERSION=1.14.2

WORKDIR /build
RUN curl -L -o zt.tar.gz https://github.com/zerotier/ZeroTierOne/archive/refs/tags/${ZT_VERSION}.tar.gz \
    && tar zxf zt.tar.gz \
    && mv ZeroTierOne-* src

WORKDIR /build/src
RUN make -j$(nproc) ZT_STATIC=1 ZT_SSO_SUPPORTED=0
RUN strip zerotier-one
RUN ln -sf zerotier-one zerotier-cli
RUN ln -sf zerotier-one zerotier-idtool

CMD ["true"]
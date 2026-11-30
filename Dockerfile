FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Configure apt with timeout and retries, use alternative mirrors
RUN echo 'Acquire::http::Timeout "30";' > /etc/apt/apt.conf.d/99timeout && \
    echo 'Acquire::ftp::Timeout "30";' >> /etc/apt/apt.conf.d/99timeout && \
    echo 'Acquire::Retries "3";' >> /etc/apt/apt.conf.d/99timeout

# Add alternative Ubuntu mirrors and install packages with retries
RUN sed -i 's|http://archive.ubuntu.com/ubuntu|http://mirror.kakao.com/ubuntu|g' /etc/apt/sources.list || true && \
    for i in 1 2 3; do \
        apt-get update --fix-missing && \
        apt-get install -y --no-install-recommends \
            wget \
            tar \
            ca-certificates \
            curl \
            libjansson4 \
            libcurl4 \
            libssl3 \
            libomp5 && \
        rm -rf /var/lib/apt/lists/* && \
        break || (echo "Attempt $i failed, retrying..." && sleep 15); \
    done

WORKDIR /opt/xmrig

# Download and build xmrig from pasabanov fork (donations are disabled)
# The commit 033fae6e74cd5877db0d7851d4d0a42c963f1d9e corresponds to v6.27.0 with disabled donations
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        wget ca-certificates build-essential cmake libuv1-dev libssl-dev libhwloc-dev; \
    for i in 1 2 3; do \
        echo "Download attempt $i..." && \
        (wget --timeout=30 --tries=3 -v \
            https://github.com/pasabanov/xmrig/archive/033fae6e74cd5877db0d7851d4d0a42c963f1d9e.tar.gz \
            -O xmrig-src.zip || \
         curl -L --connect-timeout 30 --max-time 300 --retry 3 \
            https://github.com/pasabanov/xmrig/archive/033fae6e74cd5877db0d7851d4d0a42c963f1d9e.tar.gz \
            -o xmrig-src.zip) && \
        tar -xzf xmrig-src.zip --strip-components=1 && \
        rm xmrig-src.zip && \
        mkdir build && cd build && \
        cmake .. -DCMAKE_BUILD_TYPE=Release -DWITH_CUDA=OFF -DWITH_OPENCL=OFF && \
        make -j$(nproc) && \
        cd .. && \
        cp build/xmrig . && \
        rm -rf build src cmake CMakeLists.txt scripts && \
        chmod +x xmrig && \
        ./xmrig --version && \
        break || (echo "Attempt $i failed, retrying..." && sleep 10); \
    done; \
    test -f xmrig || (echo "ERROR: xmrig binary not found!" && exit 1); \
    apt-get purge -y --auto-remove build-essential cmake libuv1-dev libssl-dev

COPY mine.sh /opt/xmrig/mine.sh
COPY monitor.sh /opt/xmrig/monitor.sh
RUN chmod +x /opt/xmrig/mine.sh && chmod +x /opt/xmrig/monitor.sh

HEALTHCHECK --interval=60s --timeout=10s --start-period=30s --retries=3 \
  CMD pgrep xmrig > /dev/null || exit 1

ENTRYPOINT ["/opt/xmrig/mine.sh"]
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

# Download and build xmrig from source (latest release, donate = 0)
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        wget ca-certificates build-essential cmake libuv1-dev libssl-dev libhwloc-dev; \
    LATEST_TAG=$(wget -qO- https://api.github.com/repos/xmrig/xmrig/releases/latest \
        | grep -oP '"tag_name":\s*"\K[^"]+'); \
    echo "Latest tag: ${LATEST_TAG}"; \
    for i in 1 2 3; do \
        echo "Download attempt $i..." && \
        (wget --timeout=30 --tries=3 -v \
            "https://github.com/xmrig/xmrig/archive/refs/tags/${LATEST_TAG}.tar.gz" \
            -O xmrig-src.tar.gz || \
         curl -L --connect-timeout 30 --max-time 300 --retry 3 \
            "https://github.com/xmrig/xmrig/archive/refs/tags/${LATEST_TAG}.tar.gz" \
            -o xmrig-src.tar.gz) && \
        tar -xzf xmrig-src.tar.gz --strip-components=1 && \
        rm xmrig-src.tar.gz && \
        sed -i 's/kDefaultDonateLevel = 1;/kDefaultDonateLevel = 0;/g' src/donate.h && \
        sed -i 's/kMinimumDonateLevel = 1;/kMinimumDonateLevel = 0;/g' src/donate.h && \
        mkdir build && cd build && \
        cmake .. -DCMAKE_BUILD_TYPE=Release && \
        make -j$(nproc) && \
        cd .. && \
        cp build/xmrig . && \
        rm -rf build src cmake CMakeLists.txt scripts && \
        chmod +x xmrig && \
        ./xmrig --version && \
        break || (echo "Attempt $i failed, retrying..." && sleep 10); \
    done; \
    test -f xmrig || (echo "ERROR: xmrig binary not found!" && exit 1);

COPY mine.sh /opt/xmrig/mine.sh
COPY monitor.sh /opt/xmrig/monitor.sh
RUN chmod +x /opt/xmrig/mine.sh && chmod +x /opt/xmrig/monitor.sh

HEALTHCHECK --interval=60s --timeout=10s --start-period=30s --retries=3 \
  CMD pgrep xmrig > /dev/null || exit 1

ENTRYPOINT ["/opt/xmrig/mine.sh"]
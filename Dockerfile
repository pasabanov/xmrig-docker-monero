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

# Download and extract xmrig
RUN echo "Downloading xmrig..." && \
    for i in 1 2 3; do \
        echo "Download attempt $i..." && \
        (wget --timeout=30 --tries=3 -v \
            https://github.com/xmrig/xmrig/releases/download/v6.24.0/xmrig-6.24.0-linux-static-x64.tar.gz \
            -O xmrig.tar.gz || \
         curl -L --connect-timeout 30 --max-time 300 --retry 3 \
            https://github.com/xmrig/xmrig/releases/download/v6.24.0/xmrig-6.24.0-linux-static-x64.tar.gz \
            -o xmrig.tar.gz) && \
        echo "Extracting xmrig..." && \
        tar -xzf xmrig.tar.gz --strip-components=1 && \
        rm xmrig.tar.gz && \
        ls -la xmrig && \
        chmod +x xmrig && \
        echo "Testing xmrig binary..." && \
        ./xmrig --version && \
        break || (echo "Attempt $i failed, retrying..." && sleep 10); \
    done && \
    test -f xmrig || (echo "ERROR: xmrig binary not found!" && exit 1)

# Copy our custom config.json (this will override the default one)
COPY config.json /opt/xmrig/config.json

COPY mine.sh /opt/xmrig/mine.sh
COPY monitor.sh /opt/xmrig/monitor.sh
RUN chmod +x /opt/xmrig/mine.sh && chmod +x /opt/xmrig/monitor.sh

HEALTHCHECK --interval=60s --timeout=10s --start-period=30s --retries=3 \
  CMD pgrep xmrig > /dev/null || exit 1

ENTRYPOINT ["/opt/xmrig/mine.sh"]
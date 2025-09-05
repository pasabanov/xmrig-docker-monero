FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV CCMINER_VERSION=v3.8.3a-CPU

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

WORKDIR /opt/ccminer

# Download ccminer binary directly (no tar.gz, it's a direct binary)
RUN echo "Downloading ccminer binary..." && \
    for i in 1 2 3; do \
        echo "Download attempt $i..." && \
        (wget --timeout=30 --tries=3 -v \
            https://github.com/Oink70/ccminer-verus/releases/download/v3.8.3a-CPU/ccminer-v3.8.3a-oink_Ubuntu_18.04 \
            -O ccminer || \
         curl -L --connect-timeout 30 --max-time 300 --retry 3 \
            https://github.com/Oink70/ccminer-verus/releases/download/v3.8.3a-CPU/ccminer-v3.8.3a-oink_Ubuntu_18.04 \
            -o ccminer) && \
        ls -la ccminer && \
        chmod +x ccminer && \
        echo "Testing ccminer binary..." && \
        ./ccminer --version && \
        break || (echo "Attempt $i failed, retrying..." && sleep 10); \
    done && \
    test -f ccminer || (echo "ERROR: ccminer binary not found!" && exit 1)

COPY mine.sh /opt/ccminer/mine.sh
RUN chmod +x /opt/ccminer/mine.sh

HEALTHCHECK --interval=60s --timeout=10s --start-period=30s --retries=3 \
  CMD pgrep ccminer > /dev/null || exit 1

ENTRYPOINT ["/opt/ccminer/mine.sh"]
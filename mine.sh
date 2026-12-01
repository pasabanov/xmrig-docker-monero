#!/bin/bash

echo "=== XMRig CPU Mining Container ==="
echo "Timestamp: $(date)"
echo "CPU Cores: $(nproc)"

# Set default values
if [ -z "$WALLET_ADDRESS" ]; then
    echo "ERROR: WALLET_ADDRESS is not defined!"
    echo "Please update WALLET_ADDRESS in the .env file."
    exit 1
fi

if [ -z "$POOL_URL" ]; then
    POOL_URL="pool.supportxmr.com:443"
fi

if [ -z "$WORKER_NAME" ]; then
    WORKER_NAME="dockerxmrig"
fi

if [ -z "$EMAIL" ]; then
    EMAIL="your-email@example.com"
fi

if [ -z "$CPU_TARGET_PERCENT" ]; then
    CPU_TARGET_PERCENT=0.8
fi

if [ -z "$TLS_ENABLED" ]; then
    TLS_ENABLED="true"
fi

if [ -z "$COIN" ]; then
    COIN="monero"
fi

# Gather CPU information
TOTAL_CORES=$(nproc)
CPU_MODEL=$(cat /proc/cpuinfo | grep "model name" | head -1 | cut -d: -f2 | xargs)
CPU_FREQ=$(cat /proc/cpuinfo | grep "cpu MHz" | head -1 | cut -d: -f2 | xargs)

echo "CPU Model: $CPU_MODEL"
echo "CPU Frequency: ${CPU_FREQ} MHz"
echo "Total Cores: $TOTAL_CORES"

echo ""
echo "=== XMRig Mining Parameters ==="
echo "Pool URL: $POOL_URL"
echo "Pool URLs: $POOL_URLS"
echo "Wallet: $WALLET_ADDRESS"
echo "Worker: $WORKER_NAME"
echo "TLS Enabled: $TLS_ENABLED"
echo "Coin: $COIN"
echo "CPU Target: ${CPU_TARGET_PERCENT}"
echo "==============================="
echo ""

# Add CPU priority level
XMRIG_ARGS="$XMRIG_ARGS --cpu-priority=2"

XMRIG_ARGS="$XMRIG_ARGS --donate-level=0 --donate-over-proxy=0"

XMRIG_ARGS="$XMRIG_ARGS --huge-pages-jit --randomx-1gb-pages"

# Build XMRig command line parameters
# Support for pool list separated with comma (fallback to POOL_URL)
POOLS_LIST="${POOL_URLS:-$POOL_URL}"

XMRIG_ARGS=""
IFS=',' read -ra POOLS <<< "$POOLS_LIST"
for pool in "${POOLS[@]}"; do
    # trim spaces
    pool=$(echo "$pool" | xargs)
    [ -z "$pool" ] && continue
    XMRIG_ARGS="$XMRIG_ARGS -o $pool -u $WALLET_ADDRESS --coin $COIN --cpu-max-threads-hint=$CPU_TARGET_PERCENT -rig-id=$WORKER_NAME"
    if [ "$TLS_ENABLED" = "true" ]; then
        XMRIG_ARGS="$XMRIG_ARGS --tls"
    fi
done

echo "Executing command: ./xmrig $XMRIG_ARGS"
exec ./xmrig $XMRIG_ARGS
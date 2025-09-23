#!/bin/bash

echo "=== XMRig CPU Mining Container ==="
echo "Timestamp: $(date)"
echo "CPU Cores: $(nproc)"

# Varsayılan değerleri ayarla
if [ -z "$WALLET_ADDRESS" ]; then
    echo "HATA: WALLET_ADDRESS tanımlanmamış!"
    echo "Lütfen .env dosyasında WALLET_ADDRESS'i güncelleyin."
    exit 1
fi

if [ -z "$POOL_URL" ]; then
    POOL_URL="xmr-eu1.nanopool.org:14433"
fi

if [ -z "$WORKER_NAME" ]; then
    WORKER_NAME="dockerxmrig"
fi

if [ -z "$EMAIL" ]; then
    EMAIL="x1vr45zh@anonaddy.me"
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

# CPU bilgilerini topla
TOTAL_CORES=$(nproc)
CPU_MODEL=$(cat /proc/cpuinfo | grep "model name" | head -1 | cut -d: -f2 | xargs)
CPU_FREQ=$(cat /proc/cpuinfo | grep "cpu MHz" | head -1 | cut -d: -f2 | xargs)

echo "CPU Model: $CPU_MODEL"
echo "CPU Frequency: ${CPU_FREQ} MHz"
echo "Total Cores: $TOTAL_CORES"

echo ""
echo "=== XMRig Mining Parametreleri ==="
echo "Pool URL: $POOL_URL"
echo "Wallet: $WALLET_ADDRESS"
echo "Worker: $WORKER_NAME"
echo "TLS Enabled: $TLS_ENABLED"
echo "Coin: $COIN"
echo "=============================="
echo ""

# XMRig komut satırı parametrelerini oluştur
XMRIG_ARGS="-o $POOL_URL -u $WALLET_ADDRESS --coin $COIN --cpu-max-threads-hint=$CPU_TARGET_PERCENT -rig-id=$WORKER_NAME"

if [ "$TLS_ENABLED" = "true" ]; then
    XMRIG_ARGS="$XMRIG_ARGS --tls --huge-pages-jit --randomx-1gb-pages --randomx-mode=auto"
fi

# CPU öncelik seviyesi ekle
XMRIG_ARGS="$XMRIG_ARGS --cpu-priority=2"

echo "Çalıştırılan komut: ./xmrig $XMRIG_ARGS"
exec ./xmrig $XMRIG_ARGS
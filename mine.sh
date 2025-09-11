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
    WORKER_NAME="docker-xmrig"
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
XMRIG_ARGS="-o $POOL_URL -u $WALLET_ADDRESS.$WORKER_NAME -p x --coin $COIN -t $THREADS"

if [ "$TLS_ENABLED" = "true" ]; then
    XMRIG_ARGS="$XMRIG_ARGS --tls"
fi

# CPU öncelik seviyesi ekle
XMRIG_ARGS="$XMRIG_ARGS --cpu-priority=2"

# Config dosyası varsa kullan, yoksa komut satırı parametreleri ile çalıştır
if [ -f "/opt/xmrig/config.json" ]; then
    echo "Config dosyası bulundu, config.json kullanılıyor..."
    exec ./xmrig --config=/opt/xmrig/config.json
else
    echo "Config dosyası bulunamadı, komut satırı parametreleri kullanılıyor..."
    echo "Çalıştırılan komut: ./xmrig $XMRIG_ARGS"
    exec ./xmrig $XMRIG_ARGS
fi
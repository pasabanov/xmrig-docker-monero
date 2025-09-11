#!/bin/bash

echo "=== XMRig CPU Mining Container ==="
echo "Timestamp: $(date)"
echo "CPU Cores: $(nproc)"

# MSR modülünü yükle (performans için gerekli)
echo "MSR modülü kontrol ediliyor..."
if ! lsmod | grep -q msr; then
    echo "MSR modülü yükleniyor..."
    modprobe msr 2>/dev/null || echo "UYARI: MSR modülü yüklenemedi (normal kullanıcı modunda)"
else
    echo "MSR modülü zaten yüklü."
fi

# 1GB Pages'i etkinleştir (performans artışı için)
echo "1GB Pages kontrol ediliyor..."
if [ -f /proc/sys/vm/nr_hugepages ]; then
    CURRENT_HUGEPAGES=$(cat /proc/sys/vm/nr_hugepages)
    echo "Mevcut hugepages: $CURRENT_HUGEPAGES"
    
    # 1GB için hugepages ayarla (sistem belleğinin %10'u kadar)
    TOTAL_MEM_GB=$(free -g | awk '/^Mem:/{print $2}')
    HUGEPAGES_COUNT=$(awk "BEGIN {printf \"%d\", $TOTAL_MEM_GB * 0.1}")
    if [ "$HUGEPAGES_COUNT" -lt 1 ]; then
        HUGEPAGES_COUNT=1
    fi
    
    echo "$HUGEPAGES_COUNT hugepages ayarlanıyor..."
    echo $HUGEPAGES_COUNT > /proc/sys/vm/nr_hugepages 2>/dev/null || echo "UYARI: Hugepages ayarlanamadı"
    
    # Hugepages durumunu kontrol et
    NEW_HUGEPAGES=$(cat /proc/sys/vm/nr_hugepages 2>/dev/null || echo "0")
    echo "Yeni hugepages: $NEW_HUGEPAGES"
else
    echo "UYARI: Hugepages desteklenmiyor"
fi

echo ""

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

if [ "$THREADS" = "0" ] || [ -z "$THREADS" ]; then
    THREADS=$(nproc)
fi

if [ -z "$TLS_ENABLED" ]; then
    TLS_ENABLED="true"
fi

if [ -z "$COIN" ]; then
    COIN="monero"
fi

# CPU kullanımını %80 ile sınırla
TOTAL_CORES=$(nproc)
MAX_CORES=$(awk "BEGIN {printf \"%d\", $TOTAL_CORES * 0.8}")
if [ "$MAX_CORES" -lt 1 ]; then
    MAX_CORES=1
fi

# Thread sayısını maksimum çekirdek sayısı ile sınırla
if [ "$THREADS" -gt "$MAX_CORES" ]; then
    THREADS=$MAX_CORES
fi

echo ""
echo "=== XMRig Mining Parametreleri ==="
echo "Pool URL: $POOL_URL"
echo "Wallet: $WALLET_ADDRESS"
echo "Worker: $WORKER_NAME"
echo "Threads: $THREADS"
echo "Max CPU Cores (80%): $MAX_CORES/$TOTAL_CORES"
echo "TLS Enabled: $TLS_ENABLED"
echo "Coin: $COIN"
echo "=============================="
echo ""

# XMRig komut satırı parametrelerini oluştur
XMRIG_ARGS="-o $POOL_URL -u $WALLET_ADDRESS.$WORKER_NAME -p x --coin $COIN -t $THREADS"

if [ "$TLS_ENABLED" = "true" ]; then
    XMRIG_ARGS="$XMRIG_ARGS --tls"
fi

# Config dosyası varsa kullan, yoksa komut satırı parametreleri ile çalıştır
if [ -f "/opt/xmrig/config.json" ]; then
    echo "Config dosyası bulundu, config.json kullanılıyor..."
    exec ./xmrig --config=/opt/xmrig/config.json
else
    echo "Config dosyası bulunamadı, komut satırı parametreleri kullanılıyor..."
    echo "Çalıştırılan komut: ./xmrig $XMRIG_ARGS"
    exec ./xmrig $XMRIG_ARGS
fi
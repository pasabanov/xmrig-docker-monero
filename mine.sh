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

# === CPU Optimizasyon ve Performans Yönetimi ===

# CPU bilgilerini topla
TOTAL_CORES=$(nproc)
CPU_MODEL=$(cat /proc/cpuinfo | grep "model name" | head -1 | cut -d: -f2 | xargs)
CPU_FREQ=$(cat /proc/cpuinfo | grep "cpu MHz" | head -1 | cut -d: -f2 | xargs)

echo "CPU Model: $CPU_MODEL"
echo "CPU Frequency: ${CPU_FREQ} MHz"
echo "Total Cores: $TOTAL_CORES"

# CPU kullanım hedefini belirle (varsayılan %80)
if [ -z "$CPU_TARGET_PERCENT" ]; then
    CPU_TARGET_PERCENT=80
fi

# Hedef CPU kullanımına göre thread sayısını hesapla
MAX_CORES=$(awk "BEGIN {printf \"%d\", $TOTAL_CORES * $CPU_TARGET_PERCENT / 100}")
if [ "$MAX_CORES" -lt 1 ]; then
    MAX_CORES=1
fi

# Thread sayısını optimize et
if [ "$THREADS" = "0" ] || [ -z "$THREADS" ] || [ "$THREADS" -gt "$MAX_CORES" ]; then
    THREADS=$MAX_CORES
fi

# CPU Affinity ayarla (performans çekirdeklerini tercih et)
if [ -f "/sys/devices/system/cpu/cpu0/topology/core_id" ]; then
    echo "CPU Affinity optimizasyonu yapılıyor..."
    # İlk çekirdekleri kullan (genellikle performans çekirdekleri)
    CPU_AFFINITY=""
    for i in $(seq 0 $((THREADS-1))); do
        if [ -z "$CPU_AFFINITY" ]; then
            CPU_AFFINITY="$i"
        else
            CPU_AFFINITY="$CPU_AFFINITY,$i"
        fi
    done
    echo "CPU Affinity: $CPU_AFFINITY"
fi

# Thermal throttling koruması
if [ -f "/sys/class/thermal/thermal_zone0/temp" ]; then
    TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo "0")
    TEMP_C=$((TEMP / 1000))
    echo "CPU Sıcaklığı: ${TEMP_C}°C"
    
    # 80°C üzerinde thread sayısını azalt
    if [ "$TEMP_C" -gt 80 ]; then
        THREADS=$((THREADS * 70 / 100))
        echo "UYARI: Yüksek sıcaklık nedeniyle thread sayısı azaltıldı: $THREADS"
    fi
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

# CPU Affinity ekle
if [ ! -z "$CPU_AFFINITY" ]; then
    XMRIG_ARGS="$XMRIG_ARGS --cpu-affinity=$CPU_AFFINITY"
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
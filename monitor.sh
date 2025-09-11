#!/bin/bash

# XMRig Performans İzleme Scripti
# Bu script CPU kullanımını, sıcaklığı ve hash rate'i izler

echo "=== XMRig Performans İzleyicisi ==="
echo "Başlatma zamanı: $(date)"
echo ""

# Performans logları için dizin oluştur
mkdir -p /opt/xmrig/logs

# Ana izleme döngüsü
while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    
    # CPU kullanımı
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    
    # CPU sıcaklığı
    if [ -f "/sys/class/thermal/thermal_zone0/temp" ]; then
        TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo "0")
        TEMP_C=$((TEMP / 1000))
    else
        TEMP_C="N/A"
    fi
    
    # Bellek kullanımı
    MEM_USAGE=$(free | grep Mem | awk '{printf "%.1f", $3/$2 * 100.0}')
    
    # XMRig process kontrolü
    XMRIG_PID=$(pgrep xmrig)
    if [ ! -z "$XMRIG_PID" ]; then
        XMRIG_STATUS="RUNNING (PID: $XMRIG_PID)"
        
        # XMRig CPU kullanımı
        XMRIG_CPU=$(ps -p $XMRIG_PID -o %cpu --no-headers 2>/dev/null || echo "0")
        
        # XMRig bellek kullanımı
        XMRIG_MEM=$(ps -p $XMRIG_PID -o %mem --no-headers 2>/dev/null || echo "0")
    else
        XMRIG_STATUS="STOPPED"
        XMRIG_CPU="0"
        XMRIG_MEM="0"
    fi
    
    # Hash rate (XMRig loglarından)
    HASH_RATE="N/A"
    if [ -f "/opt/xmrig/logs/xmrig.log" ]; then
        HASH_RATE=$(tail -n 50 /opt/xmrig/logs/xmrig.log | grep -E "speed.*H/s" | tail -1 | grep -oE '[0-9]+\.[0-9]+\s*[KMG]?H/s' | tail -1)
    fi
    
    # Konsol çıktısı
    clear
    echo "=== XMRig Performans İzleyicisi ==="
    echo "Zaman: $TIMESTAMP"
    echo ""
    echo "=== Sistem Durumu ==="
    echo "CPU Kullanımı: ${CPU_USAGE}%"
    echo "CPU Sıcaklığı: ${TEMP_C}°C"
    echo "Bellek Kullanımı: ${MEM_USAGE}%"
    echo ""
    echo "=== XMRig Durumu ==="
    echo "Status: $XMRIG_STATUS"
    echo "CPU Kullanımı: ${XMRIG_CPU}%"
    echo "Bellek Kullanımı: ${XMRIG_MEM}%"
    echo "Hash Rate: $HASH_RATE"
    echo ""
    echo "=== Hedef Performans ==="
    echo "Hedef CPU: 80%"
    echo "Mevcut CPU: ${CPU_USAGE}%"
    
    if [ "$CPU_USAGE" != "" ]; then
        CPU_DIFF=$(awk "BEGIN {printf \"%.1f\", $CPU_USAGE - 80}")
        if (( $(echo "$CPU_DIFF > 5" | bc -l) )); then
            echo "⚠️  CPU kullanımı hedefin üzerinde (+${CPU_DIFF}%)"
        elif (( $(echo "$CPU_DIFF < -10" | bc -l) )); then
            echo "📉 CPU kullanımı hedefin altında (${CPU_DIFF}%)"
        else
            echo "✅ CPU kullanımı hedef aralıkta"
        fi
    fi
    
    echo ""
    echo "Çıkmak için Ctrl+C tuşlayın"
    echo "Güncelleme: 30 saniye"
    
    # Log dosyasına kaydet
    echo "$TIMESTAMP,CPU:${CPU_USAGE}%,TEMP:${TEMP_C}°C,MEM:${MEM_USAGE}%,XMRIG_CPU:${XMRIG_CPU}%,XMRIG_MEM:${XMRIG_MEM}%,HASH:$HASH_RATE" >> /opt/xmrig/logs/performance.csv
    
    # 30 saniye bekle
    sleep 30
done
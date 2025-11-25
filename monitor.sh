#!/bin/bash

# XMRig Performance Monitoring Script
# Monitors CPU usage, temperature, and hash rate

echo "=== XMRig Performance Monitor ==="
echo "Started at: $(date)"
echo ""

# Create directory for performance logs
mkdir -p /opt/xmrig/logs

# Main monitoring loop
while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    
    # CPU usage
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    
    # CPU temperature
    if [ -f "/sys/class/thermal/thermal_zone0/temp" ]; then
        TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo "0")
        TEMP_C=$((TEMP / 1000))
    else
        TEMP_C="N/A"
    fi
    
    # Memory usage
    MEM_USAGE=$(free | grep Mem | awk '{printf "%.1f", $3/$2 * 100.0}')
    
    # XMRig process check
    XMRIG_PID=$(pgrep xmrig)
    if [ ! -z "$XMRIG_PID" ]; then
        XMRIG_STATUS="RUNNING (PID: $XMRIG_PID)"
        
        # XMRig CPU usage
        XMRIG_CPU=$(ps -p $XMRIG_PID -o %cpu --no-headers 2>/dev/null || echo "0")
        
        # XMRig memory usage
        XMRIG_MEM=$(ps -p $XMRIG_PID -o %mem --no-headers 2>/dev/null || echo "0")
    else
        XMRIG_STATUS="STOPPED"
        XMRIG_CPU="0"
        XMRIG_MEM="0"
    fi
    
    # Hash rate (from XMRig logs)
    HASH_RATE="N/A"
    if [ -f "/opt/xmrig/logs/xmrig.log" ]; then
        HASH_RATE=$(tail -n 50 /opt/xmrig/logs/xmrig.log | grep -E "speed.*H/s" | tail -1 | grep -oE '[0-9]+\.[0-9]+\s*[KMG]?H/s' | tail -1)
    fi
    
    # Console output
    clear
    echo "=== XMRig Performance Monitor ==="
    echo "Time: $TIMESTAMP"
    echo ""
    echo "=== System Status ==="
    echo "CPU Usage: ${CPU_USAGE}%"
    echo "CPU Temperature: ${TEMP_C}°C"
    echo "Memory Usage: ${MEM_USAGE}%"
    echo ""
    echo "=== XMRig Status ==="
    echo "Status: $XMRIG_STATUS"
    echo "CPU Usage: ${XMRIG_CPU}%"
    echo "Memory Usage: ${XMRIG_MEM}%"
    echo "Hash Rate: $HASH_RATE"
    echo ""
    echo "=== Target Performance ==="
    echo "Target CPU: 80%"
    echo "Current CPU: ${CPU_USAGE}%"
    
    if [ "$CPU_USAGE" != "" ]; then
        CPU_DIFF=$(awk "BEGIN {printf \"%.1f\", $CPU_USAGE - 80}")
        if (( $(echo "$CPU_DIFF > 5" | bc -l) )); then
            echo "⚠️  CPU usage above target (+${CPU_DIFF}%)"
        elif (( $(echo "$CPU_DIFF < -10" | bc -l) )); then
            echo "📉 CPU usage below target (${CPU_DIFF}%)"
        else
            echo "✅ CPU usage within target range"
        fi
    fi
    
    echo ""
    echo "Press Ctrl+C to exit"
    echo "Update interval: 30 seconds"
    
    # Save to log file
    echo "$TIMESTAMP,CPU:${CPU_USAGE}%,TEMP:${TEMP_C}°C,MEM:${MEM_USAGE}%,XMRIG_CPU:${XMRIG_CPU}%,XMRIG_MEM:${XMRIG_MEM}%,HASH:$HASH_RATE" >> /opt/xmrig/logs/performance.csv
    
    # Wait 30 seconds
    sleep 30
done
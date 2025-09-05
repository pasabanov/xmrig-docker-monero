#!/bin/bash

echo "=== Verus CPU Mining Container ==="
echo "Timestamp: $(date)"
echo "CPU Cores: $(nproc)"

if [ -z "$WALLET_ADDRESS" ] || [ "$WALLET_ADDRESS" = "RYourWalletAddressHere" ]; then
    echo "HATA: Geçerli bir WALLET_ADDRESS tanımlanmamış!"
    echo "Lütfen .env dosyasında WALLET_ADDRESS'i güncelleyin."
    exit 1
fi

if [ "$THREADS" = "0" ] || [ -z "$THREADS" ]; then
    THREADS=$(nproc)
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
echo "=== Mining Parametreleri ==="
echo "Pool URL: $POOL_URL"
echo "Wallet: $WALLET_ADDRESS"
echo "Worker: $WORKER_NAME"
echo "Threads: $THREADS"
echo "Max CPU Cores (80%): $MAX_CORES/$TOTAL_CORES"
echo "Algorithm: $ALGORITHM"
echo "CPU Priority: $CPU_PRIORITY"
echo "=========================="
echo ""

exec ./ccminer \
    -a $ALGORITHM \
    -o $POOL_URL \
    -u $WALLET_ADDRESS.$WORKER_NAME \
    -p x \
    -t $THREADS \
    --cpu-priority $CPU_PRIORITY \
    --cpu-affinity $MAX_CORES \
    --quiet
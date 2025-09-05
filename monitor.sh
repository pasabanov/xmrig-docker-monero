#!/bin/bash

echo "=== Verus Mining Monitoring ==="

if ! docker compose ps | grep -q verus-miner; then
    echo "HATA: Mining container'ı çalışmıyor!"
    echo "Başlatmak için: docker compose up -d"
    exit 1
fi

echo "✓ Mining aktif"
echo ""

echo "=== Son Loglar ==="
docker compose logs --tail 20 verus-miner
echo ""

echo "=== Container İstatistikleri ==="
docker stats --no-stream verus-miner
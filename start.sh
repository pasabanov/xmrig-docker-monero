#!/bin/bash

echo "=== Verus Mining Başlatma ==="

if [ ! -f .env ]; then
    echo "HATA: .env dosyası bulunamadı!"
    echo "Lütfen .env dosyasını oluşturun ve wallet adresinizi girin."
    exit 1
fi

WALLET_CHECK=$(grep "WALLET_ADDRESS=" .env | cut -d'=' -f2)
if [ "$WALLET_CHECK" = "RYourActualVerusWalletAddressHere" ] || [ -z "$WALLET_CHECK" ]; then
    echo "HATA: Geçersiz wallet adresi!"
    echo "Lütfen .env dosyasını düzenleyip gerçek wallet adresinizi girin."
    exit 1
fi

echo "Wallet Address: $WALLET_CHECK"
echo "Mining başlatılıyor..."

docker compose up -d

if [ $? -eq 0 ]; then
    echo "✓ Mining başarıyla başlatıldı!"
    echo ""
    echo "Komutlar:"
    echo "- Logları izle: docker compose logs -f"
    echo "- Durum kontrol: docker compose ps"
    echo "- Durdur: docker compose down"
else
    echo "HATA: Mining başlatılamadı!"
fi
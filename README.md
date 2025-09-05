# Verus CPU Mining Docker Setup

Bu setup ile Verus Coin CPU mining'ini Docker Compose kullanarak kolayca başlatabilirsiniz.

## Gerekli Dosyalar

Bu klasörde şu dosyalar olmalı:
- `Dockerfile`
- `docker-compose.yml` 
- `mine.sh`
- `.env`
- `start.sh`
- `monitor.sh`

## Kurulum Adımları

### 1. Wallet Adresini Ayarlayın

`.env` dosyasını düzenleyin:
```bash
nano .env
```

`RYourActualVerusWalletAddressHere` yerine gerçek Verus wallet adresinizi yazın.

### 2. Mining'i Başlatın

**Yöntem 1 (Direkt):**
```bash
docker compose up -d
```

**Yöntem 2 (Script ile):**
```bash
chmod +x start.sh
./start.sh
```

## Yönetim Komutları

### Temel Komutlar
```bash
# Mining başlat
docker compose up -d

# Mining durdur  
docker compose down

# Logları izle
docker compose logs -f

# Durum kontrol
docker compose ps

# Yeniden başlat
docker compose restart
```

### Script Komutları
```bash
# Durum izleme
chmod +x monitor.sh
./monitor.sh
```

## Pool Seçenekleri

`.env` dosyasında `POOL_URL` değerini değiştirebilirsiniz:

- LuckPool NA: `stratum+tcp://na.luckpool.net:3956`
- LuckPool EU: `stratum+tcp://eu.luckpool.net:3956`
- VerusMining: `stratum+tcp://na.verusmining.io:9999`
- ZPool: `stratum+tcp://zpool.ca:8824`

## Konfigürasyon Seçenekleri

`.env` dosyasındaki ayarlar:

- `WALLET_ADDRESS`: Verus wallet adresiniz (zorunlu)
- `POOL_URL`: Mining pool adresi
- `WORKER_NAME`: İşçi adı (opsiyonel)
- `THREADS`: CPU thread sayısı (0 = tüm çekirdekler)
- `CPU_PRIORITY`: CPU öncelik seviyesi (0-5)

## Sorun Giderme

### Mining başlamıyor
1. Wallet adresini kontrol edin
2. Logları inceleyin: `docker compose logs`
3. Pool bağlantısını kontrol edin

### Düşük performans
1. Thread sayısını ayarlayın (`.env` dosyasında `THREADS`)
2. CPU priority'yi artırın (`CPU_PRIORITY=3`)
3. Sistem kaynaklarını kontrol edin

## Güvenlik Notları

- Container privileged mode kullanmaz
- Sadık mining portları expose edilir
- Log dosyaları otomatik rotate edilir
- Memory kullanımı sınırlandırılmıştır
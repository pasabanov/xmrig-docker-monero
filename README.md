# XMRig CPU Mining Docker Setup

Bu setup ile Monero (XMR) CPU mining'ini Docker Compose kullanarak kolayca başlatabilirsiniz.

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

Monero wallet adresinizi ve diğer mining parametrelerini ayarlayın.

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

- Nanopool EU: `xmr-eu1.nanopool.org:14433`
- Nanopool US: `xmr-us-east1.nanopool.org:14433`
- SupportXMR: `pool.supportxmr.com:443`
- MoneroOcean: `gulf.moneroocean.stream:10128`

## Konfigürasyon Seçenekleri

`.env` dosyasındaki ayarlar:

- `WALLET_ADDRESS`: Monero wallet adresiniz (zorunlu)
- `POOL_URL`: Mining pool adresi
- `WORKER_NAME`: İşçi adı (opsiyonel)
- `THREADS`: CPU thread sayısı (0 = tüm çekirdekler)
- `TLS_ENABLED`: TLS bağlantısı (true/false)
- `COIN`: Coin türü (monero)

## Sorun Giderme

### Mining başlamıyor
1. Wallet adresini kontrol edin
2. Logları inceleyin: `docker compose logs`
3. Pool bağlantısını kontrol edin

### Düşük performans
1. Thread sayısını ayarlayın (`.env` dosyasında `THREADS`)
2. CPU priority'yi artırın (`CPU_PRIORITY=3`)
3. Sistem kaynaklarını kontrol edin

## Performans Optimizasyonları

### MSR Modülü ve 1GB Pages
Bu setup aşağıdaki performans optimizasyonlarını içerir:

- **MSR Modülü**: CPU performans sayaçlarına erişim için otomatik yüklenir
- **1GB Huge Pages**: Bellek performansını artırmak için etkinleştirilir
- **Privileged Mode**: Sistem seviyesi optimizasyonlar için gerekli

### Konfigürasyon Yönetimi

**Önemli**: XMRig tar.gz dosyası açıldığında varsayılan bir `config.json` dosyası oluşturur. Bu setup, bizim özel hazırladığımız `config.json` dosyasını otomatik olarak varsayılan dosyanın üzerine kopyalar.

- Docker build sırasında özel `config.json` dosyamız `/opt/xmrig/config.json` konumuna kopyalanır
- Bu sayede XMRig her zaman bizim optimizasyonlarımızla çalışır
- Konfigürasyon değişiklikleri için `config.json` dosyasını düzenleyin ve container'ı yeniden build edin

### Performans İpuçları

1. **Sistem Gereksinimleri**:
   - En az 4GB RAM önerilir
   - CPU'nuz AES-NI desteklemeli
   - Linux kernel 3.2+ gerekli

2. **Optimizasyon Kontrolleri**:
   ```bash
   # MSR modülü kontrolü
   docker exec xmriger lsmod | grep msr
   
   # Huge pages kontrolü
   docker exec xmriger cat /proc/meminfo | grep Huge
   
   # XMRig performans logları
   docker logs xmriger | grep -E "msr|huge|pages"
   ```

## Güvenlik Notları

- Container privileged mode kullanır (performans için gerekli)
- Sistem kaynaklarına kontrollü erişim sağlanır
- Log dosyaları otomatik rotate edilir
- Memory kullanımı sınırlandırılmıştır
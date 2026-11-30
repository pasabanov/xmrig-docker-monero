# XMRig Docker Monero (Türkçe)

[English](README.md) | **Türkçe**

XMRig kullanarak Monero (XMR) CPU madenciliği için Docker tabanlı kurulum. Kolay dağıtım, yapılandırma ve izleme.

## Özellikler

- 🐳 **Docker Tabanlı**: Docker Compose ile kolay kurulum
- ⚡ **Optimize Edilmiş Performans**: Huge pages ve CPU affinity desteği
- 🎯 **Ayarlanabilir CPU Kullanımı**: Hedef CPU kullanımını ayarlayın (varsayılan %80)
- 🔒 **TLS Desteği**: Güvenli havuz bağlantıları
- 📊 **Performans İzleme**: Yerleşik izleme araçları
- 🔧 **Esnek Yapılandırma**: Ortam değişkeni tabanlı ayarlar
- 🚀 **Tek Komutla Başlatma**: Basit başlatma scriptleri

## Hızlı Başlangıç

### Gereksinimler

- Docker 20.10+
- Docker Compose v2.0+
- Bir Monero cüzdan adresi

### Kurulum

1. **Depoyu klonlayın**:
   ```bash
   git clone https://github.com/barisariburnu/xmrig-docker-monero.git
   cd xmrig-docker-monero
   ```

2. **Cüzdanınızı yapılandırın**:
   ```bash
   cp .env.example .env
   nano .env
   ```

   Şu gerekli alanları güncelleyin:
   ```env
   WALLET_ADDRESS=MONERO_CUZDAN_ADRESINIZ
   EMAIL=email@adresiniz.com
   ```

3. **Madenciliği başlatın**:
   
   **Seçenek 1 - Doğrudan**:
   ```bash
   docker compose up -d
   ```
   
   **Seçenek 2 - Başlatma scripti ile**:
   ```bash
   chmod +x start.sh
   ./start.sh
   ```

## Kullanım

### Temel Komutlar

```bash
# Madenciliği başlat
docker compose up -d

# Madenciliği durdur
docker compose down

# Logları görüntüle
docker compose logs -f xmriger

# Durumu kontrol et
docker compose ps

# Yeniden başlat
docker compose restart
```

### İzleme

Madencilik performansını izleyin:
```bash
# Gerçek zamanlı performans izleme
docker logs -f xmrig-monitor

# Performans geçmişi (CSV formatında)
cat ./logs/performance.csv
```

### CPU Kullanımını Ayarlama

CPU kullanımını değiştirmek için `.env` dosyasını düzenleyin:
```bash
# %90 CPU kullanımı için
CPU_TARGET_PERCENT=0.9

# Değişiklikleri uygulamak için yeniden başlat
docker compose restart
```

## Yapılandırma

### Ortam Değişkenleri

Tüm yapılandırma `.env` dosyası üzerinden yapılır:

| Değişken | Açıklama | Varsayılan | Gerekli |
|----------|----------|------------|---------|
| `WALLET_ADDRESS` | Monero cüzdan adresiniz | - | ✅ |
| `POOL_URL` | Madencilik havuzu URL'si | `pool.supportxmr.com:443` | ❌ |
| `POOL_URLS` | Madencilik havuzu listesi URL'si | uzun değeri | ❌ |
| `WORKER_NAME` | İşçi/rig adı | `dockerxmrig` | ❌ |
| `EMAIL` | Havuz bildirimleri için e-posta | - | ❌ |
| `TLS_ENABLED` | TLS bağlantısını etkinleştir | `true` | ❌ |
| `COIN` | Coin türü | `monero` | ❌ |
| `CPU_TARGET_PERCENT` | CPU kullanım hedefi (0.0-1.0) | `0.8` | ❌ |

## Lisans

Bu proje MIT Lisansı altında lisanslanmıştır - detaylar için [LICENSE](LICENSE) dosyasına bakın.

## Uyarı

⚠️ **Önemli**: 
- Kripto para madenciliği önemli miktarda CPU kaynağı ve elektrik tüketir
- Donanımınızda madencilik yapmak için izniniz olduğundan emin olun
- Madencilik karlılığı birçok faktöre bağlıdır (donanım, elektrik maliyetleri, coin fiyatı)
- Her zaman kendi cüzdan adresinizi kullanın - asla herkese açık olarak paylaşmayın

## Yazar

**barisariburnu**
- GitHub: [@barisariburnu](https://github.com/barisariburnu)

---

Monero madencilik topluluğu için ❤️ ile yapıldı

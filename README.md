# XMRig Docker Monero

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Docker](https://img.shields.io/badge/Docker-20.10+-blue.svg)](https://www.docker.com/)
[![XMRig](https://img.shields.io/badge/XMRig-6.24.0-green.svg)](https://github.com/xmrig/xmrig)

A Docker-based setup for Monero (XMR) CPU mining using XMRig. Easy to deploy, configure, and monitor.

## Features

- 🐳 **Docker-based**: Easy deployment with Docker Compose
- ⚡ **Optimized Performance**: Huge pages and CPU affinity support
- 🎯 **Configurable CPU Usage**: Set target CPU usage (default 80%)
- 🔒 **TLS Support**: Secure pool connections
- 📊 **Performance Monitoring**: Built-in monitoring tools
- 🔧 **Flexible Configuration**: Environment-based settings
- 🚀 **One-Command Start**: Simple startup scripts

## Quick Start

### Prerequisites

- Docker 20.10+
- Docker Compose v2.0+
- A Monero wallet address

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/barisariburnu/xmrig-docker-monero.git
   cd xmrig-docker-monero
   ```

2. **Configure your wallet**:
   ```bash
   cp .env.example .env
   nano .env
   ```

   Update the following required fields:
   ```env
   WALLET_ADDRESS=YOUR_MONERO_WALLET_ADDRESS_HERE
   EMAIL=your-email@example.com
   ```

3. **Start mining**:
   
   **Option 1 - Direct**:
   ```bash
   docker compose up -d
   ```
   
   **Option 2 - Using startup script**:
   ```bash
   chmod +x start.sh
   ./start.sh
   ```

## Usage

### Basic Commands

```bash
# Start mining
docker compose up -d

# Stop mining
docker compose down

# View logs
docker compose logs -f xmriger

# Check status
docker compose ps

# Restart containers
docker compose restart
```

### Monitoring

Monitor mining performance:
```bash
# Real-time performance monitoring
docker logs -f xmrig-monitor

# Performance history (CSV format)
cat ./logs/performance.csv
```

### Adjusting CPU Usage

Edit `.env` file to change CPU usage:
```bash
# For 90% CPU usage
CPU_TARGET_PERCENT=0.9

# Restart to apply changes
docker compose restart
```

## Configuration

### Environment Variables

All configuration is done through the `.env` file:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `WALLET_ADDRESS` | Your Monero wallet address | - | ✅ |
| `POOL_URL` | Mining pool URL | `pool.supportxmr.com:443` | ❌ |
| `POOL_URLS` | Mining pol URL list | long value | ❌ |
| `WORKER_NAME` | Worker/rig name | `dockerxmrig` | ❌ |
| `EMAIL` | Email for pool notifications | - | ❌ |
| `TLS_ENABLED` | Enable TLS connection | `true` | ❌ |
| `COIN` | Coin type | `monero` | ❌ |
| `CPU_TARGET_PERCENT` | CPU usage target (0.0-1.0) | `0.8` | ❌ |

### Supported Mining Pools

You can use any Monero pool. Here are some popular options:

| Pool | URL | TLS Port |
|------|-----|----------|
| Nanopool EU | `xmr-eu1.nanopool.org` | `14433` |
| Nanopool US | `xmr-us-east1.nanopool.org` | `14433` |
| SupportXMR | `pool.supportxmr.com` | `443` |
| MoneroOcean | `gulf.moneroocean.stream` | `10128` |

To change pools, update `POOL_URL` in your `.env` file.

## Performance Optimization

### System Requirements

- **RAM**: 4GB minimum recommended
- **CPU**: AES-NI support recommended
- **OS**: Linux kernel 3.2+ required
- **Thermal**: Temperature monitoring recommended

### CPU Optimization

This setup includes several CPU optimizations:

- **Dynamic Thread Management**: Uses configured percentage of CPU cores
- **CPU Affinity**: Performance cores prioritized
- **Huge Pages**: Improved memory performance
- **MSR Module**: Access to CPU performance counters (optional)

### Monitoring Optimizations

Check if optimizations are active:
```bash
# Check MSR module
docker exec xmriger lsmod | grep msr

# Check huge pages
docker exec xmriger cat /proc/meminfo | grep Huge

# Check CPU affinity
docker exec xmriger ps -eo pid,psr,comm | grep xmrig

# View optimization logs
docker logs xmriger | grep -E "msr|huge|pages|affinity"
```

## Troubleshooting

### Mining not starting

1. **Check wallet address**:
   ```bash
   grep WALLET_ADDRESS .env
   ```

2. **View logs**:
   ```bash
   docker compose logs xmriger
   ```

3. **Test pool connection**:
   ```bash
   # Check if pool is reachable
   nc -zv xmr-eu1.nanopool.org 14433
   ```

### Low performance

1. **Check CPU allocation**:
   ```bash
   docker stats xmriger
   ```

2. **Increase CPU target** in `.env`:
   ```env
   CPU_TARGET_PERCENT=0.9
   ```

3. **Check system resources**:
   ```bash
   docker compose ps
   free -h
   ```

### Connection issues

1. **Verify DNS resolution**:
   ```bash
   docker exec xmriger nslookup xmr-eu1.nanopool.org
   ```

2. **Try different pool** - Update `POOL_URL` in `.env`

3. **Check firewall** - Ensure outbound connections are allowed

## Security Notes

- Container uses minimal privileges (no privileged mode)
- `IPC_LOCK` capability for huge pages support
- Logs are automatically rotated (max 10MB, 3 files)
- Memory usage is managed and monitored
- DNS servers configured for reliability

## File Structure

```
.
├── Dockerfile              # Docker image definition
├── docker-compose.yml      # Docker Compose configuration
├── mine.sh                 # Mining startup script
├── monitor.sh              # Performance monitoring script
├── start.sh                # Helper startup script
├── config.json             # XMRig configuration template
├── .env.example            # Environment variables template
├── .env                    # Your configuration (not in git)
├── README.md               # This file
├── LICENSE                 # MIT License
├── CONTRIBUTING.md         # Contribution guidelines
└── CHANGELOG.md            # Version history
```

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct and the process for submitting pull requests.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Disclaimer

⚠️ **Important**: 
- Mining cryptocurrency consumes significant CPU resources and electricity
- Ensure you have permission to mine on your hardware
- Mining profitability depends on many factors (hardware, electricity costs, coin price)
- This software is provided "as is" without warranty
- Always use your own wallet address - never share it publicly

## Acknowledgments

- [XMRig](https://github.com/xmrig/xmrig) - The mining software powering this setup
- [Monero](https://www.getmonero.org/) - The cryptocurrency being mined
- Docker community for excellent containerization tools

## Support

- 🐛 [Report bugs](https://github.com/barisariburnu/xmrig-docker-monero/issues)
- 💡 [Request features](https://github.com/barisariburnu/xmrig-docker-monero/issues)
- 📖 [Read the docs](https://github.com/barisariburnu/xmrig-docker-monero/wiki)

## Author

**barisariburnu**
- GitHub: [@barisariburnu](https://github.com/barisariburnu)

---

Made with ❤️ for the Monero mining community
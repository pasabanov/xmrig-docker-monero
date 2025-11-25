# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-11-25

### Added
- Initial release of XMRig Docker Monero miner
- Docker and Docker Compose support
- Automated CPU mining with XMRig 6.24.0
- Configurable CPU usage target (default 80%)
- TLS support for pool connections
- Health check monitoring
- Performance monitoring script
- Automated startup script
- Environment-based configuration
- Multi-pool support documentation
- Comprehensive README with setup instructions

### Features
- **Easy Setup**: One-command deployment with Docker Compose
- **Optimized Performance**: Huge pages and MSR module support
- **Flexible Configuration**: Environment variable-based settings
- **Resource Management**: Configurable CPU usage limits
- **Monitoring**: Built-in performance tracking
- **Security**: No privileged mode required (optional IPC_LOCK capability)

### Documentation
- Complete README with installation and usage guides
- Troubleshooting section
- Performance optimization tips
- Pool configuration examples

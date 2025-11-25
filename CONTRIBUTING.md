# Contributing to XMRig Docker Monero

Thank you for your interest in contributing to this project! We welcome contributions from the community.

## How to Contribute

### Reporting Bugs

If you find a bug, please create an issue on GitHub with:
- A clear, descriptive title
- Steps to reproduce the issue
- Expected behavior vs actual behavior
- Your environment (OS, Docker version, etc.)
- Relevant logs or screenshots

### Suggesting Enhancements

We welcome suggestions for new features or improvements! Please:
- Check if the feature has already been suggested
- Create an issue with a clear description of the enhancement
- Explain why this feature would be useful
- Provide examples if applicable

### Pull Requests

1. **Fork the repository** and create your branch from `main`:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**:
   - Write clear, concise commit messages
   - Follow the existing code style
   - Update documentation if needed
   - Test your changes thoroughly

3. **Test your changes**:
   ```bash
   # Build the Docker image
   docker compose build
   
   # Test the container
   docker compose up -d
   
   # Check logs
   docker compose logs -f
   ```

4. **Submit a pull request**:
   - Provide a clear description of your changes
   - Reference any related issues
   - Ensure all checks pass

### Code Style Guidelines

- Use clear, descriptive variable names
- Comment complex logic
- Keep shell scripts POSIX-compliant when possible
- Use 2 spaces for indentation in YAML files
- Use 4 spaces for indentation in shell scripts

### Testing

Before submitting a PR, please ensure:
- The Docker image builds successfully
- The container starts without errors
- Mining works with a test wallet
- All scripts execute without errors
- No sensitive information (wallet addresses, emails) is hardcoded

## Development Setup

1. Clone your fork:
   ```bash
   git clone https://github.com/YOUR_USERNAME/xmrig-docker-monero.git
   cd xmrig-docker-monero
   ```

2. Copy the example environment file:
   ```bash
   cp .env.example .env
   ```

3. Edit `.env` with your test wallet address

4. Build and test:
   ```bash
   docker compose build
   docker compose up -d
   docker compose logs -f
   ```

## Questions?

Feel free to create an issue for any questions about contributing!

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

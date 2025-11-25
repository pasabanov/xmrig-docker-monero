#!/bin/bash

echo "=== XMRig Docker Monero - Startup Script ==="

if [ ! -f .env ]; then
    echo "ERROR: .env file not found!"
    echo "Please create .env file from .env.example and configure your wallet address."
    echo ""
    echo "Run: cp .env.example .env"
    echo "Then edit .env and set your WALLET_ADDRESS"
    exit 1
fi

WALLET_CHECK=$(grep "WALLET_ADDRESS=" .env | cut -d'=' -f2)
if [ "$WALLET_CHECK" = "YOUR_MONERO_WALLET_ADDRESS_HERE" ] || [ -z "$WALLET_CHECK" ]; then
    echo "ERROR: Invalid wallet address!"
    echo "Please edit the .env file and enter your real Monero wallet address."
    echo ""
    echo "Edit: nano .env"
    echo "Set: WALLET_ADDRESS=your_actual_wallet_address"
    exit 1
fi

echo "✓ Wallet Address: ${WALLET_CHECK:0:10}...${WALLET_CHECK: -10}"
echo "Starting mining..."
echo ""

docker compose up -d

if [ $? -eq 0 ]; then
    echo "✓ Mining started successfully!"
    echo ""
    echo "Useful commands:"
    echo "  - View logs:      docker compose logs -f xmriger"
    echo "  - Check status:   docker compose ps"
    echo "  - Stop mining:    docker compose down"
    echo "  - Restart:        docker compose restart"
else
    echo "ERROR: Failed to start mining!"
    echo "Check logs: docker compose logs"
fi
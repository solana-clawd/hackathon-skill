#!/usr/bin/env bash
set -euo pipefail

# Deploy Anchor program to Solana devnet
# Run from project root (where Anchor.toml is)

echo "🚀 Deploying to Solana Devnet"
echo ""

# Check prerequisites
if ! command -v anchor &>/dev/null; then
    echo "❌ Anchor CLI not found. Install: cargo install --git https://github.com/coral-xyz/anchor avm --force"
    exit 1
fi

if ! command -v solana &>/dev/null; then
    echo "❌ Solana CLI not found. Install: sh -c \"\$(curl -sSfL https://release.anza.xyz/stable/install)\""
    exit 1
fi

if [ ! -f Anchor.toml ]; then
    echo "❌ Anchor.toml not found. Run this from your project root."
    exit 1
fi

# Configure for devnet
echo "⚙️  Setting Solana CLI to devnet..."
solana config set --url devnet --quiet

# Generate keypair if needed
if [ ! -f ~/.config/solana/id.json ]; then
    echo "🔑 Generating keypair..."
    solana-keygen new --no-passphrase --silent
fi

WALLET=$(solana address)
echo "👛 Wallet: $WALLET"

# Check balance and airdrop if needed
BALANCE=$(solana balance --lamports 2>/dev/null | awk '{print $1}')
REQUIRED=3000000000  # 3 SOL

if [ "$BALANCE" -lt "$REQUIRED" ] 2>/dev/null; then
    echo "💰 Balance low ($(echo "scale=4; $BALANCE / 1000000000" | bc) SOL). Requesting airdrop..."
    solana airdrop 2 --url devnet 2>/dev/null || echo "⚠️  Airdrop failed (rate limited). Fund manually: https://faucet.solana.com"
    sleep 2
    solana airdrop 2 --url devnet 2>/dev/null || true
    sleep 2
fi

echo "💰 Balance: $(solana balance)"
echo ""

# Build
echo "🔨 Building program..."
anchor build

# Get program ID from keypair
PROGRAM_KEYPAIR=$(find target/deploy -name "*.json" ! -name "*.idl" | head -1)
if [ -z "$PROGRAM_KEYPAIR" ]; then
    echo "❌ No program keypair found in target/deploy/"
    exit 1
fi

PROGRAM_ID=$(solana address -k "$PROGRAM_KEYPAIR")
echo "📋 Program ID: $PROGRAM_ID"
echo ""

# Update Anchor.toml with program ID
PROGRAM_NAME=$(basename "$PROGRAM_KEYPAIR" .json | sed 's/-/_/g')
if grep -q "\[programs.devnet\]" Anchor.toml; then
    sed -i "s|$PROGRAM_NAME = \"[^\"]*\"|$PROGRAM_NAME = \"$PROGRAM_ID\"|" Anchor.toml 2>/dev/null || \
    sed -i '' "s|$PROGRAM_NAME = \"[^\"]*\"|$PROGRAM_NAME = \"$PROGRAM_ID\"|" Anchor.toml 2>/dev/null || true
fi

# Update declare_id in lib.rs
LIB_RS=$(find programs -name "lib.rs" | head -1)
if [ -n "$LIB_RS" ]; then
    sed -i "s|declare_id!(\"[^\"]*\")|declare_id!(\"$PROGRAM_ID\")|" "$LIB_RS" 2>/dev/null || \
    sed -i '' "s|declare_id!(\"[^\"]*\")|declare_id!(\"$PROGRAM_ID\")|" "$LIB_RS" 2>/dev/null || true
    echo "✅ Updated $LIB_RS with program ID"
fi

# Rebuild with correct program ID
echo "🔨 Rebuilding with correct program ID..."
anchor build

# Deploy
echo "📡 Deploying to devnet..."
anchor deploy --provider.cluster devnet

echo ""
echo "✅ Deployment successful!"
echo ""
echo "📋 Program ID: $PROGRAM_ID"
echo "🔍 Explorer:   https://explorer.solana.com/address/$PROGRAM_ID?cluster=devnet"
echo ""

# Copy IDL to frontend if it exists
IDL_FILE=$(find target/idl -name "*.json" | head -1)
if [ -n "$IDL_FILE" ] && [ -d "app/src" ]; then
    mkdir -p app/src/idl
    cp "$IDL_FILE" app/src/idl/
    echo "📄 IDL copied to app/src/idl/"
fi

# Create/update .env for frontend
if [ -d "app" ]; then
    echo "VITE_PROGRAM_ID=$PROGRAM_ID" > app/.env
    echo "📄 Frontend .env updated with PROGRAM_ID"
fi

echo ""
echo "🏁 Next steps:"
echo "  1. Update your frontend to use program ID: $PROGRAM_ID"
echo "  2. Copy IDL from target/idl/ to your frontend"
echo "  3. Test on devnet: cd app && npm run dev"
echo "  4. Run verify-submission.sh before submitting"

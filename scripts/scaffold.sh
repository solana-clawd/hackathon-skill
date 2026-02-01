#!/usr/bin/env bash
set -euo pipefail

# Solana Hackathon Project Scaffolder
# Usage: bash scaffold.sh <project-name>

PROJECT_NAME="${1:-}"
if [ -z "$PROJECT_NAME" ]; then
    echo "Usage: bash scaffold.sh <project-name>"
    echo "Example: bash scaffold.sh my-defi-app"
    exit 1
fi

# Validate name (lowercase, hyphens, no spaces)
if [[ ! "$PROJECT_NAME" =~ ^[a-z][a-z0-9-]*$ ]]; then
    echo "Error: Project name must be lowercase alphanumeric with hyphens (e.g., my-app)"
    exit 1
fi

echo "🚀 Scaffolding Solana hackathon project: $PROJECT_NAME"
echo ""

# Check prerequisites
MISSING=""
command -v rustc >/dev/null 2>&1 || MISSING="$MISSING rust"
command -v solana >/dev/null 2>&1 || MISSING="$MISSING solana-cli"
command -v anchor >/dev/null 2>&1 || MISSING="$MISSING anchor"
command -v node >/dev/null 2>&1 || MISSING="$MISSING node"
command -v npm >/dev/null 2>&1 || MISSING="$MISSING npm"

if [ -n "$MISSING" ]; then
    echo "❌ Missing prerequisites:$MISSING"
    echo ""
    echo "Install them:"
    echo "  Rust:       curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
    echo "  Solana CLI: sh -c \"\$(curl -sSfL https://release.anza.xyz/stable/install)\""
    echo "  Anchor:     cargo install --git https://github.com/coral-xyz/anchor avm --force && avm install latest && avm use latest"
    echo "  Node.js:    https://nodejs.org/ (v18+)"
    exit 1
fi

echo "✅ All prerequisites found"
echo ""

# Create project directory
if [ -d "$PROJECT_NAME" ]; then
    echo "❌ Directory '$PROJECT_NAME' already exists"
    exit 1
fi

# Initialize Anchor project
echo "📦 Initializing Anchor project..."
anchor init "$PROJECT_NAME"
cd "$PROJECT_NAME"

# Configure for devnet
echo "⚙️  Configuring for devnet..."
sed -i 's/cluster = "Localnet"/cluster = "Devnet"/' Anchor.toml 2>/dev/null || \
sed -i '' 's/cluster = "Localnet"/cluster = "Devnet"/' Anchor.toml 2>/dev/null || true

# Generate keypair if needed
if [ ! -f ~/.config/solana/id.json ]; then
    echo "🔑 Generating Solana keypair..."
    solana-keygen new --no-passphrase --silent
fi

solana config set --url devnet --quiet 2>/dev/null || true

# Set up frontend
echo "🎨 Setting up React frontend..."
mkdir -p app/src

cat > app/package.json << 'PKGJSON'
{
  "name": "app",
  "private": true,
  "version": "0.0.1",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "@coral-xyz/anchor": "^0.30.1",
    "@solana/wallet-adapter-base": "^0.9.23",
    "@solana/wallet-adapter-react": "^0.15.35",
    "@solana/wallet-adapter-react-ui": "^0.9.35",
    "@solana/wallet-adapter-wallets": "^0.19.32",
    "@solana/web3.js": "^1.95.0",
    "react": "^18.3.0",
    "react-dom": "^18.3.0"
  },
  "devDependencies": {
    "@types/react": "^18.3.0",
    "@types/react-dom": "^18.3.0",
    "@vitejs/plugin-react": "^4.3.0",
    "autoprefixer": "^10.4.20",
    "postcss": "^8.4.40",
    "tailwindcss": "^3.4.7",
    "typescript": "^5.5.0",
    "vite": "^5.4.0"
  }
}
PKGJSON

cat > app/index.html << 'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Solana dApp</title>
</head>
<body class="bg-gray-900 text-white min-h-screen">
  <div id="root"></div>
  <script type="module" src="/src/main.tsx"></script>
</body>
</html>
HTML

cat > app/src/main.tsx << 'MAINTSX'
import React from 'react';
import ReactDOM from 'react-dom/client';
import { ConnectionProvider, WalletProvider } from '@solana/wallet-adapter-react';
import { WalletModalProvider } from '@solana/wallet-adapter-react-ui';
import { PhantomWalletAdapter, SolflareWalletAdapter } from '@solana/wallet-adapter-wallets';
import { clusterApiUrl } from '@solana/web3.js';
import App from './App';
import '@solana/wallet-adapter-react-ui/styles.css';
import './index.css';

const network = clusterApiUrl('devnet');
const wallets = [new PhantomWalletAdapter(), new SolflareWalletAdapter()];

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <ConnectionProvider endpoint={network}>
      <WalletProvider wallets={wallets} autoConnect>
        <WalletModalProvider>
          <App />
        </WalletModalProvider>
      </WalletProvider>
    </ConnectionProvider>
  </React.StrictMode>
);
MAINTSX

cat > app/src/App.tsx << 'APPTSX'
import { useConnection, useWallet } from '@solana/wallet-adapter-react';
import { WalletMultiButton } from '@solana/wallet-adapter-react-ui';
import { LAMPORTS_PER_SOL } from '@solana/web3.js';
import { useEffect, useState } from 'react';

export default function App() {
  const { connection } = useConnection();
  const { publicKey } = useWallet();
  const [balance, setBalance] = useState<number | null>(null);

  useEffect(() => {
    if (!publicKey) { setBalance(null); return; }
    connection.getBalance(publicKey).then(b => setBalance(b / LAMPORTS_PER_SOL));
  }, [publicKey, connection]);

  return (
    <div className="min-h-screen flex flex-col items-center justify-center p-8">
      <h1 className="text-4xl font-bold mb-8">🏗️ Solana Hackathon Project</h1>
      <WalletMultiButton />
      {publicKey && (
        <div className="mt-8 text-center">
          <p className="text-gray-400">Connected: {publicKey.toBase58().slice(0, 8)}...</p>
          <p className="text-2xl mt-2">{balance !== null ? `${balance.toFixed(4)} SOL` : 'Loading...'}</p>
        </div>
      )}
      {!publicKey && (
        <p className="mt-8 text-gray-400">Connect your wallet to get started</p>
      )}
    </div>
  );
}
APPTSX

cat > app/src/index.css << 'CSS'
@tailwind base;
@tailwind components;
@tailwind utilities;
CSS

cat > app/tsconfig.json << 'TSCONFIG'
{
  "compilerOptions": {
    "target": "ES2020",
    "useDefineForClassFields": true,
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "module": "ESNext",
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "jsx": "react-jsx",
    "strict": true,
    "noUnusedLocals": false,
    "noUnusedParameters": false,
    "noFallthroughCasesInSwitch": true
  },
  "include": ["src"]
}
TSCONFIG

cat > app/vite.config.ts << 'VITECONF'
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  define: {
    'process.env': {},
    global: 'globalThis',
  },
  resolve: {
    alias: {
      buffer: 'buffer',
    },
  },
});
VITECONF

cat > app/tailwind.config.js << 'TAILWIND'
/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: { extend: {} },
  plugins: [],
};
TAILWIND

cat > app/postcss.config.js << 'POSTCSS'
export default {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
};
POSTCSS

# Create README
cat > README.md << 'README'
# Project Name

> One-line description of your project.

## Problem

What problem does this solve? Why does it matter?

## Solution

How does your project solve it? Why blockchain? Why Solana?

## Architecture

- **On-chain:** Anchor program handling [describe instructions]
- **Frontend:** React + Vite + wallet-adapter
- **Integrations:** [Jupiter, Pyth, etc.]

## Demo

- **Live Demo:** [URL]
- **Demo Video:** [YouTube/Loom link]

## Getting Started

### Prerequisites
- Rust, Solana CLI, Anchor, Node.js 18+

### Install & Run
```bash
# Build program
anchor build

# Run tests
anchor test

# Start frontend
cd app && npm install && npm run dev
```

### Deploy to Devnet
```bash
solana config set --url devnet
anchor deploy
```

## Program ID

Devnet: `[YOUR_PROGRAM_ID]`

## Tech Stack

- Anchor v0.30.x
- React 18 + Vite + TypeScript
- @solana/wallet-adapter
- Tailwind CSS

## Team

- **Name** — Role — [GitHub](link)

## License

MIT
README

# Create LICENSE
cat > LICENSE << 'LICENSE'
MIT License

Copyright (c) 2024

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
LICENSE

# Update .gitignore
cat > .gitignore << 'GITIGNORE'
node_modules/
target/
.anchor/
dist/
.DS_Store
*.log
.env
.env.local
test-ledger/
GITIGNORE

# Initialize git
git init -q
git add -A
git commit -q -m "Initial scaffold: Anchor + React frontend"

echo ""
echo "✅ Project scaffolded successfully!"
echo ""
echo "📁 $PROJECT_NAME/"
echo "├── programs/       # Anchor program (edit programs/$PROJECT_NAME/src/lib.rs)"
echo "├── app/            # React frontend"
echo "├── tests/          # Anchor tests"
echo "├── README.md       # Fill this out!"
echo "└── Anchor.toml     # Configured for devnet"
echo ""
echo "🏁 Next steps:"
echo "  cd $PROJECT_NAME"
echo "  1. Edit programs/$PROJECT_NAME/src/lib.rs — write your program"
echo "  2. anchor build && anchor test — build and test"
echo "  3. cd app && npm install && npm run dev — start frontend"
echo "  4. bash ../scripts/deploy-devnet.sh — deploy to devnet"
echo "  5. bash ../scripts/verify-submission.sh — check submission readiness"

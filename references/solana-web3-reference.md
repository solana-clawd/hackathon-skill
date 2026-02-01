# Solana Web3.js + Frontend Reference

Patterns for building React frontends that interact with Solana programs.

---

## Wallet Adapter Setup

### Install Dependencies

```bash
npm install @solana/web3.js @solana/wallet-adapter-base \
  @solana/wallet-adapter-react @solana/wallet-adapter-react-ui \
  @solana/wallet-adapter-wallets @solana/spl-token \
  @coral-xyz/anchor
```

### Provider Wrapper (main.tsx)

```tsx
import { ConnectionProvider, WalletProvider } from '@solana/wallet-adapter-react';
import { WalletModalProvider } from '@solana/wallet-adapter-react-ui';
import { PhantomWalletAdapter, SolflareWalletAdapter } from '@solana/wallet-adapter-wallets';
import { clusterApiUrl } from '@solana/web3.js';
import '@solana/wallet-adapter-react-ui/styles.css';

const network = clusterApiUrl('devnet');
const wallets = [new PhantomWalletAdapter(), new SolflareWalletAdapter()];

function Root() {
  return (
    <ConnectionProvider endpoint={network}>
      <WalletProvider wallets={wallets} autoConnect>
        <WalletModalProvider>
          <App />
        </WalletModalProvider>
      </WalletProvider>
    </ConnectionProvider>
  );
}
```

### Connect Button

```tsx
import { WalletMultiButton } from '@solana/wallet-adapter-react-ui';

function Navbar() {
  return (
    <nav>
      <h1>My dApp</h1>
      <WalletMultiButton />
    </nav>
  );
}
```

---

## @solana/web3.js Basics

### Connection

```typescript
import { Connection, clusterApiUrl, PublicKey } from '@solana/web3.js';

// Devnet
const connection = new Connection(clusterApiUrl('devnet'), 'confirmed');

// Custom RPC (Helius, QuickNode, etc.)
const connection = new Connection('https://rpc.helius.xyz/?api-key=YOUR_KEY', 'confirmed');

// Check balance
const balance = await connection.getBalance(publicKey);
console.log(`Balance: ${balance / 1e9} SOL`);
```

### PublicKey

```typescript
import { PublicKey } from '@solana/web3.js';

const pubkey = new PublicKey('11111111111111111111111111111111');

// From string
const addr = new PublicKey(walletAddress);

// Compare
pubkey.equals(otherPubkey);

// To string
pubkey.toBase58();
```

### Transactions

```typescript
import { Transaction, SystemProgram, sendAndConfirmTransaction } from '@solana/web3.js';

// Build transaction
const tx = new Transaction().add(
  SystemProgram.transfer({
    fromPubkey: sender.publicKey,
    toPubkey: recipient,
    lamports: 0.1 * 1e9, // 0.1 SOL
  })
);

// Send (with wallet adapter)
const signature = await sendTransaction(tx, connection);
await connection.confirmTransaction(signature, 'confirmed');
```

---

## PDAs from Client Side

```typescript
import { PublicKey } from '@solana/web3.js';

const PROGRAM_ID = new PublicKey('YOUR_PROGRAM_ID');

// Derive PDA
const [statePda, bump] = PublicKey.findProgramAddressSync(
  [Buffer.from('state'), wallet.publicKey.toBuffer()],
  PROGRAM_ID
);

// Global config PDA
const [configPda] = PublicKey.findProgramAddressSync(
  [Buffer.from('config')],
  PROGRAM_ID
);

// With multiple seeds
const [stakePda] = PublicKey.findProgramAddressSync(
  [
    Buffer.from('stake'),
    wallet.publicKey.toBuffer(),
    poolPubkey.toBuffer(),
  ],
  PROGRAM_ID
);
```

---

## Anchor Client

### Setup

```typescript
import { Program, AnchorProvider, Idl, setProvider } from '@coral-xyz/anchor';
import { useAnchorWallet, useConnection } from '@solana/wallet-adapter-react';
import idl from './idl/app.json';

function useProgram() {
  const { connection } = useConnection();
  const wallet = useAnchorWallet();

  if (!wallet) return null;

  const provider = new AnchorProvider(connection, wallet, {
    commitment: 'confirmed',
  });

  return new Program(idl as Idl, provider);
}
```

### Call Instructions

```typescript
// Send transaction
const tx = await program.methods
  .initialize(new BN(42))
  .accounts({
    state: statePda,
    user: wallet.publicKey,
    systemProgram: SystemProgram.programId,
  })
  .rpc();

console.log('Transaction signature:', tx);

// Get return value without sending (simulate)
const result = await program.methods
  .calculate(new BN(10))
  .accounts({ state: statePda })
  .simulate();
```

### Read Account Data

```typescript
// Fetch single account
const state = await program.account.appState.fetch(statePda);
console.log('Data:', state.data.toNumber());
console.log('Authority:', state.authority.toBase58());

// Fetch all accounts of a type
const allStates = await program.account.appState.all();

// Fetch with filter
const userStates = await program.account.appState.all([
  {
    memcmp: {
      offset: 8, // Skip discriminator
      bytes: wallet.publicKey.toBase58(),
    },
  },
]);

// Subscribe to account changes
const listenerId = program.account.appState.subscribe(statePda, 'confirmed');
program.account.appState.addEventListener('change', (account) => {
  console.log('Account changed:', account);
});
```

### Listen for Events

```typescript
const listener = program.addEventListener('InitEvent', (event, slot) => {
  console.log('Event:', event);
  console.log('Slot:', slot);
});

// Remove listener when done
program.removeEventListener(listener);
```

---

## SPL Token Operations from JS

```typescript
import {
  getAssociatedTokenAddress,
  createAssociatedTokenAccountInstruction,
  createTransferInstruction,
  TOKEN_PROGRAM_ID,
  ASSOCIATED_TOKEN_PROGRAM_ID,
  getAccount,
} from '@solana/spl-token';

// Get ATA address
const ata = await getAssociatedTokenAddress(
  mintPubkey,
  wallet.publicKey
);

// Create ATA if needed
const ataInfo = await connection.getAccountInfo(ata);
if (!ataInfo) {
  const createAtaIx = createAssociatedTokenAccountInstruction(
    wallet.publicKey,  // payer
    ata,               // ata address
    wallet.publicKey,  // owner
    mintPubkey         // mint
  );
  // Add to transaction...
}

// Transfer tokens
const transferIx = createTransferInstruction(
  fromAta,           // source
  toAta,             // destination
  wallet.publicKey,  // owner
  1000000            // amount (raw, not decimals)
);

// Get token balance
const tokenAccount = await getAccount(connection, ata);
console.log('Balance:', tokenAccount.amount.toString());
```

---

## Common React Patterns

### Transaction Status Hook

```typescript
import { useState, useCallback } from 'react';
import { useConnection, useWallet } from '@solana/wallet-adapter-react';

type TxStatus = 'idle' | 'signing' | 'confirming' | 'confirmed' | 'error';

function useTransaction() {
  const { connection } = useConnection();
  const { sendTransaction } = useWallet();
  const [status, setStatus] = useState<TxStatus>('idle');
  const [error, setError] = useState<string | null>(null);
  const [signature, setSignature] = useState<string | null>(null);

  const send = useCallback(async (tx: Transaction) => {
    try {
      setStatus('signing');
      setError(null);
      const sig = await sendTransaction(tx, connection);
      setSignature(sig);
      setStatus('confirming');
      await connection.confirmTransaction(sig, 'confirmed');
      setStatus('confirmed');
      return sig;
    } catch (e: any) {
      setStatus('error');
      setError(e.message);
      throw e;
    }
  }, [connection, sendTransaction]);

  return { send, status, error, signature };
}
```

### Account Data Hook

```typescript
import { useEffect, useState } from 'react';

function useAccountData(program: Program | null, pda: PublicKey | null) {
  const [data, setData] = useState<any>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!program || !pda) return;

    async function fetch() {
      try {
        const account = await program!.account.appState.fetch(pda!);
        setData(account);
      } catch {
        setData(null);
      } finally {
        setLoading(false);
      }
    }

    fetch();

    // Subscribe to changes
    const id = program.provider.connection.onAccountChange(pda, () => fetch());
    return () => { program.provider.connection.removeAccountChangeListener(id); };
  }, [program, pda?.toBase58()]);

  return { data, loading };
}
```

### Balance Display

```tsx
function SolBalance({ pubkey }: { pubkey: PublicKey }) {
  const { connection } = useConnection();
  const [balance, setBalance] = useState<number | null>(null);

  useEffect(() => {
    connection.getBalance(pubkey).then(b => setBalance(b / 1e9));
  }, [pubkey, connection]);

  if (balance === null) return <span>Loading...</span>;
  return <span>{balance.toFixed(4)} SOL</span>;
}
```

---

## Sending Transactions Best Practices

1. **Set compute budget** for complex transactions:
```typescript
import { ComputeBudgetProgram } from '@solana/web3.js';

tx.add(ComputeBudgetProgram.setComputeUnitLimit({ units: 400_000 }));
tx.add(ComputeBudgetProgram.setComputeUnitPrice({ microLamports: 1000 }));
```

2. **Use versioned transactions** for address lookup tables:
```typescript
import { TransactionMessage, VersionedTransaction } from '@solana/web3.js';

const messageV0 = new TransactionMessage({
  payerKey: wallet.publicKey,
  recentBlockhash: blockhash,
  instructions,
}).compileToV0Message(lookupTableAccounts);

const tx = new VersionedTransaction(messageV0);
```

3. **Handle errors gracefully:**
```typescript
try {
  await sendTransaction(tx, connection);
} catch (e: any) {
  if (e.message.includes('User rejected')) {
    // User cancelled in wallet
  } else if (e.message.includes('0x1')) {
    // Insufficient funds
  } else {
    // Other error
    console.error('Transaction failed:', e.logs || e.message);
  }
}
```

4. **Preflight checks:**
```typescript
const sig = await sendTransaction(tx, connection, {
  skipPreflight: false,  // Default: run simulation first
  preflightCommitment: 'confirmed',
});
```

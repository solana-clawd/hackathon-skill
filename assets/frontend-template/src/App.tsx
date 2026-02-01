import { useConnection, useWallet } from '@solana/wallet-adapter-react';
import { WalletMultiButton } from '@solana/wallet-adapter-react-ui';
import { LAMPORTS_PER_SOL, PublicKey } from '@solana/web3.js';
import { Program, AnchorProvider, Idl, BN } from '@coral-xyz/anchor';
import { useCallback, useEffect, useMemo, useState } from 'react';

// Import your program IDL after building
// import idl from './idl/app.json';

const PROGRAM_ID = new PublicKey(
  import.meta.env.VITE_PROGRAM_ID || '11111111111111111111111111111111'
);

export default function App() {
  const { connection } = useConnection();
  const wallet = useWallet();
  const { publicKey } = wallet;
  const [balance, setBalance] = useState<number | null>(null);
  const [txStatus, setTxStatus] = useState<string>('');

  // Fetch balance
  useEffect(() => {
    if (!publicKey) {
      setBalance(null);
      return;
    }
    connection.getBalance(publicKey).then((b) => setBalance(b / LAMPORTS_PER_SOL));
  }, [publicKey, connection]);

  // Derive PDA
  const statePda = useMemo(() => {
    if (!publicKey) return null;
    const [pda] = PublicKey.findProgramAddressSync(
      [Buffer.from('state'), publicKey.toBuffer()],
      PROGRAM_ID
    );
    return pda;
  }, [publicKey]);

  // Example: call initialize instruction
  const handleInitialize = useCallback(async () => {
    if (!publicKey || !wallet.signTransaction) return;

    try {
      setTxStatus('Sending transaction...');
      // Uncomment when you have your IDL:
      // const provider = new AnchorProvider(connection, wallet as any, { commitment: 'confirmed' });
      // const program = new Program(idl as Idl, provider);
      // const tx = await program.methods
      //   .initialize(new BN(42))
      //   .accounts({
      //     state: statePda,
      //     user: publicKey,
      //     systemProgram: SystemProgram.programId,
      //   })
      //   .rpc();
      // setTxStatus(`Success! Tx: ${tx.slice(0, 16)}...`);

      setTxStatus('Connect your program IDL to enable transactions');
    } catch (err: any) {
      setTxStatus(`Error: ${err.message}`);
    }
  }, [publicKey, wallet, connection, statePda]);

  return (
    <div className="min-h-screen flex flex-col items-center justify-center p-8">
      {/* Header */}
      <nav className="fixed top-0 w-full flex justify-between items-center p-4 bg-gray-800/80 backdrop-blur">
        <h1 className="text-xl font-bold">🏗️ My dApp</h1>
        <WalletMultiButton />
      </nav>

      {/* Main Content */}
      <main className="mt-20 text-center max-w-lg">
        <h2 className="text-4xl font-bold mb-4">Solana Hackathon Project</h2>
        <p className="text-gray-400 mb-8">
          Connect your wallet and interact with the program.
        </p>

        {publicKey ? (
          <div className="space-y-6">
            {/* Wallet Info */}
            <div className="bg-gray-800 rounded-lg p-6">
              <p className="text-gray-400 text-sm">Connected</p>
              <p className="font-mono text-sm">{publicKey.toBase58()}</p>
              <p className="text-2xl mt-2 font-bold">
                {balance !== null ? `${balance.toFixed(4)} SOL` : 'Loading...'}
              </p>
            </div>

            {/* PDA Info */}
            {statePda && (
              <div className="bg-gray-800 rounded-lg p-6">
                <p className="text-gray-400 text-sm">State PDA</p>
                <p className="font-mono text-xs break-all">{statePda.toBase58()}</p>
              </div>
            )}

            {/* Action Button */}
            <button
              onClick={handleInitialize}
              className="w-full bg-purple-600 hover:bg-purple-700 text-white font-bold py-3 px-6 rounded-lg transition"
            >
              Initialize State
            </button>

            {/* Status */}
            {txStatus && (
              <p className="text-sm text-gray-400">{txStatus}</p>
            )}
          </div>
        ) : (
          <p className="text-gray-500">Connect your wallet to get started</p>
        )}
      </main>
    </div>
  );
}

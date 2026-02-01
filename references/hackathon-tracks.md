# Hackathon Tracks Guide

Deep analysis of common Solana hackathon tracks on Colosseum. Pick the right track, avoid common pitfalls, and build something judges actually want to see.

---

## DeFi

### What It Covers
Decentralized finance: trading, lending, borrowing, derivatives, yield, structured products, payments, stablecoins, insurance, prediction markets.

### What Judges Look For
- Novel mechanism design (not just a Uniswap clone)
- Sustainable economics (where does yield come from?)
- Composability with existing Solana DeFi protocols
- Risk management and edge case handling
- Clear explanation of the financial model

### Project Ideas

1. **Intent-Based Trading Engine** — Users express trade intents ("buy SOL if price drops to $X"), solvers compete to fill them. Composable with Jupiter.
2. **Concentrated Liquidity Manager** — Auto-rebalances LP positions on Orca/Raydium based on volatility. Backtest results in the demo.
3. **On-Chain Options Protocol** — European-style options with automated settlement. Use Pyth oracles for pricing.
4. **Yield Aggregator with Risk Scores** — Aggregates yield across protocols with transparent risk ratings per vault.
5. **Streaming Payments Protocol** — Real-time payment streams for salaries, subscriptions. Uses token extensions for transfer hooks.
6. **Cross-Collateral Lending** — Borrow against a basket of assets with dynamic LTV ratios based on correlation.
7. **Prediction Market with AMM** — Binary outcome markets with automated market making. Use real-world events via oracles.

### Past Winner Patterns
- MarginFi (lending) — Clean UX, clear risk parameters, worked on day one
- Drift Protocol (perps) — Novel vAMM design, strong technical documentation
- Phoenix (order book) — Infrastructure play with clear developer benefits

### Pitfalls to Avoid
- Don't fork Uniswap and call it new
- "Yield" with no clear source = Ponzi flag
- Ignoring slippage/MEV in your design
- No risk documentation
- Over-complex tokenomics that confuse judges

---

## DePIN

### What It Covers
Decentralized Physical Infrastructure Networks: IoT, sensors, compute, storage, wireless, energy, mapping, transportation connected to Solana.

### What Judges Look For
- Real hardware/sensor integration (even a prototype)
- Clear token incentive design for network participants
- Practical utility beyond "it's on blockchain"
- Scalability story for growing the network
- Data quality and verification mechanisms

### Project Ideas

1. **Distributed Air Quality Network** — ESP32 sensors report air quality to Solana via compressed state. Token rewards for uptime.
2. **Proof-of-Coverage for WiFi** — Verify WiFi hotspot coverage using challenge/response. Think Helium but for WiFi offload.
3. **Ride-Share Coordination Layer** — Decentralized ride matching with driver reputation on-chain. No central company taking 30%.
4. **Solar Panel Energy Trading** — Households trade excess solar energy via tokenized energy credits on Solana.
5. **Package Delivery Verification** — IoT-based proof of delivery with photo hashes on-chain. Dispute resolution via governance.
6. **Parking Space Marketplace** — Real-time parking availability from sensors, pay-per-minute via Solana Pay.

### Past Winner Patterns
- Helium (wireless) — Clear incentive loop, real hardware, massive network
- Hivemapper (mapping) — Dashcam data → map tiles, real utility
- Render Network (GPU) — Practical compute marketplace

### Pitfalls to Avoid
- No hardware component at all (pure concept)
- Token incentives that don't make economic sense
- Ignoring the oracle problem (who verifies real-world data?)
- Building something that works better as a database

---

## Consumer

### What It Covers
Apps for regular people: social, messaging, payments, loyalty, identity, content, marketplaces, tickets, subscriptions.

### What Judges Look For
- UX that doesn't feel like crypto (abstract the blockchain)
- Clear reason this needs to be on-chain
- Viral/growth mechanism
- Mobile-friendly or mobile-first
- Solana Pay / Blinks integration where relevant

### Project Ideas

1. **Token-Gated Content Platform** — Creators mint access tokens. Holders get exclusive content. Transfer = resell access.
2. **On-Chain Reputation System** — Portable reputation across dApps. SBTs for verified actions (attendance, contribution, skill).
3. **Peer-to-Peer Payments with Blinks** — Send SOL/USDC via shareable links. Recipient doesn't need a wallet to claim.
4. **Loyalty Points Protocol** — Businesses issue on-chain loyalty tokens. Interoperable across stores. Compressed NFTs for receipts.
5. **Event Ticketing with Anti-Scalping** — NFT tickets with transfer restrictions via token extensions. Refund mechanics built-in.
6. **Social Tipping Layer** — Tip content creators across platforms. Telegram bot + browser extension + Blinks.

### Past Winner Patterns
- Dialect (messaging) — Great UX, smart wallet integration
- Tensor (NFT marketplace) — Consumer-grade speed on Solana
- Tiplink — Brilliant simplicity: links that hold crypto

### Pitfalls to Avoid
- Terrible UX ("just connect your wallet and sign 3 transactions")
- No clear reason to be on-chain
- "Decentralized Twitter" without a differentiation
- Ignoring mobile users

---

## Infrastructure

### What It Covers
Developer tools, SDKs, protocols, indexers, oracles, RPCs, testing frameworks, debugging tools, documentation, analytics.

### What Judges Look For
- Solves a real developer pain point
- Documentation quality and developer experience
- Working SDK/API (not just a proposal)
- Performance benchmarks
- Comparison to existing solutions

### Project Ideas

1. **Transaction Simulation Playground** — Web-based tool to simulate Anchor programs with state visualization. Think Remix for Solana.
2. **Cross-Program Testing Framework** — Test CPI interactions between multiple programs without deploying. Mock framework.
3. **Compressed NFT Indexer** — Fast indexer for cNFTs with GraphQL API. Merkle proof generation included.
4. **Program Upgrade Monitor** — Track program upgrades across Solana. Alert system for programs you depend on. Security focused.
5. **Gas Estimation SDK** — Accurate compute unit estimation for complex transactions. Auto-sets compute budget.
6. **Anchor Type Generator** — Generate TypeScript types from any deployed program's IDL. Auto-fetch and cache.
7. **Solana Load Testing Tool** — Stress test your program with realistic traffic patterns. Measure TPS, error rates, latency.

### Past Winner Patterns
- Helius (RPC/indexing) — Solved real pain point, great DX
- Clockwork (automation) — Novel on-chain automation primitive
- Squads (multisig) — Essential infrastructure, clean SDK

### Pitfalls to Avoid
- Building something that already exists and works well
- No documentation (ironic for a dev tool)
- Demo that doesn't actually work
- Solving a problem nobody has

---

## Gaming

### What It Covers
On-chain games, gaming infrastructure, asset marketplaces, tournaments, game engines, virtual worlds.

### What Judges Look For
- Actually fun to play (not just "NFTs in a game")
- Smart use of on-chain assets (composability, true ownership)
- Sustainable game economy
- Performance (games need speed — Solana advantage)
- Polish and game feel

### Project Ideas

1. **Fully On-Chain Strategy Game** — Turn-based strategy with all state on-chain. Think on-chain chess with wagering.
2. **Gaming Asset Lending Protocol** — Lend your game NFTs to other players. Revenue share on earnings.
3. **Tournament Bracket System** — Decentralized tournament management with prize pool escrow. Works for any game.
4. **Generative Dungeon Crawler** — Procedurally generated dungeons with on-chain randomness. Loot is composable NFTs.
5. **Speed-Run Verification** — On-chain proof of game achievements. Verifiable speed-run records with replay data hashes.
6. **Cross-Game Achievement System** — Portable achievements across Solana games. Compressed NFTs for badges.

### Past Winner Patterns
- Star Atlas (space MMO) — Ambitious scope, strong art, clear vision
- Aurory (RPG) — Fun gameplay first, blockchain second
- SolCraft — Simple, fun, worked on day one

### Pitfalls to Avoid
- Game isn't fun without the crypto
- Economy that inflates to worthlessness in days
- "Play to earn" with no sustainable value
- Over-scoped (better to have 1 polished mechanic than 10 broken ones)

---

## DAOs

### What It Covers
Governance tools, treasury management, coordination mechanisms, multi-sig improvements, voting systems, contributor management.

### What Judges Look For
- Novel governance mechanism (not just token-weighted voting)
- Practical treasury management features
- Real organizations would use this
- Integration with existing DAO tooling (Realms, Squads)
- Sybil resistance considerations

### Project Ideas

1. **Quadratic Voting Implementation** — QV for Solana DAOs. Sybil resistance via identity verification or staking.
2. **Streaming Treasury Payments** — Continuous payment streams from DAO treasury. Auto-vest contributor tokens.
3. **Reputation-Weighted Governance** — Voting power based on contribution history, not just token holdings.
4. **DAO Analytics Dashboard** — Treasury health, voter participation, proposal history. Works with Realms.
5. **Conviction Voting** — Time-weighted voting where conviction accumulates. Good for continuous funding decisions.
6. **Rage Quit Mechanism** — Members can exit with proportional treasury share if they disagree with a vote. Moloch-style.

### Past Winner Patterns
- Realms (governance) — Standard governance framework, wide adoption
- Squads (multisig) — Essential primitive, clean UX
- MonkeDAO tools — Practical tools for real DAO operations

### Pitfalls to Avoid
- Token-weighted voting without acknowledging whale dominance
- No real DAO would actually use this
- Governance theater (voting on meaningless things)
- Ignoring UX for governance participants

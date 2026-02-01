# Winning Patterns

Analysis of what makes Solana hackathon projects win. Based on patterns from Colosseum hackathons, Solana Breakpoint, and Grizzlython.

---

## The Core Principle

**Winners solve real problems with working demos.**

Not theoretical problems. Not "what if" problems. Real problems that real people have today, with a demo that works right now.

---

## Pattern 1: Problem-First, Not Tech-First

### What Winners Do
- Start with a user problem, then figure out which Solana primitives solve it
- Can explain the problem in one sentence without mentioning blockchain
- Have talked to potential users (or are users themselves)

### What Losers Do
- Start with "I want to use token extensions" and look for a problem
- Can only explain the project using crypto jargon
- Built for other developers, not end users (unless in Infrastructure track)

### Litmus Test
Ask: "Would anyone pay for this if it wasn't on blockchain?" If no, rethink.

---

## Pattern 2: Working Demo > Perfect Code

### What Winners Do
- Ship a working product on devnet that judges can interact with
- Prioritize the happy path over edge cases
- Have one complete user flow that works end-to-end
- Deploy frontend to a public URL (Vercel, Netlify)

### What Losers Do
- Submit beautiful code that doesn't run
- Have 20 features, none of which work completely
- "It works on localhost" but nothing deployed
- Spend all time on architecture, no time on UX

### Priority Order
1. One feature that works completely
2. Good UX for that feature
3. Tests for that feature
4. Documentation
5. Additional features (if time permits)

---

## Pattern 3: 30-Second Value Proposition

### What Winners Do
- Judges understand the value within 30 seconds of the demo video
- The first screen of the app communicates what it does
- The README first paragraph is crystal clear

### What Losers Do
- Take 2 minutes of explanation before you understand what it does
- README starts with technical architecture
- Demo video starts with "So basically what we're trying to do is..."

### Template
"[Project] lets [who] do [what] on Solana, which is better than [alternative] because [why]."

Examples:
- "StreamPay lets DAOs pay contributors in real-time token streams, replacing monthly manual transfers with automatic continuous payments."
- "TrustScore gives DeFi users portable credit scores based on on-chain history, so lending protocols can offer better rates to reliable borrowers."

---

## Pattern 4: Leverage Solana's Strengths

### What Winners Do
- Build things that are only possible (or dramatically better) on Solana
- Use Solana-specific features: speed, low fees, token extensions, compressed NFTs, Blinks
- Compose with existing ecosystem (Jupiter, Marinade, Tensor, Helius, etc.)

### Solana Advantages to Exploit
- **400ms block times** → Real-time applications, gaming, trading
- **$0.00025 transactions** → Micropayments, frequent updates, spam-tolerant systems
- **Token Extensions** → Transfer hooks, confidential transfers, permanent delegates, interest-bearing tokens
- **Compressed NFTs** → Millions of NFTs for pennies (loyalty, tickets, badges, achievements)
- **Blinks/Actions** → Shareable links that trigger transactions. Social integration.
- **Composability** → CPI into Jupiter for swaps, Marinade for staking, etc.

### What Losers Do
- Build something that works identically on Ethereum, BSC, or a database
- Don't use any Solana-specific features
- Ignore the existing ecosystem and build everything from scratch

---

## Pattern 5: UI/UX Matters More Than You Think

### What Winners Do
- Clean, modern UI (Tailwind CSS + good design sense)
- Wallet connection is seamless
- Transaction states are clear (loading, confirming, confirmed, error)
- Error messages are human-readable
- Mobile-responsive

### What Losers Do
- Unstyled HTML or default Bootstrap
- Confusing wallet connection flow
- No loading states (user clicks button, nothing happens for 5 seconds)
- Raw error codes shown to users
- Only works on desktop at 1920x1080

### Quick Wins
- Use Tailwind CSS for styling
- Use `@solana/wallet-adapter-react-ui` for wallet buttons
- Add toast notifications for transaction status
- Show Solscan/Explorer links for completed transactions
- Handle all error states with user-friendly messages

---

## Pattern 6: Novel Use of Solana Primitives

Projects that creatively use Solana-specific primitives score bonus points.

### High-Impact Primitives

**Token Extensions (Token-2022)**
- Transfer hooks: Custom logic on every transfer (royalties, compliance, fees)
- Confidential transfers: Privacy-preserving token transfers
- Interest-bearing tokens: Tokens that auto-accrue interest
- Permanent delegate: Authority that can always transfer/burn (regulated assets)
- Non-transferable tokens: Soulbound tokens natively

**Compressed NFTs (cNFTs)**
- Mint millions of NFTs for cents
- Great for: loyalty points, event tickets, achievements, receipts, identity
- Use Bubblegum program + Merkle trees

**Blinks (Blockchain Links) / Actions**
- URLs that preview and execute transactions
- Shareable on social media, messaging
- Great for: payments, tipping, minting, voting, donations

**Lookup Tables**
- Fit more accounts per transaction
- Essential for complex DeFi operations

---

## Pattern 7: Ecosystem Integration

### What Winners Do
- Integrate with 2-3 existing Solana protocols
- Show composability is a feature, not an afterthought
- Use real price feeds, real liquidity, real data

### Popular Integrations

| Protocol | Use Case |
|----------|----------|
| **Jupiter** | Token swaps, price routing |
| **Marinade** | Liquid staking (mSOL) |
| **Pyth** | Price oracles |
| **Switchboard** | Custom oracles, VRF |
| **Helius** | RPC, webhooks, NFT APIs |
| **Metaplex** | NFTs, metadata, Bubblegum |
| **Tensor** | NFT trading, collections |
| **Dialect** | Messaging, notifications |
| **Squads** | Multisig operations |
| **Realms** | DAO governance |
| **Jito** | MEV, tips, bundles |

---

## Pattern 8: Common Mistakes to Avoid

### Technical
- **No error handling** — Programs that panic on invalid input
- **No tests** — "It works in the demo" isn't enough
- **Hardcoded keys** — Program IDs, RPC URLs, admin keys in source
- **No compute budget** — Transactions fail because of default CU limits
- **Ignoring rent** — Accounts created without enough lamports
- **PDA collisions** — Seeds that aren't unique enough

### Submission
- **Late submission** — Even 1 minute late = disqualified
- **Broken demo link** — Test your demo URL the morning of submission
- **Copy-paste README** — Judges can tell when you templated and didn't customize
- **No video** — Many judges decide based on video alone
- **Wrong track** — Submitting DeFi project to Infrastructure track

### Strategy
- **Over-scoping** — Building 10 features instead of 1 great one
- **Under-demo-ing** — Great code but terrible presentation
- **Solo-everything** — Not asking for help when stuck
- **Last-minute deployment** — Deploy to devnet early, iterate there
- **Ignoring feedback** — If weekly update reviewers suggest changes, listen

---

## The Winning Formula

```
Real Problem + Working Demo + Clear Value Prop + Solana-Native Features + Good UX = Winner
```

Nail all five and you're in the top 10%. Most projects fail on at least two.

### Time Allocation (3-week hackathon)

| Activity | Time |
|----------|------|
| Problem validation + research | 10% |
| Smart contract development | 30% |
| Frontend + UX | 25% |
| Testing + debugging | 15% |
| Documentation + README | 10% |
| Demo video + submission | 10% |

Most people spend 60% on smart contract and 5% on everything else. Don't be most people.

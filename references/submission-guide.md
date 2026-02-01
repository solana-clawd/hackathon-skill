# Colosseum Submission Guide

Everything you need to submit a winning hackathon project on Colosseum.

---

## Required Submission Fields

Every Colosseum submission requires:

1. **Project Name** — Short, memorable, relevant
2. **Track** — DeFi, DePIN, Consumer, Infrastructure, Gaming, DAOs
3. **Short Description** — 1-2 sentences. This is your elevator pitch. Make it count.
4. **Long Description** — Full project explanation: problem, solution, how it works, why Solana
5. **GitHub Repository URL** — Public repo with clean code
6. **Demo URL** — Live deployment or demo video link
7. **Demo Video** — 2-3 minute video showing the project working
8. **Team Members** — Names, roles, GitHub/Twitter handles
9. **Tech Stack** — What you used (Anchor, React, etc.)

---

## GitHub Repo Requirements

Your repo is the first thing judges look at. Make it professional.

### README.md Structure

```markdown
# Project Name

One-line description.

## Problem

What problem does this solve? Why does it matter? (2-3 sentences)

## Solution

How does your project solve it? Why blockchain? Why Solana? (2-3 sentences)

## Architecture

[Diagram or description of system architecture]
- On-chain: Anchor program handling X, Y, Z
- Off-chain: React frontend, indexer, etc.
- External integrations: Pyth, Jupiter, etc.

## Demo

- **Live Demo:** [URL]
- **Demo Video:** [YouTube/Loom link]

## Getting Started

### Prerequisites
- Rust, Solana CLI, Anchor, Node.js

### Installation
```bash
git clone https://github.com/you/project
cd project
anchor build
cd app && npm install
```

### Run Locally
```bash
anchor test
cd app && npm run dev
```

### Deploy to Devnet
```bash
solana config set --url devnet
anchor deploy
```

## Program ID

Devnet: `YOUR_PROGRAM_ID`

## Tech Stack

- Anchor v0.30.x
- React + Vite + TypeScript
- @solana/wallet-adapter
- Tailwind CSS

## Team

- **Name** — Role — [GitHub](link) / [Twitter](link)

## License

MIT
```

### Repo Hygiene

- Clean `.gitignore` (no `node_modules/`, `target/`, `.anchor/`, `dist/`)
- No secrets or private keys committed
- Meaningful commit history (not just one massive commit)
- Tests that actually pass
- Clear folder structure

---

## Demo Video Tips

The demo video is often the deciding factor. Judges watch hundreds of videos.

### Format
- **Length:** 2-3 minutes (hard limit on most hackathons)
- **Resolution:** 1080p minimum
- **Audio:** Clear narration, no background music
- **Tools:** Loom, OBS, or screen recording + webcam

### Structure (2:30 target)

**0:00-0:30 — The Problem (30 seconds)**
- What problem exists today?
- Who has this problem?
- Why hasn't it been solved?

**0:30-1:00 — The Solution (30 seconds)**
- What did you build?
- How does it solve the problem?
- Why does it need to be on Solana?

**1:00-2:00 — The Demo (60 seconds)**
- Show the product working. Actually interact with it.
- Connect wallet → perform core action → show result
- Show a complete user flow, not just individual screens

**2:00-2:30 — Technical Highlights + Next Steps (30 seconds)**
- What's novel technically? (PDAs, token extensions, CPIs, etc.)
- What would you build next with more time?

### Video Dos and Don'ts

**Do:**
- Show the product working on devnet (not localhost)
- Use real wallet interactions
- Show transaction confirmations on-chain
- Speak clearly and at a steady pace
- Have a clean desktop/browser

**Don't:**
- Spend 2 minutes on slides before showing the product
- Show code without context
- Use placeholder data when real data is possible
- Have a messy browser with 50 tabs open
- Rush through the demo

---

## Weekly Updates

Some Colosseum hackathons require weekly check-ins.

### Update Format

```markdown
## Week [N] Update — [Project Name]

### What We Built This Week
- [Specific feature or milestone]
- [Specific feature or milestone]

### Challenges
- [Problem we encountered and how we solved it]

### Next Week's Goals
- [What we plan to build]

### Links
- [Commit/PR link showing progress]
- [Screenshot or short clip if applicable]
```

### Tips
- Submit on time, every week. Missing updates hurts your standing.
- Show concrete progress, not just plans.
- Be honest about challenges — it shows maturity.
- Link to actual commits/PRs, not just descriptions.

---

## What Makes Submissions Stand Out

### Stand Out
- Working demo that judges can interact with right now
- Clean, 30-second explanation of value
- Video that starts with the product, not slides
- Real users or real data (even if small)
- Novel use of Solana-specific features
- Integration with existing ecosystem projects
- Tests and documentation

### Get Lost
- Concept only, no working code
- 5-minute video that's mostly slides
- README that says "coming soon"
- Fork of an existing project with minimal changes
- No demo deployment
- Broken build / failing tests
- Generic description that could apply to any blockchain

---

## Team Composition Tips

### Ideal Hackathon Team (2-4 people)
- **Smart contract developer** — Rust/Anchor expert, writes the program
- **Frontend developer** — React/TypeScript, builds the UI, wallet integration
- **Designer/UX** — Makes it look good, handles the demo video
- **Domain expert** — Understands the problem space (DeFi, gaming, etc.)

### Solo Hackers
- Focus on one core feature, do it well
- Use templates (like the ones in this skill) to save time
- Prioritize demo over code completeness
- Use AI agents (like the one reading this) to accelerate

### What Judges Think About Teams
- Diverse skills > all developers
- Prior Solana experience is a plus but not required
- Track record of shipping matters
- Team's understanding of the problem space shows in Q&A

---

## Timeline Strategy

### Week 1: Foundation
- Day 1-2: Pick track, validate idea, scaffold project
- Day 3-5: Core smart contract + basic tests
- Day 6-7: Basic frontend connected to program

### Week 2: Build
- Day 8-10: Full feature implementation
- Day 11-12: Frontend polish, error handling
- Day 13-14: Deploy to devnet, integration testing

### Week 3: Polish + Submit
- Day 15-16: Bug fixes, edge cases, more tests
- Day 17-18: README, documentation, architecture diagram
- Day 19: Record demo video
- Day 20: Final review, submit

### Last 48 Hours Checklist
- [ ] Program deployed to devnet and working
- [ ] Frontend deployed (Vercel/Netlify) and accessible
- [ ] Demo video recorded and uploaded
- [ ] README complete with all sections
- [ ] All tests passing
- [ ] Submission form filled out completely
- [ ] Team has reviewed everything

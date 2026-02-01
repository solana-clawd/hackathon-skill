# Anchor Framework Cheatsheet

Practical patterns for building Solana programs with Anchor.

---

## Program Structure

```rust
use anchor_lang::prelude::*;

declare_id!("YOUR_PROGRAM_ID_HERE");

#[program]
pub mod app {
    use super::*;

    pub fn initialize(ctx: Context<Initialize>, data: u64) -> Result<()> {
        let state = &mut ctx.accounts.state;
        state.authority = ctx.accounts.user.key();
        state.data = data;
        state.bump = ctx.bumps.state;

        emit!(InitEvent {
            authority: state.authority,
            data,
        });

        Ok(())
    }

    pub fn update(ctx: Context<Update>, new_data: u64) -> Result<()> {
        let state = &mut ctx.accounts.state;
        state.data = new_data;
        Ok(())
    }
}
```

---

## Account Structs

```rust
#[derive(Accounts)]
pub struct Initialize<'info> {
    #[account(
        init,
        payer = user,
        space = 8 + AppState::INIT_SPACE,
        seeds = [b"state", user.key().as_ref()],
        bump
    )]
    pub state: Account<'info, AppState>,

    #[account(mut)]
    pub user: Signer<'info>,

    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
pub struct Update<'info> {
    #[account(
        mut,
        seeds = [b"state", user.key().as_ref()],
        bump = state.bump,
        has_one = authority,
    )]
    pub state: Account<'info, AppState>,

    pub authority: Signer<'info>,

    /// CHECK: Original user for PDA derivation
    pub user: UncheckedAccount<'info>,
}
```

---

## Account Data

```rust
#[account]
#[derive(InitSpace)]
pub struct AppState {
    pub authority: Pubkey,    // 32 bytes
    pub data: u64,            // 8 bytes
    pub bump: u8,             // 1 byte
    #[max_len(200)]
    pub name: String,         // 4 + 200 bytes
    pub is_active: bool,      // 1 byte
}
```

**Space calculation:** Always add 8 bytes for the discriminator.
- `Pubkey`: 32
- `u64/i64`: 8
- `u32/i32`: 4
- `u16/i16`: 2
- `u8/i8/bool`: 1
- `String`: 4 + max_len
- `Vec<T>`: 4 + (len * size_of::<T>)
- `Option<T>`: 1 + size_of::<T>

Use `#[derive(InitSpace)]` with `#[max_len(N)]` for dynamic types to auto-calculate.

---

## Account Constraints

```rust
// Init with PDA
#[account(init, payer = user, space = 8 + 64, seeds = [b"vault"], bump)]

// Init with PDA using dynamic seed
#[account(init, payer = user, space = 8 + 64, seeds = [b"user", user.key().as_ref()], bump)]

// Mutable existing account
#[account(mut)]

// PDA validation
#[account(seeds = [b"state"], bump = state.bump)]

// Authority check
#[account(has_one = authority)]

// Custom constraint
#[account(constraint = state.is_active @ AppError::Inactive)]

// Close account (reclaim rent)
#[account(mut, close = destination)]

// Realloc (resize account)
#[account(mut, realloc = 8 + 256, realloc::payer = user, realloc::zero = false)]

// Token account
#[account(
    init,
    payer = user,
    token::mint = mint,
    token::authority = vault_authority,
)]
pub vault: Account<'info, TokenAccount>,

// Associated token account
#[account(
    init_if_needed,
    payer = user,
    associated_token::mint = mint,
    associated_token::authority = user,
)]
pub user_ata: Account<'info, TokenAccount>,
```

---

## PDA Patterns

### Deriving PDAs

```rust
// In program (automatic via seeds/bump)
#[account(seeds = [b"state", user.key().as_ref()], bump)]
pub state: Account<'info, AppState>,

// Manual derivation
let (pda, bump) = Pubkey::find_program_address(
    &[b"state", user.key().as_ref()],
    ctx.program_id,
);

// Signing with PDA (for CPI)
let seeds = &[b"vault".as_ref(), &[bump]];
let signer_seeds = &[&seeds[..]];
```

### Common PDA Patterns

```rust
// Global config (one per program)
seeds = [b"config"]

// Per-user state
seeds = [b"user", user.key().as_ref()]

// Per-user-per-resource
seeds = [b"stake", user.key().as_ref(), pool.key().as_ref()]

// Sequential (counter-based)
seeds = [b"item", &counter.to_le_bytes()]
```

---

## CPI (Cross-Program Invocation)

### System Program Transfer

```rust
use anchor_lang::system_program;

system_program::transfer(
    CpiContext::new(
        ctx.accounts.system_program.to_account_info(),
        system_program::Transfer {
            from: ctx.accounts.user.to_account_info(),
            to: ctx.accounts.recipient.to_account_info(),
        },
    ),
    amount,
)?;
```

### SPL Token Transfer

```rust
use anchor_spl::token::{self, Transfer, Token, TokenAccount, Mint};

token::transfer(
    CpiContext::new(
        ctx.accounts.token_program.to_account_info(),
        Transfer {
            from: ctx.accounts.from_ata.to_account_info(),
            to: ctx.accounts.to_ata.to_account_info(),
            authority: ctx.accounts.authority.to_account_info(),
        },
    ),
    amount,
)?;
```

### SPL Token Transfer with PDA Signer

```rust
let seeds = &[b"vault".as_ref(), &[vault_bump]];
let signer_seeds = &[&seeds[..]];

token::transfer(
    CpiContext::new_with_signer(
        ctx.accounts.token_program.to_account_info(),
        Transfer {
            from: ctx.accounts.vault_ata.to_account_info(),
            to: ctx.accounts.user_ata.to_account_info(),
            authority: ctx.accounts.vault.to_account_info(),
        },
        signer_seeds,
    ),
    amount,
)?;
```

### Mint Tokens

```rust
use anchor_spl::token::{mint_to, MintTo};

mint_to(
    CpiContext::new_with_signer(
        ctx.accounts.token_program.to_account_info(),
        MintTo {
            mint: ctx.accounts.mint.to_account_info(),
            to: ctx.accounts.destination.to_account_info(),
            authority: ctx.accounts.mint_authority.to_account_info(),
        },
        signer_seeds,
    ),
    amount,
)?;
```

### Burn Tokens

```rust
use anchor_spl::token::{burn, Burn};

burn(
    CpiContext::new(
        ctx.accounts.token_program.to_account_info(),
        Burn {
            mint: ctx.accounts.mint.to_account_info(),
            from: ctx.accounts.token_account.to_account_info(),
            authority: ctx.accounts.authority.to_account_info(),
        },
    ),
    amount,
)?;
```

---

## Token Extensions (Token-2022)

```rust
use anchor_spl::token_2022::Token2022;
use anchor_spl::token_interface::{TokenInterface, TokenAccount as TokenAccount2022, Mint as Mint2022};

#[derive(Accounts)]
pub struct TransferExtended<'info> {
    #[account(mut)]
    pub from: InterfaceAccount<'info, TokenAccount2022>,
    #[account(mut)]
    pub to: InterfaceAccount<'info, TokenAccount2022>,
    pub authority: Signer<'info>,
    pub token_program: Interface<'info, TokenInterface>,
}
```

Use `Interface` and `InterfaceAccount` to support both Token and Token-2022 accounts.

---

## Error Handling

```rust
#[error_code]
pub enum AppError {
    #[msg("The account is not active")]
    Inactive,
    #[msg("Unauthorized access")]
    Unauthorized,
    #[msg("Insufficient funds")]
    InsufficientFunds,
    #[msg("Invalid amount")]
    InvalidAmount,
    #[msg("Overflow error")]
    Overflow,
}

// Usage
require!(state.is_active, AppError::Inactive);
require_keys_eq!(state.authority, ctx.accounts.user.key(), AppError::Unauthorized);
require_gte!(state.balance, amount, AppError::InsufficientFunds);

// Or with constraint
#[account(constraint = state.is_active @ AppError::Inactive)]
```

---

## Events

```rust
#[event]
pub struct InitEvent {
    pub authority: Pubkey,
    pub data: u64,
}

#[event]
pub struct TransferEvent {
    pub from: Pubkey,
    pub to: Pubkey,
    pub amount: u64,
    pub timestamp: i64,
}

// Emit in instruction
emit!(TransferEvent {
    from: ctx.accounts.from.key(),
    to: ctx.accounts.to.key(),
    amount,
    timestamp: Clock::get()?.unix_timestamp,
});
```

---

## Common Patterns

### Escrow

```rust
#[account]
pub struct Escrow {
    pub maker: Pubkey,
    pub mint_a: Pubkey,
    pub mint_b: Pubkey,
    pub amount_a: u64,       // Deposited by maker
    pub expected_b: u64,     // Expected from taker
    pub bump: u8,
}

// Make: maker deposits token A into escrow vault
// Take: taker deposits token B, receives token A
// Cancel: maker reclaims token A
```

### Vault / Staking

```rust
#[account]
pub struct StakePool {
    pub authority: Pubkey,
    pub mint: Pubkey,
    pub total_staked: u64,
    pub reward_rate: u64,    // Rewards per second
    pub last_update: i64,
    pub bump: u8,
}

#[account]
pub struct UserStake {
    pub owner: Pubkey,
    pub pool: Pubkey,
    pub amount: u64,
    pub reward_debt: u64,
    pub last_stake_time: i64,
    pub bump: u8,
}
```

### AMM (Constant Product)

```rust
#[account]
pub struct Pool {
    pub mint_a: Pubkey,
    pub mint_b: Pubkey,
    pub reserve_a: u64,
    pub reserve_b: u64,
    pub lp_mint: Pubkey,
    pub fee_bps: u16,        // Fee in basis points (e.g., 30 = 0.3%)
    pub bump: u8,
}

// Swap: dx * dy / (dx + x) = amount_out (constant product)
// Add liquidity: deposit both tokens proportionally, mint LP tokens
// Remove liquidity: burn LP tokens, withdraw proportionally
```

---

## Testing

```typescript
import * as anchor from "@coral-xyz/anchor";
import { Program } from "@coral-xyz/anchor";
import { App } from "../target/types/app";
import { expect } from "chai";

describe("app", () => {
  const provider = anchor.AnchorProvider.env();
  anchor.setProvider(provider);
  const program = anchor.workspace.App as Program<App>;

  it("initializes", async () => {
    const user = provider.wallet.publicKey;
    const [statePda] = anchor.web3.PublicKey.findProgramAddressSync(
      [Buffer.from("state"), user.toBuffer()],
      program.programId
    );

    await program.methods
      .initialize(new anchor.BN(42))
      .accounts({
        state: statePda,
        user: user,
        systemProgram: anchor.web3.SystemProgram.programId,
      })
      .rpc();

    const state = await program.account.appState.fetch(statePda);
    expect(state.data.toNumber()).to.equal(42);
    expect(state.authority.toBase58()).to.equal(user.toBase58());
  });

  it("updates data", async () => {
    const user = provider.wallet.publicKey;
    const [statePda] = anchor.web3.PublicKey.findProgramAddressSync(
      [Buffer.from("state"), user.toBuffer()],
      program.programId
    );

    await program.methods
      .update(new anchor.BN(100))
      .accounts({
        state: statePda,
        authority: user,
        user: user,
      })
      .rpc();

    const state = await program.account.appState.fetch(statePda);
    expect(state.data.toNumber()).to.equal(100);
  });
});
```

### Testing Tips

- Use `anchor.BN` for all number arguments (Rust u64/i64)
- Derive PDAs client-side with `PublicKey.findProgramAddressSync`
- Test error cases: `expect(tx).to.be.rejectedWith("error message")`
- Use `provider.connection.requestAirdrop()` for test SOL
- Create keypairs for test users: `anchor.web3.Keypair.generate()`

---

## Cargo.toml Dependencies

```toml
[dependencies]
anchor-lang = { version = "0.30.1", features = ["init-if-needed"] }
anchor-spl = { version = "0.30.1", features = ["token", "associated_token"] }
```

For Token-2022:
```toml
anchor-spl = { version = "0.30.1", features = ["token", "token_2022", "associated_token"] }
```

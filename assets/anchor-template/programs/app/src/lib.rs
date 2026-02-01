use anchor_lang::prelude::*;

declare_id!("11111111111111111111111111111111");

#[program]
pub mod app {
    use super::*;

    /// Initialize a new app state PDA for the user.
    pub fn initialize(ctx: Context<Initialize>, data: u64) -> Result<()> {
        let state = &mut ctx.accounts.state;
        state.authority = ctx.accounts.user.key();
        state.data = data;
        state.is_active = true;
        state.bump = ctx.bumps.state;

        emit!(InitializeEvent {
            authority: state.authority,
            data,
            timestamp: Clock::get()?.unix_timestamp,
        });

        Ok(())
    }

    /// Update the data field. Only the authority can call this.
    pub fn process(ctx: Context<Process>, new_data: u64) -> Result<()> {
        let state = &mut ctx.accounts.state;
        require!(state.is_active, AppError::Inactive);

        let old_data = state.data;
        state.data = new_data;

        emit!(ProcessEvent {
            authority: state.authority,
            old_data,
            new_data,
            timestamp: Clock::get()?.unix_timestamp,
        });

        Ok(())
    }

    /// Deactivate the state. Only the authority can call this.
    pub fn deactivate(ctx: Context<Process>) -> Result<()> {
        let state = &mut ctx.accounts.state;
        state.is_active = false;
        Ok(())
    }
}

// ── Accounts ──────────────────────────────────────────────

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
pub struct Process<'info> {
    #[account(
        mut,
        seeds = [b"state", state.authority.as_ref()],
        bump = state.bump,
        has_one = authority,
    )]
    pub state: Account<'info, AppState>,

    pub authority: Signer<'info>,
}

// ── State ─────────────────────────────────────────────────

#[account]
#[derive(InitSpace)]
pub struct AppState {
    /// The authority who created and controls this state.
    pub authority: Pubkey,   // 32
    /// Arbitrary data field for demo purposes.
    pub data: u64,           // 8
    /// Whether this state is active.
    pub is_active: bool,     // 1
    /// PDA bump seed.
    pub bump: u8,            // 1
}

// ── Events ────────────────────────────────────────────────

#[event]
pub struct InitializeEvent {
    pub authority: Pubkey,
    pub data: u64,
    pub timestamp: i64,
}

#[event]
pub struct ProcessEvent {
    pub authority: Pubkey,
    pub old_data: u64,
    pub new_data: u64,
    pub timestamp: i64,
}

// ── Errors ────────────────────────────────────────────────

#[error_code]
pub enum AppError {
    #[msg("The state account is not active.")]
    Inactive,
    #[msg("Unauthorized access.")]
    Unauthorized,
    #[msg("Invalid data provided.")]
    InvalidData,
}

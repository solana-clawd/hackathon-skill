import * as anchor from "@coral-xyz/anchor";
import { Program } from "@coral-xyz/anchor";
import { App } from "../target/types/app";
import { expect } from "chai";

describe("app", () => {
  const provider = anchor.AnchorProvider.env();
  anchor.setProvider(provider);
  const program = anchor.workspace.App as Program<App>;
  const user = provider.wallet.publicKey;

  const [statePda] = anchor.web3.PublicKey.findProgramAddressSync(
    [Buffer.from("state"), user.toBuffer()],
    program.programId
  );

  it("initializes state", async () => {
    const tx = await program.methods
      .initialize(new anchor.BN(42))
      .accounts({
        state: statePda,
        user: user,
        systemProgram: anchor.web3.SystemProgram.programId,
      })
      .rpc();

    console.log("Initialize tx:", tx);

    const state = await program.account.appState.fetch(statePda);
    expect(state.data.toNumber()).to.equal(42);
    expect(state.authority.toBase58()).to.equal(user.toBase58());
    expect(state.isActive).to.be.true;
  });

  it("processes data update", async () => {
    await program.methods
      .process(new anchor.BN(100))
      .accounts({
        state: statePda,
        authority: user,
      })
      .rpc();

    const state = await program.account.appState.fetch(statePda);
    expect(state.data.toNumber()).to.equal(100);
  });

  it("deactivates state", async () => {
    await program.methods
      .deactivate()
      .accounts({
        state: statePda,
        authority: user,
      })
      .rpc();

    const state = await program.account.appState.fetch(statePda);
    expect(state.isActive).to.be.false;
  });

  it("rejects process on inactive state", async () => {
    try {
      await program.methods
        .process(new anchor.BN(200))
        .accounts({
          state: statePda,
          authority: user,
        })
        .rpc();
      expect.fail("Should have thrown");
    } catch (err: any) {
      expect(err.toString()).to.include("Inactive");
    }
  });
});

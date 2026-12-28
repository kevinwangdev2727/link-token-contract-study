# LinkToken Contract Study

Learning the Chainlink LINK token contract by rebuilding it from scratch,
stage by stage, and deploying a clone locally and on Sepolia.

The reference is the mainnet LINK contract
(`0x514910771AF9Ca656af840dff83E8264EcF986CA`), an ERC-20 + ERC-677 token
written in Solidity 0.4.16 with a fixed supply of 1,000,000,000 LINK.
The source structure follows the v0.4 contracts in
[smartcontractkit/LinkToken](https://github.com/smartcontractkit/LinkToken).

This is a study project. The clone is not the official LINK token and
must not be used as one.

## What I built

Following the dependency order of the original contracts:

1. **Interfaces** — `linkERC20Basic`, `linkERC20`, `ERC677`, `ERC677Receiver`
2. **SafeMath** — overflow-checked arithmetic (`add`, `sub`, `mul`, `div`)
3. **linkBasicToken** — `balances` ledger, `transfer`, `balanceOf`
4. **linkStandardToken** — `allowed` ledger, `transferFrom`, `approve`,
   `increaseApproval`, `decreaseApproval`
5. **ERC677Token** — `transferAndCall` with the `onTokenTransfer` callback
6. **LinkToken** — metadata, fixed total supply minted to the deployer in
   the constructor, `validRecipient` guard on the entry points
7. **Tests and local deployment** — unit tests plus an Anvil deployment
   verified with `cast`
8. **Receiver Vault** (Solidity 0.8) — credits deposits in the
   `onTokenTransfer` callback after checking `msg.sender` is the LINK
   token, and lets depositors withdraw
9. **Vulnerability lab** — intentionally vulnerable variants with exploit
   tests (see below)
10. **Sepolia deployment** — LinkToken clone and Vault deployed and
    verified on Etherscan, deposit/withdraw checked on-chain

30 tests pass: LinkToken unit tests, SafeMath unit and fuzz tests,
Vault tests, and the vulnerability lab.

## Key ideas

- LINK has no collateral behind it; the `balances` ledger itself is the token.
- `transferAndCall` moves balances first, then calls
  `onTokenTransfer(sender, value, data)` on the recipient if it is a contract.
  A plain `transfer` produces no callback, so a receiving contract cannot
  tell who sent the tokens or why. ERC-677 exists to keep the token's
  ledger and the receiver's ledger in sync within one transaction.
- The callback body lives in the receiving contract, not in LINK.
  A receiver must check `msg.sender` is the LINK contract, otherwise anyone
  can call `onTokenTransfer` directly and forge a deposit.
- `validRecipient` blocks transfers to the zero address and to the token
  contract itself, where tokens would be locked forever.
- `approve` overwrites the allowance, which creates the classic approve race;
  `increaseApproval` / `decreaseApproval` adjust it relatively instead.
- SafeMath failures use `assert`, which dies with an invalid opcode and
  consumes all remaining gas, unlike a `require` revert.

## Vulnerability lab

`test/VulnerabilityLab.t.sol` reproduces three attacks against
intentionally vulnerable variants. The token contract itself behaves
normally in each case; the bug is a broken assumption in the contract
around it.

- **Callback forgery** (`VulnerableVault`, no `msg.sender` check):
  an attacker calls `onTokenTransfer` directly, credits themselves a
  deposit without sending tokens, and withdraws another user's LINK.
- **Approve race**: lowering an allowance from 100 to 50 lets the
  spender take 100 first and then the new 50, for 150 total.
- **Reentrant withdraw** (`ReentrantVault`, pays out via
  `transferAndCall` before clearing the deposit record): the receiver's
  callback re-enters `withdraw` and gets paid twice, draining another
  user's deposit.

These contracts are for study only. Do not deploy them.

## Mixed compiler versions

The token contracts are pinned to Solidity 0.4.16 to match the mainnet
original, while the Vault and tests are Solidity 0.8 with forge-std.
Foundry compiles each file with its own compiler version. The 0.8 tests
never import the 0.4 sources; they deploy the compiled artifact with
`deployCode` and talk to it through a local interface (ABI only). The
same pattern wraps SafeMath in a 0.4 harness contract so it can be
unit- and fuzz-tested from 0.8.

Note: `forge coverage` cannot parse the 0.4-era `constant` function keyword,
so coverage is skipped for the token files to keep the source faithful to
the original.

## Usage

Build and test:

```bash
forge build
forge test
```

Run only the vulnerability lab:

```bash
forge test --match-contract VulnerabilityLabTest -vv
```

Deploy the token and Vault to a local Anvil node:

```bash
anvil
forge create src/LinkToken.sol:LinkToken \
  --rpc-url http://127.0.0.1:8545 \
  --account defaultKey \
  --broadcast

forge create src/Vault.sol:Vault \
  --rpc-url http://127.0.0.1:8545 \
  --account defaultKey \
  --broadcast \
  --constructor-args <LINK_ADDRESS>
```

Deposit into the Vault and check the credited balance:

```bash
cast send <LINK_ADDRESS> "transferAndCall(address,uint256,bytes)" \
  <VAULT_ADDRESS> 100000000000000000000 0x \
  --rpc-url http://127.0.0.1:8545 --account defaultKey

cast call <VAULT_ADDRESS> "deposits(address)(uint256)" <DEPOSITOR> \
  --rpc-url http://127.0.0.1:8545
```

## Deployment (Sepolia)

- LinkToken clone:
  [`0x4c6111b1C030907fd94Cd0D8f2D4DBc7f0F550Cb`](https://sepolia.etherscan.io/address/0x4c6111b1c030907fd94cd0d8f2d4dbc7f0f550cb)
  (verified)
- Receiver Vault:
  [`0x92a06e1944c7eDeCc7355Ab4aEcB5AdB07525dB7`](https://sepolia.etherscan.io/address/0x92a06e1944c7edecc7355ab4aecb5adb07525db7)
  (verified)

## Roadmap

- [x] Rebuild the token contracts stage by stage
- [x] Unit tests and local Anvil deployment
- [x] Receiver Vault (Solidity 0.8) with `onTokenTransfer` accounting
- [x] Vulnerability lab: callback forgery, approve race, reentrant withdraw
- [x] Sepolia deployment and Etherscan verification

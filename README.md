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

## Key ideas

- LINK has no collateral behind it; the `balances` ledger itself is the token.
- `transferAndCall` moves balances first, then calls
  `onTokenTransfer(sender, value, data)` on the recipient if it is a contract.
  A plain `transfer` produces no callback, so a receiving contract cannot
  tell who sent the tokens or why.
- The callback body lives in the receiving contract, not in LINK.
  A receiver must check `msg.sender` is the LINK contract, otherwise anyone
  can call `onTokenTransfer` directly and forge a deposit.
- `validRecipient` blocks transfers to the zero address and to the token
  contract itself, where tokens would be locked forever.
- `approve` overwrites the allowance, which creates the classic approve race;
  `increaseApproval` / `decreaseApproval` adjust it relatively instead.

## Mixed compiler versions

The token contracts are pinned to Solidity 0.4.16 to match the mainnet
original, while the tests are Solidity 0.8 with forge-std. Foundry compiles
each file with its own compiler version. The 0.8 tests never import the 0.4
sources; they deploy the compiled artifact with `deployCode` and talk to it
through a local interface (ABI only). The same pattern wraps SafeMath in a
0.4 harness contract so it can be unit- and fuzz-tested from 0.8.

Note: `forge coverage` cannot parse the 0.4-era `constant` function keyword,
so coverage is skipped for the token files to keep the source faithful to
the original.

## Usage

Build and test:

```bash
forge build
forge test
```

Deploy to a local Anvil node:

```bash
anvil
forge create src/LinkToken.sol:LinkToken \
  --rpc-url http://127.0.0.1:8545 \
  --account defaultKey \
  --broadcast
```

Then verify the deployment:

```bash
cast call <LINK_ADDRESS> "name()(string)" --rpc-url http://127.0.0.1:8545
cast call <LINK_ADDRESS> "totalSupply()(uint256)" --rpc-url http://127.0.0.1:8545
cast call <LINK_ADDRESS> "balanceOf(address)(uint256)" <DEPLOYER> \
  --rpc-url http://127.0.0.1:8545
```

## Roadmap

- [x] Rebuild the token contracts stage by stage
- [x] Unit tests and local Anvil deployment
- [ ] Receiver Vault (Solidity 0.8) with `onTokenTransfer` accounting
- [ ] Callback-forgery practice: vulnerable vs `msg.sender`-checked Vault
- [ ] Sepolia deployment and Etherscan verification

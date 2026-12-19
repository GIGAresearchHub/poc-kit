# Smart contract review checklist

A compact checklist to run against each contract in scope. It is a prompt for thinking, not a
substitute for understanding the system. Items link to examples in this repository where available.

## Access control

- [ ] Every state-changing function has the intended caller restriction.
- [ ] Initialisers cannot be called twice or front-run; implementations call `_disableInitializers`.
- [ ] Upgrade authorisation (`_authorizeUpgrade`, proxy admin) is restricted.
- [ ] Ownership transfer is two-step where losing ownership would be fatal.
- [ ] Role checks use `msg.sender`, not `tx.origin`.

## External calls and reentrancy

- [ ] State is updated before external calls (Checks-Effects-Interactions). See `examples/reentrancy`.
- [ ] Reentrancy guards cover every entry point that shares state, including view functions read by
      other protocols (read-only reentrancy).
- [ ] Callbacks (ERC-777, ERC-721/1155 receivers, flash loans, hooks) cannot reach inconsistent state.
- [ ] Return values of low-level calls and token transfers are checked.

## Accounting and arithmetic

- [ ] Share/asset conversions round in the protocol's favour and cannot be inflated by donation.
      See `examples/vault-inflation`.
- [ ] Balances are tracked internally where `balanceOf(this)` could be manipulated.
- [ ] Multiplication happens before division; intermediate values cannot overflow.
- [ ] Tokens with fees on transfer, rebasing, non-18 decimals or missing return values are handled
      or explicitly unsupported.
- [ ] Partial fills, cancellations and refunds always sum to the original amount.

## Signatures and authorisation data

- [ ] Signed messages include a domain: chain id, verifying contract, and an action type.
      See `examples/signature-replay`.
- [ ] Every signature is single-use (nonce or used-hash map) and has an expiry.
- [ ] Two different functions never accept the same signed payload format.
- [ ] `ecrecover` results are checked against `address(0)`; malleable `s` values are rejected.
- [ ] ERC-1271 smart-account signatures are supported where users may be contracts.

## Oracles and external data

- [ ] Price feeds are checked for staleness, sign and round completeness. See `examples/stale-oracle`.
- [ ] Decimals of feeds and tokens are normalised correctly.
- [ ] Spot prices from AMMs are not used for valuation (flash-loan manipulation).
- [ ] Behaviour when the oracle is down is defined: halt, not silently continue.

## Cross-chain and message passing

- [ ] The source chain and sender contract of every message are authenticated.
- [ ] Messages cannot be replayed, and their effects are correct in any arrival order.
- [ ] Storage-proof readers decode values in the format each chain actually uses.
- [ ] Timeouts and refunds cannot be combined with successful delivery to pay twice.

## Economic and protocol logic

- [ ] Limits (caps, exposure, rate limits) are enforced on every path, not just the main one.
- [ ] Liquidations stay profitable and possible under stress; no position can become unliquidatable.
- [ ] Pauses stop all value-moving paths, and only the intended role can unpause.
- [ ] Rounding over many small operations cannot accumulate into a profit.

## Denial of service and freezing

- [ ] Loops over user-controlled arrays are bounded.
- [ ] A single failing recipient cannot block others (pull over push).
- [ ] Funds cannot become permanently stuck because an address cannot sign or receive.

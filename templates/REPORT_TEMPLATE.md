# <Title: impact + location, e.g. "Unchecked share rounding in Vault.deposit lets the first depositor steal later deposits">

| Field | Value |
| --- | --- |
| Program | <name, link> |
| Asset in scope | <contract name, deployed address, chain> |
| Commit / version | <git commit or verified source link> |
| Severity (proposed) | <Critical / High / Medium / Low> |
| Impact category | <use the program's exact wording, e.g. "Direct theft of user funds"> |

## Summary

Two or three sentences. What is wrong, who can exploit it, and what they gain or what others lose.

## Vulnerability details

### Root cause

Point to the exact lines. Quote only the lines that matter.

```solidity
// path/to/Contract.sol#L120-L126
```

Explain why this code is wrong: the invariant it breaks or the assumption that does not hold.

### Attack path

1. Preconditions (state, balances, roles). Only what an unprivileged user can arrange.
2. Step-by-step actions of the attacker.
3. Resulting state.

### Why existing checks do not prevent it

Address the obvious objections before the triager raises them: access control, pauses,
slippage checks, known issues and previous audit findings.

## Impact

State it in numbers from the PoC output. Map it to the program's severity table.

```
[delta] attacker (USDC): 10000000000
[delta] victim (USDC):  -10000000000
```

- Funds at risk: <amount, with the source: on-chain balance at block N>
- Who loses: <users, protocol, LPs>
- Preconditions and likelihood: <honest assessment>

## Proof of concept

- File: `test/<Name>.t.sol` (attached / gist link)
- Environment: Foundry <version>, fork of <chain> at block <N>
- Run:

```bash
MAINNET_RPC_URL=<url> forge test --match-contract <Name> -vvvv
```

Expected output: <paste the relevant lines>

## Recommended fix

Concrete and minimal. A diff is best.

```diff
- uint256 shares = convertToShares(assets);
+ uint256 shares = convertToShares(assets);
+ if (shares == 0) revert ZeroShares();
```

Explain why the fix is sufficient and what it does not break.

## References

- Related known issue or audit finding, and why this report is different.
- Relevant standard or prior public incident, if any.

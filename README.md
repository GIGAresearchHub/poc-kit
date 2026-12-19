# poc-kit

[![CI](https://github.com/GIGAresearchHub/poc-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/GIGAresearchHub/poc-kit/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Foundry](https://img.shields.io/badge/built%20with-Foundry-FFDB1C.svg)](https://book.getfoundry.sh/)

**A Foundry toolkit for writing runnable, triage-ready proofs of concept for smart contract bug bounties.**

Most bug bounty programs (Immunefi, HackenProof, Cantina and others) reject reports without a
runnable PoC. A good PoC is short, deterministic, pinned to a block, and proves impact in numbers.
`poc-kit` gives you the boilerplate so you can spend your time on the bug, not the harness.

- **`PoCBase`**: a drop-in replacement for `forge-std/Test` with labelled actors, fork-or-skip setup,
  balance snapshots, signed deltas and profit/loss assertions for ERC-20 tokens and native ETH.
- **Worked examples**: four classic vulnerability classes, each with a vulnerable contract, an
  exploit test, a fixed contract and tests proving the fix holds.
- **Templates**: a PoC test template and a report template in the format triagers expect.
- **Docs**: an audit methodology, a review checklist and a guide to writing reports that get paid.

> **Educational use only.** The contracts under `src/examples` are deliberately vulnerable. Never deploy them.
> Only test against systems you are authorised to test, and follow each program's rules.

---

## Contents

```
src/
├── PoCBase.sol                     Base test contract (actors, forking, balance deltas)
├── utils/
│   ├── MockERC20.sol               Minimal mintable ERC-20 for local PoCs
│   └── MockAggregator.sol          Chainlink-style feed with settable answer and timestamp
└── examples/
    ├── reentrancy/                 EtherBank        vs EtherBankFixed
    ├── vault-inflation/            NaiveVault       vs HardenedVault
    ├── signature-replay/           VoucherClaim     vs VoucherClaimFixed
    └── stale-oracle/               LendingMarket    vs LendingMarketFixed
test/
├── PoCBase.t.sol                   Unit tests for the helpers
├── ForkExample.t.sol               Mainnet-fork template (skips without an RPC URL)
└── examples/                       Exploit and fix tests for every example
templates/
├── PoC.t.sol.template              Starting point for a new PoC
└── REPORT_TEMPLATE.md              Report structure for bounty submissions
docs/
├── METHODOLOGY.md                  How to review a codebase for a bounty
├── CHECKLIST.md                    Vulnerability checklist by category
└── WRITING_REPORTS.md              How to write a report that survives triage
```

## Quick start

Requirements: [Foundry](https://book.getfoundry.sh/getting-started/installation) (CI uses v1.5.1).

```bash
git clone --recurse-submodules https://github.com/GIGAresearchHub/poc-kit.git
cd poc-kit
forge build
forge test
```

Run a single example with traces:

```bash
forge test --match-contract VaultInflation -vvvv
```

Run the fork example against mainnet:

```bash
cp .env.example .env        # then set MAINNET_RPC_URL
source .env
forge test --match-contract ForkExample -vvv
```

Fork tests call `forkOrSkip`, so they **skip** instead of failing when the RPC variable is unset.
CI stays green without secrets.

## Using `PoCBase`

```solidity
import {PoCBase} from "poc-kit/PoCBase.sol";

contract MyFindingPoC is PoCBase {
    address constant USDC = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
    address constant TARGET = 0x...;              // deployed contract in scope

    function setUp() public {
        forkOrSkip("MAINNET_RPC_URL", 21_000_000); // always pin the block
    }

    function test_exploit() public {
        snapshot(USDC, attacker);
        snapshot(USDC, TARGET);

        vm.startPrank(attacker);
        // ... the attack, step by step, with comments ...
        vm.stopPrank();

        logDelta("attacker", USDC, attacker);      // paste this output into the report
        logDelta("target",   USDC, TARGET);
        assertGainAtLeast(USDC, attacker, 10_000e6);
    }
}
```

| Helper | Purpose |
| --- | --- |
| `attacker`, `victim`, `alice`, `bob` | Deterministic, labelled addresses (readable traces) |
| `forkOrSkip(rpcEnv, block)` | Fork at a pinned block, or skip when the env var is missing |
| `fund(token, account, amount)` | Set an ERC-20 or ETH (`NATIVE`) balance |
| `snapshot(token, account)` | Record a balance |
| `delta(token, account)` | Signed change since the snapshot |
| `assertGainAtLeast` / `assertLossAtLeast` | State the impact as an assertion |
| `logDelta(label, token, account)` | One-line, report-friendly output |

## Examples

Each example follows the same pattern: `test_exploit_*` shows the attack succeeding against the
vulnerable contract, and `test_fix_*` shows the same attack failing against the fixed one.

| Example | Bug class | What the exploit proves | How the fix works |
| --- | --- | --- | --- |
| `reentrancy` | Reentrancy (SWC-107) | Attacker re-enters `withdraw` and drains a 10 ETH deposit with a 1 ETH stake | Checks-Effects-Interactions plus a reentrancy lock |
| `vault-inflation` | ERC-4626 share inflation | First depositor donates to the vault, the victim's 10,000 USDC mints 0 shares and is stolen | Internal asset accounting, virtual shares, zero-share guard; fuzzed round trip |
| `signature-replay` | Signature replay (SWC-121) | One 100-token voucher is replayed 10 times, and accepted by a second deployment | EIP-712 domain separation, nonces, deadlines, malleability and zero-address checks |
| `stale-oracle` | Unchecked oracle data | Borrowing against a day-old price leaves 75,000 USD of bad debt | Staleness, sign and round-completeness checks; borrowing halts instead |

## Writing a new PoC

1. Copy `templates/PoC.t.sol.template` to `test/` and rename it.
2. Pin the fork block and use the **deployed** addresses from the program's scope.
3. Simulate privileged roles only the way the program allows (usually: normal operation, realistic values).
4. End with assertions that state the impact in tokens, not just "it did not revert".
5. Fill in `templates/REPORT_TEMPLATE.md` and paste the `logDelta` output into the Impact section.

See [`docs/WRITING_REPORTS.md`](docs/WRITING_REPORTS.md) for what triagers look for.

## Responsible disclosure

This repository contains only generic, well-known vulnerability classes on purpose-built contracts.
It does not contain details of any real, unpatched or unpublished finding. If you find a bug in a
live system, report it privately through the project's bug bounty program and respect its disclosure
policy. See [`SECURITY.md`](SECURITY.md).

## Contributing

Issues and pull requests are welcome. New examples should include a vulnerable contract, a fixed
contract, an exploit test and fix tests. See [`CONTRIBUTING.md`](CONTRIBUTING.md).

## License

[MIT](LICENSE)

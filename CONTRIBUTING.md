# Contributing

Thanks for helping improve `poc-kit`.

## Adding an example

Each example lives in `src/examples/<kebab-case-name>/` and must include:

1. `<Name>.sol`: the vulnerable contract, with a `@custom:vulnerability` NatSpec tag and a `// BUG:`
   comment on the faulty line.
2. `<Name>Fixed.sol`: the fixed contract with the same interface.
3. `test/examples/<Name>.t.sol` with:
   - at least one `test_exploit_*` test that asserts the impact with `assertGainAtLeast` or
     `assertLossAtLeast`;
   - at least one `test_fix_*` test showing the same attack fails against the fixed contract;
   - a fuzz or invariant test where the fix is about arithmetic.
4. A row in the Examples table in `README.md` and, if relevant, an item in `docs/CHECKLIST.md`.

Examples must be generic vulnerability classes. Do not add details of real, unpatched or
undisclosed vulnerabilities.

## Before opening a pull request

```bash
forge fmt
forge build
forge lint
forge test
```

CI runs the same commands and must pass.

## Commit messages

Use short imperative subjects, for example `Add oracle staleness example` or `Fix delta sign for NATIVE`.

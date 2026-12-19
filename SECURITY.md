# Security policy

## Scope of this repository

The contracts in `src/examples` are **intentionally vulnerable** teaching material. Reports about
those known, documented vulnerabilities are not security issues.

A real security issue in this repository would be, for example, a helper in `src/PoCBase.sol` that
reports a wrong balance delta, or a "fixed" example that is still exploitable. Please report those
privately.

## Reporting

Open a [private security advisory](https://github.com/GIGAresearchHub/poc-kit/security/advisories/new)
on GitHub. Please include a failing test that demonstrates the problem.

## Testing live systems

Do not use this toolkit against systems you are not authorised to test. When working on a bug
bounty, follow the program's rules: test on local forks, never exploit on mainnet, and report
through the program's official channel only.

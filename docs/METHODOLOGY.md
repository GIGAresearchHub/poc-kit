# Review methodology for bug bounties

A practical workflow for reviewing a codebase within a bounty or audit contest. It is tuned for
finding **valid, in-scope, rewardable** issues, which is not the same as finding every issue.

## 0. Read the rules before the code

Most rejected reports fail on rules, not on technical merit. Before reading any code, write down:

- **Assets in scope**: exact repositories, commits and deployed addresses.
- **Impacts in scope**: the program's severity table, in its own words. A bug only pays if it maps
  to one of these impacts.
- **Out of scope**: known issues, previous audit findings, trusted roles, oracle and third-party code,
  front-running, griefing, DoS.
- **PoC requirements**: local or fork, pinned block, which roles may be simulated and how.
- **Logistics**: KYC, submission fees, deadlines, the 24-hour reporting window, disclosure rules.

Also check how funds at risk are measured. Some programs scale rewards by the value held by the
affected contract at the time of submission. Look up the balances before you invest time.

## 1. Choose where to look

Time is the constraint. Rank code by `value at risk × novelty ÷ attention already received`.

- **New or recently changed code** (`git log --since`, diffs since the last audit) beats code that
  has been in production for years.
- **Code written by the project** beats forks of well-known protocols, where imported code is often
  out of scope.
- **Glue code** between components (adapters, bridges, settlement, accounting across modules) is
  where assumptions break.
- **Programs with many submissions and low payouts** have usually been picked clean.

## 2. Build a model of the system

- List every externally callable function and who can call it.
- List the value flows: where tokens enter, where they are held, where they leave.
- Write down the invariants in plain language, for example "total shares are always redeemable for
  at most the vault's assets" or "an order can be paid out at most once".
- Note the trust boundaries: oracles, relayers, signers, cross-chain messages, admin roles.

## 3. Attack the invariants

For each invariant, ask what would have to be true for it to break, then check whether an
unprivileged actor can make that true. Work through the categories in [`CHECKLIST.md`](CHECKLIST.md).

Useful questions:

- What happens on the **first** and the **last** call (empty state, full drain, final partial fill)?
- What happens at **boundaries** (zero amounts, maximum values, decimals other than 18, rounding)?
- What happens when **messages arrive out of order**, twice, or never?
- Can the same signature, proof or receipt be used **twice**, or in **another function**?
- Which value is read **before** and which **after** an external call?

## 4. Prove it

- Write the PoC before writing the report. If you cannot make it run, you do not have a finding yet.
- Use deployed addresses and a pinned fork block whenever the program requires it.
- Simulate privileged roles only in the ways the rules allow.
- Assert the impact in numbers. Run it twice from a clean checkout.

## 5. Check for duplicates and known issues

- Search the known-issues list, previous audits and the issue tracker for the same root cause.
- If a similar issue is listed, explain precisely why yours is different (different root cause,
  incomplete fix, different impact).

## 6. Report

Follow [`WRITING_REPORTS.md`](WRITING_REPORTS.md). Submit within the program's reporting window
and only through the official channel.

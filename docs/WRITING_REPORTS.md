# Writing reports that survive triage

Triagers read many reports a day. Most are rejected in the first minute for avoidable reasons.
These guidelines aim to make yours easy to accept.

## What gets a report rejected

- **No runnable PoC**, or a PoC that only works against mocks when the program requires a fork.
- **Out-of-scope impact**: the bug is real but does not map to an impact in the severity table.
- **Privileged-role assumptions**: the attack requires an admin, oracle or relayer to misbehave.
- **Known issue or audit finding** with the same root cause.
- **Theoretical impact**: "an attacker could potentially" with no numbers.
- **Inflated severity**: claiming Critical for a griefing issue costs credibility on every later report.

## Structure

Use [`templates/REPORT_TEMPLATE.md`](../templates/REPORT_TEMPLATE.md). The order matters:

1. **Title**: impact and location in one line. "Reentrancy in `withdraw` drains all deposits" beats
   "Reentrancy issue".
2. **Summary**: three sentences at most. A triager should know the severity after reading it.
3. **Root cause**: exact file and lines, and the broken invariant.
4. **Attack path**: numbered steps an unprivileged attacker takes.
5. **Impact**: numbers from the PoC, mapped to the program's own wording.
6. **PoC**: one command to run it, the environment, the expected output.
7. **Fix**: a minimal diff and why it is sufficient.

## Style

- Write for a busy engineer who knows the codebase better than you do.
- Prefer short sentences and concrete numbers.
- Quote only the code that matters, with line references to the in-scope commit.
- Address the obvious objection ("but the pause would stop this") before it is raised.
- Be honest about preconditions and likelihood. Triagers reward accuracy.

## After submitting

- Respond to questions promptly and precisely; provide extra tests if asked.
- If you disagree with a decision, argue from the program's rules and the PoC, not from effort spent.
- Do not disclose anything publicly until the program allows it.

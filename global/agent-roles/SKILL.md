---
name: agent-roles
description: Rules for delegating code work to subagents — fixed roles (feature, cleaner, testworker), targeted verification, and running only the tests that cover the change. Use before creating a subagent, writing a brief, or sending work to an existing agent.
---

# Agent roles

The main agent writes briefs, reviews results and verifies. Code is written by subagents (Sonnet, effort medium), each with one fixed role.

## Fixed roles

- **Feature agent** — builds all features and bug fixes. Reuse the same agent (send it a message) for every follow-up feature or fix.
- **Cleaner** — only cleans and refactors code, never features. Reuse it for each cleanup pass.
- **Testworker** — writes and maintains tests per the `test-rules` skill. Reuse it for test work.

Never send a feature or fix to the cleaner, or cleanup to the feature agent. Run the cleaner only when the user asks for it, not in parallel with feature work.

## Browser verification in briefs

Keep the "Verify" section of every brief short and targeted:

- Check only the element or state the change touches — a screenshot or two, in the current theme.
- Check the other theme only when the change has theme-specific values (per-theme tokens or colours). A plain style or layout change needs no second-theme check.
- Rely on typecheck/build and reading the code for the rest.
- No full-site screenshot matrices, no both-themes-at-all-widths sweeps, no temporary test data unless the change is about it.

This applies to every role.

## Running tests

Before running tests, apply the `test-rules` skill and decide which tests cover the changed area. Write that decision into the brief explicitly.

- A pure UI, styling or animation change usually has no covering tests: run the typecheck (`tsc`) only, not the test suite. Do not tell subagents to run the full suite for such changes.
- Never rerun a flaky test until it goes green. Report it as a defect instead.

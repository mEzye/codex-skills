---
name: test-rules
description: Write, review, and prune automated tests so they catch real regressions without bloating or slowing the suite. Use when adding or changing tests, when about to add tests after a code change, when a suite is slow or flaky, or when deciding whether accumulated tests need a cleanup.
---

# Test rules

A test earns its place when it fails for a real defect and passes for correct code. Every test also costs run time, maintenance, and attention. Write the few tests that protect behavior that matters, keep them fast and deterministic, and remove them once they stop protecting anything.

Test count is not a quality metric. Ten precise tests beat two hundred that restate the code.

## Decide whether a test is needed

Start from the risk, not from the diff. A test is justified for:

- behavior a user or caller can observe: return values, persisted data, emitted events, HTTP responses, rendered output that carries meaning;
- business rules, boundaries, and error paths: empty input, limits, off-by-one, invalid states, permission checks;
- a bug that was just fixed: a regression test that fails without the fix;
- contracts between modules, services, or the database schema;
- risky areas: money, data loss, migrations, security, concurrency, parsing of external input.

These changes usually need no new test: copy and message text, styling, renames, moving code, trivial getters and pass-through wrappers, configuration values. If an existing test already covers the behavior, extend or adjust it instead of adding a new file or a near-copy.

Follow the project's existing test framework, file layout, naming, fixtures, and helpers. Do not introduce a new test framework or harness without a concrete reason or a request.

## Do not

Each of these adds cost without catching real defects:

- **Testing constants and literals.** Asserting that a config value equals itself, that an error message has exact wording, or that "each letter" of a string is present. Such tests break on every harmless edit and never catch a logic bug. Test the behavior that uses the value.
- **Mirroring the implementation.** Asserting that private helpers were called in a given order, or re-computing the expected value with the same algorithm as the code. Refactoring breaks the test while real bugs pass through it.
- **Mocks testing mocks.** Mocking a dependency, then asserting that the mock returned what it was told to return. Mocking cheap, deterministic in-process code that could simply run for real.
- **Testing the library, framework, or language.** That `JSON.parse` parses, that an ORM saves a row, that a dict stores a key. Test your code's use of them.
- **Giant snapshots.** Large serialized dumps that change on every edit and get updated without being read. Use a snapshot only for a small, stable, reviewed output; otherwise assert the fields that matter.
- **Empty or tautological assertions.** A test with no assertion, `expect(x).toBe(x)`, `assert result is not None` as the only check, or a `try/catch` that swallows the failure.
- **Duplicates and bulk parametrization.** The same scenario under different names, or hundreds of near-identical parameter rows that add no new class of input.
- **Bending the test to pass.** Weakening or deleting an assertion, adding `skip`, raising a timeout, or changing expected values to match wrong output. Fix the code, or explain why the expectation itself was wrong.
- **Real time, real network, shared state.** `sleep`, wall-clock time, live external services, random values without a seed, and order-dependent global state make tests slow and flaky. See [Time and timers](#time-and-timers).

## How to write a useful test

- One test checks one behavior. Its name states the situation and the expected outcome, for example `rejects_order_when_stock_is_insufficient`.
- Structure it as arrange, act, assert. Keep the setup short; move repeated setup into the project's fixtures or builders.
- Assert outcomes and observable effects: returned value, stored state, raised error, sent message. Avoid asserting internal calls unless the call itself is the contract, such as "charges the payment gateway exactly once".
- Replace only system boundaries with fakes: network, clock, randomness, filesystem when slow, third-party services. Prefer a simple in-memory fake over a deep mock chain.
- Cover the boundaries and the failure paths, not only the happy path. Pick one representative per equivalence class plus the edges.
- Keep tests deterministic and isolated: fixed seeds, fixed time, fresh data per test, no reliance on execution order.
- Prove the test can fail. Temporarily break the code under test, or revert the fix, and confirm the test goes red. A test that cannot fail protects nothing.

Before-and-after examples are in [references/examples.md](references/examples.md).

## Time and timers

Never synchronize a test with a fixed pause. `sleep(2)`, `await new Promise(r => setTimeout(r, 1000))`, and `time.sleep` either waste seconds on every run or fail on a slow machine. Their cost multiplies across the whole suite and every CI run.

Replace them in this order of preference:

1. **Injected clock.** Let the code receive a clock, timer, or scheduler. In tests pass a fake and advance it explicitly.
2. **Framework fake timers.** `vi.useFakeTimers()` / `jest.useFakeTimers()` with `advanceTimersByTime`, `time-machine` or `freezegun` in Python, `tokio::time::pause()` with `advance` in Rust, a clock interface in Go.
3. **Wait for the condition, not for the time.** Await the event, promise, channel, or callback. If polling is unavoidable, poll the condition at a short interval with a timeout that serves only as an upper bound.
4. **Isolate real-time tests.** When genuine wall-clock behavior must be verified, put the test in a separate slow or integration group that does not run on every change, and keep it short.

Timeouts are a safety net, not a synchronization mechanism. Debounce, throttle, retry with backoff, TTL caches, scheduled jobs, and expiry logic are all testable in milliseconds with a fake clock.

## Running tests

- While working, run the tests for the area you changed. Use the runner's file or name filter.
- Run the full relevant suite before declaring the task done.
- A flaky test is a defect. Do not rerun it until it turns green; find the cause, usually time, ordering, shared state, or an unawaited operation.
- Report failures honestly with the output. Do not hide a failing test behind `skip` without telling the user.

## Pruning the suite

Fewer good tests make a better codebase than many weak ones. Each change adds a few tests, and agents change code often, so weak and outdated tests pile up within days. Judge when to clean up by what has accumulated, not by how much time has passed.

**Cleanup is not triggered by a single step.** Writing or changing tests for a task is not a reason to start a cleanup. Whether to clean up is decided by the orchestrator: the agent that plans and coordinates the overall work. When there is no separate orchestrator, that is the agent leading the whole task. A subagent doing one step never starts a cleanup; if it sees signs of accumulation, it mentions them in its report.

**During ordinary work**, only remove or rewrite tests that the current change itself invalidated: tests of a deleted function, a removed feature, or behavior that was intentionally changed. That is part of the change, not a cleanup.

**Signs that tests have accumulated:**

- one behavior is covered by several tests, or the area has many more tests than distinct behaviors;
- the test file has grown faster than the code it tests, or rivals it in size;
- recent changes kept editing existing tests only to keep them passing, which shows the tests are tied to implementation, not behavior;
- you are about to add a test and find near-copies of it already there;
- the suite or the area takes noticeably longer to run than before, or a few slow tests dominate the run time;
- tests in the area fail intermittently.

**How the orchestrator decides.** Weigh these signs together with the state of the work: a feature has just been finished, the project has become dense, or many iterations have passed over the same code. A good moment is between tasks, never in the middle of one. Then act by the size of the project:

- **Small or personal project.** The orchestrator may start a cleanup on its own when it judges it useful. Mention it in the report afterwards.
- **Large, complex, or heavy codebase.** Ask the user first, naming the area and the signs you saw. Do not clean up until the user agrees.
- **The user asked for a cleanup.** Do it, whatever the project size.

**How to clean up:**

1. Measure first: total run time and the slowest tests from the runner's durations report.
2. Find candidates: tests of removed or changed behavior, duplicates, implementation mirrors, constant and literal checks, oversized snapshots, timer-based waits.
3. Delete or merge them. Rewrite timer-based tests using [Time and timers](#time-and-timers). Keep at least one test for each behavior that still matters; deleting coverage of live, risky behavior is not cleanup.
4. Run the suite again and compare time and results.
5. Keep cleanup in its own commit, separate from feature work, so it can be reviewed and reverted on its own.

## Report

State briefly which behaviors are now covered, which tests were removed or merged and why, and run time before and after when it changed. Mention any test that is skipped, slow by necessity, or could not be run. Do not present the number of added tests as the result.

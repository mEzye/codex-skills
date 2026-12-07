# Test craft examples

Short before-and-after pairs. Adapt them to the project's framework and conventions.

## Constant check → behavior check

Bad: breaks on any wording edit, never catches a logic bug.

```ts
it("has correct error message", () => {
  expect(ERRORS.OUT_OF_STOCK).toBe("Item is out of stock");
});
```

Good: checks the rule that uses the value.

```ts
it("rejects an order when stock is insufficient", () => {
  const inventory = new Inventory({ sku1: 1 });
  expect(() => placeOrder(inventory, { sku: "sku1", qty: 2 })).toThrow(OutOfStockError);
  expect(inventory.count("sku1")).toBe(1);
});
```

## Implementation mirror → outcome

Bad: asserts internal steps; any refactor breaks it, a wrong total passes.

```python
def test_total(mocker):
    calc = mocker.spy(pricing, "_apply_discount")
    order_total(cart)
    calc.assert_called_once()
```

Good: asserts the result for a meaningful case.

```python
def test_discount_applies_above_threshold():
    cart = Cart(items=[Item(price=60), Item(price=50)])
    assert order_total(cart, discount_threshold=100, discount=0.1) == 99
```

## Mock testing a mock → fake at the boundary

Bad: the test only verifies its own setup.

```ts
const repo = { find: vi.fn().mockResolvedValue({ id: 1, name: "A" }) };
expect(await repo.find(1)).toEqual({ id: 1, name: "A" });
```

Good: a small in-memory fake, real code under test.

```ts
const repo = new InMemoryUserRepo([{ id: 1, name: "A", active: false }]);
await activateUser(repo, 1);
expect((await repo.find(1))?.active).toBe(true);
```

## `sleep` → fake timers

Bad: adds a full second to every run and still flakes on a slow CI.

```ts
it("debounces saves", async () => {
  editor.type("a"); editor.type("b");
  await new Promise((r) => setTimeout(r, 1000));
  expect(save).toHaveBeenCalledTimes(1);
});
```

Good: runs in milliseconds, exact timing.

```ts
beforeEach(() => vi.useFakeTimers());
afterEach(() => vi.useRealTimers());

it("debounces saves", () => {
  editor.type("a"); editor.type("b");
  vi.advanceTimersByTime(499);
  expect(save).not.toHaveBeenCalled();
  vi.advanceTimersByTime(1);
  expect(save).toHaveBeenCalledTimes(1);
});
```

Jest uses the same shape with `jest.useFakeTimers()` and `jest.advanceTimersByTime()`.

## TTL cache with an injected clock (Python)

Bad:

```python
def test_cache_expires():
    cache = TtlCache(ttl=2)
    cache.set("k", 1)
    time.sleep(2.1)
    assert cache.get("k") is None
```

Good: the cache takes a clock; the test controls it.

```python
class FakeClock:
    def __init__(self, now=0.0): self.now = now
    def __call__(self): return self.now

def test_cache_expires_after_ttl():
    clock = FakeClock()
    cache = TtlCache(ttl=2, clock=clock)
    cache.set("k", 1)
    clock.now = 1.99
    assert cache.get("k") == 1
    clock.now = 2.0
    assert cache.get("k") is None
```

When the code reads time directly and cannot take a clock yet, `time-machine` (`with time_machine.travel(start, tick=False) as t: t.shift(2)`) or `freezegun` (`with freeze_time(start) as f: f.tick(2)`) can control it.

## Retry with backoff (Rust, tokio)

```rust
#[tokio::test(start_paused = true)] // requires tokio's "test-util" feature
async fn retries_three_times_then_fails() {
    let svc = FlakyService::failing_always();
    let task = tokio::spawn(fetch_with_retry(svc.clone(), 3));
    tokio::time::advance(Duration::from_secs(10)).await;
    assert!(task.await.unwrap().is_err());
    assert_eq!(svc.calls(), 3);
}
```

With a paused clock, tokio also auto-advances when all tasks are idle, so the backoff sleeps cost no real time.

## Clock interface (Go)

```go
type Clock interface{ Now() time.Time }

type fakeClock struct{ t time.Time }
func (f *fakeClock) Now() time.Time { return f.t }

func TestTokenExpires(t *testing.T) {
    clk := &fakeClock{t: time.Unix(0, 0)}
    tok := NewToken(clk, time.Hour)
    clk.t = clk.t.Add(time.Hour)
    if tok.Valid() {
        t.Fatal("token should expire after its lifetime")
    }
}
```

## Waiting for a condition instead of a pause

When the operation is truly asynchronous and has no event to await, poll the condition with a short interval and treat the timeout as an upper bound only.

```ts
await vi.waitFor(() => expect(queue.processed).toBe(3), { timeout: 2000, interval: 20 });
```

```python
def wait_until(cond, timeout=2.0, interval=0.02):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if cond():
            return
        time.sleep(interval)
    raise AssertionError("condition not met in time")
```

The test finishes as soon as the condition holds; the timeout only matters when something is broken.

## Bulk parametrization → equivalence classes and edges

Bad: fifty rows from 1 to 50, all the same class.

Good: one value per class plus the boundaries.

```python
@pytest.mark.parametrize("age, allowed", [
    (-1, False),   # invalid
    (0, False),    # lower edge
    (17, False),   # just below the limit
    (18, True),    # limit
    (120, True),   # upper plausible edge
])
def test_age_gate(age, allowed):
    assert can_register(age) is allowed
```

## Cleanup checklist

Find the slowest tests first:

| Runner | Command |
| --- | --- |
| pytest | `pytest --durations=20` |
| Vitest | `vitest run --reporter=verbose` (per-test durations) |
| Jest | `jest --verbose` |
| cargo | `cargo nextest run` (per-test times), or `cargo test -- -Z unstable-options --report-time` on nightly |
| Go | `go test -v ./...` (per-test times), `go test -json` for tooling |

Then look for:

- tests that reference removed functions, flags, endpoints, or fields;
- several tests asserting the same behavior;
- tests that only check constants, literals, or exact messages;
- tests that assert internal calls instead of outcomes;
- snapshots nobody reviews;
- `sleep`, `setTimeout`, real network, and wall-clock reads;
- skipped tests with no reason or an outdated one.

Delete or merge, rewrite timer-based tests with a fake clock, keep at least one test per live behavior, rerun, and compare run time. Commit the cleanup separately from feature work.

---
name: generate-tests
description: >
  Generates comprehensive test suites covering happy paths, edge cases, and failure scenarios.
  Use this skill whenever the user asks to generate tests, write tests, create test cases, add test coverage,
  write unit tests, integration tests, or end-to-end tests. Also trigger when the user says things like
  "test this function", "I need tests for", "add tests", "cover this code", "increase coverage",
  "write specs for", "create test suite", or mentions anything about testing a feature, module, or API.
  Trigger even when the user just shares code and asks "can you test this" or "make sure this works".
  This skill saves ~17 minutes per feature by generating a complete test suite instead of writing tests one by one.
---

# Generate-Tests

Generates production-quality test suites that go beyond basic assertions. The key insight: most bugs live
at boundaries and in unexpected states, not in the happy path. This skill ensures every function gets tested
where it actually breaks.

## Workflow

When the user provides code to test, follow this sequence:

### Step 1: Analyze the code

Before writing a single test, understand what you're testing:

1. **Identify the public API surface** — what functions/methods/endpoints are exposed? These are your test targets.
2. **Map the input space** — for each parameter: what types does it accept? What are the boundaries? What's the valid range?
3. **Trace the decision paths** — follow every `if`, `switch`, `try/catch`, early return. Each branch is a test case.
4. **Find the side effects** — database writes, API calls, file system operations, event emissions. Each needs verification.
5. **Identify dependencies** — what needs to be mocked? What's the minimal setup?

Present this analysis briefly to the user before writing tests so they can course-correct early.

### Step 2: Generate the test suite

Organize tests into three tiers:

#### Tier 1: Happy Path (the "it works" tests)
These confirm the primary use cases work correctly. For each public function:
- Test with typical, expected inputs
- Verify the return value matches expectations
- Verify side effects happened correctly (DB writes, API calls, etc.)
- Test the most common workflow end-to-end

Keep happy path tests simple and readable. They're the documentation of how the code is supposed to be used.

#### Tier 2: Edge Cases (the "what about..." tests)
This is where most bugs hide. For each input parameter, test:

**Boundary values**
- Zero, one, max, max+1
- Empty string, single char, very long string
- Empty array, single element, large collection
- First and last element operations
- Date boundaries (midnight, DST transitions, leap years, epoch)

**Type boundaries**
- null, undefined, NaN, Infinity
- Wrong types (string where number expected, object where array expected)
- Unicode, special characters, emoji in strings
- Negative numbers where only positive expected
- Floating point precision (0.1 + 0.2)

**State boundaries**
- First call vs subsequent calls
- Concurrent access
- Already initialized / not yet initialized
- Cache hit vs cache miss

**Combination cases**
- Multiple optional parameters: all provided, none provided, partial combinations
- Interactions between parameters that might conflict

#### Tier 3: Failure Scenarios (the "when things go wrong" tests)
Test that failures are handled gracefully:

- Network timeouts and connection failures
- Database errors (connection lost, constraint violations, deadlocks)
- Invalid input validation (does it throw the right error with the right message?)
- Permission/auth failures
- Resource exhaustion (disk full, memory limits)
- Dependency service returning unexpected responses (500s, malformed JSON, empty body)
- Partial failures in batch operations

For each failure, verify:
- The error is caught (not propagated as an unhandled rejection)
- The error message is useful for debugging
- Partial state is cleaned up (no half-written records)
- The system can recover (next call still works)

### Step 3: Write the tests

**Naming convention**: Test names should read like specifications.
```
// Bad
test('processOrder')

// Good
test('processOrder rejects orders with zero quantity and returns INVALID_QUANTITY error')
```

**Structure each test with Arrange-Act-Assert (AAA)**:
```
// Arrange: set up the test data and mocks
// Act: call the function under test
// Assert: verify the outcome
```

**Test isolation**: Each test must be independent. No test should depend on another test's execution or state.
Use `beforeEach` for shared setup, and reset all mocks between tests.

**Mock strategy**:
- Mock external services (APIs, databases, file system) — never make real network calls in unit tests
- Don't mock the thing you're testing
- Prefer dependency injection over module mocking when possible
- Use realistic mock data, not just `"test"` and `123`

**Framework detection**: Detect the project's testing framework from config files (package.json, pytest.ini,
go.mod, etc.) and use it. Common frameworks:
- JavaScript/TypeScript: Jest, Vitest, Mocha
- Python: pytest, unittest
- Go: testing package
- Java: JUnit
- Rust: built-in #[test]
- Ruby: RSpec, Minitest

If no framework is detected, ask the user or recommend one based on the language.

## Output format

Deliver the test file(s) ready to run. Include:

1. **Test summary** at the top (as a comment):
   - Total test count
   - Breakdown by tier (happy path / edge cases / failures)
   - Coverage targets (which functions/branches are covered)

2. **The tests themselves**, organized by:
   - Group by function/method under test using `describe` blocks (or equivalent)
   - Within each group, order: happy path → edge cases → failures
   - Add brief comments for non-obvious test cases explaining *why* this case matters

3. **Setup instructions** if any dependencies need to be installed or configured.

## Guidelines

- Aim for meaningful coverage, not 100% line coverage. Testing trivial getters/setters is noise.
- Each test should fail for exactly one reason. If a test can fail for multiple reasons, split it.
- Tests are code too — keep them DRY where it helps, but prioritize readability over abstraction. A little
  repetition in tests is better than an abstraction that makes them hard to understand.
- Generate realistic test data. Use factories or builders for complex objects.
- If the function has known bugs or TODOs, write tests that expose them (marked as expected failures or skipped
  with a note explaining why).
- Include performance-sensitive tests as comments or marked as "optional" — they're useful but flaky in CI.

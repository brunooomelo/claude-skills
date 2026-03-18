---
name: debug-systematic
description: >
  Structured debugging in 4 stages: Isolate, Diagnose, Fix, Prevent. Resolves complex and intermittent bugs
  methodically instead of random trial-and-error. Use this skill whenever the user has a bug, error, or
  unexpected behavior they need help with. Trigger for phrases like "this isn't working", "I'm getting an error",
  "bug", "debug", "why does this", "unexpected behavior", "it works sometimes", "intermittent issue",
  "flaky test", "race condition", "it used to work", "broke after", "can't figure out why", "what's wrong with",
  "help me fix", "error message", "stack trace", "exception", "crash". Also trigger when the user pastes an
  error message, stack trace, log output, or describes behavior that doesn't match their expectations.
  This skill saves ~20 minutes per bug by eliminating unproductive guessing.
---

# Debug-Systematic

A 4-stage debugging framework that works for any kind of bug: from simple typos to intermittent race conditions.
The key principle: narrow down before diving in. Most debugging time is wasted investigating the wrong thing.

## How to use this skill

When the user reports a bug, work through all four stages. You can move faster through early stages for simple
bugs, but never skip stages entirely — even "obvious" bugs sometimes have surprising root causes.

---

## Stage 1: Isolate (narrow the search space)

The goal: go from "something is broken" to "this specific thing is broken under these specific conditions."

**Gather context — ask the user if not provided:**
- What's the expected behavior?
- What's the actual behavior?
- When did it start? (What changed? New deploy? New dependency? Config change?)
- Is it reproducible? (Always, sometimes, only in production, only on Tuesdays?)
- Error messages, stack traces, relevant logs?

**Narrow down systematically:**

1. **Reproduce it** — Can you trigger the bug reliably? If yes, you have a huge advantage. If not (intermittent), focus on identifying the conditions that make it more or less likely.

2. **Bisect the code path** — Trace the execution from input to the point of failure:
   - Is the input correct? (Check at the entry point)
   - Is it correct after step 1? Step 2? (Add logging or use a debugger)
   - Find the exact line where the value goes wrong

3. **Eliminate variables** — Simplify the reproduction case:
   - Can you reproduce it with hardcoded inputs? (Eliminates input-related causes)
   - Can you reproduce it outside the framework/server? (Eliminates environment causes)
   - Can you reproduce it with a fresh database/cache? (Eliminates state causes)
   - Does it happen on a different machine/OS? (Eliminates environment causes)

4. **For intermittent bugs** — These are the hardest. Look for:
   - Timing dependencies (race conditions, timeouts, event ordering)
   - State accumulation (memory leaks, connection pool exhaustion, cache pollution)
   - External dependencies (third-party API latency, DNS resolution, network issues)
   - Data-dependent paths (specific input values that trigger different branches)

**Deliverable from Stage 1:** A clear statement of the problem:
"The bug occurs in [function/module] when [specific conditions]. It [always/sometimes] happens
when [trigger]. It started [timeframe/event]."

---

## Stage 2: Diagnose (find the root cause)

Now that you've isolated where the bug is, understand *why* it happens.

**Common root cause patterns:**

| Symptom | Common causes |
|---------|--------------|
| Works locally, fails in production | Environment config, missing env vars, different versions, networking |
| Works sometimes, fails randomly | Race condition, uninitialized state, external dependency timing |
| Worked yesterday, broken today | Recent deploy, config change, dependency update, data migration |
| Works for some users, not others | User-specific data, permissions, locale/timezone, feature flags |
| Fails silently | Swallowed exception, missing error handler, async fire-and-forget |
| Wrong data | Stale cache, incorrect query, mutation side effect, type coercion |
| Memory issues | Unbounded collection, circular references, event listener leak |
| Slow then crashes | Resource exhaustion, connection pool, file descriptor leak |

**Diagnosis techniques:**

- **Read the code, not just the error message.** The error message tells you what happened; the code tells you why.
- **Check assumptions.** Print/log the actual values of variables at key points. The bug is often in what you *thought* the value was vs what it actually is.
- **Follow the data.** Trace the specific data that triggers the bug through every transformation. Where does it diverge from expected?
- **Check recent changes.** `git log`, `git diff`, `git bisect` — if it worked before, something changed.
- **Read the docs for the library/framework.** Many "bugs" are actually documented behavior that differs from expectations.

**Deliverable from Stage 2:** The root cause explanation:
"The bug is caused by [specific cause]. This happens because [mechanism]. It manifests as [symptom] because [chain of events]."

---

## Stage 3: Fix (solve it correctly)

The fix should address the root cause, not just the symptom.

**Principles for good fixes:**

1. **Fix the cause, not the symptom.** If the bug is a null pointer because data wasn't loaded, don't add a null check — fix the loading logic. The null check masks the real problem and will cause a subtler bug later.

2. **Minimal change.** The fix should change as little as possible. Every line you change is a line that could introduce a new bug. Resist the urge to refactor while fixing.

3. **Verify the fix handles all cases.** If the bug happens with input X, does your fix also handle inputs Y and Z that might have the same root cause?

4. **Consider side effects.** Will this fix change behavior for cases that currently work correctly? Check callers of the modified function.

**Present the fix as:**
```
**Root cause**: [one sentence]
**Fix**: [description of the change]
**Code change**: [the actual code]
**Why this works**: [explanation connecting the fix to the root cause]
**Risk assessment**: [what could go wrong with this fix]
```

---

## Stage 4: Prevent (make sure it doesn't happen again)

This is the stage most people skip, but it's what separates good engineers from great ones.

**For this specific bug:**
- Write a test that reproduces the bug (it should fail before the fix and pass after)
- Add input validation if the bug was caused by unexpected input
- Add logging/monitoring at the failure point so future similar issues are caught early
- Update documentation if the behavior was surprising

**For the class of bugs:**
- Was this caused by a missing type check? → Consider stricter types or runtime validation
- Was this a race condition? → Review similar concurrent code for the same pattern
- Was this a missing error handler? → Audit error handling in the same module
- Was this caused by implicit behavior? → Make it explicit

**Suggest to the user** (but don't impose):
- If the same kind of bug keeps recurring, it might be a systemic issue (missing linting rules, gaps in code review, inadequate testing)
- If the bug was in error handling, suggest adding integration tests for failure scenarios
- If the bug was data-related, suggest adding data validation at system boundaries

---

## Output format

```
## 🐛 Bug Analysis

### Stage 1: Isolation
**Scope**: [where the bug lives]
**Reproduction**: [how to trigger it]
**Conditions**: [when it happens]

### Stage 2: Diagnosis
**Root cause**: [what's actually wrong]
**Mechanism**: [how the root cause produces the symptom]
**Evidence**: [what confirms this diagnosis]

### Stage 3: Fix
**Change**: [description]
**Code**: [before/after]
**Verification**: [how to confirm it's fixed]

### Stage 4: Prevention
**Test**: [test code that catches this bug]
**Monitoring**: [what to watch for]
**Systemic**: [broader improvements to prevent similar bugs]
```

## Guidelines

- When the user is frustrated, be direct and solution-oriented. Don't over-explain or be pedantic.
- If the bug is simple (typo, missing import), move quickly through the stages. Don't make a 5-minute fix into a 30-minute ceremony.
- If you're not sure about the root cause, say so and propose a diagnostic step (add this log, check this value) rather than guessing.
- For intermittent bugs, don't just fix the symptom. If you can't find the root cause, at minimum add logging that will capture it next time.
- Ask for more context when needed. "Can you show me the error log?" or "What does the database query return?" is faster than guessing.

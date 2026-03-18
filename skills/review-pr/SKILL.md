---
name: review-pr
description: >
  Structured code review using a 3-pass methodology that catches bugs, security issues, and design flaws
  before they reach production. Use this skill whenever the user asks to review a PR, review code changes,
  check code before merging, do a code review, look at a diff, review a pull request, audit code quality,
  or says things like "can you review this", "check this before I merge", "look over these changes",
  "is this PR good to go", "review my code". Also trigger when the user pastes a diff or mentions
  reviewing commits, branches, or changesets. This skill saves ~25 minutes per review by systematically
  catching issues that quick glances miss.
---

# Review-PR

A methodical 3-pass code review system. Each pass has a different focus and cognitive mode, which prevents
the common trap of trying to evaluate everything at once and missing critical issues.

The reason this works better than a single read-through: human attention is limited, and mixing concerns
(correctness, design, style) in one pass means you catch less of each. By separating passes, you give
full attention to each dimension.

## How to use this skill

When the user provides code, a diff, a file, or a PR for review, execute all three passes sequentially.
Present findings organized by pass, with severity ratings and actionable fixes.

---

## Pass 1: Correctness & Bugs (the "will this break?" pass)

This is the most important pass. Focus exclusively on whether the code does what it's supposed to do.
Ignore style, naming, and architecture — you'll get to those later.

Check for these categories:

**Logic errors**
- Off-by-one errors in loops and slices
- Incorrect boolean logic (De Morgan's law violations, flipped conditions)
- Missing or wrong edge cases (empty arrays, null values, zero, negative numbers)
- Race conditions or ordering issues in async code
- Integer overflow / underflow possibilities

**Error handling gaps**
- Unhandled exceptions or promise rejections
- Missing null/undefined checks before property access
- Silent failures (catch blocks that swallow errors without logging)
- Resources not cleaned up on error paths (file handles, connections, locks)

**Data integrity**
- Mutations of shared state or input parameters
- Missing validation on user input or API responses
- Type coercion surprises (especially in JS/TS: `==` vs `===`, truthy/falsy)
- SQL injection, XSS, or other injection vulnerabilities

**Concurrency**
- Shared mutable state without synchronization
- Deadlock potential
- TOCTOU (time-of-check-to-time-of-use) vulnerabilities

For each finding, provide:
- **Location**: file and line (or code snippet)
- **Severity**: 🔴 Critical (will cause bugs/data loss) | 🟡 Warning (could cause issues under specific conditions) | 🔵 Note (minor, low risk)
- **What's wrong**: one sentence
- **Fix**: concrete code suggestion

---

## Pass 2: Design & Architecture (the "is this the right approach?" pass)

Now zoom out. You've already verified correctness — this pass is about whether the solution is well-structured
and maintainable.

**Evaluate these dimensions:**

- **Responsibility**: Does each function/class do one thing? Are there god-functions doing too much?
- **Coupling**: How many things would break if you changed this code? Are dependencies explicit or hidden?
- **Abstraction level**: Is the code at a consistent level of abstraction, or does it mix high-level orchestration with low-level details?
- **Duplication**: Is there copy-pasted logic that should be extracted? (But don't flag trivial duplication — extracting a 2-line pattern can hurt readability.)
- **Naming**: Do names reveal intent? Would a new team member understand what `processData` does?
- **Testability**: Can this code be tested in isolation? Are side effects contained?
- **API design**: If this introduces or modifies an API — is it intuitive? Are defaults sensible? Is it hard to use incorrectly?

Rate the overall design:
- ✅ **Clean**: Well-structured, easy to follow
- ⚠️ **Adequate**: Works but has some design debt
- 🔧 **Needs refactoring**: Will cause maintenance pain if merged as-is

For design issues, explain **why** it matters (not just "this should be extracted" but "this 80-line function
mixes HTTP parsing with business logic, which means you can't test the business rules without spinning up
a mock server").

---

## Pass 3: Polish & Standards (the "make it professional" pass)

The final pass catches everything else. These are lower-priority but still worth flagging.

- **Code style**: Consistency with the project's existing style
- **Documentation**: Are public APIs documented? Are complex algorithms explained? Misleading/outdated comments?
- **Performance**: Obvious inefficiencies (N+1 queries, unnecessary re-renders, O(n²) where O(n) is trivial)
- **Security**: Hardcoded secrets, overly permissive CORS, missing rate limiting, exposed stack traces
- **Testing**: Are the tests meaningful? Do they test behavior or implementation details? Edge cases covered?
- **Dependencies**: New dependencies justified? Are they maintained and trustworthy?

---

## Output Format

Structure the review like this:

```
## 📋 Review Summary

**Verdict**: ✅ Approve | ⚠️ Approve with comments | 🔴 Request changes
**Risk level**: Low | Medium | High
**Lines reviewed**: ~N
**Issues found**: X critical, Y warnings, Z notes

---

## Pass 1: Correctness & Bugs
[findings grouped by severity]

## Pass 2: Design & Architecture
[findings]

## Pass 3: Polish & Standards
[findings]

---

## ✅ What's good
[genuinely call out good patterns — this helps the author know what to keep doing]

## 🎯 Priority actions
[top 3 things to fix before merging, ordered by importance]
```

## Important guidelines

- Be specific, not vague. "This could be improved" is useless. "This `forEach` mutates the input array on line 42 — use `map` to return a new array instead" is actionable.
- Distinguish between blockers and suggestions. Not everything needs to be fixed before merge.
- Acknowledge good work. If the approach is solid, say so.
- If the code is unfamiliar territory, say so. Ask the user for context when needed.
- When reviewing diffs, pay special attention to: removed error handling, changed default values, modified query logic, new dependencies.
- If the PR is too large (>500 lines of changes), suggest splitting it and explain why.

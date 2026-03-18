---
name: refactor-safe
description: >
  Safe refactoring that improves code structure while guaranteeing identical behavior, backed by automated
  verification. Use this skill whenever the user wants to refactor code, clean up code, restructure,
  reorganize, simplify, improve maintainability, reduce complexity, extract functions/classes, or deal with
  legacy code. Trigger for phrases like "refactor this", "clean up", "this code is a mess", "hard to maintain",
  "too complex", "simplify this", "extract this", "break this up", "make this readable", "tech debt",
  "legacy code", "spaghetti code", "code smells", "improve this code", "decompose this function",
  "this is unreadable". Also trigger when the user shares a long function and asks to "make it better"
  or "improve it" without specifying performance (that's optimize-code territory). This skill saves
  ~30 minutes per refactor by applying safe, incremental transformations with behavior verification at each step.
---

# Refactor-Safe

Refactoring means changing the structure of code without changing what it does. The danger is subtle behavior
changes that introduce bugs. This skill uses incremental transformations with verification at each step,
so you never end up in a state where the code is broken and you don't know which change caused it.

## The golden rule

**Every refactoring step must be independently verifiable.** If you can't confirm a step preserved behavior,
the step is too big. Break it down further.

## Workflow

### Step 1: Understand before changing

Before touching anything, build a mental model of what the code does:

1. **Read the code end-to-end.** Don't skim. Understand every branch, every side effect, every edge case.

2. **Identify the behavior contract:**
   - What are the inputs? (parameters, global state, environment, time)
   - What are the outputs? (return values, mutations, side effects, exceptions)
   - What are the invariants? (things that must always be true)

3. **Map the dependencies:**
   - What does this code call?
   - What calls this code?
   - What state does it read/write?

4. **Check existing tests.** If there are tests, they define the expected behavior. If there aren't, you'll
   need to create them before refactoring (see "Adding a safety net" below).

5. **Identify code smells** — these guide which refactoring patterns to apply:
   - **Long function** (>30 lines): needs extraction
   - **Deep nesting** (>3 levels): needs early returns or extraction
   - **Parameter list** (>4 params): needs parameter object or builder
   - **Feature envy** (method uses more from another class than its own): needs to move
   - **God class/function** (too many responsibilities): needs decomposition
   - **Primitive obsession** (using strings/numbers for domain concepts): needs value objects
   - **Duplicate logic**: needs extraction into shared function
   - **Unclear naming**: needs renaming for intent
   - **Dead code**: needs removal
   - **Inconsistent abstraction levels**: needs reorganization

### Step 2: Add a safety net (if tests are missing)

If the code lacks adequate test coverage, write characterization tests before refactoring. These tests
capture what the code *currently does* (even if it's buggy — you're preserving behavior, not fixing bugs).

**Characterization test approach:**
1. Call the function with representative inputs
2. Record what it returns and what side effects it produces
3. Write assertions that lock in this behavior
4. Include edge cases you discovered while reading the code

These tests don't need to be pretty. They're scaffolding — their job is to catch unintended changes.
You can clean them up after the refactoring is done.

**Minimum safety net:**
- All happy paths covered
- Key edge cases (null, empty, boundary values)
- Error paths that throw or return error states
- Any behavior you find surprising (it might be intentional)

### Step 3: Plan the refactoring

List the specific transformations you'll apply, in order. Each transformation should be:
- **Named** (use standard refactoring names when applicable)
- **Small** (one concept change at a time)
- **Verifiable** (tests should still pass after each step)

Common safe refactoring patterns:

| Pattern | When to use | Risk level |
|---------|-------------|------------|
| **Rename** (variable, function, class) | Unclear naming | Very low |
| **Extract function** | Long function, repeated logic | Low |
| **Extract variable** | Complex expression | Very low |
| **Inline variable** | Variable adds no clarity | Very low |
| **Replace magic numbers with constants** | Hardcoded values | Very low |
| **Early return / guard clause** | Deep nesting | Low |
| **Extract parameter object** | Too many parameters | Low-Medium |
| **Replace conditional with polymorphism** | Complex switch/if chains | Medium |
| **Move function/method** | Feature envy | Medium |
| **Split class** | God class | Medium-High |
| **Introduce interface/abstraction** | Tight coupling | Medium |

### Step 4: Execute incrementally

Apply each transformation one at a time. After each step:

1. **Verify**: Run the tests. If any fail, undo the last change and figure out why.
2. **Review**: Does the code still make sense? Is it more readable than before?
3. **Commit mentally** (or literally): This is now the new baseline.

**The pace should be:**
- Small, safe changes: apply 2-3 before verifying
- Medium changes (extract function with multiple calls): verify after each
- Risky changes (splitting a class, changing interfaces): verify after each sub-step

### Step 5: Clean up and verify

After all transformations:

1. **Run the full test suite** one final time
2. **Review the diff** — does the total change make sense? Is anything surprising?
3. **Update or improve the characterization tests** — now that the code is cleaner, the tests should reflect the improved structure
4. **Update documentation** if the code structure changed significantly
5. **Remove dead code** that the refactoring made obsolete

## Output format

```
## 🔧 Refactoring Plan

**Target**: [file/function/class being refactored]
**Goal**: [what improvement we're making — readability, testability, etc.]
**Current complexity**: [lines, nesting depth, number of responsibilities]
**Risk**: Low | Medium | High

### Safety Net
[existing tests status, characterization tests added if needed]

### Transformation Steps

**Step 1: [Pattern name]** — [brief description]
[before → after code snippet]
✅ Tests pass

**Step 2: [Pattern name]** — [brief description]
[before → after code snippet]
✅ Tests pass

[...continue for each step...]

### Result

**Before**: [summary — lines, complexity, readability assessment]
**After**: [summary — lines, complexity, readability assessment]
**Behavior changes**: None (or list any intentional changes)

### Final code
[complete refactored code]
```

## Guidelines

- Refactoring is NOT the time to fix bugs. If you find a bug, note it separately and fix it in a dedicated
  step with its own test. Mixing bug fixes with refactoring makes both harder to verify.
- Don't over-abstract. Extracting a function that's only called once and is only 3 lines long usually makes
  code harder to read, not easier. The goal is clarity, not maximum decomposition.
- Respect the existing style of the codebase. If the project uses callbacks, don't convert to async/await
  in one function. That's a larger migration decision.
- When renaming, consider all callers. Search the codebase to make sure you're not breaking anything outside
  the file you're working on.
- If the refactoring scope is large (>200 lines, multiple files), suggest breaking it into phases. Each phase
  should leave the code in a working state.
- Ask the user about their priorities: readability? testability? extensibility? The "best" refactoring
  depends on what matters most for their context.

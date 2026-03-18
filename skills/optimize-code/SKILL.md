---
name: optimize-code
description: >
  Analyzes code performance and delivers specific, measurable optimizations with before/after comparisons.
  Use this skill whenever the user mentions slow code, performance issues, optimization, latency, response time,
  throughput, memory usage, CPU usage, load time, or wants to make code faster. Also trigger for phrases like
  "this is slow", "takes too long", "performance bottleneck", "how can I speed this up", "optimize this",
  "reduce load time", "improve performance", "why is this slow", "profiling", or when the user shares code
  and asks about efficiency. Trigger even for implicit performance concerns like "this API takes 3 seconds"
  or "users are complaining about speed". This skill saves ~45 minutes per optimization cycle by providing
  a systematic analysis instead of guesswork.
---

# Optimize-Code

Performance optimization done right: measure first, identify the bottleneck, fix it specifically, verify
the improvement. This skill avoids the common trap of optimizing things that don't matter while ignoring
the real bottleneck.

## The optimization process

### Phase 1: Profile & Measure

Before suggesting any change, understand where time is actually spent. Premature optimization is the root
of all evil — but targeted optimization is engineering.

**Identify the performance target:**
- What is the current performance? (response time, throughput, memory, etc.)
- What's the goal? (e.g., "under 200ms p95" or "handle 1000 req/s")
- Where is it measured? (client-side, server-side, database, network)

**Analyze the code for common bottlenecks:**

1. **Database / I/O bottlenecks** (most common by far)
   - N+1 query patterns (loop doing individual queries instead of batch)
   - Missing indexes on filtered/sorted columns
   - Fetching more data than needed (SELECT * when you need 2 columns)
   - Sequential I/O that could be parallel
   - Missing connection pooling
   - Unoptimized joins or subqueries

2. **Algorithm complexity**
   - O(n²) or worse where O(n) or O(n log n) is possible
   - Repeated computation that could be cached/memoized
   - Unnecessary sorting, filtering, or transformation passes
   - Using the wrong data structure (array lookup where a Set/Map would be O(1))

3. **Network bottlenecks**
   - Too many sequential API calls (waterfall pattern)
   - Large payloads (sending full objects when IDs suffice)
   - Missing compression (gzip/brotli)
   - No caching headers / missing CDN

4. **Memory bottlenecks**
   - Loading entire datasets into memory instead of streaming
   - Accumulating objects without releasing references
   - Deep cloning when shallow copy suffices
   - String concatenation in loops (use builders/arrays)

5. **Frontend-specific**
   - Unnecessary re-renders (missing memoization, unstable references)
   - Large bundle sizes (unused imports, missing code splitting)
   - Layout thrashing (reading and writing DOM in alternation)
   - Unoptimized images/assets
   - Blocking the main thread with synchronous work

6. **Concurrency issues**
   - Not utilizing available parallelism
   - Oversaturating resources (too many concurrent connections)
   - Lock contention
   - Thread pool exhaustion

### Phase 2: Prioritize by impact

Rank the identified bottlenecks using this framework:

| Priority | Impact | Effort | Example |
|----------|--------|--------|---------|
| 🔴 P0 | >50% improvement | Low-Medium | Add missing DB index, fix N+1 |
| 🟡 P1 | 20-50% improvement | Medium | Restructure algorithm, add caching |
| 🔵 P2 | 5-20% improvement | Varies | Parallelize I/O, optimize serialization |
| ⚪ P3 | <5% improvement | Any | Micro-optimizations, minor refactors |

Focus on P0 and P1 first. Don't touch P3 unless everything else is already optimized.

### Phase 3: Implement & Verify

For each optimization, provide:

**1. The problem (what's slow and why)**
```
The /api/orders endpoint makes 1 DB query per order item to fetch product details.
For an order with 50 items, that's 51 queries (1 for order + 50 for products).
At ~5ms per query, that's 255ms just in DB round-trips.
```

**2. The solution (specific code change)**
Show the exact before/after code. Not pseudocode — real, copy-pasteable code.

**3. Expected impact**
Quantify: "Reduces DB queries from N+1 to 2, expected latency drop from ~255ms to ~10ms for
a 50-item order."

**4. Trade-offs**
Every optimization has costs. Be explicit:
- Does it increase memory usage?
- Does it add complexity?
- Does it reduce readability?
- Does it introduce caching invalidation challenges?
- Could it cause issues at different scale?

**5. How to verify**
Provide a concrete way to measure the improvement:
- A profiling command or script
- Key metrics to compare before/after
- Load test parameters if applicable

## Output format

```
## ⚡ Performance Analysis

**Current state**: [what the user reported or what you measured]
**Target**: [goal, if specified]
**Primary bottleneck**: [the #1 thing to fix]

---

### 🔴 P0: [Bottleneck name]
**Impact**: [estimated improvement]
**Problem**: [clear explanation]
**Before**: [code]
**After**: [optimized code]
**Trade-offs**: [what you're giving up]
**Verification**: [how to confirm improvement]

### 🟡 P1: [Next bottleneck]
[same structure]

---

## 📊 Expected total improvement
[summary of cumulative impact if all P0+P1 changes are applied]

## ⚠️ What NOT to optimize
[things that might look slow but don't matter, to prevent the user from wasting time]
```

## Guidelines

- Always ask "does this actually matter?" before optimizing. A function that runs once during startup
  and takes 500ms is rarely worth optimizing. A function that runs per-request and takes 50ms might be critical.
- Prefer algorithmic improvements over micro-optimizations. Changing O(n²) to O(n log n) beats any
  amount of loop unrolling.
- Consider caching carefully. It solves many performance problems but creates invalidation problems.
  Only suggest caching when the data is read-heavy and staleness is acceptable.
- When suggesting async/parallel execution, verify there are no ordering dependencies.
- Don't sacrifice correctness for performance. If an optimization changes behavior, flag it clearly.
- For database optimizations, always consider the query plan (EXPLAIN) and index impact on write performance.

# Claude Skills

Custom skills and agent definitions for [Claude Code](https://claude.com/claude-code).

## Skills

| Skill | Description |
|-------|-------------|
| **optimize-code** | Performance analysis with prioritized, measurable optimizations |
| **review-pr** | 3-pass structured code review (correctness → design → polish) |
| **refactor-safe** | Incremental refactoring with behavior verification at each step |
| **debug-systematic** | 4-stage debugging: Isolate → Diagnose → Fix → Prevent |
| **generate-tests** | Comprehensive test generation (happy path, edge cases, failures) |

### External Skills (referenced, not bundled)

| Skill | Source |
|-------|--------|
| **seo-audit** | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) |
| **vercel-react-best-practices** | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) |

## Installation

```bash
git clone https://github.com/brunooomelo/claude-skills.git ~/claude-skills
cd ~/claude-skills
chmod +x install.sh
./install.sh
```

The install script:
1. Creates symlinks from `~/.claude/skills/` → this repo for each custom skill
2. Clones external skill repos and symlinks them too
3. Detects existing non-symlink directories and warns instead of overwriting

## Updating

```bash
cd ~/claude-skills
git pull
./install.sh   # also pulls latest external skills
```

## Editing Skills

Skills are edited directly in this repo. Since `~/.claude/skills/` entries are symlinks, changes are reflected immediately in Claude Code — no reinstall needed.

## Structure

```
skills/              # Custom skill definitions (SKILL.md files)
agents/              # Future: custom agent definitions
external-skills.json # References to external skill repos
install.sh           # Symlink installer
```

#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_SKILLS_DIR="$HOME/.claude/skills"
EXTERNAL_DIR="$REPO_DIR/external"

echo "=== Claude Skills Installer ==="
echo "Repo: $REPO_DIR"
echo ""

# --- 1. Link custom skills ---
echo ">> Linking custom skills to $CLAUDE_SKILLS_DIR ..."
mkdir -p "$CLAUDE_SKILLS_DIR"

for skill_dir in "$REPO_DIR"/skills/*/; do
  skill_name="$(basename "$skill_dir")"
  target="$CLAUDE_SKILLS_DIR/$skill_name"

  if [ -L "$target" ]; then
    current="$(readlink "$target")"
    if [ "$current" = "$skill_dir" ] || [ "$current" = "${skill_dir%/}" ]; then
      echo "  ✓ $skill_name (symlink already correct)"
      continue
    fi
    echo "  ↻ $skill_name (updating symlink)"
    rm "$target"
  elif [ -e "$target" ]; then
    echo "  ⚠ $skill_name exists and is not a symlink — skipping (back up and remove manually)"
    continue
  fi

  ln -s "${skill_dir%/}" "$target"
  echo "  ✓ $skill_name → linked"
done

echo ""

# --- 2. Clone and link external skills ---
echo ">> Setting up external skills ..."
mkdir -p "$EXTERNAL_DIR"

# Parse external-skills.json (requires python3 or jq)
if command -v jq &>/dev/null; then
  PARSER="jq"
elif command -v python3 &>/dev/null; then
  PARSER="python3"
else
  echo "  ⚠ Neither jq nor python3 found — skipping external skills"
  PARSER=""
fi

if [ -n "$PARSER" ] && [ -f "$REPO_DIR/external-skills.json" ]; then
  if [ "$PARSER" = "jq" ]; then
    skills=$(jq -r '.skills | to_entries[] | "\(.key)|\(.value.sourceUrl)|\(.value.skillPath)"' "$REPO_DIR/external-skills.json")
  else
    skills=$(python3 -c "
import json, sys
with open('$REPO_DIR/external-skills.json') as f:
    data = json.load(f)
for name, info in data['skills'].items():
    print(f\"{name}|{info['sourceUrl']}|{info['skillPath']}\")
")
  fi

  while IFS='|' read -r name url skill_path; do
    repo_name="$(basename "$url" .git)"
    clone_dir="$EXTERNAL_DIR/$repo_name"

    if [ -d "$clone_dir" ]; then
      echo "  ↻ $name — pulling latest ..."
      git -C "$clone_dir" pull --quiet 2>/dev/null || echo "    ⚠ pull failed, using existing"
    else
      echo "  ⬇ $name — cloning $url ..."
      git clone --quiet "$url" "$clone_dir" 2>/dev/null || { echo "    ⚠ clone failed — skipping"; continue; }
    fi

    target="$CLAUDE_SKILLS_DIR/$name"
    source_dir="$clone_dir/$skill_path"

    if [ ! -d "$source_dir" ]; then
      echo "    ⚠ skill path $skill_path not found in repo — skipping"
      continue
    fi

    if [ -L "$target" ]; then
      rm "$target"
    elif [ -e "$target" ]; then
      echo "    ⚠ $name exists and is not a symlink — skipping"
      continue
    fi

    ln -s "$source_dir" "$target"
    echo "  ✓ $name → linked"
  done <<< "$skills"
fi

echo ""
echo "=== Done ==="
echo "Verify with: ls -la $CLAUDE_SKILLS_DIR"

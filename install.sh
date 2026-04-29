#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

usage() {
  echo "Usage: $0 <project-path> <target> [target...]"
  echo "       $0 --uninstall <project-path> <target> [target...]"
  echo ""
  echo "Targets: kiro, codex, gemini"
  exit 1
}

UNINSTALL=false
if [[ "${1:-}" == "--uninstall" ]]; then
  UNINSTALL=true
  shift
fi

[[ $# -lt 2 ]] && usage

PROJECT="$(cd "$1" && pwd)"
shift
TARGETS=("$@")

# --- Process each target ---

for TARGET in "${TARGETS[@]}"; do

case "$TARGET" in
  kiro)
    AGENTS_DEST="$PROJECT/.kiro/agents"
    SKILLS_DEST="$PROJECT/.kiro/skills"
    RESOURCES_DEST="$PROJECT/.agents/resources"
    AGENT_EXT="json"
    ;;
  codex)
    AGENTS_DEST="$PROJECT/.codex/agents"
    SKILLS_DEST="$PROJECT/.agents/skills"
    RESOURCES_DEST="$PROJECT/.agents/resources"
    AGENT_EXT="toml"
    ;;
  gemini)
    AGENTS_DEST="$PROJECT/.gemini/agents"
    SKILLS_DEST="$PROJECT/.agents/skills"
    RESOURCES_DEST="$PROJECT/.agents/resources"
    AGENT_EXT="md"
    ;;
  *)
    echo "Error: unknown target '$TARGET'"
    usage
    ;;
esac

# --- Helpers ---

link_file() {
  local src="$1" dest="$2"
  if [[ ! -e "$src" ]]; then
    echo "  SKIP (not found): $src"
    return
  fi
  if $UNINSTALL; then
    if [[ -L "$dest" ]]; then
      rm "$dest"
      echo "  REMOVED: $dest"
    fi
    return
  fi
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" && ! -L "$dest" ]]; then
    echo "  SKIP (local file exists): $dest"
    return
  fi
  ln -sf "$src" "$dest"
  echo "  LINKED: $dest -> $src"
}

link_dir() {
  local src="$1" dest="$2"
  if [[ ! -d "$src" ]]; then
    echo "  SKIP (not found): $src"
    return
  fi
  if $UNINSTALL; then
    if [[ -L "$dest" ]]; then
      rm "$dest"
      echo "  REMOVED: $dest"
    fi
    return
  fi
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" && ! -L "$dest" ]]; then
    echo "  SKIP (local dir exists): $dest"
    return
  fi
  ln -sf "$src" "$dest"
  echo "  LINKED: $dest -> $src"
}

# --- Install/Uninstall ---

if $UNINSTALL; then
  echo "==> Uninstalling target '$TARGET' from $PROJECT"
else
  echo "==> Installing target '$TARGET' into $PROJECT"
fi

# Agents (target-specific configs)
echo ""
echo "Agents ($TARGET):"
for src in "$REPO_DIR/agents/$TARGET"/*."$AGENT_EXT"; do
  [[ -f "$src" ]] || continue
  name="$(basename "$src")"
  link_file "$src" "$AGENTS_DEST/$name"
done

# Shared prompts
echo ""
echo "Prompts (shared):"
for src in "$REPO_DIR/agents/prompts"/*.md; do
  [[ -f "$src" ]] || continue
  name="$(basename "$src")"
  link_file "$src" "$AGENTS_DEST/prompts/$name"
done

# Skills (SKILL.md directories)
echo ""
echo "Skills:"
for src in "$REPO_DIR/skills"/*/SKILL.md; do
  [[ -f "$src" ]] || continue
  skill_dir="$(dirname "$src")"
  name="$(basename "$skill_dir")"
  link_dir "$skill_dir" "$SKILLS_DEST/$name"
done

# Resources
echo ""
echo "Resources:"
for src in "$REPO_DIR/resources"/*; do
  [[ -e "$src" ]] || continue
  name="$(basename "$src")"
  link_file "$src" "$RESOURCES_DEST/$name"
done

# AGENTS.md at project root
echo ""
echo "AGENTS.md:"
link_file "$REPO_DIR/AGENTS.md" "$PROJECT/AGENTS.md"

echo ""

done # end target loop

if $UNINSTALL; then
  echo "Done. Removed symlinks for target(s): ${TARGETS[*]}"
else
  echo "Done. All files symlinked for target(s): ${TARGETS[*]}"
fi

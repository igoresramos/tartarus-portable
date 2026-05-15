#!/bin/bash
# Tartarus panorama: extracts frontmatter from active projects + last LOG date
# Injected into Claude Code context at SessionStart

TARTARUS_ROOT="${TARTARUS_ROOT:-$HOME}"
PROJECTS_DIR="$TARTARUS_ROOT/Tartarus/Projetos"

if [ ! -d "$PROJECTS_DIR" ]; then
  echo "[Tartarus] Nenhum projeto encontrado."
  exit 0
fi

echo "[Tartarus] Panorama dos projetos ativos:"
echo ""

for project_md in "$PROJECTS_DIR"/*/*/PROJECT.md; do
  [ -f "$project_md" ] || continue

  # Extract frontmatter fields
  project=$(awk '/^project:/{print $2}' "$project_md")
  status=$(awk '/^status:/{print $2}' "$project_md")
  hidden=$(awk '/^hidden:/{print $2}' "$project_md")
  priority=$(awk '/^priority:/{print $2}' "$project_md")
  hours=$(awk '/^hours:/{print $2}' "$project_md")

  # Skip hidden or done/cancelled
  [ "$hidden" = "true" ] && continue
  [ "$status" = "done" ] && continue
  [ "$status" = "cancelled" ] && continue

  # Get last LOG date
  project_dir=$(dirname "$project_md")
  log_file="$project_dir/LOG.md"
  last_log=""
  if [ -f "$log_file" ]; then
    last_log=$(grep -m1 '^## [0-9]' "$log_file" | sed 's/^## //')
  fi

  # Count untriaged TODO items (only in items section, not promoted)
  todo_file="$project_dir/TODO.md"
  todo_count=0
  if [ -f "$todo_file" ]; then
    todo_count=$(awk '/^items:/{f=1;next} /^promoted:/{f=0} f && /- desc:/{c++} END{print c+0}' "$todo_file")
  fi

  echo "  $project | $status | $priority | ${hours}h | ultimo:${last_log:-nunca} | todo:$todo_count"
done

echo ""

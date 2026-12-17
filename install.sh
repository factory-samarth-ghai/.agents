#!/usr/bin/env bash
# Link the parts of ~/.agents that Droid reads only from ~/.factory.
# Safe to re-run: existing correct links are kept, real files are never overwritten.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

# FACTORY_HOMES: colon-separated Droid config folders to link into (default ~/.factory).
IFS=: read -r -a TARGET_HOMES <<< "${FACTORY_HOMES:-$HOME/.factory}"

conflicts=0

link() {
  local src="$1" dest="$2"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok       $dest"
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    echo "SKIP     $dest exists and is not a link to $src; move it aside and re-run" >&2
    conflicts=$((conflicts + 1))
    return
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "would    $dest -> $src"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "linked   $dest -> $src"
}

for home in "${TARGET_HOMES[@]}"; do
  # Custom droids: link each file so Droid-managed droids in the same folder stay untouched.
  for droid in "$REPO_DIR"/droids/*.md; do
    [ -e "$droid" ] || continue
    link "$droid" "$home/droids/$(basename "$droid")"
  done

  if [ -f "$REPO_DIR/hooks/hooks.json" ]; then
    link "$REPO_DIR/hooks/hooks.json" "$home/hooks.json"
  fi

  # Everything under factory/ maps to the same relative path in the Factory home.
  while IFS= read -r -d '' file; do
    rel="${file#"$REPO_DIR/factory/"}"
    link "$file" "$home/$rel"
  done < <(find "$REPO_DIR/factory" -type f ! -name '.gitkeep' -print0 2>/dev/null)

  if [ -d "$home/skills" ] && [ -n "$(ls -A "$home/skills" 2>/dev/null)" ]; then
    echo "WARN     $home/skills is not empty; same-name skills there override ~/.agents/skills" >&2
  fi
done

if [ "$conflicts" -gt 0 ]; then
  echo "$conflicts conflict(s); nothing was overwritten." >&2
  exit 1
fi
echo "done"

#!/usr/bin/env bash
# Keeps every collaborator's copy of the FNAF Company notes in step with GitHub.
#   sync.sh pull   (SessionStart) -> pull the latest notes before working
#   sync.sh push   (Stop)         -> commit changed note files, pull, push
# Only the note files below are committed automatically; anything else is
# left for Claude to commit on purpose.
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" || exit 0
NOTES="STATE.md CHANGELOG.md CLAIMS.md MESSAGES.md TODO.md GAME_GUIDE.md JOIN.md ART_DIRECTION.md"
export GIT_TERMINAL_PROMPT=0

pull() {
  if ! git pull --rebase --autostash -q 2>/tmp/fnaf-sync.err; then
    git rebase --abort 2>/dev/null
    return 1
  fi
}

case "$1" in
pull)
  if pull; then
    echo "Notes synced from GitHub. Latest: $(git log -1 --format='%an, %ar: %s')"
  else
    echo "WARNING: could not pull from GitHub ($(head -1 /tmp/fnaf-sync.err)). Notes may be out of date; run git pull and resolve before editing."
  fi
  ;;
push)
  input=$(cat)
  changed=$(git status --porcelain -- $NOTES)
  if [ -n "$changed" ]; then
    git add -- $NOTES
    who=$(git config user.name || echo collaborator)
    git commit -q -m "Notes sync ($who)" -- $NOTES 2>/tmp/fnaf-sync.err || {
      echo "Notes sync: commit failed: $(head -1 /tmp/fnaf-sync.err). Set git user.name and user.email." >&2; exit 0; }
  fi
  # Nothing to send? Done, no network call.
  [ -z "$(git log '@{u}..HEAD' --oneline 2>/dev/null)" ] && exit 0
  if pull && git push -q 2>/tmp/fnaf-sync.err; then
    exit 0
  fi
  # Tell Claude once (not again if this stop was already caused by the hook).
  if echo "$input" | grep -q '"stop_hook_active": *true'; then exit 0; fi
  echo "Notes sync failed: $(head -1 /tmp/fnaf-sync.err). Run git pull, resolve any conflict in the notes (keep both people's lines), then push." >&2
  exit 2
  ;;
esac
exit 0

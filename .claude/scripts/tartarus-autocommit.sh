#!/bin/bash
# Auto-commit, safe rebase, e push do repo home (Tartarus + .claude) ao encerrar sessao.
# Roda no hook Stop.
#
# Configuracao via env vars:
#   TARTARUS_ROOT (default: $HOME) -- raiz do repo
#   TARTARUS_BRANCH (default: master) -- branch principal
#
# Estrategia:
# 1. Commit local (so se houver mudancas)
# 2. git fetch
# 3. Se HEAD == origin/$BRANCH: push direto
# 4. Se ha divergencia: git pull --rebase
#    - Se conflito so em arquivos auto-resolveis (.claude.json, history.jsonl): resolver e continuar
#    - Se conflito em qualquer outro arquivo: abortar rebase, deixar tudo como estava, reportar
# 5. Push
# 6. Reportar tudo ao stderr (vai pro log do Claude Code)

set +e

TARTARUS_ROOT="${TARTARUS_ROOT:-$HOME}"
BRANCH="${TARTARUS_BRANCH:-master}"

cd "$TARTARUS_ROOT" || exit 0

LOG="$TARTARUS_ROOT/.claude/scripts/tartarus-autocommit.log"
echo "=== $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$LOG"

# 1. Commit local se houver mudancas
if ! (git diff --quiet && git diff --cached --quiet && [ -z "$(git ls-files --others --exclude-standard)" ]); then
  git add -A 2>>"$LOG"
  git commit -m "chore: auto-save session $(date '+%Y-%m-%d %H:%M')" >>"$LOG" 2>&1
  echo "[autocommit] committed local changes" >> "$LOG"
fi

# 2. Fetch
git fetch origin >>"$LOG" 2>&1

# 3-4. Pull --rebase se necessario
LOCAL=$(git rev-parse HEAD)
REMOTE=$(git rev-parse "origin/$BRANCH" 2>/dev/null)
BASE=$(git merge-base HEAD "origin/$BRANCH" 2>/dev/null)

if [ -z "$REMOTE" ]; then
  echo "[autocommit] could not resolve origin/$BRANCH, skip" >> "$LOG"
elif [ "$LOCAL" = "$REMOTE" ]; then
  echo "[autocommit] up to date with origin" >> "$LOG"
elif [ "$LOCAL" = "$BASE" ]; then
  # Local atras de remote: fast-forward
  git pull --ff-only origin "$BRANCH" >>"$LOG" 2>&1
  echo "[autocommit] fast-forwarded" >> "$LOG"
elif [ "$REMOTE" = "$BASE" ]; then
  # Remote atras de local: nada a pullar, push resolvera
  echo "[autocommit] local ahead, will push" >> "$LOG"
else
  # Divergencia real: rebase
  git pull --rebase origin "$BRANCH" >>"$LOG" 2>&1
  REBASE_RC=$?

  if [ "$REBASE_RC" != "0" ]; then
    # Tentar auto-resolver os arquivos conhecidos
    CONFLICTED=$(git diff --name-only --diff-filter=U)
    UNKNOWN=""
    for f in $CONFLICTED; do
      case "$f" in
        ".claude/history.jsonl"|*"history.jsonl")
          # Auto-merge por uniao + dedup
          python3 "$TARTARUS_ROOT/.claude/scripts/safe-merge-history.py" "$f" >>"$LOG" 2>&1
          if [ "$?" = "0" ]; then
            git add "$f" >>"$LOG" 2>&1
            echo "[autocommit] auto-merged $f" >> "$LOG"
          else
            UNKNOWN="$UNKNOWN $f"
          fi
          ;;
        *)
          UNKNOWN="$UNKNOWN $f"
          ;;
      esac
    done

    if [ -n "$UNKNOWN" ]; then
      # Tem conflito em arquivo nao-auto-resolvel: abort
      git rebase --abort >>"$LOG" 2>&1
      MSG="[autocommit] ABORTED rebase -- conflicts in: $UNKNOWN"
      echo "$MSG" >> "$LOG"
      echo "$MSG" >&2
      echo "[autocommit] local commit kept; resolve manually with /tartarus:update" >&2
      exit 0
    fi

    # So conflitos resolvidos: continuar rebase
    git -c core.editor=true rebase --continue >>"$LOG" 2>&1
    if [ "$?" != "0" ]; then
      git rebase --abort >>"$LOG" 2>&1
      echo "[autocommit] ABORTED rebase -- continue failed" >&2
      exit 0
    fi
    echo "[autocommit] rebase continued after auto-merge" >> "$LOG"
  fi
fi

# 5. Push
PUSH_OUT=$(git push origin "$BRANCH" 2>&1)
PUSH_RC=$?
echo "$PUSH_OUT" >> "$LOG"

if [ "$PUSH_RC" != "0" ]; then
  echo "[autocommit] PUSH FAILED:" >&2
  echo "$PUSH_OUT" | tail -5 >&2
  exit 0
fi

echo "[autocommit] push ok" >> "$LOG"

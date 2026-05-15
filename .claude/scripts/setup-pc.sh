#!/bin/bash
# Setup completo de PC novo para ambiente Claude Code + Tartarus.
#
# Uso normal (apos ja ter clonado o repo no $HOME):
#   bash $HOME/.claude/scripts/setup-pc.sh
#
# Setup do zero (PC novo):
#   cd $HOME
#   git init
#   git remote add origin <SEU-REPO-URL>
#   git fetch origin
#   git checkout -f master
#   bash .claude/scripts/setup-pc.sh
#
# Configuracao via env vars:
#   REPO_URL    -- URL do remote (so usado se .git nao existe)
#   REPO_BRANCH -- branch principal (default: master)

set -e

REPO_URL="${REPO_URL:-https://github.com/<your-github-user>/<your-repo>.git}"
REPO_BRANCH="${REPO_BRANCH:-master}"

echo "=== Setup Tartarus Portable ==="
echo ""

# 1. Clone do repo no home (se ainda nao tem .git)
if [ -d "$HOME/.git" ]; then
  echo "[OK] Repo ja existe em ~/"
else
  echo "[..] Clonando repo no home ($REPO_URL)..."

  # Backup de dotfiles existentes que vao conflitar
  for f in .bashrc .profile .gitconfig .bash_logout; do
    [ -f "$HOME/$f" ] && [ ! -L "$HOME/$f" ] && mv "$HOME/$f" "$HOME/${f}.original"
  done

  # Clone no home via init+fetch (home nao esta vazio)
  cd "$HOME"
  git init
  git remote add origin "$REPO_URL"
  git fetch origin
  git checkout -f "$REPO_BRANCH"

  echo "[OK] Repo clonado em ~/"
fi

# 2. Tornar scripts executaveis
chmod +x "$HOME"/.claude/scripts/*.sh 2>/dev/null || true
echo "[OK] Scripts marcados como executaveis"

# 3. Git config no repo
cd "$HOME"
if [ -z "$(git config user.name)" ]; then
  echo "[AVISO] git user.name nao configurado. Rode:"
  echo "        git config user.name \"Seu Nome\""
fi
if [ -z "$(git config user.email)" ]; then
  echo "[AVISO] git user.email nao configurado. Rode:"
  echo "        git config user.email \"voce@example.com\""
fi

# 4. GitHub CLI (gh) -- opcional, util pra criar issues/PRs
if command -v gh &>/dev/null; then
  echo "[OK] GitHub CLI $(gh --version | head -1)"
else
  echo "[AVISO] GitHub CLI nao instalado (opcional)."
  echo "        Veja https://cli.github.com/"
fi

# 5. python3 -- necessario pro safe-merge-history.py
if command -v python3 &>/dev/null; then
  echo "[OK] Python3 $(python3 --version 2>&1)"
else
  echo "[AVISO] python3 nao instalado. Sem ele o auto-merge de history.jsonl nao funciona."
fi

echo ""
echo "=== Pronto ==="
echo "Proximos passos:"
echo "  1. Abra Claude Code (claude)"
echo "  2. Rode /tartarus:help pra ver os comandos disponiveis"
echo "  3. Crie seu primeiro projeto: /tartarus:novo"

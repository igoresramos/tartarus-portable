# INSTALL.md

Passo-a-passo de instalacao do Tartarus Portable em uma maquina nova.

## Pre-requisitos

```bash
# Claude Code (escolha o instalador do seu OS)
# https://claude.com/claude-code

# git e python3
sudo apt-get install -y git python3   # Debian/Ubuntu/WSL
brew install git python                # macOS

# (opcional) GitHub CLI
brew install gh                        # macOS
sudo apt-get install -y gh             # Debian/Ubuntu (apos adicionar repo)
```

## Fluxo 1: usar o tartarus-portable como ele e (fork ou clone direto)

Use esse fluxo se voce so quer experimentar o sistema. Voce clona o repo publico no `$HOME` e ja sai usando.

```bash
# 1. Clone o repo no $HOME (sem deletar o que ja tem la)
cd ~
git init
git remote add origin https://github.com/<your-github-user>/<your-repo>.git
git fetch origin
git checkout -f master

# 2. Rode o setup
bash .claude/scripts/setup-pc.sh

# 3. Configure git
git config user.name "Seu Nome"
git config user.email "voce@example.com"
```

Pronto. Abra o Claude Code e rode `/tartarus:help`.

## Fluxo 2: criar seu proprio repo (recomendado pra uso real)

Use esse fluxo pra ter seu proprio repo privado onde voce vai commitando seus projetos.

```bash
# 1. Crie um repo privado no GitHub (via web ou gh)
gh repo create meu-tartarus --private --source=. --remote=origin

# Ou via web: github.com/new -> crie "meu-tartarus" -> private

# 2. Faca fork local do tartarus-portable
cd ~
git clone https://github.com/<your-github-user>/<your-repo>.git tartarus-temp
mv tartarus-temp/.[!.]* ./ 2>/dev/null || true
mv tartarus-temp/* ./ 2>/dev/null || true
rm -rf tartarus-temp ./.git

# 3. Init novo repo apontando pro seu remote
git init
git branch -m master
git remote add origin git@github.com:SEU-USER/meu-tartarus.git
git add -A
git commit -m "chore: bootstrap from tartarus-portable"
git push -u origin master

# 4. Atualize REPO_URL no setup-pc.sh (substituir placeholder pelo seu repo)
sed -i 's|<your-github-user>/<your-repo>|SEU-USER/meu-tartarus|g' .claude/scripts/setup-pc.sh
sed -i 's|<your-github-user>/<your-repo>|SEU-USER/meu-tartarus|g' .claude/commands/tartarus:update.md

# 5. Rode o setup
bash .claude/scripts/setup-pc.sh

# 6. Commit das adaptacoes
git add -A
git commit -m "chore: personalize tartarus to my repo"
git push
```

Em qualquer outra maquina sua, basta:

```bash
cd ~
git init
git remote add origin git@github.com:SEU-USER/meu-tartarus.git
git fetch origin
git checkout -f master
bash .claude/scripts/setup-pc.sh
```

## Verificacao

```bash
# Hook do panorama deve funcionar
bash ~/.claude/scripts/tartarus-panorama.sh
# -> "[Tartarus] Panorama dos projetos ativos:" (vazio inicialmente)

# Auto-commit deve estar pronto
ls ~/.claude/scripts/tartarus-autocommit.sh

# Commands devem aparecer no Claude Code
ls ~/.claude/commands/tartarus:*.md
```

Dentro do Claude Code, digite `/tartarus:help` -- deve listar todos os comandos.

## Multi-PC

Depois que voce tem o sistema rodando em mais de uma maquina:

- **Comecar trabalho:** `/tartarus:update` (pull do remoto)
- **Encerrar trabalho:** `/tartarus:fim` ou apenas saia -- o hook Stop comita e empurra automatico
- **Conflitos:** o autocommit script auto-resolve `.claude/history.jsonl` por uniao. Outros conflitos sao reportados pra resolver manualmente.

## Customizacao

- **Adicionar categorias de projeto:** crie pastas em `Tartarus/Projetos/`. O panorama detecta `Projetos/*/*/PROJECT.md` automaticamente.
- **Branch principal nao e `master`?** Setar `TARTARUS_BRANCH=main` no env antes de rodar os scripts.
- **Repo nao mora em `$HOME`?** Setar `TARTARUS_ROOT=/caminho/do/repo` no env.

## Solucao de problemas

**O auto-commit nao roda no Stop**
- Verifique permissoes: `chmod +x ~/.claude/scripts/*.sh`
- Veja o log: `tail ~/.claude/scripts/tartarus-autocommit.log`

**`/tartarus:*` nao aparece no Claude Code**
- Os commands precisam estar em `~/.claude/commands/`
- Reinicie o Claude Code apos clonar

**Conflito de merge ao puxar**
- Rode `/tartarus:update` -- a skill resolve auto-merge nos arquivos conhecidos
- Outros casos: resolva manualmente, depois commit

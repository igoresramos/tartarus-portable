---
name: tartarus:update
description: Sync local Tartarus with GitHub repo. Use when the user says "atualizar tartarus", "sync tartarus", "puxar tartarus", "tartarus update", "pull tartarus", "sincronizar", "pega do github", "atualiza do repo", "traz as mudancas", or wants to sync Tartarus data between PCs. Also trigger when the user mentions needing to update from remote, pulling changes, or syncing across machines.
---

# Sincronizar Tartarus com GitHub

Puxa as mudancas do repositorio remoto e aplica no Tartarus local.

**Premissa fundamental:** a fonte de verdade e o GitHub, nao o git local. O hook auto-save commita varias vezes por minuto em multiplos PCs simultaneamente, entao corrupcao de `.git` em WSL/Windows acontece. A skill checa primeiro o remoto e depois lida com o local.

## Instrucoes

1. **GitHub primeiro -- ground truth, independente do estado do git local:**
   ```bash
   gh api repos/<your-github-user>/<your-repo>/commits?per_page=5 \
     --jq '.[] | "\(.sha[0:7])  \(.commit.author.date)  \(.commit.message | split("\n")[0])"'
   ```
   - Se falhar (auth/rede): abortar, reportar erro externo.
   - Se sucesso: mostrar os 5 ultimos commits do remoto. Anotar o SHA mais novo (TIP).

2. **Health check do `.git` local antes de qualquer operacao git:**
   ```bash
   cd $HOME
   git rev-parse --verify HEAD 2>&1
   git fsck --no-dangling 2>&1 | head -20
   ```
   - Se `rev-parse HEAD` falhar OU fsck reclamar de "empty/missing object", entrar em **modo recuperacao**:
     1. Achar ultimo SHA bom: `cat .git/refs/remotes/origin/master` ou olhar `.git/logs/HEAD` (tail).
     2. Verificar que o SHA bom esta integro: `git cat-file -t <sha>` deve retornar `commit`.
     3. Apontar master pro SHA bom: `git update-ref refs/heads/master <sha-bom>`
     4. Confirmar: `git fsck --no-dangling` deve sair clean (warnings de submodulo duplicado sao OK).
   - Se nada quebrado: prosseguir.
   - **Nao apagar `.git/objects/`** -- o `git prune` no final cuida disso.

3. Navegar ate a raiz do Tartarus (definida em rules/tartarus.md) e verificar mudancas locais nao commitadas:
   ```bash
   git status --porcelain
   ```
   - Se houver mudancas: listar e avisar o usuario.
   - Sugerir: stash, commit, ou continuar (pull pode gerar conflitos).
   - Se o usuario nao quiser resolver agora, abortar.

4. Buscar mudancas remotas:
   ```bash
   git fetch origin
   ```
   - Se falhar com "bad object refs/heads/master" mesmo apos step 2: investigar -- pode ter mais ref quebrado.

5. Comparar local vs remoto:
   ```bash
   git log HEAD..origin/master --oneline | wc -l
   git diff --stat HEAD..origin/master | tail -20
   ```
   - Se 0 commits: tudo atualizado, encerrar.

6. Aplicar -- preferir `--ff-only` (nao destrutivo):
   ```bash
   git pull --ff-only origin master
   ```
   - Se abortar por "Your local changes ... would be overwritten":
     - Pra `.claude.json`: counters locais nao importam, descartar -- `git restore --staged .claude.json && git checkout -- .claude.json`
     - Pra `.claude/history.jsonl`: backup -> descartar local -> pull -> union merge depois
     - Pra outros: parar e perguntar.
   - Se diverged (nao e fast-forward): parar e perguntar -- nao usar `--hard` cego.

7. Reportar: quantos commits puxados, arquivos afetados.

8. Se houve conflitos no pull, regras especificas:

   **a. `.claude/history.jsonl` (ou qualquer `*history.jsonl`):**
   - Auto-merge seguro por uniao com dedup:
     ```bash
     python3 $HOME/.claude/scripts/safe-merge-history.py .claude/history.jsonl
     git add .claude/history.jsonl
     ```
   - Se o script nao existir, fallback inline:
     ```bash
     cat .claude/history.jsonl .claude/history.jsonl.local-backup | awk '!seen[$0]++' > .claude/history.jsonl.merged
     mv .claude/history.jsonl.merged .claude/history.jsonl
     ```
   - Logica: cada linha e append-only log independente, uniao das linhas unicas e segura.

   **b. `.claude.json` (ou `.claude/.claude.json`):**
   - **NUNCA** fazer auto-merge. **NUNCA** usar `git checkout --theirs` ou `--ours` cego.
   - Mostrar diff: `git diff .claude.json`
   - Reportar e pedir decisao explicita.
   - Razao: contadores e estado de sessao -- merge cego corrompe.

   **c. Qualquer outro arquivo em conflito:**
   - Listar nominalmente e pedir intervencao. **Nao** decidir sozinho.

9. Apos resolver conflitos automaticos, se rebase em curso:
   ```bash
   git -c core.editor=true rebase --continue
   ```

10. Verificar markers de conflito enterrados (defesa contra auto-save hook):
    ```bash
    grep -rln "<<<<<<<\|=======\|>>>>>>>" .claude/ Tartarus/ 2>/dev/null
    ```
    Se aparecer algo, alertar o usuario antes de continuar.

11. **Limpar objetos orfaos** (se passou pelo modo recuperacao do step 2):
    ```bash
    git prune
    git fsck --no-dangling 2>&1 | head -5
    ```
    Exit 0 do fsck confirma que o `.git` esta saudavel.

12. **Sincronizar repos especificos dos projetos ativos** -- pra cada projeto em `Tartarus/Projetos/*/PROJECT.md` com frontmatter `repo:` e `status` ativo (`v1-live`, `active`, `v2-next-live`, `planning`):
    ```bash
    cd $HOME/{projeto}      # ex: $HOME/planejamento-montagem
    git fetch origin
    # Ver mudancas locais nao commitadas
    git status --porcelain
    # Ver commits remotos novos
    git log HEAD..origin/HEAD --oneline 2>/dev/null
    # Se nao tem nada local pendente E remoto tem novos: git pull --ff-only origin <branch>
    # Se tem local: NAO mexer cego -- listar e perguntar
    # Se diverged: NAO mexer cego -- listar e perguntar
    ```
    Reportar pra cada repo: status (clean/dirty), commits behind, acao tomada (pull / no-op / blocked).

    **Regras nesse step:**
    - Nao force pull, nao reset, nao stash automatico
    - Se houver mudancas locais nao commitadas, parar e listar -- usuario decide
    - Se branch local divergiu de remote, parar e listar -- usuario decide
    - Pode usar pull --ff-only com confianca (nao causa data loss)

## Regras
- **GitHub e ground truth.** Checar remoto antes de tocar no git local.
- Nunca fazer force pull, reset --hard cego, ou `--theirs`/`--ours` automatico.
- `.claude.json` em conflito: SEMPRE perguntar ao usuario.
- `history.jsonl` em conflito: auto-merge via `safe-merge-history.py` (union por linha) e seguir.
- Outros arquivos em conflito: listar e pedir intervencao.
- Tartarus raiz: definida em rules/tartarus.md
- Modo recuperacao do step 2 e sempre preferivel a `rm -rf .git` ou re-clone (preserva reflog, configs locais, refs de feature branches).

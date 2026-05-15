---
name: tartarus:fim
description: Finalize a Tartarus work session - update LOG, PROJECT status, hours, and commit. Use when the user says "acabei", "finalizar", "encerrar sessao", "parar por hoje", "vou sair", "terminei", "chega por hoje", "fecha a sessao", "to saindo", "salva o progresso", "registra o que fizemos", "vou almocar", "pronto pode fechar", "fim de sessao", "fecha tudo", or any variation indicating the work session is ending and Tartarus project files need updating with session data.
---

# Finalizar sessao no Tartarus

Atualiza todos os arquivos relevantes do projeto trabalhado antes de encerrar a sessao.

## Instrucoes

1. Identificar qual(is) projeto(s) foram trabalhados na sessao. Se ambiguo, perguntar.

2. Para cada projeto trabalhado:

   a. **LOG.md** -- registrar sessao:
      ```
      ## {data-de-hoje}

      ### Sessao | {hora-inicio}-{hora-fim} | {participantes}
      - {resumo do que foi feito, 2-5 itens}
      ```

   b. **PROJECT.md** -- atualizar:
      - "Estado atual" com descricao curta de onde o projeto esta agora
      - `hours` no frontmatter: somar horas da sessao

   c. **TASKS.md** -- verificar:
      - Tarefas que foram concluidas estao marcadas como `done` com `completed` preenchido?
      - Tarefas que avancaram estao com status correto?
      - Horas e tokens das tarefas estao preenchidos?

   d. **TODO.md** -- verificar:
      - Surgiram itens novos durante a sessao que nao foram registrados?

   e. **LESSONS.md** -- verificar:
      - Houve alguma decisao ou aprendizado que deveria ser registrado?

   f. **Wiki** -- avaliar:
      - Algo desta sessao e conhecimento reutilizavel alem deste projeto?
      - Se sim: criar nota(s) em `Tartarus/Wiki/entries/`, atualizar `Tartarus/Wiki/INDEX.md`
      - Se nao: pular
      - Criterio: se o conhecimento faria sentido pra alguem que nunca ouviu falar do projeto, e wiki

3. **Verificar artefatos orfaos (CRITICO)** -- caso ver rule `artefatos de trabalho` em rules/tartarus.md.

   Se o LOG da sessao mencionou qualquer uma destas palavras: `prototipo`, `prototype`, `export`, `standalone`, `mockup`, `wireframe`, `brainstorm`, `screenshot`, `render`, `HTML servido`, `porta 61xxx`:

   Rodar verificacao:
   ```bash
   # Artefatos em locais fora do projeto, modificados nas ultimas 24h
   # Ajuste DOWNLOAD_DIRS conforme seu OS (ex: $HOME/Downloads, /mnt/c/Users/$USER/Downloads no WSL).
   DOWNLOAD_DIRS="/tmp $HOME/Downloads"
   find $DOWNLOAD_DIRS -maxdepth 4 -type f \
     \( -name "*.html" -o -name "*.png" -o -name "*.jpg" -o -name "*.svg" -o -name "*.webp" -o -name "*.mp4" \) \
     -mmin -1440 2>/dev/null | head -30
   ```

   Para cada arquivo listado:
   - Avaliar se e artefato de trabalho do projeto da sessao
   - Se sim: **mostrar path ao usuario e perguntar explicitamente** se deve copiar pra `Tartarus/Projetos/{projeto}/docs/prototypes/` (ou subpasta apropriada) antes de commitar
   - Se usuario confirmar: copiar com nome datado `YYYY-MM-DD_descricao.html`
   - Se ambiguo: mostrar todos os candidatos numerados e pedir selecao

   **Nao pular este step**. Razao: artefato fora do path do projeto nao e commitado, e some quando o ambiente temporario do outro PC e descartado.

4. Commit no git do Tartarus (repo root = ~/):
   ```bash
   cd $HOME
   git add Tartarus/Projetos/ Tartarus/Wiki/
   git commit -m "chore: session update - {projeto} - {data}"
   git push origin master
   ```

5. **Sincronizar repo(s) especifico(s) do projeto** -- se o projeto trabalhado tem repo proprio (PROJECT.md frontmatter `repo:`), garantir que mudancas locais foram comitadas e empurradas:
   ```bash
   # Pra cada projeto trabalhado que tem repo:
   cd $HOME/{projeto}    # ex: $HOME/planejamento-montagem
   git status --porcelain      # se nao vazio, ha mudancas pendentes
   # Se houver: nao mexer cego -- listar mudancas pendentes pro usuario
   # decidir se commit (titulo apropriado) ou stash. Em caso de duvida,
   # listar arquivos e perguntar.
   git log --oneline @{push}.. # commits ainda nao empurrados
   # Se houver commits nao-pushed: git push origin <branch> (default ui-polish/main)
   ```
   Pra cada repo, reportar: branch, commits ahead/behind, mudancas nao-commitadas, status do push. **Nao force push, nao reset hard, nao skip hooks.** Se conflito remoto, parar e avisar.

6. Confirmar ao usuario o que foi atualizado em cada repo (Tartarus + repo do projeto), incluindo artefatos movidos (se houve), commits feitos, pushes realizados.

## Regras
- Nao inventar informacoes. Se nao sabe a hora de inicio, perguntar ou omitir.
- Se nao houve trabalho real em nenhum projeto, nao criar entrada falsa no LOG.
- Nunca pular o step 3 (artefatos orfaos) -- mesmo que pareca que nao ha artefatos.
- Tartarus raiz: definida em rules/tartarus.md

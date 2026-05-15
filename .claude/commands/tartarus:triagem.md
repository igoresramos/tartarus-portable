---
name: tartarus:triagem
description: Triage TODO items across all Tartarus projects. Use when the user wants to organize, prioritize, clean up, review pending items, "triagem", "organizar TODOs", "limpar pendencias", "revisar itens", "organizar pendencias", "promover TODO", "descartar", "priorizar", "ta uma bagunca", "tem coisa acumulada", "backlog", "itens nao triados", or decide what to do with untriaged items. Also trigger when the user wants to review, promote, discard, or move TODO items between Tartarus projects.
---

# Triagem de TODOs do Tartarus

Varre os TODO.md de todos os projetos ativos e ajuda o usuario a decidir o que fazer com cada item.

## Instrucoes

1. Ler todos os `TODO.md` dos projetos ativos em `Tartarus/Projetos/*/*/`:
   - Ignorar projetos com `hidden: true` ou `status: done/cancelled` no PROJECT.md
   - Coletar todos os `items` de cada TODO.md

2. Apresentar resumo:
   ```
   TRIAGEM -- {data}

   {projeto-a}: {N} itens nao triados
   {projeto-b}: {M} itens nao triados
   Total: {X} itens

   ALERTAS
   Atrasados:
   - {desc} | {projeto} | prazo era: {deadline}

   Deadline proximo (< 3 dias):
   - {desc} | {projeto} | prazo: {deadline}

   Lembrete atingido (remind_after):
   - {desc} | {projeto} | lembrar desde: {remind_after}

   Compromissos proximos (scheduled):
   - {desc} | {projeto} | agendado: {scheduled}
   ```

3. Para cada item, perguntar ao usuario (pode processar em lote):
   - **Promover** -> criar tarefa em TASKS.md (perguntar qual missao, ou criar nova)
   - **Manter** -> fica no TODO.md
   - **Descartar** -> remover do TODO.md
   - **Mover** -> transferir pra outro projeto (ver instrucoes abaixo)

4. Ao promover:
   - Criar a tarefa na missao indicada no TASKS.md do projeto
   - Mover item de `items` para `promoted` no TODO.md com `promoted_to`

5. Ao mover para outro projeto:
   - Remover o item do TODO.md do projeto atual
   - Adicionar o item no TODO.md do projeto destino (em `items`)
   - Preservar todos os campos (desc, date, priority, deadline, etc)

6. Limpar promoted com mais de 30 dias automaticamente (sem perguntar).

7. Commit no git (repo root = ~/):
   ```bash
   cd $HOME
   git add Tartarus/Projetos/
   git commit -m "chore: triagem de TODOs - {data}"
   ```

## Regras
- Nunca descartar item sem confirmacao do usuario
- Se o usuario disser "auto", usar julgamento: itens claros promove, ambiguos pergunta, atrasados alerta
- Tartarus raiz: definida em rules/tartarus.md

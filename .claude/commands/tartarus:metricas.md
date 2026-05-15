---
name: tartarus:metricas
description: Generate metrics report for Tartarus projects - hours, tokens, tasks by period. Use when the user asks about "horas", "quanto gastei", "metricas", "relatorio", "semanal", "mensal", "produtividade", "quanto tempo", "onde to gastando tempo", "horas por projeto", "tokens por projeto", "quem resolveu", "tarefas concluidas", or wants to understand time/effort spent on projects. Also trigger for any request about productivity analysis, period comparisons, or effort breakdown across Tartarus projects.
---

# Metricas do Tartarus

Gera relatorio de horas, tokens e atividade por projeto para um periodo especifico.

## Instrucoes

1. Determinar o periodo. Se o usuario nao especificar, usar a semana atual (segunda a domingo). Aceitar:
   - `semana` ou `semanal` -> semana atual
   - `mes` ou `mensal` -> mes atual
   - `semana passada`, `mes passado` -> periodo anterior
   - datas especificas: `2026-03-20 a 2026-03-30`

2. Ler os `TASKS.md` e `TASKS-archive.md` de todos os projetos em `Tartarus/Projetos/*/*/`:
   - Ignorar projetos com `hidden: true` no PROJECT.md
   - Coletar tarefas com `completed` dentro do periodo

3. Ler os `LOG.md` de todos os projetos:
   - Coletar entradas (sessoes, eventos, erros) dentro do periodo

4. Se houver periodo anterior comparavel (semana anterior, mes anterior), coletar dados dele tambem.

5. Apresentar o relatorio:

   ```
   METRICAS -- {inicio} a {fim}

   HORAS POR PROJETO
     {projeto-a}: {X}h ({N} tarefas) [anterior: {Y}h]
     {projeto-b}: {X}h ({N} tarefas) [anterior: {Y}h]
     Total: {Z}h [anterior: {W}h]

   TOKENS POR PROJETO
     {projeto-a}: {X} tokens
     {projeto-b}: {Y} tokens
     Total: {Z} tokens

   TAREFAS CONCLUIDAS
     {projeto-a}:
       - {tarefa-1} | {horas}h | {resolvido_por}
       - {tarefa-2} | {horas}h | {resolvido_por}
     {projeto-b}:
       - {tarefa-3} | {horas}h | {resolvido_por}

   QUEM RESOLVEU
     igor: {N} tarefas, {X}h
     claude-code: {M} tarefas, {Y}h
     {agente}: {K} tarefas, {W}h

   SESSOES
     {projeto-a}: {N} sessoes
     {projeto-b}: {M} sessoes

   PROJETOS SEM ATIVIDADE
     {projeto-c}: ultima atividade em {data}
   ```

6. Se o usuario pedir, salvar o relatorio no LOG.md de um projeto ou em local centralizado.

## Regras
- Horas oficiais = soma de `hours` das tarefas concluidas no periodo (fonte canonica: TASKS.md)
- Tokens sempre como numero inteiro
- Se nenhuma tarefa foi concluida no periodo, mostrar mesmo assim (0h, 0 tarefas)
- Comparacao com periodo anterior e opcional -- mostrar se houver dados
- Tartarus raiz: definida em rules/tartarus.md

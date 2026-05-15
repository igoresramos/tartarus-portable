---
name: tartarus:status
description: Show panorama of all active Tartarus projects with alerts. Use this when the user asks "como ta", "status", "panorama", "o que tem", "projetos ativos", "onde parei", "overview", "visao geral", "o que ta rolando", "algum atrasado", "deadline proximo", "pendente", or wants any kind of overview, summary, or situational awareness of what's happening across projects. Also trigger when the user seems to be starting a session and wants context about current state, or asks about urgency/deadlines across projects.
---

# Status do Tartarus

Mostra o panorama atual de todos os projetos ativos. Equivalente ao hook de SessionStart, mas invocavel a qualquer momento.

## Instrucoes

1. Ler o frontmatter de todos os `PROJECT.md` em `Tartarus/Projetos/*/*/`.
2. Ignorar projetos com `hidden: true` ou `status: done/cancelled`.
3. Para cada projeto ativo, ler:
   - `TODO.md`: contar itens nao triados
   - `TASKS.md`: contar tarefas ativas e pendentes
   - `LOG.md`: pegar data da ultima entrada

4. Apresentar:

   ```
   TARTARUS -- {data} {hora}

   PROJETOS ATIVOS ({N})
     {projeto} | {status} | {priority} | {hours}h | ultimo: {data-log} | todo: {N} | tasks: {M} ativas

   ALERTAS
     Deadlines proximos (< 3 dias):
       - {desc} | {projeto} | {deadline}
     Atrasados:
       - {desc} | {projeto} | prazo era: {deadline}
     Lembretes:
       - {desc} | {projeto} | lembrar desde: {remind_after}
   ```

5. Se nao houver alertas, nao mostrar a secao ALERTAS.

## Regras
- Rapido e leve -- nao ler TASKS.md inteiro, so contar tarefas
- Ordenar projetos por prioridade (alta primeiro) e depois por atividade recente
- Tartarus raiz: definida em rules/tartarus.md

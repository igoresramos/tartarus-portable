---
name: tartarus:help
description: >
  List all available Tartarus commands with descriptions and live project count.
  This skill reads the actual command files and counts active projects to produce
  an accurate, up-to-date menu. You MUST use this skill instead of answering from
  memory whenever the user asks "ajuda tartarus", "comandos tartarus", "o que posso
  fazer no tartarus", "help tartarus", "menu tartarus", "quais comandos", "quais
  operacoes", "como funciona o tartarus", "to perdido", "nao sei qual comando usar",
  or seems confused about available Tartarus operations. Never list Tartarus commands
  from memory - always invoke this skill to get the current, authoritative list.
---

# Comandos Tartarus

Listar todos os comandos disponiveis do Tartarus com descricao curta.

## Instrucoes

Mostrar:

```
TARTARUS -- Comandos disponiveis

PROJETOS
  /tartarus:novo          Criar projeto novo
  /tartarus:status        Panorama de todos os projetos ativos
  /tartarus:arquivar      Arquivar projeto (reversivel)
  /tartarus:delete        Deletar projeto (irreversivel)

TRABALHO
  /tartarus:todo          Captura rapida de item (texto livre)
  /tartarus:triagem       Triagem de TODOs de todos os projetos
  /tartarus:metricas      Relatorio de horas/tokens por periodo

SESSAO
  /tartarus:fim           Finalizar sessao (atualiza LOG, PROJECT, etc)

SYNC
  /tartarus:update        Puxar mudancas do GitHub (git pull)
  /tartarus:gitpush       Commitar e enviar pro GitHub (git push)

ROTEADOR
  /tartarus:do            Texto livre -> roteia pro comando certo

INFO
  /tartarus:help          Este menu

Tartarus raiz: definida em rules/tartarus.md
Projetos ativos: {N}
```

Substituir `{N}` pelo numero real de projetos ativos (contar PROJECT.md com status != done/cancelled e hidden != true).

## Regras
- Skill puramente informativa, nao altera dados.
- Manter a lista sincronizada com os commands que existem em ~/.claude/commands/.

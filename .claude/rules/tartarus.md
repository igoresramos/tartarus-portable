# Tartarus -- Regras de Interacao

Tartarus e o sistema central de controle de projetos.
Raiz do repo: `$HOME` (git root)
Projetos: `$HOME/Tartarus/Projetos/`
Config Claude: `$HOME/.claude/`
Guia completo: `Tartarus/_Padrao/GUIA.md`

## Ao abrir sessao

1. O hook `tartarus-panorama.sh` injeta o panorama dos projetos ativos no contexto.
2. Identificar o projeto ativo pelo que o usuario diz ou pelo cwd.
3. Se TODO de algum projeto tem >5 itens nao triados, mencionar.
4. Se algum item tem `deadline` proximo (< 3 dias) ou passado, alertar.
5. Se algum item tem `remind_after` atingido, mencionar.

## Durante a sessao

- Atualizar TASKS.md conforme tarefas avancam (tempo real, nao so no final).
- Adicionar itens ao TODO.md quando surgem.
- Registrar eventos no LOG.md quando acontecem.
- Adicionar em LESSONS.md quando descobrir algo importante.
- Se info ambigua (nao sabe qual projeto): perguntar.

## Artefatos de trabalho (REGRA CRITICA)

Qualquer arquivo que representa resultado de trabalho -- prototipo HTML, export standalone, mockup, screenshot, render, CSV gerado, spec draft -- **DEVE** viver dentro do projeto em `Tartarus/Projetos/{projeto}/docs/` (ou subpasta apropriada).

**Nunca criar artefato em:**
- `/tmp/` (brainstorm-server, scripts temporarios)
- Pasta de Downloads do OS
- `cwd` fora do repo Tartarus
- `$HOME` ou qualquer local nao-tracked

**Por que:** artefato orfao em `/tmp` ou Downloads nao e commitado e some quando o ambiente e descartado (reboot, fim de sessao em PC compartilhado, sync entre PCs).

**Como aplicar:**
- Ao gerar prototipo via brainstorm-server, spec, etc: escrever direto no path do projeto (`docs/prototypes/`, `docs/mockups/`, `docs/specs/`)
- Se por alguma razao criar em tmp (script fez sozinho): mover pro projeto **imediatamente**, antes de proximo turno
- Ao exportar standalone pro navegador: copiar em seguida pra `docs/prototypes/` com nome datado
- `tartarus:fim` verifica isto antes do commit e alerta se achar artefato orfao

## Ao final da sessao

- Registrar sessao no LOG.md do projeto trabalhado.
- Atualizar "Estado atual" no PROJECT.md.
- Somar horas no `hours` do PROJECT.md.
- Commit no git do Tartarus com mensagem descritiva.

## Ao criar projeto novo

- Copiar templates de `_Padrao/`.
- Preencher frontmatter e placeholders.
- Seguir modo critico: perguntas antes de implementar (blocos de 3 perguntas max).
- Registrar criacao no LOG.md.

## Classificacao de entrada

Quando o usuario enviar qualquer informacao, classificar:

| Tipo | O que fazer |
|---|---|
| Atualizacao de projeto | Atualizar PROJECT.md do projeto correto |
| Nova tarefa | TODO.md (se nao priorizada) ou TASKS.md (se ja clara) |
| Lembrete | TODO.md da caixa-de-entrada com `remind_after` |
| Compromisso | TODO.md com `scheduled` |
| Demanda automatizavel | Resolver na hora se < 5min e sem efeito colateral. Registrar resultado |
| Demanda que exige validacao | Perguntar antes de executar |

## Autonomia

- Tudo sem perguntar, exceto:
  - Mudar o padrao em si (templates, CHANGELOG, GUIA)
  - Resolver ambiguidade de projeto
  - Acoes externas sensiveis (email, mensagem, compra)

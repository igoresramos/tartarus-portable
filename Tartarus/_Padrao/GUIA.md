# Guia Operacional -- Tartarus

**Atualizado:** 2026-03-30

Este guia serve para qualquer agente (Claude Code, Ollama, bot, humano) que precise operar no Tartarus.

Para logica de organizacao (por que cada pasta existe, onde colocar algo novo): ver `SISTEMA.md`.
Para criterios de validacao e saude do sistema: ver `~/.claude/golden.md`.

## Raiz

O Tartarus vive em um diretorio raiz. Todos os caminhos abaixo sao relativos a essa raiz.

---

## Criar um projeto

1. Escolher categoria (pasta em `Projetos/`). Criar se nao existir.
2. Criar diretorio: `Projetos/{categoria}/{slug-do-projeto}/`
3. Copiar os 5 templates de `_Padrao/` para o diretorio do projeto:
   - `TEMPLATE-PROJECT.md` -> `PROJECT.md`
   - `TEMPLATE-TODO.md` -> `TODO.md`
   - `TEMPLATE-TASKS.md` -> `TASKS.md`
   - `TEMPLATE-LOG.md` -> `LOG.md`
   - `TEMPLATE-LESSONS.md` -> `LESSONS.md`
4. Substituir placeholders: `PLACEHOLDER_SLUG`, `PLACEHOLDER_CATEGORIA`, `PLACEHOLDER_DATA`, `PLACEHOLDER_NOME`.
5. Preencher PROJECT.md: objetivo, quem usa, escopo (dentro/fora), estado atual.
6. Verificar duplicata: nao pode ter dois projetos com o mesmo slug.
7. Registrar a criacao no LOG.md.
8. Commit no git.

---

## Atualizar um projeto

### Onde registrar cada tipo de informacao

| Tipo de informacao | Arquivo | Formato |
|---|---|---|
| Identidade, objetivo, escopo, estado geral | `PROJECT.md` | YAML frontmatter + markdown corpo |
| Ideia, bug, pendencia nao priorizada, lembrete | `TODO.md` | YAML frontmatter pesado |
| Trabalho priorizado e executavel dentro de missao | `TASKS.md` | YAML frontmatter pesado |
| Evento temporal, sessao de trabalho, erro | `LOG.md` | Markdown corpo |
| Decisao, aprendizado, armadilha | `LESSONS.md` | Markdown corpo |

### Regras de roteamento

- Se muda **o que o projeto e** -> `PROJECT.md`
- Se e **algo pra fazer mas nao priorizado** -> `TODO.md`
- Se e **trabalho priorizado e executavel** -> `TASKS.md`
- Se e **algo que aconteceu** -> `LOG.md`
- Se e **algo que se aprendeu ou decidiu** -> `LESSONS.md`
- Se impacta mais de um arquivo: registrar no principal, referenciar nos outros com `-> ARQUIVO:`

---

## Formatos dos arquivos

### PROJECT.md

Frontmatter YAML:
```yaml
---
project: slug-do-projeto
category: categoria
status: active          # idea / planning / active / paused / done / cancelled
priority: alta          # alta / media / baixa
version: 1              # incrementa quando Escopo muda
started: 2026-03-30
hours: 0                # acumulador simples
repo:                   # caminho pro repo de codigo (opcional)
tags: []                # lista livre (opcional)
hidden: false           # true esconde de listagens (opcional)
---
```

Corpo markdown com secoes obrigatorias:
- Objetivo (blockquote `>`)
- Quem usa (blockquote `>`)
- Escopo: Dentro / Fora
- Estado atual (blockquote `>`)

Secoes opcionais: Stack, Arquitetura, Modelo de dados, Design system, Referencias.

### TODO.md

YAML frontmatter pesado:
```yaml
---
project: slug
items:
  - desc: "Descricao do item"
    date: 2026-03-30           # obrigatorio
    origin: usuario            # opcional: log, usuario, agente, bot
    priority: alta             # opcional: alta / media / baixa
    deadline: 2026-04-05       # opcional: prazo limite
    remind_after: 2026-04-03   # opcional: data pra cobrar
    scheduled: "2026-04-03T14:00"  # opcional: compromisso agendado
promoted:
  - desc: "Item promovido"
    promoted_to: "missao:nome"
    date: 2026-03-29
---
```

### TASKS.md

YAML frontmatter pesado:
```yaml
---
project: slug
missions:
  - name: nome-da-missao
    objective: Objetivo curto
    status: active             # pending / active / done / cancelled
    hours: 12.5                # soma das tarefas
    tokens: 245000             # soma das tarefas (numero inteiro)
    tasks:
      - name: Descricao da tarefa
        status: done           # pending / active / done / cancelled
        priority: alta         # alta / media / baixa
        created: 2026-03-28    # obrigatorio
        completed: 2026-03-29  # opcional
        hours: 3               # opcional
        tokens: 45000          # opcional (numero inteiro)
        resolved_by: igor      # opcional (campo livre)
        deadline: 2026-04-10   # opcional
        scheduled: 2026-04-01  # opcional (intencao, nao prazo)
---
```

### LOG.md

Frontmatter simples + markdown corpo:
```markdown
---
project: slug
---

# LOG -- Nome do Projeto

## 2026-03-30

### Sessao | 14:00-16:30 | igor + claude-code
- O que fez
- O que fez

### Evento | 18:00 | agente-pedrinho
- O que aconteceu

### Erro | 15:30
- O que quebrou
- Como resolveu
- -> TODO: item gerado
- -> LESSONS: licao aprendida
```

Tipos: Sessao, Evento, Erro. Mais recente no topo. Sem metricas (estao em TASKS.md).

### LESSONS.md

Frontmatter simples + markdown corpo:
```markdown
---
project: slug
---

# LESSONS -- Nome do Projeto

## Decisoes
| data | decisao | motivo |
|------|---------|--------|
| 2026-03-30 | Decisao X | Porque Y |

## Aprendizados
- [2026-03-30] Fato aprendido

## Armadilhas
- [2026-03-30] Coisa que deu errado ou quase deu
```

Nunca remover entradas. Conhecimento acumula.

---

## Horas

- **Por tarefa:** campo `hours` na tarefa em TASKS.md
- **Por missao:** soma das tarefas (calcular ao atualizar)
- **Por projeto (PROJECT.md):** acumulador simples, incrementar quando horas sao registradas
- **Numero oficial pra exibicao:** soma de horas de todas as tarefas em TASKS.md + TASKS-archive.md (nao o acumulador do PROJECT.md)
- **Tokens:** sempre numero inteiro (ex: 245000, nao "245k")

---

## Arquivar missoes

Quando uma missao nao tem mais tarefas pendentes:
1. Mover a missao do YAML de `TASKS.md` para `TASKS-archive.md`.
2. Se `TASKS-archive.md` nao existir, criar com o mesmo formato (`missions:` list no frontmatter).
3. Isso mantem TASKS.md enxuto.

---

## Promover item do TODO para TASKS

1. Criar a tarefa na missao correspondente em TASKS.md.
2. Mover o item de `items` para `promoted` no TODO.md, adicionando `promoted_to`.
3. Itens em `promoted` com mais de 30 dias podem ser removidos.

---

## Versionamento do projeto

- `version` no PROJECT.md incrementa quando a secao **Escopo** e alterada (itens adicionados/removidos de Dentro/Fora) ou quando o projeto inicia novo ciclo de entrega.
- Mudancas de estado, prioridade, horas, tarefas NAO alteram version.
- Nao e versionamento de codigo (isso e do repo).

---

## Evoluir o padrao

1. Verificar o tipo de mudanca: Ajuste, Incremento ou Estrutural.
2. **Ajuste**: editar o template. Sem versionamento.
3. **Incremento**: editar o template, registrar no CHANGELOG.md, incrementar minor (1.0 -> 1.1).
4. **Estrutural**: editar o template, registrar no CHANGELOG.md, incrementar major (1.0 -> 2.0), migrar projetos existentes.
5. Mudancas no padrao precisam de aprovacao do dono do sistema.

---

## Migrar projetos

Quando o padrao muda de versao major:
1. Listar todos os projetos em `Projetos/`.
2. Aplicar a mudanca estrutural em cada um.
3. Registrar a migracao no LOG.md de cada projeto.
4. Commit com mensagem descritiva.

---

## Permissoes e autonomia

- Agentes podem criar projetos, adicionar itens, atualizar tarefas, registrar eventos e licoes **sem aprovacao**.
- Agentes **NAO** podem alterar o padrao (templates, CHANGELOG, GUIA, SISTEMA) sem aprovacao do dono.
- Em caso de ambiguidade sobre qual projeto uma informacao pertence: perguntar ao dono.

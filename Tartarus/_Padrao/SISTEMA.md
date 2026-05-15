# Sistema Tartarus -- Logica de Organizacao

**Atualizado:** 2026-03-30

Pra entender por que cada coisa esta onde esta e saber onde colocar algo novo.

---

## O principio

Existem 3 tipos de coisa nesse sistema:

1. **Dados de projeto** -- o que esta acontecendo no mundo real (tarefas, decisoes, horas, estado)
2. **Comportamento da IA** -- como o Claude deve agir (regras, comandos, automacoes)
3. **Memoria** -- o que o Claude precisa lembrar entre sessoes (preferencias, contexto, correcoes)

Cada tipo tem seu lugar. Nunca se misturam.

---

## Onde cada tipo mora e por que

### Tartarus (`OneDrive/Documentos/Tartarus/`)

**O que vai aqui:** tudo que descreve projetos e o padrao que eles seguem.

**Por que aqui:** porque e a fonte de verdade que qualquer coisa pode ler -- Claude, front-end futuro, bot futuro, voce mesmo. Fica no OneDrive pra sincronizar. Fica no git pra ter historico.

**Subpastas:**

| Pasta | Logica |
|---|---|
| `Projetos/` | Dados dos projetos. 5 arquivos obrigatorios por projeto. |
| `_Padrao/` | Templates, guia operacional, spec do padrao, ESTE ARQUIVO. |
| `_Backup/claude/` | Copia de seguranca de ~/.claude/. NINGUEM le ou atua sobre essa pasta. So o script de backup escreve aqui. |

**Como decidir se algo vai aqui:**
- E sobre um projeto? -> `Projetos/`
- E sobre o padrao que projetos seguem? -> `_Padrao/`
- E sobre como a IA se comporta? -> NAO vai aqui

### Pasta do Claude (`~/.claude/`)

**O que vai aqui:** tudo que diz ao Claude como trabalhar.

**Por que aqui:** porque e onde o Claude Code procura configuracao. E local na maquina. Backup automatico pro Tartarus/_Backup/ a cada sessao.

**Subpastas e a logica de cada uma:**

| Local | Logica |
|---|---|
| `CLAUDE.md` | Regras fundamentais que SEMPRE se aplicam. Curto (< 200 linhas). Tipo "constituicao" do Claude. |
| `golden.md` | O "checklist oficial" do sistema. Define o que deveria existir e o que e proibido. Nada executa a partir dele -- serve como referencia pro diagnostico. |
| `silver.md` | Golden anterior. Quando golden atualiza, a antiga vira silver. |
| `bronze.md` | Silver anterior. 3 geracoes de historico. |
| `rules/` | Regras detalhadas de comportamento. Carregam toda sessao. So 2 arquivos: tartarus.md (interacao com Tartarus) e qualidade.md (self-review e melhoria). |
| `commands/` | Acoes invocaveis pelo usuario via `/comando`. Carregam so quando chamadas. Cada arquivo tem frontmatter com name e description pro triggering. |
| `scripts/` | Codigo que roda automaticamente (hooks). 3 scripts: panorama (SessionStart), backup (Stop), rotacao golden. |
| `settings.json` | Config tecnica: hooks, permissoes, plugins. |

**Como decidir se algo vai aqui:**
- E uma regra de como o Claude age? -> `rules/`
- E um comando que o usuario invoca? -> `commands/`
- E um script que roda sozinho? -> `scripts/`
- E o que "deveria existir" no sistema? -> `golden.md`
- E dado de projeto? -> NAO vai aqui, vai no Tartarus

### Memoria (`~/.claude/projects/.../memory/`)

**O que vai aqui:** coisas que o Claude aprendeu sobre voce e sobre o trabalho que precisam sobreviver entre sessoes.

**Por que aqui:** porque o Claude Code tem um sistema de memoria embutido que le esses arquivos no inicio de cada sessao. E o unico mecanismo que o Claude tem pra "lembrar" de conversas passadas.

**Como decidir se algo vai aqui:**
- E algo sobre voce que afeta como o Claude trabalha? -> memoria (type: user)
- E uma correcao que voce fez e nao quer repetir? -> memoria (type: feedback)
- E um fato sobre um projeto que nao esta no Tartarus? -> memoria (type: project)
- E um link pra recurso externo? -> memoria (type: reference)
- Ja esta em uma rule ou no CLAUDE.md? -> NAO duplicar na memoria

---

## Decisoes de design

**Por que separar Tartarus da pasta do Claude?**
Porque Tartarus e dados e a pasta do Claude e comportamento. Se misturar, o front-end futuro teria que filtrar arquivos de config no meio dos projetos. E se a IA mudar (trocar Claude por outra), o Tartarus continua funcionando.

**Por que rules separadas do CLAUDE.md?**
Porque CLAUDE.md tem limite de ~200 linhas pra funcionar bem. Regras detalhadas iam estourar. Em rules/ cada arquivo tem um tema, facil de achar e editar.

**Por que golden separada das rules?**
Porque golden e "o que deveria existir" e rules e "como se comportar". Golden e referencia passiva, rules e instrucao ativa. Se misturar, o Claude tenta "seguir" a golden como se fosse comportamento, quando na verdade ela so serve pro diagnostico comparar.

**Por que silver/bronze?**
Porque quando a golden muda, voce precisa saber o que era antes. 3 geracoes de historico sem depender de git.

**Por que backup no Tartarus?**
Porque ~/.claude/ vive no WSL que pode resetar. O backup copia tudo pro Tartarus que fica no OneDrive. Se WSL morrer, restaura dali.

**Por que memoria separada de rules?**
Porque regras sao fixas (voce define) e memorias sao aprendidas (o Claude descobre). Regras nao mudam sozinhas. Memorias o Claude cria e atualiza conforme trabalha.

**Por que commands separados de rules?**
Porque rules carregam sempre (custo de token fixo) e commands carregam so quando invocados (custo sob demanda). Se uma skill grande ficasse em rules, gastaria tokens toda sessao mesmo quando nao usada.

---

## Arvore de decisao: onde colocar algo novo?

```
Algo novo surgiu. Onde vai?

E sobre um projeto?
  -> Tartarus/Projetos/{categoria}/{projeto}/
  -> Qual arquivo? Ver GUIA.md (matriz de atualizacao)

E sobre o padrao de projetos?
  -> Tartarus/_Padrao/

E uma regra de como o Claude deve agir?
  -> Curta e fundamental? CLAUDE.md
  -> Detalhada e especifica? rules/{tema}.md

E um comando que o usuario invoca?
  -> commands/{namespace}:{nome}.md

E um script automatico?
  -> scripts/{nome}.sh + registrar em settings.json

E o que o sistema deveria ter?
  -> golden.md (rodar golden-rotate.sh antes de editar)

E algo que o Claude precisa lembrar entre sessoes?
  -> memory/{tipo}_{tema}.md + registrar em MEMORY.md
  -> Ja existe em rules ou CLAUDE.md? Nao duplicar.

Nao sabe?
  -> Se e dado, vai no Tartarus
  -> Se e comportamento, vai em ~/.claude/
  -> Se e memoria, vai em memory/
  -> Na duvida, pergunte
```

---

## Regra de isolamento

**Cada tipo de arquivo so existe na pasta designada. Sem excecao.**

- Arquivo de regra fora de `rules/` -> erro
- Arquivo de memoria fora de `memory/` -> erro
- Arquivo de skill fora de `commands/` -> erro
- Dados de projeto fora de `Tartarus/Projetos/` -> erro
- Config de IA dentro do Tartarus -> erro
- Qualquer .md solto em `~/.claude/` raiz que nao seja CLAUDE.md, golden.md, silver.md, bronze.md -> erro

O `/claude:diagnostico` verifica isso contra a `golden.md`. Se encontrar arquivo fora do lugar, reporta como CRITICO.

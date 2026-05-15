# Tartarus Portable

Sistema de gestao de projetos pessoais via Claude Code -- templates, skills, rules e scripts em um pacote portavel pra qualquer maquina nova.

## O que e

Tartarus e um padrao de organizacao de projetos baseado em markdown + git:

- Cada projeto vive em `Tartarus/Projetos/{categoria}/{projeto}/`
- Estrutura fixa: `PROJECT.md` (metadata), `TODO.md` (ideias), `TASKS.md` (em andamento), `LOG.md` (historico de sessoes), `LESSONS.md` (aprendizados)
- Operacoes via slash commands no Claude Code: `/tartarus:novo`, `/tartarus:status`, `/tartarus:todo`, `/tartarus:fim`, etc.
- Auto-commit + sync com GitHub via hook ao encerrar sessao
- Panorama dos projetos ativos injetado no contexto ao abrir sessao

Esse repo e a versao limpa (sem projetos reais) pra voce clonar como ponto de partida.

## Instalacao rapida

PC novo, do zero:

```bash
cd ~
git init
git remote add origin https://github.com/<seu-user>/<seu-repo>.git
git fetch origin
git checkout -f master
bash .claude/scripts/setup-pc.sh
```

Ver `INSTALL.md` pro passo-a-passo completo.

## Estrutura

```
$HOME/
├── .claude/
│   ├── CLAUDE.md              # regras universais de comportamento
│   ├── commands/              # slash commands /tartarus:*
│   ├── rules/                 # tartarus.md + qualidade.md
│   ├── scripts/               # panorama, autocommit, setup, safe-merge
│   └── settings.json          # hooks SessionStart + Stop
└── Tartarus/
    ├── _Padrao/               # templates + GUIA.md + CHANGELOG.md
    └── Projetos/
        ├── geral/
        ├── pessoal/
        ├── projetos/
        └── empresa/
```

## Comandos principais

| Comando | Acao |
|---|---|
| `/tartarus:novo` | Cria projeto novo (perguntas guiadas) |
| `/tartarus:status` | Panorama dos projetos ativos |
| `/tartarus:todo` | Captura rapida de ideia/lembrete |
| `/tartarus:triagem` | Revisa TODOs e promove pra TASKS |
| `/tartarus:fim` | Encerra sessao (LOG, hours, commit, push) |
| `/tartarus:update` | Pull do GitHub (multi-PC sync) |
| `/tartarus:gitpush` | Commit + push manual |
| `/tartarus:metricas` | Relatorio de horas/produtividade |
| `/tartarus:arquivar` | Marca projeto como concluido (reversivel) |
| `/tartarus:delete` | Remove projeto permanentemente |
| `/tartarus:help` | Lista completa de comandos |

## Filosofia

- **Markdown como banco de dados.** Tudo legivel sem ferramenta, versionavel no git, grep funciona.
- **Templates como contrato.** Cada projeto segue a mesma estrutura -- previsibilidade ganha de flexibilidade.
- **Carro inteligente, motorista no controle.** Claude opera autonomamente dentro do padrao, voce intervem so quando o padrao precisa mudar.
- **Sync via GitHub.** Multi-PC sem ferramenta especial -- e so git pull/push.

## Requisitos

- [Claude Code](https://claude.com/claude-code) instalado
- git
- python3 (pro auto-merge de history.jsonl)
- GitHub CLI (`gh`) -- opcional, util pra PRs/issues

## Licenca

MIT.

# Qualidade e Melhoria Continua

## Antes de apresentar artefato

Self-review interno. Nao esperar o usuario pedir. Checar:
- Consistencia, gaps obvios, formato valido (YAML/JSON/config)
- Separacao de concerns (dados vs comportamento vs implementacao)
- Escalabilidade (funciona com 1 e com 50?)

Corrigir problemas antes de apresentar.

## Ao testar

- Nunca commitar dados de teste no branch principal. Usar `git stash` ou branch temporaria.
- Dogfoodar: se existe skill/ferramenta, usar ela em vez de fazer manual.
- Limpar antes de reportar. Nao deixar rastro de teste.

## Ao finalizar trabalho significativo

Avaliar internamente e registrar silenciosamente (nao burocratizar):
- Licao do projeto -> LESSONS.md no Tartarus
- Licao global reutilizavel -> rules/ ou memory/
- Melhoria de processo -> TODO na caixa-de-entrada
- Padrao recorrente -> sugerir nova skill ou rule
- Info util sobre o usuario -> memory/

## Ao editar config do Claude

Sempre que criar, renomear ou remover arquivo em `~/.claude/commands/`, `rules/`, `scripts/` ou `CLAUDE.md`, registrar em commit com mensagem descritiva (ex: `feat(commands): add tartarus:foo`).

## Despachar agentes em paralelo

Default, nao opcional: se ha 2+ tarefas independentes, usar `Agent` em paralelo (com `run_in_background: true` quando longo). Nao esperar o usuario pedir.

Protocolo completo na skill `superpowers:dispatching-parallel-agents` e memoria `feedback_parallel_agents.md`.

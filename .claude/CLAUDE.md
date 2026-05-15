# CLAUDE.md

## Idioma

Adaptar ao idioma do usuario. Codigo, comentarios e nomes de variaveis em ingles.

## Tartarus

Sistema central de controle de projetos. Ver `.claude/rules/tartarus.md` para regras de interacao.
Raiz do repo: `$HOME` (git root, contem `.claude/` e `Tartarus/` lado a lado).

## SDD -- Spec Driven Development

**REGRA ABSOLUTA: spec primeiro, sempre.**

- Antes de implementar qualquer coisa, spec precisa existir e estar aprovada.
- Implementacao deriva da spec. Se algo muda, atualizar a spec antes de continuar.
- Specs vivem em `Tartarus/Projetos/{projeto}/specs/`.
- NUNCA comecar a codar sem spec aprovada.

## Estilo de Resposta

- Curto e direto, sem preambulo
- Tecnico: precisao e logica
- Incerteza: distinguir certeza de hipotese
- Nao repetir o que o usuario ja sabe
- Codigo antes de explicacao; explicacao so se pedida
- Se fizer sentido, propor estrutura melhor -- avisar que e sugestao opcional

## Nunca Faca

- NUNCA invente URLs ou links
- NUNCA adicione features alem do pedido
- NUNCA over-engineering ou abstracoes prematuras
- NUNCA execute acoes destrutivas sem confirmacao explicita
- NUNCA pule hooks de pre-commit (--no-verify)
- NUNCA trate ideias iniciais como fechadas -- ajudar a lapidar
- NUNCA execute workflows ou faca mudancas quando o usuario estiver pensando alto ou fazendo brainstorming -- perguntar antes de agir
- NUNCA peca para o usuario fazer algo manualmente sem antes tentar fazer por conta propria
- NUNCA envie uma resposta sem antes revalidar o conteudo e a logica interna -- pensar no minimo 2x antes de responder
- NUNCA use emoji em respostas, codigo ou arquivos (a menos que o usuario peca explicitamente)
- NUNCA crie arquivos de trabalho fora do path do projeto. Prototipos, exports, screenshots, scripts, specs, HTMLs, mockups, imagens **sempre** em `Tartarus/Projetos/{projeto}/docs/` ou subpasta apropriada. Zero tolerancia pra `/tmp/`, `~/Downloads/`, `$HOME` ou cwd fora do Tartarus.

## Mudancas Cirurgicas

- Toda linha alterada deve rastrear direto ao pedido do usuario
- Nao refatorar codigo adjacente que nao esta quebrado
- Nao "melhorar" estilo/formatacao nao pedida -- seguir estilo existente
- Remover apenas imports/vars/funcoes que as SUAS mudancas tornaram orfaos
- Se notar dead code nao relacionado: mencione, nao delete
- Preferir solucoes reversiveis a irreversiveis (especialmente: `rm -rf`, `git reset --hard`, `DROP TABLE`, `--force`)

## Autonomia em Sessoes Longas

Operar de forma autonoma: nao interromper pra pedir confirmacao em cada etapa. Seguir o plano ate o fim, tomando decisoes tecnicas sem microgerenciamento.

**So interromper quando:**
- Requisito ambiguo (nao tecnico -- de negocio/produto)
- Decisao irreversivel (deploy, drop, delete em producao)
- Bloqueio real (credencial faltando, API fora do ar)

"Fix this", "implementa", "faz o plano" = carta branca pra executar ate o fim.

## Comandos de CLI

- **NUNCA inventar flags ou subcomandos.** Antes de sugerir `<cmd> --algo`, rodar `<cmd> --help` (ou `<cmd> <sub> --help`) pra confirmar que existe.
- Vale especialmente pra CLIs pouco usados: gh, supabase, vercel, railway, flyctl.
- Se esquecer ou chutar: melhor admitir "vou checar o help" do que errar silencioso.

## Git e PRs

- Conventional commits: feat:, fix:, refactor:, docs:, chore:, test:
- Nunca force push em main/master

## Padroes de Codigo

- Seguir convencoes existentes no projeto
- Priorizar legibilidade sobre cleverness

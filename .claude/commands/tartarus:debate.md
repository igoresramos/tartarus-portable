---
name: tartarus:debate
description: "Run structured multi-round debates between external AI models via OpenRouter API. Use this skill when the user wants to debate a technical decision, compare implementation approaches, get multiple AI perspectives on architecture, design, or planning. Also trigger on 'debate', 'debater', 'confrontar ideias', 'pedir opiniao de IAs', 'round de debate', 'multiplas perspectivas', 'comparar abordagens', 'pedir pra IAs debaterem'."
---

# Debate Estruturado entre IAs

Orquestra debates de 5 rounds entre modelos de IA externos via OpenRouter. Cada modelo recebe o contexto do projeto e debate independentemente, com rounds progressivos de confronto e sintese.

## Argumentos

- Primeiro argumento: topico do debate (obrigatorio)
- `--context ARQUIVO`: path pra arquivo com contexto adicional
- `--models modelo1,modelo2,...`: override dos modelos (default: 4 modelos)
- `--output DIR`: onde salvar arquivos do debate
- `--project NOME`: projeto Tartarus associado

Exemplo: `/tartarus:debate "plano de implementacao v1" --context specs/foundation.md --project projeto-ancora`

Parsear do `$ARGUMENTS`. Se topico nao fornecido, perguntar.

## Modelos Default

1. `xiaomi/mimo-v2-pro` (MiMo v2 Pro)
2. `deepseek/deepseek-v3.2` (DeepSeek v3.2)
3. `minimax/minimax-m2.7` (MiniMax M2.7)
4. `openai/gpt-5.4-mini` (GPT-5.4 Mini)

## Setup

1. Obter API key do OpenRouter da variavel de ambiente:
   ```bash
   API_KEY="${OPENROUTER_API_KEY:?Set OPENROUTER_API_KEY in your shell env or secrets manager}"
   ```
   Se a env var nao estiver setada, pedir pro usuario configurar (ex: `export OPENROUTER_API_KEY=...` no `.bashrc`/`.zshrc` ou via secrets manager como Bitwarden, 1Password, pass).

2. Criar diretorio de output:
   - Se `--output` fornecido, usar esse
   - Se `--project` fornecido, usar `Tartarus/Projetos/{categoria}/{projeto}/v0/docs/debate-{topico-slug}/`
   - Senao, usar diretorio atual + `debate-{topico-slug}/`

3. Montar o prompt base com o topico + contexto. Se `--context` fornecido, ler o arquivo e incluir no prompt.

## Os 5 Rounds

### Round 1: Abertura

Cada modelo recebe o contexto e apresenta sua proposta completa.

**Prompt template:**
```
Voce e um debatedor tecnico em um debate sobre: {TOPICO}

CONTEXTO:
{CONTEXTO}

Este e o Round 1: ABERTURA. Apresente sua proposta COMPLETA.
Seja opinativo, detalhado e completo. Maximo 800 palavras. Responda em pt-BR.
```

**Config:** temperature 0.8, max_tokens 2500

### Round 2: Ataque

Cada modelo recebe as propostas dos OUTROS 3 e critica.

**Prompt template:**
```
Este e o Round 2: ATAQUE. Abaixo estao as propostas dos outros debatedores:

{PROPOSTAS_OUTROS}

Identifique FALHAS e FRAQUEZAS de cada proposta adversaria.
Seja incisivo mas tecnico -- ataque as ideias, nao as pessoas.
Foque nos 3-4 pontos de maior divergencia.
Maximo 600 palavras. Responda em pt-BR.
```

**Config:** temperature 0.8, max_tokens 2000

### Round 3: Replica

Cada modelo recebe SUA proposta original + os ataques dos outros 3 e se defende.

**Prompt template:**
```
Este e o Round 3: REPLICA. Sua proposta original:

{MINHA_PROPOSTA}

Ataques que recebeu:

{ATAQUES_OUTROS}

Defenda sua proposta. Reconheca pontos validos se houver.
Maximo 600 palavras. Responda em pt-BR.
```

**Config:** temperature 0.8, max_tokens 2000

### Round 4: Conciliacao

Cada modelo recebe TODO o historico (rounds 1-3) e busca consenso.

**Prompt template:**
```
Este e o Round 4: CONCILIACAO. Historico completo do debate:

{TODOS_ROUNDS_1_A_3}

Identifique PONTOS DE CONSENSO e DIVERGENCIAS irreconciliaveis.
Proponha CONCESSOES e uma SINTESE que incorpore o melhor de cada.
Maximo 600 palavras. Responda em pt-BR.
```

**Config:** temperature 0.7, max_tokens 2000

### Round 5: Votacao com Argumentos Finais

Cada modelo recebe TODO o historico (rounds 1-4) e vota.

**Prompt template:**
```
Este e o Round 5: VOTACAO COM ARGUMENTOS FINAIS. Historico completo:

{TODOS_ROUNDS_1_A_4}

FORMATO OBRIGATORIO:
## Argumento Final
(maximo 200 palavras)

## Voto
Voto em: [nome do debatedor]
Razoes:
1. ...
2. ...
3. ...

## Plano Final Proposto
(proposta consolidada com fases numeradas)

Maximo 600 palavras. Responda em pt-BR.
```

**Config:** temperature 0.7, max_tokens 2000

## Execucao Tecnica

Para CADA round, chamar os 4 modelos em PARALELO:

1. Montar payload JSON via python3 (garante escaping correto):
   ```python
   python3 -c "
   import json
   prompt = open('/tmp/debate-prompt-{model}.txt').read()
   print(json.dumps({
       'model': '{MODEL_ID}',
       'messages': [{'role': 'user', 'content': prompt}],
       'max_tokens': {MAX_TOKENS},
       'temperature': {TEMPERATURE}
   }))
   " > /tmp/debate-payload-{model}.json
   ```

2. Chamar via curl em paralelo:
   ```bash
   curl -s https://openrouter.ai/api/v1/chat/completions \
     -H "Authorization: Bearer $API_KEY" \
     -H "Content-Type: application/json" \
     -d @/tmp/debate-payload-{model}.json
   ```

3. Extrair resposta:
   ```python
   python3 -c "
   import sys,json
   r=json.load(sys.stdin)
   if 'choices' in r: print(r['choices'][0]['message']['content'])
   else: print('ERROR:', json.dumps(r)[:500])
   "
   ```

4. Salvar cada resposta em `{output}/round{N}-{modelo}.md` com header:
   ```markdown
   # Round {N}: {Nome do Round} -- {Nome do Modelo}
   > Modelo: {model_id}

   {resposta}
   ```

5. Usar `&` e `wait` pra paralelizar. NAO esperar entre rounds -- executar tudo em sequencia continua.

## Compilacao Final

Apos os 5 rounds, compilar documento unico `debate-{topico}.md`:

```markdown
---
tipo: debate
projeto: {projeto se fornecido}
assunto: {topico}
data: {data de hoje}
debatedores: [{modelos usados}]
rounds: [abertura, ataque, replica, conciliacao, votacao]
vencedor: {extrair dos votos}
---

# Debate: {Topico}

**Debatedores:** {lista}
**Rounds:** Abertura > Ataque > Replica > Conciliacao > Votacao

---

{conteudo de todos os rounds, separados por headers e ---}

# RESULTADO

**Votacao: {X}/4 para {vencedor}**
```

Extrair votos com: `grep -i "voto em" {output}/round5-*.md`

## Apos o Debate

1. Apresentar ao usuario:
   - Resultado da votacao
   - Resumo das convergencias principais
   - Plano final proposto pelo vencedor

2. Se `--project` foi fornecido e e projeto Tartarus:
   - Registrar debate no LOG.md do projeto
   - Adicionar documento compilado na pasta docs/ do projeto

## Regras

- NAO pausar entre rounds -- executar tudo de uma vez e apresentar resultado final
- NAO inventar respostas -- toda resposta vem dos modelos externos via API
- Se API retornar erro, reportar qual modelo falhou e continuar com os demais
- Se a env var OPENROUTER_API_KEY nao estiver setada, pedir pro usuario fornecer a key manualmente
- Limpar arquivos temporarios em /tmp/ ao final
- Se algum modelo nao responder, continuar o debate com os que responderam
- Ao final, fazer commit se projeto Tartarus: `chore: debate {topico} -- {vencedor} ({X}/4 votos)`

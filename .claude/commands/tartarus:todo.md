---
name: tartarus:todo
description: Quick capture of a TODO item into a Tartarus project. Use this when the user mentions a task, reminder, idea, "lembra de", "adiciona", "anota", "registra", "comprar", "ligar pra", or any loose item that needs tracking. Also use when the user dictates something that sounds like a to-do or reminder, even without saying "todo".
---

# Captura rapida de TODO no Tartarus

Adiciona um item ao TODO.md de um projeto. Captura rapida, zero fricção.

## Instrucoes

1. Parsear o que o usuario disse. Extrair:
   - Descricao do item
   - Projeto destino (se mencionado)
   - Prioridade (se mencionada)
   - Prazo (se mencionado)
   - Horario agendado (se mencionado)
   - Data de lembrete (se mencionado algo como "me lembra dia X", "daqui 3 dias")

2. Se o projeto nao foi especificado, usar `caixa-de-entrada`.

3. Montar o item YAML:
   ```yaml
   - desc: "{descricao}"
     date: {data-de-hoje}
     priority: {prioridade se informada}
     deadline: {prazo se informado}
     remind_after: {data de lembrete se informada}
     scheduled: "{data/hora se informado}"
     origin: usuario
   ```
   Omitir campos nao informados.

4. Adicionar o item na lista `items` do TODO.md do projeto.

5. Commit no git (repo root = ~/):
   ```bash
   cd $HOME
   git add "Tartarus/Projetos/{categoria}/{slug}/TODO.md"
   git commit -m "feat: add TODO item to {slug}"
   ```

6. Confirmar ao usuario: o que foi registrado, em qual projeto, com quais campos.

## Exemplos de uso

- `/tartarus:todo comprar batata` -> caixa-de-entrada, sem prazo
- `/tartarus:todo ligar pro fornecedor amanha` -> caixa-de-entrada, deadline amanha
- `/tartarus:todo sensor-temperatura: testar cabo de 5m` -> projeto sensor-temperatura, sem prazo
- `/tartarus:todo reuniao com cliente quinta 14h` -> caixa-de-entrada, scheduled quinta 14h
- `/tartarus:todo me lembra de pagar boleto dia 5` -> caixa-de-entrada, remind_after dia 5

## Regras
- Se o texto comeca com "{slug}:" interpreta como projeto destino
- Converter datas relativas ("amanha", "quinta", "daqui 3 dias") pra datas absolutas
- Nunca perguntar nada. Captura e registra direto. Se faltar info, usa defaults.
- Tartarus raiz: definida em rules/tartarus.md

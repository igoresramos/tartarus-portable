---
name: tartarus:arquivar
description: Archive a Tartarus project (reversible - sets hidden+done). Use when the user wants to "arquivar", "esconder", "concluir projeto", "tirar do radar", "marcar como concluido", "projeto ta done", "terminei o projeto", "sumir do panorama", "tirar do status", "nao preciso mais ver", or mark a project as finished without deleting it. Also trigger when the user says a project is complete, delivered, or no longer active and wants it hidden from the panorama.
---

# Arquivar projeto no Tartarus

Marca um projeto como concluido/arquivado. O projeto some do panorama e do board mas continua existindo. Reversivel.

## Instrucoes

1. Identificar o projeto. Se o usuario nao especificar, listar projetos ativos e perguntar qual.

2. Ler o PROJECT.md do projeto.

3. Atualizar frontmatter:
   - `status: done` (ou `cancelled` se o usuario indicar)
   - `hidden: true`

4. Registrar no LOG.md:
   ```
   ## {data-de-hoje}

   ### Evento | {quem}
   - Projeto arquivado via /tartarus:arquivar
   ```

5. Commit no git (repo root = ~/):
   ```bash
   cd $HOME
   git add "Tartarus/Projetos/{categoria}/{slug}/"
   git commit -m "chore: archive project {slug}"
   ```

6. Confirmar ao usuario.

## Desarquivar

Se o usuario pedir pra reativar um projeto arquivado:
1. Atualizar `status: active` e `hidden: false` no PROJECT.md
2. Registrar no LOG.md
3. Commit

## Regras
- Nao pedir confirmacao pra arquivar (e reversivel)
- Tartarus raiz: definida em rules/tartarus.md

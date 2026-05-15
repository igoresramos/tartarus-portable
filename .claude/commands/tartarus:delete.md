---
name: tartarus:delete
description: >
  Permanently delete a Tartarus project directory via git rm (irreversible, requires
  explicit user confirmation). Use when the user wants to "deletar projeto",
  "apagar projeto", "remover projeto", "excluir projeto", "eliminar projeto",
  "remove de vez", "apagar permanentemente", "nao quero mais esse projeto", or any
  request to permanently remove a Tartarus project from the system. This skill handles
  the full deletion workflow: shows summary of what will be lost, requires explicit
  "sim" confirmation, runs git rm, and cleans up empty categories. You MUST use this
  skill for any Tartarus project deletion - do not attempt to delete project
  directories manually. Always suggest tartarus:arquivar as alternative if the user
  seems hesitant.
---

# Deletar projeto do Tartarus

Apaga o diretorio inteiro de um projeto. Irreversivel (historico preservado no git).

## Instrucoes

1. Identificar o projeto. Se o usuario nao especificar, listar projetos e perguntar qual.

2. Mostrar resumo do que sera deletado:
   ```
   DELETAR: {slug}
   Categoria: {categoria}
   Status: {status}
   Horas: {hours}h
   Missoes: {N}
   TODO items: {M}
   Arquivos: PROJECT.md, TODO.md, TASKS.md, LOG.md, LESSONS.md
   ```

3. **PEDIR CONFIRMACAO EXPLICITA.** Mostrar: "Isso vai apagar todos os arquivos do projeto. O historico fica no git. Confirma? (sim/nao)"

4. Se confirmado:
   ```bash
   cd $HOME
   git rm -r "Tartarus/Projetos/{categoria}/{slug}/"
   git commit -m "chore: delete project {slug}"
   ```

5. Se a pasta da categoria ficou vazia, remover:
   ```bash
   rmdir "Tartarus/Projetos/{categoria}/" 2>/dev/null
   ```

6. Confirmar ao usuario o que foi deletado.

## Regras
- SEMPRE pedir confirmacao antes de deletar
- NUNCA deletar sem o usuario digitar "sim" explicitamente
- Se o projeto tem horas > 0 ou tarefas ativas, alertar antes de confirmar
- Sugerir /tartarus:arquivar como alternativa se o usuario parecer hesitante
- Tartarus raiz: definida em rules/tartarus.md

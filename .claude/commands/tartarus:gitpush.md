---
name: tartarus:gitpush
description: Commit and push Tartarus changes to GitHub. Use when the user says "push tartarus", "sobe pro github", "manda pro repo", "commit tartarus", "salva no github", "gitpush", "empurra", "envia pro remote", or wants to send local Tartarus changes to the remote repository. Also trigger when finishing work and the user wants to persist changes to GitHub for syncing across PCs.
---

# Push Tartarus para GitHub

Commita mudancas locais e envia para o repositorio remoto.

## Instrucoes

1. Navegar ate a raiz do Tartarus (definida em rules/tartarus.md).

2. Verificar status do repositorio:
   ```bash
   git status --porcelain
   ```
   - Se nao houver mudancas: informar e encerrar.

3. Mostrar resumo das mudancas:
   ```bash
   git diff --stat
   ```
   Listar tambem arquivos untracked.

4. Fazer stage dos arquivos relevantes:
   - Adicionar arquivos modificados e novos
   - Respeitar o `.gitignore` existente
   - NAO usar `git add -A` -- ser especifico

5. Gerar mensagem de commit descritiva baseada nas mudancas:
   - Seguir conventional commits (feat:, chore:, docs:, fix:)
   - Se varias mudancas, resumir o principal
   - Exemplo: `chore: session update - {projeto} - {YYYY-MM-DD}`

6. Commitar:
   ```bash
   git commit -m "{mensagem}"
   ```

7. Mostrar o commit criado e pedir confirmacao antes do push:
   - Exibir: hash, mensagem, arquivos incluidos
   - Perguntar: "Posso fazer push para origin/master?"

8. Se confirmado, push para o remoto:
   ```bash
   git push origin master
   ```

9. Reportar: commit hash, quantidade de arquivos, push OK.

## Regras
- Nunca force push
- Nunca commitar .env, credenciais ou segredos
- Se houver conflitos no push, avisar e sugerir pull primeiro
- Tartarus raiz: definida em rules/tartarus.md

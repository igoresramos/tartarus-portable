---
name: tartarus:novo
description: Create a new project in Tartarus. Use this when the user mentions creating a project, starting something new, "novo projeto", "quero comecar", "vou criar", "cria um projeto", "iniciar projeto", "rastrear desenvolvimento", "organizar o desenvolvimento de", "preciso de um projeto pra", or wants to set up any new initiative, product, system, or effort to track. Also trigger when the user describes a new idea or effort and implies they want structured tracking for it.
---

# Criar novo projeto no Tartarus

Cria um projeto seguindo o padrao Tartarus v1.0.

## Instrucoes

1. Verificar se o usuario ja forneceu informacoes na invocacao do comando. Tudo que ja foi dito nao precisa ser perguntado novamente.

2. Perguntar SOMENTE o que falta (maximo 3 perguntas por vez):

**Minimo obrigatorio:**
- Nome do projeto (gera slug automaticamente)
- Categoria (sugerir existentes ou criar nova)
- Objetivo (1-2 frases)
- Escopo v1: dentro e fora

**Opcional (so perguntar se relevante):**
- Prioridade (default: media)
- Quem usa (default: o proprio usuario)
- Stack/ferramentas
- Repo
- Prazo

3. Verificar duplicata: checar se ja existe projeto com mesmo slug em `Tartarus/Projetos/*/*/`. Se existir, avisar e pedir novo nome.

4. Criar diretorio: `Tartarus/Projetos/{categoria}/{slug}/`

5. Copiar os 5 templates de `Tartarus/_Padrao/` para o diretorio:
   - `TEMPLATE-PROJECT.md` -> `PROJECT.md`
   - `TEMPLATE-TODO.md` -> `TODO.md`
   - `TEMPLATE-TASKS.md` -> `TASKS.md`
   - `TEMPLATE-LOG.md` -> `LOG.md`
   - `TEMPLATE-LESSONS.md` -> `LESSONS.md`

6. Substituir placeholders nos 5 arquivos:
   - `PLACEHOLDER_SLUG` -> slug do projeto
   - `PLACEHOLDER_CATEGORIA` -> categoria
   - `PLACEHOLDER_DATA` -> data de hoje (YYYY-MM-DD)
   - `PLACEHOLDER_NOME` -> nome completo do projeto

7. Preencher PROJECT.md com as respostas do usuario:
   - Objetivo (blockquote)
   - Quem usa (blockquote)
   - Escopo Dentro/Fora (listas)
   - Estado atual: "Recem-criado."
   - Se informou stack, adicionar secao Stack
   - Se informou repo, preencher campo `repo` no frontmatter
   - Se informou prioridade, atualizar campo `priority`

8. Registrar criacao no LOG.md:
   ```
   ## {data-de-hoje}

   ### Evento | usuario + claude-code
   - Projeto criado via /tartarus:novo
   ```

9. Commit no git (repo root = ~/):
   ```bash
   cd $HOME
   git add "Tartarus/Projetos/{categoria}/{slug}/"
   git commit -m "feat: create project {slug}"
   ```

10. Confirmar ao usuario: projeto criado, caminho, arquivos.

## Regras
- Se alguma resposta for vaga, pedir clareza antes de continuar
- Nao criar projeto sem pelo menos: nome, objetivo e escopo
- Se o usuario ja deu tudo na invocacao, nao fazer perguntas -- criar direto
- Tartarus raiz: definida em rules/tartarus.md

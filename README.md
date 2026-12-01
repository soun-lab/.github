# soun-lab/.github

Repositório especial da org `soun-lab`. Os arquivos abaixo valem para todos os repositórios da org, públicos ou privados, que não tenham o seu próprio arquivo do mesmo tipo:

| Arquivo | O que é |
| --- | --- |
| `.github/pull_request_template.md` | Template de PR: o que muda, card do Kanban, como testar e checklist |
| `.github/ISSUE_TEMPLATE/` | Formulários de bug e de feature (com o código `FT-<n>`); issue em branco desligada |
| `.github/CONTRIBUTING.md` | Fluxos de branch (app, API e outros), commits, PRs, segredos e como criar um repositório |
| `profile/README.md` | Texto da página pública da org |

Este repositório precisa ser **público** para o GitHub usar esses padrões. Por isso nada aqui pode citar chave, projeto ou link interno.

O CI (`validar`) roda shellcheck nos scripts, confere o YAML dos formulários e roda o actionlint nas workflows. Ele é check obrigatório no `main`.

## Scripts

Rodar no Git Bash (ou em qualquer bash) com o `gh` logado. Não precisam de mais nada.

| Script | Para quê |
| --- | --- |
| `scripts/proteger-repo.sh <repo> [check ...]` | Aplica o ruleset `soun-lab-padrao`: em `main`, `homolog`, `develop` e `release*`, mudança só por PR, checks informados obrigatórios, sem force push e sem apagar o branch. Rodar de novo atualiza o ruleset. |
| `scripts/cadastrar-secrets.sh <repo> [SECRET ...] [--var NOME=valor ...]` | Cadastra os secrets de Actions do repositório. Pede cada valor no terminal, sem mostrar, e nunca grava nem imprime os valores. |

Exemplos:

```bash
scripts/proteger-repo.sh workflows "actionlint"
scripts/cadastrar-secrets.sh PalavraEmJogo EXPO_TOKEN GH_PAT FIREBASE_TOKEN --var EXPO_OWNER=lthomaz_soun
```

## Por que assim (plano Free)

No GitHub Free, repositório **privado** não tem ruleset nem lê secrets da org. Por isso:

- os repositórios de base (`.github`, `workflows` e os templates) são **públicos** e recebem o ruleset padrão; eles não guardam segredo nenhum;
- os repositórios de produto são **privados** e têm os próprios secrets, cadastrados com `cadastrar-secrets.sh`.

Nunca coloque chave, token, projeto GCP ou URL interna em arquivo de repositório público.

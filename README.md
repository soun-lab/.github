# soun-lab/.github

Repositório especial da org `soun-lab`. O que fica aqui vale para todos os repositórios da org que não tenham o seu próprio (PR template, issue forms, CONTRIBUTING e o perfil da org, que chegam no FT-133).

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

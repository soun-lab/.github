# Como contribuir nos repositórios da soun-lab

Este guia vale para todo repositório da org que não tenha o seu próprio `CONTRIBUTING.md`.

## Antes de começar

Todo trabalho nasce de um card no Kanban **SoUn Features** (Notion), com código `FT-<n>`. O card traz as regras e os critérios de aceite. Se o card não estiver em "Pronta pra dev", ele ainda precisa de refinamento.

## Branches

Nome da branch de trabalho: `feature/FT-<n>_descricao-curta` (ex.: `feature/FT-112_teclado`).

Os branches `main`, `homolog`, `develop` e `release*` só mudam por pull request.

### App (Expo)

```
feature/FT-<n>  →  release_V<versão>  →  develop (APK DEV)  →  main
```

- O padrão do repositório é `homolog`.
- O push na feature abre sozinho o PR para a `release_V<versão>` da versão do `app.json`.
- O PR da release para o `develop` fica sempre atualizado. Mesclar no `develop` gera o APK de DEV e abre o PR para o `main`.

### API (.NET)

```
feature/FT-<n>  →  develop (DEV)  →  release (HOM)  →  main (PROD)
```

- O push na feature abre sozinho o PR para o `develop`.
- Depois de cada deploy, a esteira abre o PR para o próximo ambiente.

### Outros repositórios (ferramentas, scripts, jogos, base)

```
feature/FT-<n>  →  main
```

## Commits

[Conventional Commits](https://www.conventionalcommits.org/pt-br/), em português:

- `feat:` funcionalidade nova
- `fix:` correção
- `chore:` manutenção, dependências, versão
- `docs:` documentação
- `test:` testes
- `ci:` esteira

Cite o card quando ajudar, ex.: `fix: teclado não cobre os campos no Lobby (FT-112)`.

## Pull requests

- Preencha o template: o que muda, card, como testar e checklist.
- O CI precisa passar para mesclar.
- Um PR por card. Se o card ficou grande, divida o card antes.

## Segredos

- Nunca commite chave, token, senha, `google-services.json`, conta de serviço ou ID de projeto de produção.
- Segredos de esteira ficam nos secrets do repositório. Cadastre com `scripts/cadastrar-secrets.sh` deste repositório, que pede cada valor sem mostrar na tela.
- Segredos de execução da API ficam no Secret Manager do projeto.
- Os repositórios públicos têm detecção de segredos e bloqueio de push ligados. Se o push for bloqueado, remova o segredo do commit e gere uma chave nova.

## Repositório novo

1. No GitHub, **Use this template** no template certo, dono `soun-lab`. Repositório de produto é **sempre privado**.
2. Clone e rode o `init` do template. Ele troca os nomes e se apaga.
3. Cadastre os secrets com `scripts/cadastrar-secrets.sh` (a lista está no README do repositório novo).
4. Crie o card no Kanban e o produto em Produtos, com o campo Repositório.

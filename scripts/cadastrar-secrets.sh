#!/usr/bin/env bash
# Cadastra secrets e variáveis de GitHub Actions num repositório.
#
# Uso:
#   scripts/cadastrar-secrets.sh <repo> [SECRET ...] [--var NOME=valor ...]
#
#   <repo>       nome do repositório na org soun-lab (ex.: PalavraEmJogo) ou owner/nome.
#   SECRET       nome de cada secret. O valor é pedido no terminal, sem aparecer na tela.
#   --var N=v    variável (não secreta), por exemplo --var EXPO_OWNER=lthomaz_soun.
#
# Exemplo:
#   scripts/cadastrar-secrets.sh PalavraEmJogo EXPO_TOKEN GH_PAT FIREBASE_TOKEN --var EXPO_OWNER=lthomaz_soun
#
# No plano Free, repositório privado não lê secrets da org, então cada repo
# tem os seus. O script nunca grava nem imprime valores de secrets.

set -euo pipefail

DEFAULT_OWNER="soun-lab"

usage() {
  sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-1}"
}

[[ $# -ge 1 ]] || usage 1
[[ "$1" == "-h" || "$1" == "--help" ]] && usage 0

repo="$1"
shift
[[ "$repo" == */* ]] || repo="$DEFAULT_OWNER/$repo"

secrets=()
vars=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --var)
      [[ $# -ge 2 && "$2" == *=* ]] || { echo "--var precisa de NOME=valor." >&2; exit 1; }
      vars+=("$2")
      shift 2
      ;;
    --var=*)
      vars+=("${1#--var=}")
      shift
      ;;
    -*)
      echo "Opção desconhecida: $1" >&2
      usage 1
      ;;
    *)
      secrets+=("$1")
      shift
      ;;
  esac
done

[[ ${#secrets[@]} -gt 0 || ${#vars[@]} -gt 0 ]] || { echo "Informe ao menos um secret ou uma --var." >&2; exit 1; }

name_ok() { [[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; }

command -v gh >/dev/null || { echo "gh (GitHub CLI) não encontrado." >&2; exit 1; }
gh api "repos/$repo" --silent || { echo "Não achei o repositório $repo ou não tenho acesso." >&2; exit 1; }

for name in "${secrets[@]}"; do
  name_ok "$name" || { echo "Nome de secret inválido: $name" >&2; exit 1; }
  if [[ -t 0 ]]; then
    printf 'Valor de %s (não aparece na tela): ' "$name" >&2
    IFS= read -rs value
    printf '\n' >&2
  else
    echo "Rode este script num terminal interativo para digitar os valores." >&2
    exit 1
  fi
  [[ -n "$value" ]] || { echo "Valor vazio para $name; pulei." >&2; unset value; continue; }
  printf '%s' "$value" | gh secret set "$name" --repo "$repo"
  unset value
done

for pair in "${vars[@]}"; do
  name="${pair%%=*}"
  val="${pair#*=}"
  name_ok "$name" || { echo "Nome de variável inválido: $name" >&2; exit 1; }
  gh variable set "$name" --repo "$repo" --body "$val"
done

echo "Pronto. Secrets em $repo:"
gh secret list --repo "$repo"
[[ ${#vars[@]} -eq 0 ]] || { echo "Variáveis:"; gh variable list --repo "$repo"; }

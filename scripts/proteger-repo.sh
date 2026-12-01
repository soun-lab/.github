#!/usr/bin/env bash
# Aplica o ruleset padrão do SoUnLab (soun-lab-padrao) num repositório.
#
# Uso:
#   scripts/proteger-repo.sh <repo> [check-obrigatorio ...]
#
#   <repo>  nome do repositório na org soun-lab (ex.: workflows) ou owner/nome.
#   check   nome de um check de CI que precisa estar verde para mesclar
#           (ex.: "ci / lint"). Sem checks, o ruleset exige só PR.
#
# O que o ruleset faz em main, homolog, develop e release*:
#   - mudança só por pull request;
#   - os checks informados precisam passar;
#   - sem force push e sem apagar o branch.
# Branches feature/* ficam livres.
#
# No plano Free, rulesets só funcionam em repositórios públicos.
# Rodar de novo atualiza o ruleset existente (não duplica).

set -euo pipefail

RULESET_NAME="soun-lab-padrao"
DEFAULT_OWNER="soun-lab"

usage() {
  sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-1}"
}

[[ $# -ge 1 ]] || usage 1
[[ "$1" == "-h" || "$1" == "--help" ]] && usage 0

repo="$1"
shift
[[ "$repo" == */* ]] || repo="$DEFAULT_OWNER/$repo"

command -v gh >/dev/null || { echo "gh (GitHub CLI) não encontrado." >&2; exit 1; }

visibility="$(gh api "repos/$repo" --jq '.visibility')"
if [[ "$visibility" != "public" ]]; then
  echo "Aviso: $repo é $visibility. No plano Free o GitHub recusa rulesets em repositório privado." >&2
fi

json_str() {
  local s="${1//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '"%s"' "$s"
}

checks_rule=""
if [[ $# -gt 0 ]]; then
  items=""
  for check in "$@"; do
    [[ -n "$items" ]] && items+=","
    items+="{\"context\":$(json_str "$check")}"
  done
  checks_rule=",{\"type\":\"required_status_checks\",\"parameters\":{\"strict_required_status_checks_policy\":false,\"required_status_checks\":[$items]}}"
fi

body="{
  \"name\": $(json_str "$RULESET_NAME"),
  \"target\": \"branch\",
  \"enforcement\": \"active\",
  \"conditions\": {\"ref_name\": {
    \"include\": [\"refs/heads/main\", \"refs/heads/homolog\", \"refs/heads/develop\", \"refs/heads/release*\"],
    \"exclude\": []
  }},
  \"rules\": [
    {\"type\": \"deletion\"},
    {\"type\": \"non_fast_forward\"},
    {\"type\": \"pull_request\", \"parameters\": {
      \"required_approving_review_count\": 0,
      \"dismiss_stale_reviews_on_push\": false,
      \"require_code_owner_review\": false,
      \"require_last_push_approval\": false,
      \"required_review_thread_resolution\": false
    }}$checks_rule
  ]
}"

existing_id="$(gh api "repos/$repo/rulesets" --jq ".[] | select(.name == \"$RULESET_NAME\") | .id" | head -n1)"

if [[ -n "$existing_id" ]]; then
  echo "$body" | gh api --method PUT "repos/$repo/rulesets/$existing_id" --input - --jq '"Ruleset \(.name) atualizado (id \(.id))."'
else
  echo "$body" | gh api --method POST "repos/$repo/rulesets" --input - --jq '"Ruleset \(.name) criado (id \(.id))."'
fi

#!/usr/bin/env bash
# Regle : un composant = un dossier terraform/environments/<env>/<composant>/ qui contient des .tf
# Les modules (terraform/modules/) et le reste du depot ne declenchent rien.
set -euo pipefail
BASE="$1"; HEAD="$2"

if [ "$BASE" = "ALL" ] || [ "$BASE" = "0000000000000000000000000000000000000000" ]; then
  FILES=$(git ls-files 'terraform/environments/')
else
  FILES=$(git diff --name-only "$BASE" "$HEAD")
fi

COMPS=$(echo "$FILES" | grep -E '^terraform/environments/[^/]+/[^/]+/' | cut -d/ -f1-4 | sort -u || true)

KEEP=""
for d in $COMPS; do
  if ls "$d"/*.tf >/dev/null 2>&1; then KEEP="$KEEP$d"$'\n'; fi
done

NETS=$(printf '%s' "$KEEP" | grep -E '/network$' || true)
APPS=$(printf '%s' "$KEEP" | grep -vE '/network$' | grep . || true)

to_json() { if [ -z "$1" ]; then echo '[]'; else printf '%s\n' "$1" | jq -R . | jq -cs .; fi; }

NJ=$(to_json "$NETS"); AJ=$(to_json "$APPS")
ANY=false; [ "$NJ" != "[]" ] || [ "$AJ" != "[]" ] && ANY=true

echo "Composants network : $NJ"
echo "Autres composants  : $AJ"
{ echo "networks=$NJ"; echo "apps=$AJ"; echo "any=$ANY"; } >> "$GITHUB_OUTPUT"
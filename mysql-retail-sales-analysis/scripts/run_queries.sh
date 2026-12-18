#!/usr/bin/env bash
# Run one query file, or all of them, inside the running MySQL container.
#   ./scripts/run_queries.sh                      # run every file in queries/
#   ./scripts/run_queries.sh queries/05_*.sql     # run selected files
#   ./scripts/run_queries.sh --save               # run all and save output to results/
set -euo pipefail
cd "$(dirname "$0")/.."

SAVE=0
if [[ "${1:-}" == "--save" ]]; then SAVE=1; shift; fi
FILES=("$@")
[[ ${#FILES[@]} -eq 0 ]] && FILES=(queries/*.sql)

for f in "${FILES[@]}"; do
  echo "=== $f"
  if [[ $SAVE -eq 1 ]]; then
    out="results/$(basename "${f%.sql}").txt"
    docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -t 2>/dev/null' < "$f" | tee "$out"
  else
    docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -t 2>/dev/null' < "$f"
  fi
done

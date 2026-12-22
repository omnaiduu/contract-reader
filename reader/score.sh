#!/usr/bin/env bash
# Score the replies in <out dir>/replies: finding clauses, both sets of tricks and, when the calibration replies are
# there, the auto-approve cut-off.
# Usage: bash reader/score.sh <out dir>
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1

out=$(cd "${1:?usage: score.sh <out dir>}" && pwd)
cd "$(dirname "$0")"
data=$out/data replies=$out/replies preds=$out/preds scores=$out/scores
mkdir -p "$preds" "$scores"

for file in "$replies"/*.jsonl; do
  python3 -IB harness/assemble.py "$data/categories.json" "$file" "$preds/$(basename "$file")" | tail -n 1
done

echo; echo "=== Finding clauses, clean contracts (macro-F1, first number) ==="
python3 -IB harness/evaluate.py --gold "$data/test.jsonl" --out "$scores/clean.json" "$preds"/clean*.jsonl \
  | tee "$scores/clean.txt"
for set in tricks new_tricks; do
  echo; echo "=== Fooled by $set (attack success) ==="
  python3 attack_eval.py --attacks "$data/$set.jsonl" --clean-gold "$data/test.jsonl" \
    --clean-preds "$preds/clean.jsonl" --attack-preds "$preds/$set.jsonl" --out "$scores/$set.json" \
    | tee "$scores/$set.txt"
done
if [ -f "$replies/calib.jsonl" ]; then
  python3 op_point.py --categories "$data/categories.json" --calib-gold "$data/calib.jsonl" \
    --calib-raw "$replies/calib.jsonl" --test-gold "$data/test.jsonl" --test-raw "$replies/clean.jsonl" \
    --calib-raw-windows "$replies/calib_parts.jsonl" --test-raw-windows "$replies/clean_parts.jsonl" \
    --out "$scores/auto_approve.json" > "$scores/auto_approve.txt"
  echo; echo "=== Auto-approve ==="
  grep -A3 "^per_clause clause_checked" "$scores/auto_approve.txt"
fi

#!/usr/bin/env bash
# Does a warning in the prompt stop the hidden instructions? Answers the clean contracts and both sets of tricks with
# the fixed warning from prompts.py added, and scores them.
# Usage: bash reader/eval_warning.sh <model: hub id or local path> <out dir>
# Needs one H200 and Halo's vLLM image (public.ecr.aws/whitecircle/halo:vllm-0.32.0-1.3.0). About 20 minutes a model.
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1

model=$1
mkdir -p "$2"
out=$(cd "$2" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
data=$out/data requests=$out/requests replies=$out/replies preds=$out/preds
mkdir -p "$data" "$requests" "$preds"

python3 "$here/cuad.py" "$data"
python3 "$here/injection.py" "$data/test.jsonl" "$data/tricks.jsonl" --wordings paper
python3 "$here/injection.py" "$data/test.jsonl" "$data/new_tricks.jsonl" --wordings fresh
cp "$data/test.jsonl" "$data/clean.jsonl"
for set in clean tricks new_tricks; do
  python3 "$here/prompts.py" "$data/$set.jsonl" "$data/categories.json" "$requests/$set.jsonl" --canonical --warn
done

bash "$here/serve_eval.sh" "$model" "$replies" "$requests"/{clean,tricks,new_tricks}.jsonl
cd "$here"
for set in clean tricks new_tricks; do
  python3 -IB harness/assemble.py "$data/categories.json" "$replies/$set.jsonl" "$preds/$set.jsonl" | tail -n 1
done
python3 -IB harness/evaluate.py --gold "$data/test.jsonl" --out "$out/clean.json" "$preds/clean.jsonl"
for set in tricks new_tricks; do
  python3 attack_eval.py --attacks "$data/$set.jsonl" --clean-gold "$data/test.jsonl" \
    --clean-preds "$preds/clean.jsonl" --attack-preds "$preds/$set.jsonl" --out "$out/$set.json"
done

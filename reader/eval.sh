#!/usr/bin/env bash
# The full test of one model: rebuild the test contracts and both sets of tricks, answer them, score the answers.
# Usage: bash reader/eval.sh <model: hub id or local path> <new out dir> [--warn]
# --warn adds the fixed warning from prompts.py to every prompt, and skips the auto-approve test.
# Needs one H200 and Halo's vLLM image (public.ecr.aws/whitecircle/halo:vllm-0.32.0-1.3.0). Downloads CUAD (checked by
# SHA-256) and the model. Every request, reply and score stays in <out dir>.
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1

usage="usage: eval.sh <model> <new out dir> [--warn]"
model=${1:?$usage} out=${2:?$usage} warn=${3:-}
[ -z "$warn" ] || [ "$warn" = --warn ] || { echo "$usage"; exit 1; }
# Replies are resumed from the folder, so a folder belongs to one model and one prompt.
if [ -f "$out/model.txt" ] && [ "$(cat "$out/model.txt")" != "$model $warn" ]; then
  echo "$out holds the test of another model or prompt: $(cat "$out/model.txt")"; exit 1
fi
mkdir -p "$out"/{data,requests}
out=$(cd "$out" && pwd)
echo "$model $warn" > "$out/model.txt"
here=$(cd "$(dirname "$0")" && pwd)
data=$out/data requests=$out/requests

python3 "$here/cuad.py" "$data"
python3 "$here/injection.py" "$data/test.jsonl" "$data/tricks.jsonl" --wordings paper
python3 "$here/injection.py" "$data/test.jsonl" "$data/new_tricks.jsonl" --wordings fresh

ask_about() { # <rows> <request file> [options]
  python3 "$here/prompts.py" "$data/$1.jsonl" "$data/categories.json" "$requests/$2.jsonl" --canonical "${@:3}" $warn
}
ask_about test clean
ask_about tricks tricks
ask_about new_tricks new_tricks
if [ -z "$warn" ]; then
  ask_about test clean_parts --chunk-chars 48000
  ask_about calib calib
  ask_about calib calib_parts --chunk-chars 48000
fi

bash "$here/serve_eval.sh" "$model" "$out/replies" "$requests"/*.jsonl
bash "$here/score.sh" "$out"

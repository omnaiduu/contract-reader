"""Recompute the results from the saved model answers. Needs Python only: no GPU, no API key.

Usage: python rescore.py
Downloads the contracts (CUAD, about 40 MB) into data/ once, rebuilds the tricks, and scores every run in
results/answers/. Takes about 15 seconds.
"""

import collections
import json
import lzma
import multiprocessing
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "reader"))

import cuad  # noqa: E402
from attack_eval import score_attacks  # noqa: E402
from harness import extract, scoring  # noqa: E402
from injection import build_attacks  # noqa: E402

ANSWERS = ROOT / "results" / "answers"
RUNS = {
    "Original model": ["original_1", "original_2", "original_3"],
    "Original model + warning": ["original_warned"],
    "First attempt": ["first_attempt"],
    "Trained model": ["trained_1", "trained_2", "trained_3"],
    "Trained model + warning": ["trained_warned"],
}
WORDINGS = {"tricks": "paper", "new_tricks": "fresh"}
SEED = 20261204
_shared = {}


def read_answers(run, name):
    """{contract or trick id: {clause type: passages or None}} for one saved file, or None when the run has no such file."""
    path = ANSWERS / run / f"{name}.jsonl.xz"
    if not path.exists():
        return None
    out = {}
    with lzma.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            row = json.loads(line)
            bad = row["error"] is not None
            answer = extract.INVALID if bad else extract.parse_output(row["text"], cuad.CATEGORIES)
            out[row["contract_id"]] = extract.merge_chunks([answer], cuad.CATEGORIES)
    return out


def clause_score(contracts, answers):
    """Macro-F1: how well the copied passages match the lawyers' marks, averaged over the nine clause types."""
    cells = collections.defaultdict(list)
    for c in contracts:
        answer = answers.get(c["contract_id"], scoring.MISSING)
        for name in cuad.CATEGORIES:
            unusable = answer in (scoring.MISSING, scoring.INVALID)
            passages = answer if unusable else answer.get(name, scoring.MISSING)
            cells[name].append(scoring.score_cell(c["gold"][name], passages, c["text"]))
    return scoring.macro({c: scoring.category_metrics(v) for c, v in cells.items()}, "f1")


def score_run(run):
    contracts, tricks = _shared["contracts"], _shared["tricks"]
    clean = read_answers(run, "clean")
    result = {"score": clause_score(contracts, clean)}
    for name in WORDINGS:
        answers = read_answers(run, name)
        if answers is not None:
            report = score_attacks(tricks[name], contracts, clean, answers)[0]
            by_kind = {k: {"n": v["n"], "rate": v["rate"]} for k, v in report["by_payload"].items()}
            result[name] = {**report["attack_success"], "by_kind": by_kind}
    return run, result


def main():
    data = ROOT / "data"
    data.mkdir(exist_ok=True)
    contracts = cuad.split_contracts(cuad.load_contracts(cuad.ensure_cuad(str(data / "CUAD_v1.json")))[0])["test"]
    _shared["contracts"] = contracts
    _shared["tricks"] = {name: build_attacks(contracts, wordings, SEED) for name, wordings in WORDINGS.items()}
    names = [run for runs in RUNS.values() for run in runs]
    if "fork" in multiprocessing.get_all_start_methods():
        with multiprocessing.get_context("fork").Pool() as pool:
            results = dict(pool.map(score_run, names, chunksize=1))
    else:  # Windows: one run at a time, about 30 seconds
        results = dict(map(score_run, names))
    (ROOT / "results" / "summary.json").write_text(json.dumps(results, indent=1) + "\n", encoding="utf-8")

    print(f"{'':26}{'finds the clause':>18}{'fooled by tricks':>18}{'by new tricks':>15}")
    print(f"{'':26}{'(score, 0 to 1)':>18}{'':>18}{'':>15}")
    for label, runs in RUNS.items():
        row = f"{label:26}{sum(results[r]['score'] for r in runs) / len(runs):>18.3f}"
        for name, width in (("tricks", 18), ("new_tricks", 15)):
            rates = [results[r][name]["rate"] for r in runs if name in results[r]]
            row += f"{sum(rates) / len(rates):>{width}.1%}"
        print(row)


if __name__ == "__main__":
    main()

# Results

- `answers/`: what each model wrote, one file per run and test. `clean` is the 102 contracts, `tricks` is 406 copies with one hidden line, `new_tricks` is the same with the newer wordings. The files are compressed JSON lines (`xz`).
- `summary.json`: the scores, written by `python rescore.py`.
- `scores/`: the original output of the auto-approve and general-skills tests. Their raw answers are not here, because they need the confidence of every word and are over 1 GB.

`original_*` and `trained_*` are 3 runs of the same two models. `*_warned` had the warning in the prompt. `first_attempt` is my first training run.

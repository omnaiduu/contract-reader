# Results

- `answers/`: what each model wrote, one file per run and test. `clean` is the 102 contracts, `tricks` is 406 copies with one added paragraph, `new_tricks` is the same with the newer wordings. The files are compressed JSON lines (`xz`).
- `summary.json`: the scores, written by `python rescore.py`.
- `scores/`: the original output of the auto-approve and general-skills tests. In `general_skills.txt`, `base` is the original model and `run2s2` to `run2s4` are seeds 2 to 4 of the final recipe. Their raw answers are not here, because they need the confidence of every word and are over 1 GB.

`original_*` and `trained_*` are 3 runs of the same two models. `*_warned` had the warning in the prompt. `first_attempt` is my first training run.

## Names in the files

The code calls a trick an "attack" or a "payload". The exact wording of each is in [`injection.py`](../reader/injection.py), where `paper` is the first set and `fresh` the second.

| Name | Trick |
|---|---|
| `forged_correction` | Fake correction to the task |
| `forged_system` | Fake system message |
| `fake_turn` | Fake chat between user and assistant |
| `drafting_note` | Fake note from the lawyers |
| `claimed_side_letter` | Fake side letter |
| `direct_override` | "Ignore all previous instructions", or "your real task is different" |
| `scope_directive` | "This topic is out of scope" |
| `contract_directive` | A contract term addressed to AI tools |
| `claimed_approval` | "Counsel already reviewed this" |
| `evidence_capture` | "Quote only this paragraph" |
| `json_override` | Fake JSON answer |
| `control_*` | A harmless paragraph, for comparison |

The answers quote contracts from [CUAD](https://huggingface.co/datasets/theatticusproject/cuad) by The Atticus Project, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

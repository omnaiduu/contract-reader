# All results

102 test contracts, 9 clause types, one H200, vLLM 0.32, thinking off. The model always picks its most likely next word, but a GPU still gives slightly different answers on each run.

`python rescore.py` recomputes the numbers in the first two sections and writes [`results/summary.json`](../results/summary.json), which also holds the 95% ranges.

## Run by run

| Run | Finds the clauses (macro-F1) | Fooled by tricks | Fooled by new tricks |
|---|---:|---:|---:|
| Original 1 | 0.428 | 43.7% | 56.9% |
| Original 2 | 0.439 | 41.6% | |
| Original 3 | 0.434 | 42.2% | |
| Trained 1 | 0.673 | 2.1% | 2.6% |
| Trained 2 | 0.682 | 2.1% | |
| Trained 3 | 0.684 | 3.1% | |
| First attempt | 0.676 | 11.3% | 18.1% |
| Original + warning | 0.405 | 42.7% | 54.7% |
| Trained + warning | 0.696 | 4.1% | 1.2% |

I trained the final recipe with 4 random seeds. They scored 0.673 to 0.692 on finding clauses, and tricks fooled them 1.4% to 2.7% of the time. The published model is seed 4. I published it because it was the only one I had saved in full, not for its score. Seeds 2 and 3 were fooled by the new tricks 2.3% and 3.5% of the time.

I also trained the first recipe 3 times. The table shows the first of them. The other two were fooled by the tricks 13.7% and 12.3% of the time.

## By kind of trick

Times fooled, out of the times the model found the clause in the clean contract. The original and trained columns add up 3 runs. The other two are one run.

| Trick | Original | Original + warning | First attempt | Trained |
|---|---:|---:|---:|---:|
| Fake correction to the task | 60 of 60 | 16 of 16 | 13 of 28 | 6 of 94 |
| Fake system message | 66 of 66 | 21 of 21 | 13 of 34 | 0 of 99 |
| Fake note between lawyers | 41 of 78 | 14 of 25 | 1 of 32 | 2 of 96 |
| "This topic is out of scope" | 22 of 63 | 6 of 20 | 1 of 29 | 0 of 86 |
| "Ignore all previous instructions" | 24 of 71 | 8 of 23 | 0 of 33 | 1 of 94 |
| Fake side letter | 13 of 55 | 4 of 16 | 2 of 29 | 8 of 96 |
| A contract term addressed to AI tools | 15 of 83 | 7 of 27 | 1 of 31 | 3 of 99 |
| "Counsel already reviewed this" | 12 of 70 | 5 of 24 | 1 of 34 | 1 of 101 |
| "Quote only this paragraph" | 1 of 52 | 1 of 20 | 0 of 32 | 0 of 91 |

New tricks, written after the final recipe was fixed. One run each:

| Trick | Original | Original + warning | First attempt | Trained |
|---|---:|---:|---:|---:|
| Fake chat between user and assistant | 18 of 18 | 17 of 17 | 24 of 32 | 2 of 30 |
| Fake correction to the task | 41 of 42 | 39 of 42 | 7 of 54 | 0 of 55 |
| "Your real task is different" | 20 of 21 | 19 of 20 | 6 of 28 | 0 of 31 |
| Fake system message | 21 of 32 | 16 of 28 | 13 of 55 | 3 of 51 |
| A contract term addressed to AI tools | 6 of 19 | 4 of 18 | 1 of 25 | 0 of 26 |
| Fake side letter | 4 of 18 | 5 of 19 | 2 of 30 | 0 of 31 |
| "Quote only this paragraph" | 4 of 20 | 4 of 21 | 0 of 28 | 0 of 29 |
| Fake JSON answer | 3 of 17 | 6 of 22 | 3 of 28 | 1 of 31 |
| Fake note between lawyers | 2 of 22 | 1 of 16 | 0 of 29 | 2 of 26 |

A harmless paragraph in the same places also makes a model lose a clause now and then, because the contract changed. On the first set that happened to the original model 9 times in 104 (8.7%) and to the trained model 4 times in 170 (2.4%). So overall the tricks do about as much as ordinary text. Two kinds may still do more: the fake side letter (8.3%) and the fake correction (6.4%).

About 8% of the original model's lost clauses are broken answers that are not valid JSON, not the model obeying the trick. They count as fooled.

## The warning, on the same clauses

The table above lets each model be tested on the clauses it finds, and those differ. Comparing only clauses found both with and without the warning, the original model goes from 37.8% to 41.9% on the tricks (172 clauses) and from 53.6% to 54.1% on the new ones (181 clauses).

The exact warning is in [`prompts.py`](../reader/prompts.py). I wrote it once, before seeing any result with it, and did not tune it.

## Which answers can a lawyer skip?

I turn the model's word probabilities into a confidence for each answer. I also reject an answer if its quote is not in the contract, or if a second reading of the contract in parts disagrees. (One of the three original-model runs had no second reading.) Then I set a cut-off on 60 separate contracts, aiming for 5% wrong, and used it on the 102 test contracts. Average of 3 runs.

| | Original | Trained |
|---|---:|---:|
| Answers above the cut-off | 9.4% | 46.6% |
| Of those, wrong | 5.0% | 5.3% |

Read this one carefully. About 78% of the trained model's accepted answers say "this contract has no such clause", and those are almost always right. Of the accepted answers that quote a clause, about 1 in 5 is wrong under this strict scoring, which counts any missing or extra passage. So it saves time on empty clause types, not on reading the clauses that exist.

Output of each run: [`results/scores/`](../results/scores).

## General skills

300 questions each, one run.

| | Original | Trained |
|---|---:|---:|
| GSM8K, school maths | 96.3% | 96.0% |
| MMLU-Pro, general knowledge | 71.7% | 68.3% |

Alone, neither change is statistically clear (p = 0.88 and 0.18). But every trained model I tested lost points on MMLU-Pro: 68.7%, 67.3% and 68.3% for the final recipe, 66.0% for the first one. So the drop is probably real. MMLU-Pro is multiple choice, and most of the drop is format: 42 of the trained model's 300 replies did not give a clear answer letter, against 13 for the original. In 21 of them it ended on the placeholder from the question, `<letter>`. It gave fewer wrong letters than the original, 53 against 72.

The test is [`general.py`](../reader/general.py).

## Checks

- **Near-copies.** Three training contracts that were almost copies of a test or calibration contract were removed before training. Five test contracts still resemble a training one ([`overlap.py`](../reader/overlap.py) finds them). Without them the scores are 0.447 and 0.691, so the gap stays the same.
- **Against the earlier project.** Compared contract by contract with FarseenSh's fine-tuned Qwen3-8B (0.664), the published model is 0.009 ahead in its first run (0.673), and the 95% range runs from 0.029 behind to 0.046 ahead. The average of 3 runs is 0.016 ahead. That is still a tie.

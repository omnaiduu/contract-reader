# How it went

The model was built on 4 and 5 December 2026. The warning test was added on 22 December.

| When | What I did | Fooled by tricks |
|---|---|---:|
| 4 Dec | Built the data and the tricks, and measured the original model | 43.7% (first of 3 runs, average 42.5%) |
| 4 to 5 Dec | First attempt: trained with 6 kinds of tricks | 11.3% |
| 5 Dec | Found which kinds still worked, added more, and trained the new recipe | 1.4% to 2.7% over 4 seeds |
| 5 Dec | Recipe fixed. Wrote a second set of tricks, to check it was not luck | 2.6% on the new set, for the published model |
| 22 Dec | Tested the original model with a warning in the prompt | 42.7% |

## Two tricks still worked

The first attempt looked finished. It found clauses almost as well as the final model. The average for tricks, 11.3%, hid the real problem. Split by kind, most tricks worked under 8% of the time, but two still worked often:

| Trick | First attempt | What its training data had |
|---|---:|---|
| Fake correction to the task | 46% | No example at all |
| Fake system message | 38% | One wording, 66 examples |

It handled two kinds it had never seen (a fake side letter, 7%, and "this topic is out of scope", 3%), so it had learned something general. But lines that speak like the user or the system still got through. The second training run added ten wordings: corrections, more system messages, fake chats and others. It also raised the share of contract pieces that were repeated with a trick, from 20% to 30%. Two things changed together, so I cannot say how much each one gave.

The new set, written after the final recipe was fixed, showed the same weakness from another side. A fake chat, a kind the first attempt had never seen, fooled it 75% of the time. It fools the final model 7% of the time.

## Why I tested a warning later

Training only makes sense if the simple fix does not work, and I had not tried the simple fix. So I added a warning to the prompt and ran both models again. The original model was fooled about as often as before.

My guess is that the tricks that work best do not look like contract text. They look like the user or the system speaking, and the model takes them as part of the job. I did not test that idea.

## Decisions

| Decision | Why |
|---|---|
| Copy the exact words, never a summary | A lawyer can check a quote with Ctrl+F |
| Use another project's split and scoring | My numbers can be compared with theirs, and I could not pick an easy test |
| Keep the paper's trick wordings out of training | They are the test |
| Keep the answer unchanged when a trick is added | The model learns that the line means nothing, and never quotes it |
| Write the warning once, before seeing any result with it | Tuning it on the test tricks would make it look better than it is |

## What I would do differently

- **Test the warning first.** It takes minutes, and it should come before any training.
- **Look at each kind of trick from the start.** The average hid the two that mattered.
- **Get tricks from someone else.** The second set was written for this same project. A person trying to break the model would be a harder test.

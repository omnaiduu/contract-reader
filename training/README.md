# Training

[`recipe.yaml`](recipe.yaml) is the recipe of the published model. It runs in [Halo](https://github.com/whitecircle/halo) 1.3.0, on 2 H200 GPUs, in about 30 minutes.

1. Download the exact training file, [`data/train.jsonl`](https://huggingface.co/datasets/omnaidu23/cuad-clause-extraction-sft). Or rebuild it. These commands give the same rows in the same order. Run them from the top folder of this repo:

```bash
pip install "tokenizers<1"
```

```bash
curl -L -o tokenizer.json https://huggingface.co/omnaidu23/lightning-cuad-clause-extraction/resolve/main/tokenizer.json
```

```bash
python reader/cuad.py data
```

```bash
python reader/sft_data.py data/train.jsonl data/categories.json tokenizer.json data/sft.jsonl --wordings train_wide --attack-share 0.3
```

2. Copy `recipe.yaml` into a Halo checkout, set `dataset:` to the training file and `output_dir:` to a folder of yours, and train:

```bash
torchrun --nproc_per_node=2 scripts/training/sft.py recipe.yaml
```

| Setting | Value |
|---|---|
| Model | `nvidia/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16` |
| Method | Supervised fine-tuning with LoRA, rank 32, alpha 64 |
| Examples | 2,557, of which 590 have a hidden line. 52 were held back to watch the training. |
| Schedule | 2 passes, 202 steps, 8 rows of up to 16,384 tokens a step |
| Learning rate | 1e-4, cosine |

The first attempt used the same recipe, on data built with `--wordings train --attack-share 0.2` in the last rebuild command.

The original runs, their logs and the scripts that launched them are in the [`ft-nemotron` branch](https://github.com/omnaiduu/halo/tree/ft-nemotron/competition/ft_nemotron).

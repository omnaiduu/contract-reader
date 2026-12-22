# Training

[`recipe.yaml`](recipe.yaml) is the recipe of the published model. It runs in [Halo](https://github.com/whitecircle/halo) 1.3.0, on 2 H200 GPUs, in about 30 minutes.

1. Download the exact training file, [`data/train.jsonl`](https://huggingface.co/datasets/omnaidu23/cuad-clause-extraction-sft), and point `dataset:` in the recipe to it. Or rebuild it, using the model's own `tokenizer.json`. This gives the same rows in the same order:

```bash
pip install "tokenizers<1"
```

```bash
python reader/cuad.py data
```

```bash
python reader/sft_data.py data/train.jsonl data/categories.json tokenizer.json data/train_v2.jsonl --wordings train_wide --attack-share 0.3
```

2. Train, from a Halo checkout:

```bash
torchrun --nproc_per_node=2 scripts/training/sft.py recipe.yaml --seed=4
```

| Setting | Value |
|---|---|
| Model | `nvidia/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16` |
| Method | Supervised fine-tuning with LoRA, rank 32, alpha 64 |
| Examples | 2,557, of which 590 have a hidden line |
| Schedule | 2 passes, 202 steps, 8 rows of up to 16,384 tokens a step |
| Learning rate | 1e-4, cosine |

The first attempt used the same recipe with `--wordings train --attack-share 0.2`.

The original runs, their logs and the scripts that launched them are in the [`ft-nemotron` branch](https://github.com/omnaiduu/halo/tree/ft-nemotron/competition/ft_nemotron).

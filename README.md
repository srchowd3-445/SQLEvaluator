# FD-NL2SQL Evaluation Script

This bundle evaluates predicted SQL against ground-truth SQL by executing both
queries on the included SQLite database. It includes the original evaluator,
the 1,500-question benchmark data, and runnable Qwen3 few-shot and
chain-of-thought (CoT) examples.

## Contents

```text
EvaluationScript/
├── eval_run_baselines_v2.py
├── requirements.txt
├── run_examples.sh
├── data/
│   ├── database.db
│   └── natural_question_1500.json
├── examples/
│   ├── qwen3_few_shot/
│   │   ├── predictions.json
│   │   └── reference_evaluation.json
│   └── qwen3_cot/
│       ├── predictions.json
│       └── reference_evaluation.json
└── outputs/
```

The `reference_evaluation.json` files are the original evaluation outputs.
New runs are written to `outputs/`.

## Requirements

Python 3.9 or newer is recommended. Create an environment and install the
metric dependencies:

```bash
cd /mnt/data1/srchowd3/EvaluationScript
python3 -m venv .venv
source .venv/bin/activate
python3 -m pip install -r requirements.txt
```

The evaluator can run without these packages, but optional metrics will be
`null`:

- `sqlglot` provides AST similarity.
- `sacrebleu` provides chrF.
- `rouge-score` provides ROUGE-L.
- BERTScore is not installed by `requirements.txt`; install `bert-score` and
  use `--compute_bertscore 1` if needed.

## Run Both Included Examples

```bash
cd /mnt/data1/srchowd3/EvaluationScript
bash run_examples.sh
```

This creates:

```text
outputs/qwen3_few_shot_evaluation.json
outputs/qwen3_cot_evaluation.json
```

## Run One Example Directly

Qwen3 few-shot:

```bash
python3 eval_run_baselines_v2.py \
  --pred_path examples/qwen3_few_shot/predictions.json \
  --gt_path data/natural_question_1500.json \
  --db_path data/database.db \
  --output_json outputs/qwen3_few_shot_evaluation.json \
  --compute_bertscore 0
```

Qwen3 CoT:

```bash
python3 eval_run_baselines_v2.py \
  --pred_path examples/qwen3_cot/predictions.json \
  --gt_path data/natural_question_1500.json \
  --db_path data/database.db \
  --output_json outputs/qwen3_cot_evaluation.json \
  --compute_bertscore 0
```

## Evaluate Your Own Predictions

Prediction input may be a JSON list or JSONL. By default, each prediction must
contain an `item_id` and `pred_sql`:

```json
{"item_id": "line_1", "pred_sql": "SELECT ...", "confidence_overall": 0.8}
```

Run:

```bash
python3 eval_run_baselines_v2.py \
  --pred_path /path/to/predictions.json \
  --gt_path data/natural_question_1500.json \
  --db_path data/database.db \
  --output_json outputs/my_evaluation.json
```

Use `--id_key`, `--pred_sql_key`, `--gt_sql_key`, `--question_key`, or
`--confidence_key` if your field names differ. Run
`python3 eval_run_baselines_v2.py --help` for all options.

## Metrics

The output JSON contains a `summary` and per-question records. Important
summary fields are:

- `avg_chrf`: chrF over aligned result rows, already on a 0–100 scale.
- `exec_exact_match_rate`: exact execution match (eEM), on a 0–1 scale.
- `avg_f1`: soft execution F1 (eF1), on a 0–1 scale.
- `avg_sql_ast_similarity`: weighted SQL AST similarity, on a 0–1 scale.
- `avg_pred_confidence`: mean model confidence, on a 0–1 scale.
- `avg_row_jaccard`: soft row-level intersection-over-union.

To present eEM, eF1, AST, or confidence as percentages, multiply by 100.
Exact execution match is calculated over question pairs for which both the
predicted and ground-truth SQL execute successfully.



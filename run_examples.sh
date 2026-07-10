#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PYTHON_BIN="${PYTHON_BIN:-python3}"

mkdir -p "${SCRIPT_DIR}/outputs"

"${PYTHON_BIN}" "${SCRIPT_DIR}/eval_run_baselines_v2.py" \
  --pred_path "${SCRIPT_DIR}/examples/qwen3_few_shot/predictions.json" \
  --gt_path "${SCRIPT_DIR}/data/natural_question_1500.json" \
  --db_path "${SCRIPT_DIR}/data/database.db" \
  --output_json "${SCRIPT_DIR}/outputs/qwen3_few_shot_evaluation.json" \
  --compute_bertscore 0

"${PYTHON_BIN}" "${SCRIPT_DIR}/eval_run_baselines_v2.py" \
  --pred_path "${SCRIPT_DIR}/examples/qwen3_cot/predictions.json" \
  --gt_path "${SCRIPT_DIR}/data/natural_question_1500.json" \
  --db_path "${SCRIPT_DIR}/data/database.db" \
  --output_json "${SCRIPT_DIR}/outputs/qwen3_cot_evaluation.json" \
  --compute_bertscore 0

echo "Evaluation outputs written to ${SCRIPT_DIR}/outputs"

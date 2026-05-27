#!/bin/sh
cd ../
python3 swe_bench_pro_eval.py --raw_sample_path=./helper_code/sweap_eval_full_v2.jsonl --patch_path=./golden/gold_preds_pro_all.json --output_dir=golden_results_output --scripts_dir=run_scripts --num_workers=40 --dockerhub_username=jefzda --use_local_docker


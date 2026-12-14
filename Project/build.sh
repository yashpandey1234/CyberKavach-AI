
#!/usr/bin/env bash

set -e

python -m pip install --upgrade pip
python -m pip install -r requirements.txt

python run_database_setup.py
python run_data_pipeline.py
python run_model_training.py
python run_knowledge_indexing.py

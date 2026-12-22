@echo off
REM Re-creates cleaned data + trains the 4 models + reports (takes ~2 min on 1 CPU core).
cd /d %~dp0data-management && python preprocessing.py || exit /b 1
cd /d %~dp0machine-learning && python train.py && python compare_models.py && python evaluate.py

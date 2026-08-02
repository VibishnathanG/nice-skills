# MLOps & Production Data Science Instructions

## Code & Artifact Standards
- **Model Reproducibility**: Seed all random number generators (`numpy`, `torch`, `python random`) and record exact dataset versions (DVC hashes, Delta Lake versions).
- **Type Annotations & Validation**: Use Pydantic v2 for data payload schemas and type hint all model inference parameters.
- **Experiment Tracking**: Log all hyperparameter runs, loss curves, confusion matrices, and model weights to a centralized tracking server (MLflow/W&B).
- **Inference Latency Optimization**: Keep pre-processing and post-processing steps vectorized (NumPy/Pandas/Polars) without explicit Python `for` loops.

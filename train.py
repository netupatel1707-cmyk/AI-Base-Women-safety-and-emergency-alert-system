"""Train the Women Safety AI models and write reports/accuracy.txt.

    python train.py
"""
import safety

if __name__ == "__main__":
    print("Loading NCRB district data and training the models (about 10-30 seconds)...")
    safety.train_all(verbose=True)
    print("Saved models to instance/ and the report to reports/accuracy.txt")

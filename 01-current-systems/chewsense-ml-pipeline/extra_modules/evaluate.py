import numpy as np
import torch
import torch.nn as nn
from sklearn.metrics import (
    accuracy_score,
    roc_auc_score,
    precision_score,
    recall_score,
    f1_score,
    confusion_matrix,
)

# -------------------------
# Load model
# -------------------------

CHECKPOINT_PATH = "chewnet.pth"

checkpoint = torch.load(CHECKPOINT_PATH, map_location="cpu", weights_only=False)

input_dim = checkpoint["input_dim"]
hidden_dim = checkpoint["hidden_dim"]
mean = checkpoint["mean"]
std = checkpoint["std"]

class ChewNet(nn.Module):
    def __init__(self, input_dim, hidden_dim=32):
        super().__init__()
        self.net = nn.Sequential(
            nn.Linear(input_dim, hidden_dim),
            nn.ReLU(),
            nn.Linear(hidden_dim, hidden_dim),
            nn.ReLU(),
            nn.Linear(hidden_dim, 1)
        )

    def forward(self, x):
        return self.net(x).squeeze(-1)

model = ChewNet(input_dim, hidden_dim)
model.load_state_dict(checkpoint["model_state_dict"])
model.eval()

# -------------------------
# Load *TEST* data
# -------------------------

X = np.load("features_output/X.npy").astype(np.float32)
y = np.load("features_output/y.npy").astype(np.float32)

# IMPORTANT: use SAME normalization as training
X = (X - mean) / std

X_t = torch.from_numpy(X)

# -------------------------
# Run inference
# -------------------------

with torch.no_grad():
    logits = model(X_t)
    probs = torch.sigmoid(logits).numpy()

# -------------------------
# Threshold predictions
# -------------------------

preds = (probs >= 0.5).astype(np.int32)

# -------------------------
# Metrics
# -------------------------

acc = accuracy_score(y, preds)
auc = roc_auc_score(y, probs)
prec = precision_score(y, preds)
rec = recall_score(y, preds)
f1 = f1_score(y, preds)
cm = confusion_matrix(y, preds)

print("\nEVALUATION RESULTS")
print("------------------")
print(f"Accuracy:  {acc:.4f}")
print(f"ROC AUC:   {auc:.4f}")
print(f"Precision:{prec:.4f}")
print(f"Recall:   {rec:.4f}")
print(f"F1 Score: {f1:.4f}")
print("\nConfusion Matrix:")
print(cm)
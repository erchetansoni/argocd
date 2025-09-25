#!/bin/bash

# Variables
ARGOCD_VERSION="8.5.6"   # <-- Update this if you want a different version


########## 🎯 Install ArgoCD ###########################

echo "🚀 Installing Argo CD via Helm..."
echo " Check for Compatible here: https://github.com/argoproj/argo-helm/releases"

# Check if Helm is installed
if ! command -v helm &> /dev/null; then
    echo "❌ Helm is not installed. Please install Helm first."
    exit 1
fi

# Add/Update Helm repo
# helm repo list | grep -q "argo"             # Check if the repo already exists
helm repo add argo "https://argoproj.github.io/argo-helm"
helm repo update argo

# Install/Upgrade ArgoCD
echo "⚙️  Installing/Upgrading Argo CD version $ARGOCD_VERSION..."
helm upgrade --install argocd argo/argo-cd \
    --namespace argocd \
    --version "$ARGOCD_VERSION" \
    --create-namespace

echo "⏳ Waiting for ArgoCD pods to be ready..."

# Wait for all pods in the argocd namespace to be Ready
kubectl wait --namespace argocd \
  --for=condition=Ready pods \
  --all \
  --timeout=300s \
  -l app.kubernetes.io/name=argocd-server

if [ $? -eq 0 ]; then
  echo "✅ ArgoCD pods are ready!"
else
  echo "❌ Timeout waiting for ArgoCD pods."
  exit 1
fi


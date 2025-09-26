#!/bin/bash


# 1. Run the create-kind-cluster.sh script to set up the local Kubernetes cluster
echo "🚀 Setting up the local Kubernetes cluster using Kind..."
./create-kind-cluster.sh

if [ $? -ne 0 ]; then
  echo "❌ Failed to create Kind cluster. Exiting."
  exit 1
fi

# 2. Run the install-argocd.sh script to install ArgoCD on the cluster
echo "🚀 Installing ArgoCD..."
./install-argocd.sh

if [ $? -ne 0 ]; then
  echo "❌ Failed to install ArgoCD. Exiting."
  exit 1
fi
# 3. Run the install-apps-via-argocd.sh script to install applications via ArgoCD
echo "🚀 Installing applications via ArgoCD..."
./install-apps-via-argocd.sh

if [ $? -ne 0 ]; then
  echo "❌ Failed to install applications via ArgoCD. Exiting."
  exit 1
fi

# 4. Register the GitHub repository with ArgoCD using argocd-register-repo.sh
echo "🚀 Registering GitHub repository with ArgoCD..."
./argocd-register-repo.sh

if [ $? -ne 0 ]; then
  echo "❌ Failed to register GitHub repository with ArgoCD. Exiting."
  exit 1
fi

# 5. Apply Root App of Apps manifest
echo "🚀 Applying Root App of Apps manifest..."
# kubectl apply -f ./root-app.yaml

if [ $? -ne 0 ]; then
  echo "❌ Failed to apply Root App of Apps manifest. Exiting."
  exit 1
fi
echo "✅ All steps completed successfully!"
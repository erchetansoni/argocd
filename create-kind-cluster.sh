#!/bin/bash


########## 🚀 Creating Kind Local Cluster ###########################

K8S_VERSION=$(grep 'image:' ./kind-cluster-config.yaml | awk -F':' '{print $3}' | sed -E 's/^v([0-9]+\.[0-9]+).*/\1/')
echo "🚀 The Kind cluster will be created with Kubernetes version ${K8S_VERSION}."
read -p "Do you want to proceed? (y/n): " user_input

if [[ "$user_input" != "y" && "$user_input" != "Y" ]]; then
  echo "❌ Operation canceled. Please update the Kubernetes version in the kind-cluster-config.yaml file if needed."
  exit 1
fi

echo "🚀 Creating Kind cluster with Kubernetes version ${K8S_VERSION} ..."
kind create cluster --config "./kind-cluster-config.yaml"

echo "⏳ Waiting for all core Kubernetes components to be ready..."

# Wait for all pods in kube-system namespace to be Ready
kubectl wait --namespace kube-system \
  --for=condition=Ready pods \
  --all \
  --timeout=180s

if [ $? -eq 0 ]; then
  echo "✅ Kind cluster is ready!"
else
  echo "❌ Timeout waiting for Kind cluster components."
  exit 1
fi

echo "🔍 Verifying cluster..."
kubectl cluster-info --context kind-kind-local-cluster
kubectl get nodes
kubectl config current-context

# # ✅ Export kind-specific kubeconfig if needed
# # Save the current kind kubeconfig to a dedicated file
# kind get kubeconfig --name kind-local-cluster > ./kind-kubeconfig.yaml

# ########## 🎯 Install ArgoCD ###########################
# echo "🎯 Installing ArgoCD..."
# # Variables
# NAMESPACE="argocd"
# HELM_REPO_NAME="argo"
# HELM_REPO_URL="https://argoproj.github.io/argo-helm"
# CHART_NAME="argo/argo-cd"
# ARGOCD_VERSION="8.5.6"   # <-- Update this if you want a different version

# echo "🚀 Installing Argo CD via Helm..."
# echo "   Namespace      : $NAMESPACE"
# echo "   Helm Repo Name : $HELM_REPO_NAME"
# echo "   Chart Name     : $CHART_NAME"
# echo "   Version        : $ARGOCD_VERSION"
# echo " Check for Compatible here: https://github.com/argoproj/argo-helm/releases"

# # Check if Helm is installed
# if ! command -v helm &> /dev/null; then
#     echo "❌ Helm is not installed. Please install Helm first."
#     exit 1
# fi

# # Create namespace if not exists
# if ! kubectl get namespace "$NAMESPACE" &> /dev/null; then
#     echo "📦 Creating namespace: $NAMESPACE"
#     kubectl create namespace "$NAMESPACE"
# else
#     echo "✅ Namespace $NAMESPACE already exists."
# fi

# # Add/Update Helm repo
# if ! helm repo list | grep -q "$HELM_REPO_NAME"; then
#     echo "📡 Adding Helm repo: $HELM_REPO_NAME"
#     helm repo add "$HELM_REPO_NAME" "$HELM_REPO_URL"
# else
#     echo "🔄 Updating Helm repo: $HELM_REPO_NAME"
#     helm repo update "$HELM_REPO_NAME"
# fi

# # Install/Upgrade ArgoCD
# echo "⚙️  Installing/Upgrading Argo CD..."
# helm upgrade --install argocd "$CHART_NAME" \
#     --namespace "$NAMESPACE" \
#     --version "$ARGOCD_VERSION" \
#     --create-namespace

# echo "⏳ Waiting for ArgoCD pods to be ready..."

# # Wait for all pods in the argocd namespace to be Ready
# kubectl wait --namespace argocd \
#   --for=condition=Ready pods \
#   --all \
#   --timeout=300s \
#   -l app.kubernetes.io/name=argocd-server

# if [ $? -eq 0 ]; then
#   echo "✅ ArgoCD pods are ready!"
# else
#   echo "❌ Timeout waiting for ArgoCD pods."
#   exit 1
# fi


# ########## 🌐 Install NGINX Ingress Controller ###########################
# PROVIDER=kind
# echo "🌐 Checking compatible Ingress-NGINX version for Kubernetes version ${K8S_VERSION}..."

# # Define a compatible Ingress-NGINX version for the Kubernetes version
# if [[ "${K8S_VERSION}" =~ ^1\.(34|33|32|31|30|29)$ ]]; then
#   INGRESS_NGINX_VERSION="controller-v1.13.2"
# elif [[ "${K8S_VERSION}" == "1.28" ]]; then
#   INGRESS_NGINX_VERSION="controller-v1.12.6"
# elif [[ "${K8S_VERSION}" =~ ^1\.(27|26)$ ]]; then
#   INGRESS_NGINX_VERSION="controller-v1.11.8"
# else
#   echo "❌ Unsupported Kubernetes version ${K8S_VERSION}."
#   echo "🔗 Please refer to the official site for supported versions:"
#   echo "   https://github.com/kubernetes/ingress-nginx?tab=readme-ov-file#supported-versions-table"
#   exit 1
# fi

# echo "🌐 Installing NGINX Ingress Controller version ${INGRESS_NGINX_VERSION}..."
# kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/${INGRESS_NGINX_VERSION}/deploy/static/provider/${PROVIDER}/deploy.yaml

# # # Optional latest version (may not be compatible with all K8s versions):
# # kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/${PROVIDER}/deploy.yaml

# echo "⏳ Waiting for NGINX Ingress Controller pods to be ready..."

# # Wait for all ingress-nginx pods in namespace ingress-nginx to be Ready
# kubectl wait --namespace ingress-nginx \
#   --for=condition=Ready pods \
#   --selector=app.kubernetes.io/component=controller \
#   --timeout=1800s

# if [ $? -eq 0 ]; then
#   echo "✅ NGINX Ingress Controller is ready!"
# else
#   echo "❌ Timeout waiting for NGINX Ingress Controller pods."
#   exit 1
# fi


# ########## 🔐 Install External Secrets Operator ###########################
# echo "🔐 Installing External Secrets Operator..."

# helm repo add external-secrets https://charts.external-secrets.io

# helm upgrade --install external-secrets \
#    external-secrets/external-secrets \
#     -n external-secrets \
#     --create-namespace \
#   # --set installCRDs=true


# echo "⏳ Waiting for External Secrets Operator deployment to be ready..."
# kubectl wait deployment external-secrets \
#   -n external-secrets \
#   --for=condition=Available=True \
#   --timeout=120s

# echo "✅ External Secrets Operator is ready!"

# ########## ✅ Cluster Setup Complete ###########################
# echo "✅ Kind cluster setup complete!"
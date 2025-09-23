#!/bin/bash
set -e

# ------------------------------------------------
# Step 0: Check if argocd CLI is installed
# ------------------------------------------------
if ! command -v argocd >/dev/null 2>&1; then
  echo "❌ argocd CLI is not installed!"
  echo "Please install it from: https://github.com/argoproj/argo-cd/releases/"
  exit 1
fi

# ------------------------------------------------
# Load GitHub credentials from .env file
# ------------------------------------------------
if [[ ! -f ".env" ]]; then
  echo "❌ .env file not found!"
  exit 1
fi

export $(grep -v '^#' .env | xargs)

if [[ -z "$GITHUB_USERNAME" || -z "$GITHUB_PAT" ]]; then
  echo "❌ GITHUB_USERNAME or GITHUB_PAT not set in .env"
  exit 1
fi

# ------------------------------------------------
# Variables
# ------------------------------------------------
ARGOCD_NAMESPACE="argocd"
ARGOCD_SERVER_PORT=8080
ARGOCD_ADMIN_USER="admin"
REPO_URL="https://github.com/chetansoni-it/argocd"

# ------------------------------------------------
# Step 1: Get Argo CD admin password from Kubernetes
# ------------------------------------------------
ARGOCD_ADMIN_PASSWORD=$(kubectl -n $ARGOCD_NAMESPACE get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 --decode)

if [[ -z "$ARGOCD_ADMIN_PASSWORD" ]]; then
  echo "❌ Failed to retrieve Argo CD admin password"
  exit 1
fi
echo "✅ Retrieved Argo CD admin password"
echo "   Password: $ARGOCD_ADMIN_PASSWORD"

# ------------------------------------------------
# Step 2: Start port-forward in background
# ------------------------------------------------
echo "🔌 Port-forwarding Argo CD server to localhost:$ARGOCD_SERVER_PORT ..."
kubectl -n $ARGOCD_NAMESPACE port-forward svc/argocd-server $ARGOCD_SERVER_PORT:443 >/dev/null 2>&1 &
PF_PID=$!
sleep 5  # give some time for port-forward to establish
echo "✅ Port-forward established (PID $PF_PID)"

# Ensure cleanup of port-forward on exit
trap "kill $PF_PID" EXIT

# ------------------------------------------------
# Step 3: Login to Argo CD CLI
# ------------------------------------------------
echo "🔑 Logging in to Argo CD CLI..."
argocd login localhost:$ARGOCD_SERVER_PORT \
  --username $ARGOCD_ADMIN_USER \
  --password $ARGOCD_ADMIN_PASSWORD \
  --insecure

# ------------------------------------------------
# Step 4: Check if repo is already registered
# ------------------------------------------------
if argocd repo list | grep -q "$REPO_URL"; then
  echo "✅ Repository $REPO_URL is already registered in Argo CD"
else
  echo "📥 Registering repository $REPO_URL..."
  argocd repo add $REPO_URL \
    --username "$GITHUB_USERNAME" \
    --password "$GITHUB_PAT" \
    --type git
fi

# ------------------------------------------------
# Step 5: Validate registration
# ------------------------------------------------
echo "⏳ Validating repository registration..."
if argocd repo list | grep -q "$REPO_URL"; then
  echo "🎉 Repository $REPO_URL successfully registered in Argo CD!"
else
  echo "❌ Failed to register repository $REPO_URL"
  exit 1
fi

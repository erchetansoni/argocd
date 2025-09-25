#!/bin/bash

# 1. Install NGINX Ingress Controller
echo "🚀 Installing NGINX Ingress Controller..."
kubectl apply -f ./apps/nginx-ingress/nginx-ingress.yaml

# Wait for NGINX Ingress Controller pods to be ready
echo "⏳ Waiting for NGINX Ingress Controller pods to be ready..."
kubectl wait --namespace ingress-nginx \
  --for=condition=Ready pods \
  --all \
  --timeout=300s

if [ $? -eq 0 ]; then
  echo "✅ NGINX Ingress Controller pods are ready!"
else
  echo "❌ Timeout waiting for NGINX Ingress Controller pods."
  exit 1
fi

# 2.1 Install External Secrets Operator
echo "🚀 Installing External Secrets Operator..."
kubectl apply -f ./do-not-install/external-secrets/1_eso-crd.yaml

# Wait for CRDs to be established
echo "⏳ Waiting for All External Secrets CRDs to be established..."
kubectl wait --for=condition=Established \
    crd --all \
    --timeout=120s

if [ $? -eq 0 ]; then
  echo "✅ All External Secrets CRDs are established!"
else
  echo "❌ Timeout waiting for External Secrets CRDs to be established."
  exit 1
fi

# 2.2 Install External Secrets Operator Deployment
kubectl apply -f ./do-not-install/external-secrets/2_eso-app.yaml
echo "⏳ Waiting for External Secrets Operator pods to be ready..."
kubectl wait --namespace external-secrets \
  --for=condition=Ready pods \
  --all \
  --timeout=300s

if [ $? -eq 0 ]; then
  echo "✅ External Secrets Operator pods are ready!"
else
  echo "❌ Timeout waiting for External Secrets Operator pods."
  exit 1
fi

# 3. Install Cert-Manager
echo "🚀 Installing Cert-Manager..."
kubectl apply -f ./apps/cert-manager/cert-manager.yaml

# Wait for CRDs to be established
echo "⏳ Waiting for All Cert-Manager CRDs to be established..."
kubectl wait --for=condition=Established \
    crd --all \
    --timeout=120s

if [ $? -eq 0 ]; then
  echo "✅ All Cert-Manager CRDs are established!"
else
  echo "❌ Timeout waiting for Cert-Manager CRDs to be established."
  exit 1
fi

# 3.2 Install Cert-Manager Deployment
kubectl apply -f ./do-not-install/cert-manager/2_cert-manager-app.yaml
echo "⏳ Waiting for Cert-Manager pods to be ready..."
kubectl wait --namespace cert-manager \
  --for=condition=Ready pods \
  --all \
  --timeout=300s

if [ $? -eq 0 ]; then
  echo "✅ Cert-Manager pods are ready!"
else
  echo "❌ Timeout waiting for Cert-Manager pods."
  exit 1
fi
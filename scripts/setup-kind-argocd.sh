#!/bin/bash

# Setup Kind cluster with ArgoCD for Bills App

set -e

CLUSTER_NAME="bills-dev"

echo "Creating Kind cluster: $CLUSTER_NAME"
kind create cluster --name $CLUSTER_NAME --config ../kind-config.yaml

echo "Installing ArgoCD"
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/applicationset/stable/manifests/install.yaml

echo "Installing NGINX Ingress controller"
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=120s

echo "Waiting for ArgoCD to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd
kubectl wait --for=condition=available --timeout=300s deployment/argocd-application-controller -n argocd
kubectl wait --for=condition=available --timeout=300s deployment/argocd-applicationset-controller -n argocd

kubectl apply -f ../k8s/argocd-ingress.yaml

echo "ArgoCD admin password:"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

echo "ArgoCD UI is available at http://argocd.local"
echo "Username: admin"
echo "Password: (shown above)"
echo "If the hostname does not resolve, add '127.0.0.1 argocd.local' to /etc/hosts"

echo "Setup complete! You can now create ArgoCD apps pointing to your k8s/ directory."
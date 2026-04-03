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

echo "Waiting for ArgoCD to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd
kubectl wait --for=condition=available --timeout=300s deployment/argocd-application-controller -n argocd
kubectl wait --for=condition=available --timeout=300s deployment/argocd-applicationset-controller -n argocd

echo "ArgoCD admin password:"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

echo "Port forwarding ArgoCD UI to localhost:8080"
kubectl port-forward svc/argocd-server -n argocd 8080:443 &

echo "To access ArgoCD UI: https://localhost:8080"
echo "Username: admin"
echo "Password: (shown above)"

echo "Setup complete! You can now create ArgoCD apps pointing to your k8s/ directory."
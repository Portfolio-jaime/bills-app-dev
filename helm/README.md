# Helm Chart for Bills App

Este es un Helm chart profesional y modular para desplegar la bills-app en Kubernetes.

## Estructura

```
bills-app/
├── Chart.yaml           # Metadata del chart
├── values.yaml          # Valores por defecto (prod)
├── values-dev.yaml      # Valores para desarrollo
├── values-secrets.yaml  # Secretos (NO COMMITEAR a Git!)
└── templates/           # Templates de Kubernetes
    ├── _helpers.tpl     # Funciones y macros reutilizables
    ├── namespace.yaml   # Namespace
    ├── configmap.yaml   # ConfigMaps
    ├── secret.yaml      # Secrets
    ├── postgres.yaml    # PostgreSQL
    ├── redis.yaml       # Redis
    ├── api-deployment.yaml
    ├── api-service.yaml
    ├── web-deployment.yaml
    ├── web-service.yaml
    └── ingress.yaml
```

## Instalación Local (Kind + ArgoCD)

### 1. Agregar el repositorio a ArgoCD

En ArgoCD UI o CLI:
```bash
argocd repo add https://github.com/Portfolio-jaime/bills-app-dev --name bills-app --type git
```

### 2. Crear la aplicación en ArgoCD

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: bills-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/Portfolio-jaime/bills-app-dev
    targetRevision: main
    path: helm/bills-app
    helm:
      releaseName: bills-app
      valueFiles:
        - values.yaml
        - values-dev.yaml  # Overrides for dev
  destination:
    server: https://kubernetes.default.svc
    namespace: bills
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
```

O crear vía UI:
1. **+ New App**
2. **App Name**: bills-app
3. **Project**: default
4. **Repository URL**: https://github.com/Portfolio-jaime/bills-app-dev
5. **Path**: helm/bills-app
6. **Destination Cluster**: https://kubernetes.default.svc
7. **Destination Namespace**: bills
8. En **Helm**, set **Release Name**: bills-app y valores según necesites
9. **Sync Policy**: Automated (para GitOps)

### 3. Verificar despliegue

```bash
kubectl get pods -n bills
kubectl get svc -n bills
kubectl port-forward svc/bills-web -n bills 3000:3000
```

## Variables Importantes

Cambiar en `values.yaml` o `values-secrets.yaml`:
- `image.registry`: Tu DockerHub o registry privado
- `image.api.tag` / `image.web.tag`: Tags de las imágenes
- `postgres.environment.POSTGRES_PASSWORD`: Contraseña de BD
- `redis.environment.REDIS_PASSWORD`: Contraseña de Redis
- `api.environment.JWT_SECRET`: Secret para JWT
- `web.environment.NEXTAUTH_SECRET`: Secret para NextAuth

## Secretos en Producción

NO commitees `values-secrets.yaml` a Git. En producción usa:
- **Sealed Secrets**: https://github.com/bitnami-labs/sealed-secrets
- **External Secrets Operator**: https://external-secrets.io/
- **HashiCorp Vault**: https://www.vaultproject.io/
- **AWS Secrets Manager** / GCP Secret Manager

## Testing Localmente

```bash
# Valida el chart
helm lint helm/bills-app

# Template preview (sin instalar)
helm template bills-app helm/bills-app -f helm/bills-app/values.yaml -f helm/bills-app/values-dev.yaml

# Instala sin ArgoCD (opcional)
helm install bills-app helm/bills-app -f helm/bills-app/values-dev.yaml -n bills --create-namespace
```

## Desinstalar

```bash
# Vía ArgoCD: Delete en UI
# O vía CLI/Helm:
helm uninstall bills-app -n bills
kubectl delete namespace bills
```

#!/bin/bash
set -e

echo "==> Verificando dependências..."

check_cmd() {
  if ! command -v "$1" &>/dev/null; then
    echo "  [ERRO] '$1' não encontrado. Instale com: $2"
    exit 1
  else
    echo "  [OK] $1"
  fi
}

check_cmd terraform  "brew install terraform"
check_cmd terragrunt "brew install terragrunt"
check_cmd kind       "brew install kind"
check_cmd kubectl    "brew install kubectl"
check_cmd helm       "brew install helm"
check_cmd docker     "https://docs.docker.com/desktop/mac/install/"

echo ""
echo "==> Subindo cluster kind..."
REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

if kind get clusters | grep -q "terragrunt-lab"; then
  echo "  [INFO] Cluster 'terragrunt-lab' já existe, pulando criação."
else
  kind create cluster --config "$REPO_ROOT/lab/k8s/kind-config.yaml" --name terragrunt-lab
  echo "  [OK] Cluster criado."
fi

echo ""
echo "==> Instalando Nginx Ingress Controller..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml

echo ""
echo "==> Aguardando ingress-nginx ficar pronto..."
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=120s

echo ""
echo "==> Criando namespaces..."
kubectl create namespace app-dev  --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace app-prod --dry-run=client -o yaml | kubectl apply -f -

echo ""
echo "✅ Setup concluído! Siga os passos em lab/LAB.md"
echo ""
echo "   Próximo passo:"
echo "   cd $REPO_ROOT/lab/infra/terragrunt/envs/dev/helm-release"
echo "   terragrunt init && terragrunt plan"

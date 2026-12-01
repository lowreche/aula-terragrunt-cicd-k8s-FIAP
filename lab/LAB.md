# 🧪 Lab Hands-On — Terragrunt + Kubernetes Local

> Tempo estimado: **90 minutos** | Ferramentas: kind, kubectl, helm, terraform, terragrunt

---

## Visão Geral do Lab

Neste lab você vai:
1. Subir um cluster Kubernetes local com **kind**
2. Criar um **módulo Terraform** para deploy via Helm
3. Usar **Terragrunt** para gerenciar `dev` e `prod` com configs diferentes
4. Simular um **pipeline CI/CD** rodando localmente
5. Verificar o deploy no cluster

---

## ⏱️ Parte 1 — Setup do Ambiente (15 min)

### 1.1 — Subir o cluster kind

**macOS / Linux:**
```bash
cd lab/k8s
kind create cluster --config kind-config.yaml --name terragrunt-lab
```

**Windows (PowerShell ou WSL2):**
```powershell
cd lab\k8s
kind create cluster --config kind-config.yaml --name terragrunt-lab
```

Verificar se subiu:
```bash
kubectl get nodes
# Esperado: 1 control-plane + 1 worker com status Ready
```

### 1.2 — Instalar o Nginx Ingress Controller

**macOS / Linux / Windows (WSL2 ou PowerShell):**
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
```

**Aguardar ficar pronto — macOS / Linux:**
```bash
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=90s
```

**Aguardar ficar pronto — Windows (PowerShell):**
```powershell
kubectl wait --namespace ingress-nginx `
  --for=condition=ready pod `
  --selector=app.kubernetes.io/component=controller `
  --timeout=90s
```

---

## ⏱️ Parte 2 — Explorar a Estrutura Terragrunt (20 min)

### 2.1 — Entender o root terragrunt.hcl

**macOS / Linux:**
```bash
cat lab/infra/terragrunt/terragrunt.hcl
```

**Windows (PowerShell):**
```powershell
Get-Content lab\infra\terragrunt\terragrunt.hcl
```

> 💡 **Dica:** O root HCL define o backend e o provider uma vez só. Todos os módulos filhos herdam isso via `find_in_parent_folders()`.

### 2.2 — Ver o módulo reutilizável

**macOS / Linux:**
```bash
cat lab/infra/terragrunt/modules/helm-release/main.tf
cat lab/infra/terragrunt/modules/helm-release/variables.tf
```

**Windows (PowerShell):**
```powershell
Get-Content lab\infra\terragrunt\modules\helm-release\main.tf
Get-Content lab\infra\terragrunt\modules\helm-release\variables.tf
```

> 💡 **Dica:** O módulo não sabe nada sobre `dev` ou `prod`. Ele só recebe variáveis.

### 2.3 — Comparar dev vs prod

**macOS / Linux:**
```bash
cat lab/infra/terragrunt/envs/dev/helm-release/terragrunt.hcl
cat lab/infra/terragrunt/envs/prod/helm-release/terragrunt.hcl
```

**Windows (PowerShell):**
```powershell
Get-Content lab\infra\terragrunt\envs\dev\helm-release\terragrunt.hcl
Get-Content lab\infra\terragrunt\envs\prod\helm-release\terragrunt.hcl
```

Observe as diferenças:
- `replica_count`: dev=1, prod=2
- `namespace`: dev=`app-dev`, prod=`app-prod`
- `image_tag`: dev=`latest`, prod=`stable`

---

## ⏱️ Parte 3 — Deploy com Terragrunt (30 min)

### 3.1 — Criar os namespaces

```bash
kubectl create namespace app-dev
kubectl create namespace app-prod
```

### 3.2 — Inicializar e planejar o ambiente dev

**macOS / Linux:**
```bash
cd lab/infra/terragrunt/envs/dev/helm-release
terragrunt init
terragrunt plan
```

**Windows (PowerShell):**
```powershell
cd lab\infra\terragrunt\envs\dev\helm-release
terragrunt init
terragrunt plan
```

> 💡 **Dica:** O `plan` mostra exatamente o que será criado. Leia com atenção antes de aplicar.

### 3.3 — Aplicar o ambiente dev

```bash
terragrunt apply
```

Confirme com `yes` quando solicitado.

### 3.4 — Verificar o deploy no cluster

```bash
kubectl get pods -n app-dev
kubectl get svc -n app-dev
```

### 3.5 — Fazer o mesmo para prod

**macOS / Linux:**
```bash
cd ../../../prod/helm-release
terragrunt init
terragrunt plan
terragrunt apply
```

**Windows (PowerShell):**
```powershell
cd ..\..\..\prod\helm-release
terragrunt init
terragrunt plan
terragrunt apply
```

```bash
kubectl get pods -n app-prod
# Esperado: 2 pods (replica_count=2)
```

---

## ⏱️ Parte 4 — Simular CI/CD (15 min)

### 4.1 — Ver o pipeline

**macOS / Linux:**
```bash
cat .github/workflows/terragrunt.yml
```

**Windows (PowerShell):**
```powershell
Get-Content .github\workflows\terragrunt.yml
```

Entenda as etapas:
- `on: push` na branch `main` → roda plan + apply em dev automaticamente
- `on: pull_request` → roda apenas plan (sem apply)
- Deploy em prod requer aprovação manual (`environment: production`)

### 4.2 — Simular o pipeline localmente

```bash
cd lab/infra/terragrunt/envs/dev/helm-release

# Simula o que o CI faz no PR
terragrunt plan -out=tfplan

# Simula o apply após merge
terragrunt apply tfplan
```

### 4.3 — Testar mudança de configuração

Edite o arquivo `lab/infra/terragrunt/envs/dev/helm-release/terragrunt.hcl`:

```hcl
# Mude replica_count de 1 para 2
replica_count = 2
```

Rode o plan e veja a mudança detectada:
```bash
terragrunt plan
# Deve mostrar: ~ update helm_release.app (replicaCount: 1 -> 2)
```

Aplique:
```bash
terragrunt apply
kubectl get pods -n app-dev
# Agora deve ter 2 pods
```

---

## ⏱️ Parte 5 — run-all (10 min)

O `run-all` é um dos superpoderes do Terragrunt — aplica todos os módulos de uma vez respeitando dependências.

```bash
cd lab/infra/terragrunt/envs/dev

# Plan em todos os módulos do ambiente dev de uma vez
terragrunt run-all plan

# Apply em todos
terragrunt run-all apply
```

> 💡 **Dica:** Em projetos reais, você teria módulos `vpc`, `eks`, `rds`, `helm-release` e o `run-all` garante a ordem correta de criação.

---

## 🧹 Limpeza

**macOS / Linux:**
```bash
cd lab/infra/terragrunt/envs/dev/helm-release && terragrunt destroy
cd ../../../prod/helm-release && terragrunt destroy
kind delete cluster --name terragrunt-lab
```

**Windows (PowerShell):**
```powershell
cd lab\infra\terragrunt\envs\dev\helm-release; terragrunt destroy
cd ..\..\..\prod\helm-release; terragrunt destroy
kind delete cluster --name terragrunt-lab
```

---

## ✅ Checklist do Lab

- [ ] Cluster kind rodando com `kubectl get nodes`
- [ ] Deploy dev aplicado com Terragrunt
- [ ] Deploy prod aplicado com Terragrunt (2 réplicas)
- [ ] Mudança de config detectada pelo `plan`
- [ ] `run-all` executado com sucesso
- [ ] Pipeline CI/CD entendido

---

## 🐛 Troubleshooting

| Problema | Solução |
|---|---|
| `Error: could not find tiller` | Helm v3 não usa Tiller, verifique a versão: `helm version` |
| `Error acquiring the state lock` | Rode `terragrunt force-unlock <ID>` |
| `kind cluster not found` | Rode `kind get clusters` para ver os clusters existentes |
| `ImagePullBackOff` | Verifique se a imagem existe: `kubectl describe pod <pod> -n app-dev` |
| `terragrunt: command not found` | macOS: `brew install terragrunt` / Linux: veja README / Windows: `choco install terragrunt` |

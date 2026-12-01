# 🚀 Terragrunt em CI/CD + Kubernetes — Aula Prática

> Duração estimada: **2 horas** | Nível: **Intermediário**

---

## 📚 O que você vai aprender

| Tópico | Descrição |
|---|---|
| Terragrunt basics | O que é, por que usar, diferença do Terraform puro |
| DRY com Terragrunt | Como eliminar repetição de código de infra |
| Estrutura de ambientes | `dev` e `prod` com configs separadas |
| CI/CD com GitHub Actions | Pipeline que roda `terragrunt plan/apply` automaticamente |
| Deploy no Kubernetes | Usar Helm via Terragrunt para deployar apps no cluster |
| Teste local com kind | Subir um cluster Kubernetes local para o lab |

---

## 🧠 Conceitos Fundamentais

### O que é Terragrunt?

Terragrunt é um **wrapper do Terraform** criado pela Gruntwork. Ele resolve problemas reais que aparecem quando você escala o uso de Terraform:

```
Terraform puro          Terragrunt
─────────────────       ──────────────────────────────
Muito copy/paste   →    DRY: um módulo, N ambientes
Backend manual     →    Backend gerado automaticamente
Sem ordem de deps  →    run-all com dependências
Sem herança        →    inputs herdados via root HCL
```

### Estrutura DRY com Terragrunt

```
infra/
├── terragrunt.hcl          ← root: backend + provider (compartilhado)
└── envs/
    ├── dev/
    │   ├── env.hcl         ← variáveis do ambiente dev
    │   └── helm-release/
    │       └── terragrunt.hcl  ← aponta pro módulo + override de vars
    └── prod/
        ├── env.hcl
        └── helm-release/
            └── terragrunt.hcl
```

**Por que isso é poderoso?**
- O módulo Terraform fica escrito **uma vez**
- Cada ambiente só define o que é **diferente** (réplicas, tamanho, etc.)
- O backend S3/DynamoDB é configurado **automaticamente** por ambiente

### Terragrunt no CI/CD

```
Push na branch main
        │
        ▼
GitHub Actions detecta mudança em infra/envs/dev/**
        │
        ▼
terragrunt run --all plan   ← mostra o que vai mudar
        │
        ▼
Aprovação manual (prod) ou automática (dev)
        │
        ▼
terragrunt run --all apply  ← aplica a mudança
```

### Terragrunt + Kubernetes (Helm)

O provider `helm` do Terraform permite gerenciar releases Helm como código.  
Com Terragrunt, você gerencia **múltiplos ambientes** do mesmo chart sem duplicar código:

```hcl
# dev/helm-release/terragrunt.hcl
inputs = {
  replica_count = 1        # dev: 1 réplica
  image_tag     = "latest"
}

# prod/helm-release/terragrunt.hcl  
inputs = {
  replica_count = 3        # prod: 3 réplicas
  image_tag     = "v1.2.0"
}
```

---

## 🛠️ Pré-requisitos

Instale as ferramentas abaixo antes da aula. **Docker Desktop é obrigatório em todos os sistemas.**

### 🍎 macOS

```bash
brew install terraform terragrunt kind kubectl helm
```

### 🐧 Linux (Ubuntu/Debian)

```bash
# Terraform
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common curl wget
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt-get update && sudo apt-get install -y terraform

# Terragrunt
TG_VERSION=$(curl -s https://api.github.com/repos/gruntwork-io/terragrunt/releases/latest | grep tag_name | cut -d'"' -f4)
wget -q https://github.com/gruntwork-io/terragrunt/releases/download/${TG_VERSION}/terragrunt_linux_amd64
chmod +x terragrunt_linux_amd64 && sudo mv terragrunt_linux_amd64 /usr/local/bin/terragrunt

# kind
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.22.0/kind-linux-amd64
chmod +x kind && sudo mv kind /usr/local/bin/kind

# kubectl
curl -LO "https://dl.k8s.io/release/$(curl -sL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl && sudo mv kubectl /usr/local/bin/kubectl

# Helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
```

### 🪟 Windows (PowerShell como Administrador)

```powershell
# Instalar Chocolatey (se não tiver)
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Instalar todas as ferramentas
choco install terraform terragrunt kind kubernetes-cli kubernetes-helm -y
```

> 💡 No Windows, recomenda-se usar o **WSL2 com Ubuntu** para melhor compatibilidade. Após instalar o WSL2, siga os passos do Linux acima.

### ✅ Verificar instalação (todos os sistemas)

```bash
terraform version    # >= 1.5
terragrunt --version # >= 0.55
kind version
kubectl version --client
helm version
```

---

## 🔗 Recursos para aprofundar

- 📖 [Documentação oficial Terragrunt](https://terragrunt.gruntwork.io/docs/)
- 📖 [Terragrunt Quick Start](https://terragrunt.gruntwork.io/docs/getting-started/quick-start/)
- 📖 [Terraform Helm Provider](https://registry.terraform.io/providers/hashicorp/helm/latest/docs)
- 🎥 [How to manage multiple environments with Terragrunt](https://www.youtube.com/watch?v=p2Es4GlJGHE)
- 📦 [kind — Kubernetes in Docker](https://kind.sigs.k8s.io/)
- 🏗️ [Gruntwork Infrastructure as Code Library](https://gruntwork.io/)

---

## 📁 Estrutura do Repositório

```
aula-terragrunt-cicd-k8s/
├── README.md
├── .github/
│   └── workflows/
│       └── terragrunt.yml       ← pipeline CI/CD
├── lab/
│   ├── app/
│   │   └── chart/               ← Helm chart da app de exemplo
│   ├── infra/
│   │   └── terragrunt/
│   │       ├── terragrunt.hcl   ← root config
│   │       ├── modules/
│   │       │   └── helm-release/ ← módulo Terraform reutilizável
│   │       └── envs/
│   │           ├── dev/
│   │           └── prod/
│   └── k8s/
│       └── kind-config.yaml     ← config do cluster local
└── ci/
    └── scripts/
        └── setup.sh             ← script de setup do lab
```

---

## ▶️ Lab Hands-On

Veja o arquivo [`lab/LAB.md`](lab/LAB.md) para o passo a passo completo.

---

## 💡 Dicas de Aprendizado

1. **Comece pelo problema** — tente escrever infra Terraform pura com 2 ambientes e sinta a dor do copy/paste. Aí o Terragrunt faz sentido.
2. **Leia o `terragrunt.hcl` root primeiro** — ele é o coração da configuração.
3. **Use `terragrunt run --all plan` antes de qualquer apply** — sempre.
4. **`--terragrunt-log-level debug`** é seu melhor amigo para entender o que está acontecendo.
5. **No CI/CD, separe plan de apply** — plan em todo PR, apply só na main.

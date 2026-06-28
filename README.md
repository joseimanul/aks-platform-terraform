# aks-platform-terraform

[![CI](https://github.com/joseimanul/aks-platform-terraform/actions/workflows/ci.yml/badge.svg)](https://github.com/joseimanul/aks-platform-terraform/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A minimal, cost-aware **AKS** lab: stand up a cheap Azure Kubernetes cluster + ACR, build an image, and ship a Helm app — all from GitHub Actions, with the infrastructure in **Terraform**.

> This is the **Terraform** implementation of the same lab I first built in Bicep ([`aks-infra-lab`](https://github.com/joseimanul/aks-infra-lab)). Same scope, two IaC tools — useful if you want to compare the modeling.

## Scope

The repo covers the base infrastructure lifecycle only:

- creates a resource group and an **AKS** cluster (Free tier control plane)
- creates an **Azure Container Registry** (Basic) and grants `AcrPull` to the AKS kubelet identity
- builds and pushes an image with `az acr build` (no local Docker)
- deploys a small app with **Helm**
- one system node pool; `destroy` tears down the whole resource group

No ingress / DNS / TLS / observability yet — see *What I'd improve next*.

## Architecture

```mermaid
flowchart LR
  gha[GitHub Actions<br/>self-hosted runner] -->|terraform apply| tf[Terraform<br/>azurerm provider]
  tf --> aks[AKS cluster<br/>Free tier · 1 node]
  tf --> acr[(ACR · Basic)]
  acr -->|AcrPull to kubelet identity| aks
  gha -->|az acr build| acr
  gha -->|helm upgrade --install| aks
```

## Stack & why

| Layer | Choice | Why |
|---|---|---|
| IaC | **Terraform** (`azurerm ~> 4.0`) | Modular (`modules/aks`, `modules/acr`), reusable, plan/apply review; `use_cli = true` reuses the runner's `az login` so there are no service-principal secrets to manage for a lab. |
| Cluster | **AKS** Free tier, 1 node | Free control plane; single small node keeps cost low. |
| Registry | **ACR** Basic | Cheapest tier; `az acr build` builds images server-side (no local Docker). |
| App delivery | **Helm** | Parameterized chart for the sample `aks-hello` service. |
| Automation | **GitHub Actions** (4 manual workflows) | Create / build / deploy / destroy as explicit, inputable steps. |
| State | local by default; **remote (azurerm) documented** in `backend.tf` | Local is fine for a personal lab; the remote backend block is ready to uncomment. |

## Repository layout

```text
infra/
  main.tf                 # RG data source + aks/acr modules
  variables.tf  outputs.tf  backend.tf
  modules/aks/            # cluster, system node pool, kubelet identity
  modules/acr/            # registry + AcrPull role assignment
  envs/dev.tfvars         # dev defaults (no secrets)
apps/aks-hello/           # Dockerfile + Helm chart + tiny Python app
.github/workflows/        # ci.yml + aks-create / image-build / app-deploy / aks-destroy
```

## Cost control

AKS Free tier doesn't charge the control plane, but nodes do. Kept low by: `Free` cluster tier, `node_count = 1`, a 30 GB node disk, `Basic` ACR, and a `destroy` that removes the whole resource group. (Note: AKS system node pools don't support B-series VMs.)

## How to run

**Prerequisites:** Terraform ≥ 1.7, Azure CLI logged in (`az login`), Helm + kubectl (only to deploy the app).

```bash
# Validate the infrastructure (no cloud calls)
cd infra
terraform fmt -check -recursive
terraform init -backend=false
terraform validate

# Deploy: the resource group is created first, then Terraform provisions AKS + ACR
az group create -n rg-aks-infra-lab-dev -l eastus2
ssh-keygen -t rsa -b 4096 -f /tmp/aks -N ''
terraform init
terraform apply -var-file=envs/dev.tfvars -var="ssh_public_key=$(cat /tmp/aks.pub)"

# Build + push the image, then deploy with Helm
az acr build --registry joseaksinfralabdev --image aks-hello:dev ../apps/aks-hello
az aks get-credentials -g rg-aks-infra-lab-dev -n aks-infra-lab-dev --admin --overwrite-existing
helm upgrade --install aks-hello ../apps/aks-hello/chart -n apps --create-namespace \
  --set image.repository=joseaksinfralabdev.azurecr.io/aks-hello --set-string image.tag=dev

# Tear everything down
terraform destroy -var-file=envs/dev.tfvars -var="ssh_public_key=$(cat /tmp/aks.pub)"
# or, faster: az group delete -n rg-aks-infra-lab-dev --yes --no-wait
```

The four GitHub Actions workflows (`aks-create`, `image-build`, `app-deploy`, `aks-destroy`) do the same steps on a self-hosted runner that reuses the local `az login` session — an intentionally simple bootstrap with no OIDC / app registrations.

## Operational reality

- **No long-lived secrets:** the provider uses the runner's `az` session (`use_cli = true`); `ssh_public_key` is marked `sensitive` and passed at apply time, never committed.
- **Least privilege:** ACR access is a single `AcrPull` role assignment scoped to the kubelet identity — the cluster can pull images and nothing else.
- **Failure modes handled:** the create workflow registers the required resource providers on first run in a fresh subscription; `destroy` waits for the resource group deletion to confirm.

## What I'd improve next

- Enable the documented remote state backend (azurerm blob) + state locking for team use.
- Add ingress + cert-manager (TLS) and a small observability stack (Prometheus/Grafana).
- Move the runner auth to **OIDC** (federated credentials) instead of a self-hosted `az login` session.
- A `terraform plan` gate on PRs in CI.

## License

MIT — see [LICENSE](LICENSE).

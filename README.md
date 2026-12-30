# Agent Skills for DevOps: Getting Started

Demo files for the Udemy course **Agent Skills for DevOps: Getting Started**. The course walks through every step, and this repository holds the files it uses. It stands in for the platform repository of BrezyWeather, the course's example company.

## Requirements

- Claude Code, signed in. GitHub Copilot CLI is optional.
- Docker Desktop, kind, and kubectl, for the Kubernetes runbook skill.
- Terraform 1.9 or later, for the plan review skill. An Azure subscription and the Azure CLI are optional: `infra/plan.txt` is a saved plan you can review without them.

## Setup

From the repository root, create the cluster, wait for its node, and deploy the forecast API. The Deployment fails on purpose:

```bash
kind create cluster --config k8s/brezyweather-kind-cluster.yaml
kubectl wait --for=condition=Ready nodes --all --timeout=120s
kubectl apply -f k8s/brezyweather-forecast-api.yaml
```

To run the Terraform plan yourself, sign in to Azure and initialize Terraform:

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id --output tsv)
terraform -chdir=infra init
```

## Folders

`infra/` holds the Terraform configuration and a saved plan, `k8s/` the cluster configuration and the forecast API manifest, and `completed-skills/` finished copies of both skills. [COMMANDS.md](COMMANDS.md) lists every demo's commands.

## Warnings

- The course only runs `terraform plan`. Don't run `terraform apply`: it creates a resource group and a storage account in your subscription.

## Tear down

```bash
kind delete cluster --name brezyweather
```

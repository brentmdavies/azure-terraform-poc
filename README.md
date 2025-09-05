# Azure Terraform PoC

This repository demonstrates an end-to-end Azure infrastructure deployment using Terraform and GitHub Actions CI/CD. It includes modules for networking and AKS.

## Architecture

- **Resource Group**: Container for all resources
- **Virtual Network**: 10.0.0.0/16 with two subnets:
  - AKS subnet: 10.0.1.0/24
  - App subnet: 10.0.2.0/24  
- **Network Security Group**: SSH, HTTP, and HTTPS access rules
- **AKS Cluster**: 2-node cluster with system-assigned managed identity
- **Storage Account**: For Terraform remote state

## Quick Start

### Prerequisites
- Azure CLI installed and logged in
- Terraform v1.4+ installed
- An Azure subscription with Contributor permissions

### Setup Commands

All setup has been completed! The following resources are ready:

```bash
# Verify your setup
./scripts/verify-setup.sh

# Plan the infrastructure
terraform plan

# Deploy the infrastructure  
terraform apply
```

## Project Structure

```
.
├── .github/workflows/
│   └── terraform-ci-cd.yml      # GitHub Actions workflow
├── app/
│   ├── Dockerfile                # Custom Docker image definition
│   └── index.html               # Website source code
├── modules/
│   ├── networking/               # VNet, subnets, NSG
│   │   ├── networking-resources.tf
│   │   ├── networking-variables.tf
│   │   └── networking-outputs.tf
│   └── aks/                      # Kubernetes cluster  
│       ├── aks-cluster.tf
│       ├── aks-variables.tf
│       └── aks-outputs.tf  
├── k8s/
│   ├── website.yaml              # Demo application deployment
│   ├── ssl-ingress.yaml          # HTTPS ingress with Let's Encrypt
│   ├── letsencrypt-issuer.yaml   # Certificate issuer
│   └── network-policy.yaml       # Network security policy
├── scripts/
│   ├── setup.sh                  # Initial Azure resource setup
│   ├── load-env.sh              # Load environment variables
│   └── verify-setup.sh          # Verify setup completion
├── main.tf                       # Root module
├── variables.tf                  # Input variables
├── outputs.tf                    # Output values
├── terraform.tfvars             # Variable values
└── .env                         # Environment variables (git-ignored)
```

## DNS Setup

- Create an A record for `brentmdavies.com` pointing to the Ingress public IP
- Create a CNAME for `www` pointing to `brentmdavies.com`
- (Recommended) Add a CAA record to restrict certificate issuance to Let's Encrypt only:
  - Type: CAA, Name: `@`, Flags: `0`, Tag: `issue`, Value: `letsencrypt.org`

## Application Deployment

The demo website is packaged as a custom Docker image and deployed to AKS:

```bash
# Build and push the Docker image
cd app/
docker build -t acrterraformpoc.azurecr.io/azure-terraform-poc:v1 .
docker push acrterraformpoc.azurecr.io/azure-terraform-poc:v1

# Deploy to Kubernetes
kubectl apply -f k8s/website.yaml
kubectl apply -f k8s/ssl-ingress.yaml
```

The website runs as a containerized nginx server with:
- Custom HTML/CSS content baked into the image
- Resource limits and health checks
- SSL termination via nginx-ingress
- Automatic certificate management with Let's Encrypt

## SSL / TLS

cert-manager with a `ClusterIssuer` (Let's Encrypt) issues and renews certificates automatically.

Ingress hardening included:
- HSTS with preload and includeSubDomains
- TLSv1.2+ only and server cipher preference
- Security headers: X-Content-Type-Options, X-Frame-Options, Referrer-Policy, Permissions-Policy, CSP

## Current Status

**Completed Setup**:
- Service principal created with Contributor role
- Resource group `rg-terraform-poc` created  
- Storage account `tfstatepoc7b19327e` created
- Storage container `tfstate` created
- Terraform backend configured
- All modules validated
- Azure Container Registry `acrterraformpoc` created
- Custom Docker image built and deployed

**Live Website**: https://brentmdavies.com - Fully deployed with SSL and running on AKS
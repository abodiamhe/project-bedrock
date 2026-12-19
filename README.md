# Project Bedrock

Online Boutique (v0.10.7) on Amazon EKS for InnovateMart, built with Terraform, Helm and GitHub Actions.

## Architecture

![Architecture](architecture.png)

A VPC (10.0.0.0/16) with 2 public and 2 private subnets across us-east-1a and us-east-1b. One NAT gateway serves the private subnets. EKS 1.37 runs a managed node group of 3 t3.medium nodes in the private subnets. An ALB, created by the AWS Load Balancer Controller from the Ingress, fronts the frontend. The cart uses ElastiCache Redis, and its endpoint is stored in Secrets Manager. Images live in 11 ECR repositories. GitHub Actions authenticates through OIDC.

## Prerequisites

Git, Docker, Terraform 1.11+, AWS CLI v2, kubectl, Helm 3, jq. An AWS account with MFA on root, a budget (`bedrock-budget`) and a state bucket `bedrock-tfstate-bar260110` created by hand with versioning and Block Public Access.

## Rehearsal on the AWS Emulator

1. Build and start the emulator with Docker (`Dockerfile.emulator`), then point the shell at it (`AWS_ENDPOINT_URL`, credentials and CA bundle under `~/.aws/emulator/9297`).
2. Create `terraform/emulator_override.tf` (local backend, gitignored).
3. From `terraform/`: `export TF_DATA_DIR=.terraform-emulator`, `terraform init`, `terraform apply -auto-approve -var-file=emulator.tfvars`, then `terraform plan -var-file=emulator.tfvars`.
Evidence: `evidence/emulator-apply.txt` and `evidence/emulator-replan.txt` ("No changes.").

## Deploy

1. `terraform init && terraform apply` from a laptop (first apply creates the OIDC role).
2. Build and push 11 images tagged with the commit SHA (or run `deploy.yml`).
3. Install the AWS Load Balancer Controller (chart 3.8.0) into `kube-system`.
4. `helm upgrade --install onlineboutique ./helm-chart -n online-boutique -f helm/values-eks.yaml --set images.repository=... --set images.tag=... --set cartDatabase.connectionString=... --wait`
5. `kubectl apply -f k8s/ingress.yaml`
6. Install monitoring: `helm upgrade --install kps oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack -n monitoring --create-namespace -f monitoring/kps-values.yaml`

## Pipeline

`terraform.yml` runs on changes under `terraform/**`. Pull requests run fmt, validate and plan and post a `### Terraform plan` comment. Pushes to main apply in the `production` environment, which requires a reviewer. `deploy.yml` builds all 11 images in a matrix (linux/amd64, tagged with the commit SHA), deploys with Helm, applies the Ingress and fails unless `/_healthz` returns 200. Both workflows authenticate to AWS with OIDC and no stored keys.

## Teardown

1. `kubectl delete -f k8s/ingress.yaml`, then wait until the ALB is gone from the EC2 console.
2. `helm uninstall kps -n monitoring`, `helm uninstall onlineboutique -n online-boutique`, `helm uninstall aws-load-balancer-controller -n kube-system`.
3. `terraform destroy`.
4. Delete the access key of `bedrock-dev-view` if Terraform did not, then empty and delete the state bucket.
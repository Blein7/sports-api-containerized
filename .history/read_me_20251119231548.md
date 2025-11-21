# Sports API (Containerized) — Deployment with Terraform

**Project:** A small Python-based sports API packaged with a `Dockerfile` and deployable to AWS using the included Terraform configuration (`*.tf`).

**This README explains how to run the project locally and how to deploy it to AWS using the Terraform files in this repository.**

**Requirements:**
- **Python:** 3.8+ installed locally for local testing.
- **Docker:** to build and test the image locally and to push to a registry.
- **AWS CLI:** configured with credentials that have permissions to create IAM, ECR, ECS, and networking resources.
- **Terraform:** 1.0+ (or a recent stable release).

Files of interest:
- `app.py` : the Python Flask (or similar) app entrypoint.
- `Dockerfile` : builds the container image for the service.
- `*.tf` (e.g., `main.tf`, `ecs.tf`, `provider.tf`, `variables.tf`, `outputs.tf`) : Terraform configuration used to provision and deploy to AWS.
- `requirements.txt` : Python dependencies.

Quick overview — two main flows:
- Run locally (quick dev/test)
- Deploy to AWS with Terraform (container runs in ECS / Fargate or as configured)

1) Run locally (quick test)

- Create and activate a virtual environment (PowerShell):

```powershell
python -m venv .venv
.\.venv\Scripts\Activate
pip install -r requirements.txt
python app.py
```

- The app will be available on the port configured inside `app.py` (usually `http://localhost:5000`). Check logs printed to console.

2) Build the Docker image (optional local image test)

```powershell
docker build -t sports-api:latest .
docker run -p 5000:5000 sports-api:latest
```

3) Prepare for Terraform deployment (AWS)

- Ensure `AWS CLI` is configured with credentials that have permissions to create resources:

```powershell
aws configure
# or set environment variables:
$Env:AWS_ACCESS_KEY_ID = "YOUR_KEY"
$Env:AWS_SECRET_ACCESS_KEY = "YOUR_SECRET"
$Env:AWS_REGION = "us-east-1"
```

- Inspect `variables.tf` to see which variables the Terraform code expects (for example: `aws_region`, `cluster_name`, `container_image`, etc.). Create a `terraform.tfvars` file in the repo root or pass variables on the CLI.

Example `terraform.tfvars` (adjust to your environment):

```hcl
aws_region = "us-east-1"
cluster_name = "sports-api-cluster"
# If your Terraform config expects the container image URI, set it here or allow TF to create/push an ECR repo
container_image = "<aws_account_id>.dkr.ecr.us-east-1.amazonaws.com/sports-api:latest"
```

4) (Optional) Build and push the Docker image to ECR

- If your Terraform uses a pre-built image, push the container to ECR. Replace placeholders with your account/region and repo name.

```powershell
# Build
docker build -t sports-api:latest .

# Authenticate Docker to ECR (PowerShell uses $Env for environment variables)
$ecr_uri = "<aws_account_id>.dkr.ecr.$Env:AWS_REGION.amazonaws.com"
aws ecr get-login-password --region $Env:AWS_REGION | docker login --username AWS --password-stdin $ecr_uri

# Create tag and push
docker tag sports-api:latest $ecr_uri/sports-api:latest
docker push $ecr_uri/sports-api:latest
```

Note: Some Terraform setups create the ECR repository and push the image as part of the pipeline. Inspect `ecs.tf` / `main.tf` to see whether Terraform expects the image to be pre-pushed or if it builds/publishes itself.

5) Deploy with Terraform

- From the repository root (where the `*.tf` files live):

```powershell
terraform init
terraform validate
terraform plan -out=tfplan -var-file="terraform.tfvars"
terraform apply "tfplan"
# Or, to skip plan file and automatically apply (careful):
terraform apply -auto-approve -var-file="terraform.tfvars"
```

- If you pass variables directly on the CLI, use `-var "key=value"` for each variable.

6) Verify and get outputs

- After `terraform apply` completes, Terraform's `outputs` (configured in `outputs.tf`) may show endpoints, load balancer DNS, or cluster info. Run:

```powershell
terraform output
```

7) Tear down (destroy resources)

```powershell
terraform destroy -var-file="terraform.tfvars"
```

Troubleshooting tips
- If Terraform fails with permission errors, verify the IAM user/role has enough permissions (EC2, ECS, ECR, IAM, CloudWatch, VPC, ELB, etc.).
- If image not found in ECR, double-check `container_image` variable and if the ECR repo and tag exist.
- Check `terraform plan` output carefully for unexpected changes before applying.

Notes and next steps
- Inspect `variables.tf` and `ecs.tf` to understand exactly which resources are created and which parameters you must provide.
- If you want me to: I can generate a sample `terraform.tfvars` based on `variables.tf`, add an automated ECR image push script, or update Terraform to build the Docker image as part of deployment — tell me which you prefer.

Contact / Changes
- If parts of the Terraform assume CI/CD (image build + push), and you prefer a manual flow, tell me so I can adapt instructions or add helper scripts.

Enjoy deploying — let me know if you want me to add a `Makefile`, PowerShell script, or a sample `terraform.tfvars` created from your `variables.tf`.

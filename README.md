# Terraform Multi-Cloud Architecture (AWS & Azure)

[![Terraform CI/CD Pipeline](https://github.com/beatrizvassiliadis/terraform-cloud-architecture/actions/workflows/terraform.yml/badge.svg)](https://github.com/beatrizvassiliadis/terraform-cloud-architecture/actions/workflows/terraform.yml)

Production-oriented Infrastructure as Code (IaC) portfolio repository demonstrating multi-cloud provisioning across **Amazon Web Services (AWS)** and **Microsoft Azure** using **Terraform**, modular architecture, advanced HCL expressions, and automated CI validation via **GitHub Actions**.

---

## Architecture Overview

The repository is organized into three independent execution environments:

* **`aws/`**: Provisions an AWS VPC, dynamically calculated subnets (`cidrsubnet`), Internet Gateway, Route Tables, a dynamic Security Group (`dynamic "ingress"`), an Ubuntu EC2 instance, and multi-region S3 buckets using provider aliases, `depends_on`, conditional creation, `lifecycle` rules, `time_sleep`, and `terraform_data`.
* **`azure/`**: Deploys multi-region Azure infrastructure across multiple locations simultaneously using `for_each`, Resource Groups, Virtual Networks, Subnets, Public IPs, Network Security Groups, Network Interfaces, Linux Virtual Machines, and continuous infrastructure assertions (`check` blocks).
* **`multicloud/`**: Orchestrates both `hashicorp/aws` and `hashicorp/azurerm` providers within a single Terraform state, reusing local AWS networking modules alongside native Azure networking and compute resources.

---

## Repository Structure

```text
terraform-cloud-architecture/
├── .github/
│   └── workflows/
│       └── terraform.yml        # GitHub Actions CI pipeline (fmt, init, validate)
├── aws/
│   ├── network/                 # Reusable local AWS networking module
│   │   ├── network.tf
│   │   ├── outputs.tf
│   │   └── variables.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── variables.tf
│   └── vm.tf
├── azure/
│   ├── locals.tf
│   ├── main.tf
│   ├── network.tf
│   ├── outputs.tf
│   ├── variables.tf
│   └── vm.tf
├── multicloud/
│   ├── aws.tf
│   ├── azure.tf
│   ├── locals.tf
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── .gitignore
└── README.md
```

---

## Key Terraform Concepts Implemented

* **Modularity**: Local reusable modules (`./network`) with clean input variables and splat expression outputs (`[*]`).
* **Meta-Arguments**: `count`, `for_each`, `depends_on`, `provider` aliases (multi-region deployments), and `lifecycle` (`prevent_destroy`, `ignore_changes`).
* **Expressions & Built-in Functions**: Conditional expressions (`? :`), `for` expressions, `dynamic` blocks, `merge()`, `cidrsubnet()`, and `file()`.
* **State & Environment Isolation**: Terraform Workspaces (`terraform.workspace`) for separating `dev` and `prod` states.
* **Data Sources & Lifecycle Utilities**: `aws_ami`, `aws_caller_identity`, `aws_region`, `time_sleep`, `terraform_data` with `local-exec`, and post-plan `check` blocks.
* **CI/CD Automation**: Matrix-based GitHub Actions workflow enforcing `terraform fmt -check`, `terraform init`, and `terraform validate` on every push and pull request to `main`.

---

## Prerequisites

* [Terraform](https://hashicorp.com) `>= 1.5.0`
* [AWS CLI](https://amazon.com) configured with valid credentials (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`)
* [Azure CLI](https://microsoft.com) authenticated (`az login` or Service Principal environment variables)
* An SSH public key available at `~/.ssh/id_rsa_azure.pub`

---

## Usage

1. **Clone the repository:**
   ```bash
   git clone https://github.com/beatrizvassiliadis/terraform-cloud-architecture.git
   cd terraform-cloud-architecture
   ```

2. **Navigate to the desired stack (`aws`, `azure`, or `multicloud`):**
   ```bash
   cd multicloud
   ```

3. **Initialize, validate, and preview the execution plan:**
   ```bash
   terraform init
   terraform validate
   terraform plan
   ```

4. **Apply or destroy resources (when deploying to live cloud accounts):**
   ```bash
   terraform apply
   terraform destroy
   ```

---

## Author

**Beatriz Vassiliadis**  
Cloud & DevOps Portfolio — Built with Terraform

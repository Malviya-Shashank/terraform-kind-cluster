# Terraform — KinD Kubernetes Cluster

Infrastructure as Code for managing a local [KinD](https://kind.sigs.k8s.io/) (Kubernetes in Docker) cluster using Terraform.

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────┐
│                  Root Module                     │
│  (main.tf — orchestration & provider config)     │
├────────────┬────────────────┬────────────────────┤
│  Cluster   │   Namespaces   │     Workloads      │
│  Module    │   Module       │     Module         │
├────────────┼────────────────┼────────────────────┤
│ kind_      │ kubernetes_    │ kubernetes_        │
│ cluster    │ namespace      │ deployment         │
│            │ (for_each)     │ (nginx)            │
└────────────┴────────────────┴────────────────────┘
```

## 📋 Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5.0
- [Docker](https://docs.docker.com/get-docker/) (running)
- [KinD](https://kind.sigs.k8s.io/docs/user/quick-start/#installation) (installed)
- [kubectl](https://kubernetes.io/docs/tasks/tools/) (optional, for verification)

## 🚀 Quick Start

### 1. Initialize Terraform

```bash
cd terraform-kind-cluster
terraform init
```

### 2. Review the plan

```bash
terraform plan
```

### 3. Apply changes

```bash
terraform apply
```

### 4. Verify

```bash
kubectl get nodes
kubectl get pods -A
```

## 📥 Importing Existing Resources

If the cluster and resources already exist, use `terraform import` to adopt them into Terraform state **without recreating** them:

```bash
# Import the KinD cluster
terraform import module.cluster.kind_cluster.this app-cluster

# Import namespaces
terraform import 'module.namespaces.kubernetes_namespace.this["dev"]' dev
terraform import 'module.namespaces.kubernetes_namespace.this["stg"]' stg

# Import the nginx deployment
terraform import 'module.workloads.kubernetes_deployment.nginx[0]' dev/nginx-deployment
```

## ⚙️ Configuration

All configuration is managed via `terraform.tfvars`. Key variables:

| Variable | Type | Default | Description |
|---|---|---|---|
| `cluster_name` | `string` | `"app-cluster"` | KinD cluster name |
| `worker_count` | `number` | `2` | Number of worker nodes |
| `namespaces` | `list(string)` | `["dev", "stg"]` | Custom namespaces |
| `nginx_config` | `object` | See below | Nginx deployment config |
| `common_labels` | `map(string)` | `managed-by=terraform` | Labels for all resources |

### Nginx Configuration Object

```hcl
nginx_config = {
  namespace      = "dev"
  replicas       = 3
  image          = "nginx:1.24"
  container_port = 80
  cpu_request    = "250m"
  cpu_limit      = "500m"
  memory_request = "64Mi"
  memory_limit   = "128Mi"
}
```

## 📁 Project Structure

```
.
├── main.tf              # Root module — wires sub-modules together
├── variables.tf         # Input variable definitions
├── outputs.tf           # Output value definitions
├── locals.tf            # Computed local values
├── terraform.tfvars     # Variable values (matches live cluster)
├── versions.tf          # Provider & Terraform version constraints
├── modules/
│   ├── cluster/         # KinD cluster lifecycle
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── namespaces/      # Kubernetes namespace management
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── workloads/       # Application deployments
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── README.md
```

## 🛡️ Safety Features

- **`prevent_destroy`** on the cluster resource prevents accidental deletion
- **Version pinning** on all providers ensures reproducible builds
- **Input validation** catches misconfigurations before apply
- **`wait_for_rollout`** ensures deployments are healthy before completing
- **Liveness & readiness probes** on workloads for production-grade health checking

## 🔄 Common Operations

### Scale nginx replicas

```hcl
# In terraform.tfvars, change:
nginx_config = {
  ...
  replicas = 5
  ...
}
```

Then: `terraform apply`

### Add a new namespace

```hcl
# In terraform.tfvars, change:
namespaces = ["dev", "stg", "prod"]
```

Then: `terraform apply`

### Add a worker node

```hcl
# In terraform.tfvars, change:
worker_count = 3
```

> ⚠️ KinD clusters are immutable — changing node count requires cluster recreation.

## 📝 Notes

- This configuration uses a **local state backend**. For team use, migrate to a remote backend (S3, GCS, Terraform Cloud).
- The KinD provider does **not support in-place updates** to the cluster. Node changes require destroy + recreate.
- All values in `terraform.tfvars` match the current live cluster state to ensure zero drift on initial plan.

# terraform-aws-eks-platform

Production-style **AWS EKS platform** provisioned with modular **Terraform** — a
secure VPC, a managed EKS cluster with autoscaling node groups, least-privilege
IAM, and an Application Load Balancer ingress path.

Built to mirror real-world enterprise infrastructure: private workloads, NAT-based
egress, tagged resources, and reusable modules across `dev` / `staging` / `prod`.

> ⚠️ This is a sanitized, generic reference implementation — no proprietary or
> client-specific configuration. Use it as a starting point, not as-is in prod.

---

## 🏗️ Architecture

```
                          ┌─────────────────────────────────────────────┐
                          │                  AWS VPC                     │
                          │              (10.0.0.0/16)                   │
   Internet               │                                             │
      │                   │   ┌──────────────┐     ┌──────────────┐     │
      ▼                   │   │ Public Subnet│     │ Public Subnet│     │
 ┌─────────┐   ┌──────────┼──▶│   (AZ-a)     │     │   (AZ-b)     │     │
 │  Users  │──▶│   ALB    │   │  NAT GW ───┐ │     │  NAT GW ───┐ │     │
 └─────────┘   └──────────┼─┐ └────────────┼─┘     └────────────┼─┘     │
                          │ │              │                    │       │
                          │ │   ┌──────────▼───┐     ┌──────────▼───┐   │
                          │ └──▶│ Private Subnet│     │ Private Subnet│  │
                          │     │   (AZ-a)      │     │   (AZ-b)      │  │
                          │     │ ┌───────────┐ │     │ ┌───────────┐ │  │
                          │     │ │ EKS Nodes │ │     │ │ EKS Nodes │ │  │
                          │     │ │ (managed  │ │     │ │ (managed  │ │  │
                          │     │ │  node grp)│ │     │ │  node grp)│ │  │
                          │     │ └───────────┘ │     │ └───────────┘ │  │
                          │     └───────────────┘     └───────────────┘  │
                          │              EKS Control Plane (managed)      │
                          └─────────────────────────────────────────────┘
```

**Highlights**
- Workloads run in **private subnets**; egress via **NAT Gateways**.
- **ALB** in public subnets routes ingress to services in the cluster.
- **IAM least-privilege** roles for the cluster and node groups (no wildcards).
- Multi-AZ for high availability; everything tagged for cost tracking.

---

## 📁 Structure

```
.
├── modules/
│   ├── vpc/          # VPC, public/private subnets, IGW, NAT, route tables
│   ├── eks/          # EKS cluster, OIDC provider, managed node group
│   └── iam/          # Least-privilege cluster + node IAM roles
├── envs/
│   ├── dev/          # dev environment composition (calls modules)
│   ├── staging/
│   └── prod/
├── versions.tf       # Terraform & provider version pinning
└── README.md
```

Each environment under `envs/` is a thin composition that wires the modules
together with environment-specific variables (CIDR, instance types, node counts).

---

## 🚀 Usage

> Prerequisites: Terraform ≥ 1.5, AWS CLI configured, `kubectl`.

```bash
cd envs/dev

terraform init
terraform plan -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars

# Connect kubectl to the new cluster
aws eks update-kubeconfig --region ap-south-1 --name <cluster_name>
kubectl get nodes
```

To tear down:

```bash
terraform destroy -var-file=dev.tfvars
```

---

## 🔧 Key inputs (per environment `*.tfvars`)

| Variable          | Example         | Description                          |
|-------------------|-----------------|--------------------------------------|
| `region`          | `ap-south-1`    | AWS region (Mumbai)                  |
| `vpc_cidr`        | `10.0.0.0/16`   | VPC CIDR block                       |
| `cluster_name`    | `platform-dev`  | EKS cluster name                     |
| `cluster_version` | `1.29`          | Kubernetes version                   |
| `node_instance_type` | `t3.medium`  | Worker node instance type            |
| `node_desired`    | `2`             | Desired node count                   |
| `node_min` / `node_max` | `1` / `4` | Autoscaling bounds                   |

---

## 🛡️ Notes on security & cost

- IAM roles follow **least-privilege**; no `*:*` policies.
- Worker nodes have **no public IPs**; ingress only via the ALB.
- Remote state should use an **S3 backend + DynamoDB lock** (see `versions.tf`
  comment) — left as a local backend here for easy demo.
- Right-size `node_instance_type` and use the autoscaling bounds to control cost.

---

## 👤 Author

**Brain Eldin** — Cloud & DevOps Engineer
[GitHub](https://github.com/eldinbrain97) · [LinkedIn](https://www.linkedin.com/in/braineldin)

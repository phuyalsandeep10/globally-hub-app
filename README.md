# globally-hub-app — Application Repository

Frontend React application for **DoctorOnCall**, containerized with Nginx and deployed via GitHub Actions → AWS ECR → Argo CD GitOps.

---

## Live Access URLs (Local)

| Service | URL | Username | Password |
| :--- | :--- | :--- | :--- |
| **Frontend** (Docker Compose) | http://localhost:3001 | — | — |
| **Frontend Staging** (Kubernetes) | http://staging.localhost | — | — |
| **Frontend Production** (Kubernetes) | http://prod.localhost | — | — |
| **ArgoCD UI** | http://localhost:30080 | `admin` | `E1fRDk6L1Oqg0wb-` |
| **Grafana** | http://localhost:30300 | `admin` | `changeme123` |
| **Prometheus** | http://localhost:9090 | — | — |
| **AlertManager** | http://localhost:9093 | — | — |

> Add this line to `/etc/hosts` to open staging/prod in browser:
> ```
> 127.0.0.1  staging.localhost prod.localhost grafana.doctor-on-call.com
> ```

---

## Branch & Environment Mapping

| Git Branch | GitHub Environment | Kubernetes Namespace | Image Tag Format |
| :--- | :--- | :--- | :--- |
| `staging` / `develop` | `staging` | `staging` | `staging-<short-sha>` |
| `prod` / `main` | `production` | `production` | `prod-<short-sha>` |

---

## GitHub Environments Setup

Create two GitHub Environments under **Settings → Environments**: `staging` and `production`.

Use the **exact same variable and secret names** in both environments:

### Environment Secrets
| Secret Name | Description |
| :--- | :--- |
| `AWS_ACCESS_KEY_ID` | IAM user access key with ECR push permissions |
| `AWS_SECRET_ACCESS_KEY` | IAM user secret key |
| `GITOPS_PAT` | GitHub PAT (`repo` scope) to push to the GitOps repo |

### Environment Variables
| Variable Name | `staging` Value | `production` Value |
| :--- | :--- | :--- |
| `AWS_REGION` | `us-east-1` | `us-east-1` |
| `ECR_REPOSITORY` | `doctoroncall-frontend` | `doctoroncall-frontend` |
| `GITOPS_REPO` | `phuyalsandeep10/globally-hub-gitops` | `phuyalsandeep10/globally-hub-gitops` |
| `GITOPS_BRANCH` | `main` | `main` |
| `GITOPS_VALUES_FILE` | `environments/staging/app/values.yaml` | `environments/prod/app/values.yaml` |
| `REACT_APP_API_BASE_URL` | `/api/v1` | `/api/v1` |

---

## Local Run

### Option 1 — Node / Yarn (development)
```bash
yarn install
yarn start
```
Open http://localhost:3000

### Option 2 — Docker Compose (production container)
```bash
docker compose up --build
```
Open http://localhost:3001

### Option 3 — Restore Kubernetes port-forwards (after reboot)
```bash
bash port-forward.sh
```

---

## CI/CD Pipeline Flow

```
Git push (staging/develop/prod/main)
        │
        ▼
GitHub Actions (.github/workflows/ci-cd.yml)
  1. resolve-environment  → detect branch, map to staging/production
  2. build-and-push       → build Docker image, push to AWS ECR
  3. update-gitops        → update image tag in globally-hub-gitops repo
        │
        ▼
Argo CD detects GitOps change → auto-syncs to Kubernetes
```

---

## Container Details

- **Port:** `8080` (non-root `nginx` user)
- **Health:** `GET /healthz` → `{"status":"ok","service":"doctoroncall-frontend"}`
- **Logs:** JSON structured logs to `/dev/stdout` and `/var/log/nginx/`

---

## Related Repositories

| Repository | URL |
| :--- | :--- |
| Infrastructure (Terraform + Ansible + Helm) | https://github.com/phuyalsandeep10/globally-hub-infra |
| GitOps (Argo CD + environment values) | https://github.com/phuyalsandeep10/globally-hub-gitops |

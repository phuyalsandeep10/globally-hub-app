# globally-hub-app

> **Application Repository** — React frontend, Dockerized with Nginx, deployed via GitHub Actions → AWS ECR → Argo CD GitOps.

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

> **Note:** Add this line to `/etc/hosts` so staging/prod open directly in your browser:
> ```
> 127.0.0.1  staging.localhost prod.localhost grafana.doctor-on-call.com
> ```

---

## Branch & Environment Mapping

| Git Branch | GitHub Environment | Kubernetes Namespace | Image Tag |
| :--- | :--- | :--- | :--- |
| `staging` / `develop` | `staging` | `staging` | `staging-<short-sha>` |
| `prod` / `main` | `production` | `production` | `prod-<short-sha>` |

---

## GitHub Environments Setup

Go to **Settings → Environments** and create two environments: `staging` and `production`.

Use the **exact same** secret and variable names in both:

### Secrets

| Name | Description |
| :--- | :--- |
| `AWS_ACCESS_KEY_ID` | IAM user access key with ECR push permissions |
| `AWS_SECRET_ACCESS_KEY` | IAM user secret key |
| `GITOPS_PAT` | GitHub PAT (`repo` scope) to push to globally-hub-gitops |

### Variables

| Name | `staging` | `production` |
| :--- | :--- | :--- |
| `AWS_REGION` | `us-east-1` | `us-east-1` |
| `ECR_REPOSITORY` | `doctoroncall-frontend` | `doctoroncall-frontend` |
| `GITOPS_REPO` | `phuyalsandeep10/globally-hub-gitops` | `phuyalsandeep10/globally-hub-gitops` |
| `GITOPS_BRANCH` | `main` | `main` |
| `GITOPS_VALUES_FILE` | `environments/staging/app/values.yaml` | `environments/prod/app/values.yaml` |
| `REACT_APP_API_BASE_URL` | `/api/v1` | `/api/v1` |

---

## Local Run

### Option 1 — Node / Yarn
```bash
yarn install
yarn start
```
Opens at http://localhost:3000

### Option 2 — Docker Compose
```bash
docker compose up --build
```
Opens at http://localhost:3001

### Option 3 — Restore port-forwards after reboot
```bash
bash port-forward.sh
```

---

## CI/CD Pipeline

```
Git push  →  GitHub Actions (.github/workflows/ci-cd.yml)
                │
                ├─ 1. resolve-environment   detect branch → staging / production
                ├─ 2. build-and-push        build Docker image, push to AWS ECR
                └─ 3. update-gitops         update image tag in globally-hub-gitops
                                                    │
                                                    ▼
                                        Argo CD auto-syncs to Kubernetes
```

---

## Container

| Property | Value |
| :--- | :--- |
| Port | `8080` (non-root `nginx` user) |
| Health check | `GET /healthz` → `{"status":"ok","service":"doctoroncall-frontend"}` |
| Logs | JSON structured → `/dev/stdout` + `/var/log/nginx/` |

---

## Related Repositories

| Repository | URL |
| :--- | :--- |
| Infrastructure (Terraform + Ansible + Helm) | https://github.com/phuyalsandeep10/globally-hub-infra |
| GitOps (Argo CD + environment values) | https://github.com/phuyalsandeep10/globally-hub-gitops |

---

## Screenshots

### 1. DoctorOnCall Frontend Application — http://localhost:3001
![DoctorOnCall Frontend](docs/screenshots/01-frontend-localhost-3001.jpg)

### 2. Argo CD Applications Dashboard — http://localhost:30080
![Argo CD Applications](docs/screenshots/02-argocd-localhost-30080.jpg)

### 3. Prometheus Metrics & Targets (`up`) — http://localhost:9090
![Prometheus Metrics](docs/screenshots/03-prometheus-localhost-9090.jpg)

### 4. Alertmanager — http://localhost:9093
![Alertmanager](docs/screenshots/04-alertmanager-localhost-9093.png)

### 5. Grafana Dashboard (Kubernetes / Pods) — http://localhost:30300
![Grafana Dashboard](docs/screenshots/05-grafana-localhost-30300.jpg)


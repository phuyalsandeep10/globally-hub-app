# DoctorOnCall Frontend — Application Repository

Frontend React application for **DoctorOnCall**, containerized with Nginx and deployed via GitHub Actions + AWS ECR + Argo CD GitOps.

> All backend code (`./api`) has been removed as part of the frontend-only DevOps deployment setup.

---

## Branch & Environment Mapping

| Git Branch | GitHub Environment | Kubernetes Namespace | Image Tag Format |
| :--- | :--- | :--- | :--- |
| `staging` / `develop` | `staging` | `staging` | `staging-<short-sha>` |
| `prod` / `main` | `production` | `production` | `prod-<short-sha>` |

---

## GitHub Environments Setup (Identical Variable & Secret Names)

Create two GitHub Environments under **Settings → Environments**:
1. `staging`
2. `production`

Configure the **exact same variable and secret names** in both environments:

### Environment Secrets
| Secret Name | Value |
| :--- | :--- |
| `AWS_ACCESS_KEY_ID` | IAM user access key with ECR push permissions |
| `AWS_SECRET_ACCESS_KEY` | IAM user secret key |
| `GITOPS_PAT` | GitHub Personal Access Token (`repo` scope) to push to the GitOps repo |

### Environment Variables
| Variable Name | `staging` Value | `production` Value |
| :--- | :--- | :--- |
| `AWS_REGION` | `us-east-1` | `us-east-1` |
| `ECR_REPOSITORY` | `doctoroncall-frontend` | `doctoroncall-frontend` |
| `GITOPS_REPO` | `<github-user>/doctoroncall-gitops` | `<github-user>/doctoroncall-gitops` |
| `GITOPS_BRANCH` | `main` | `main` |
| `GITOPS_VALUES_FILE` | `environments/staging/app/values.yaml` | `environments/prod/app/values.yaml` |
| `REACT_APP_API_BASE_URL` | `/api/v1` | `/api/v1` |

---

## Local Run

### 1. Run with Node / Yarn
```bash
yarn install
yarn start
```
Open `http://localhost:3000`.

### 2. Run Production Container via Docker Compose
```bash
docker compose up --build
```
Open:
- App: `http://localhost:3000`
- Health endpoint: `http://localhost:3000/healthz`

---

## Container Endpoints & Logging

- **Port:** `8080` (runs as non-root `nginx` user)
- **Healthcheck:** `GET /healthz` → `{"status":"ok","service":"doctoroncall-frontend"}`
- **Nginx Stub Status:** `GET /nginx_status` (internal cluster/localhost access)
- **Logs:** Structured JSON access logs and warning+ error logs written to both `/dev/stdout` & `/dev/stderr` and `/var/log/nginx/{access,error}.log`.

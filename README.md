# Azure Advanced CI/CD – Node.js Web App (Express) — **Deepak kumar**

A production-grade, *unique* reference project deploying a containerized Node.js (Express) app to **Azure Web App for Containers** across **dev → staging → prod** environments using **GitHub Actions with OIDC (no secrets)**, **Blue-Green/Canary-style slots**, **Bicep IaC**, and **automated quality gates** (tests, lint, CodeQL, Trivy).

> Watermark: The app UI shows **Deepak kumar** in the footer and as an HTTP response header (`X-Watermark: Deepak kumar`).

---

## Highlights (What makes it advanced & uncommon)

- **Multi-env pipeline**: dev (auto), staging (manual approval), prod (manual + health checks).
- **Zero secret CI**: GitHub → Azure via **OpenID Connect** federated credentials.
- **Container-first**: Docker build + push to **Azure Container Registry (ACR)**, deploy to Web App slots.
- **Blue-Green/Canary**: deploy to `staging` slot, run smoke tests, then **swap** to prod.
- **IaC with Bicep**: One-command provisioning of resource group, ACR, App Service plan, Web App, Slots, Managed Identity, and RBAC.
- **Security & Quality**: Jest tests, ESLint, **CodeQL** (code scanning), **Trivy** (image scan), Dependabot.
- **Observability**: Application Insights + Health endpoint + basic OpenTelemetry hooks (extensible).

---

## Repo Structure

```
azure-advanced-cicd-node/
├─ app/
│  ├─ src/
│  │  ├─ index.js
│  │  ├─ routes.js
│  │  ├─ health.js
│  │  └─ telemetry.js
│  ├─ public/
│  │  └─ styles.css
│  ├─ views/
│  │  └─ index.html
│  ├─ tests/
│  │  └─ smoke.test.js
│  ├─ package.json
│  ├─ package-lock.json (generated locally)
│  └─ .eslintrc.json
├─ infra/
│  ├─ main.bicep
│  └─ parameters.dev.json
├─ .github/
│  ├─ workflows/
│  │  ├─ ci-cd.yaml
│  │  └─ codeql.yaml
│  └─ dependabot.yaml
├─ Dockerfile
├─ docker-compose.yaml
├─ .dockerignore
├─ .gitignore
└─ README.md
```

---

## Quick Start (Local)

```bash
# 1) run locally (http://localhost:3000)
npm --prefix app ci
npm --prefix app run dev
# Or with Docker:
docker compose up --build
```

---

## Provision Azure (Bicep)

> Replace the values below, then run:
```bash
az group create -n rg-deepak-cicd -l centralindia
az deployment group create -g rg-deepak-cicd -f infra/main.bicep -p @infra/parameters.dev.json
```

Outputs include `acrName`, `webAppName`, and `appInsightsName`.

---

## Configure GitHub OIDC → Azure (No Secrets)

1. In Azure Portal, create an **App Registration** (name: `github-oidc-deploy`).
2. Add a **Federated Credential** for your repo (`<owner>/<repo>`) with subject `repo:<owner>/<repo>:environment:dev` (repeat for `staging`, `prod`).
3. Grant the App Registration **Contributor** on the resource group and **ACRPull/ACRPush** roles on ACR.
4. Note down:
   - `AZURE_CLIENT_ID` = App registration (application) ID
   - `AZURE_TENANT_ID`
   - `AZURE_SUBSCRIPTION_ID`

Create GitHub **Environments**: `dev`, `staging` (with required reviewers), `prod` (with protection rules). Add the three vars above as **encrypted environment variables** in each environment.

---

## CI/CD

- **ci-cd.yaml** builds & tests, scans code & container, pushes to ACR, deploys to a **slot** (`staging`), runs smoke tests, then **swaps** to production with approvals.
- **codeql.yaml** adds static code analysis.
- **dependabot.yaml** keeps dependencies fresh.

Manual approvals happen on **staging** and **prod** environments via GitHub Environments.

---

## App Watermark

- Footer shows **Deepak kumar**.
- Response header `X-Watermark: Deepak kumar` on every request.

---

## Variables To Change

- In `infra/parameters.dev.json`: `baseName`, `location`.
- In `.github/workflows/ci-cd.yaml`: `azureContainerRegistry`, `azureWebApp`, `slotName`, and ACR login server (auto-injected from Bicep outputs; see notes inline).

---

## Notes

- For canary traffic via slots: adjust `az webapp traffic-routing set` or use `azure/cli` action step.
- Trivy step needs Docker-in-Docker; GitHub-hosted Ubuntu runner is enabled accordingly.
- This template intentionally avoids secrets by design using OIDC.

---

## License

MIT

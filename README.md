# Wisecow on Kubernetes – AccuKnox DevOps Trainee Assessment

This repository contains the Wisecow shell application, its Docker image definition, Kubernetes manifests, a GitHub Actions CI/CD workflow, and two Problem Statement 2 automation objectives.

## Architecture

Developer push to `main` -> GitHub Actions build job -> Docker image published to GHCR with `latest` and full commit-SHA tags -> self-hosted Windows runner -> Kubernetes manifests applied -> deployment image updated to the immutable SHA tag -> rollout verification.

The build job runs on GitHub-hosted Ubuntu. The deployment job runs on a self-hosted Windows runner with access to Docker Desktop Kubernetes.

## Technology stack

Docker, Kubernetes, GitHub Actions, GitHub Container Registry, Bash, Python, Linux, NGINX Ingress, Git.

## Project Screenshots

### 1. GitHub Actions – CI/CD Pipeline
![GitHub Actions CI/CD success](docs/screenshots/github-actions-success.png)

Successful GitHub Actions run showing the build-and-publish and Deploy to Kubernetes jobs.

### 2. Kubernetes – Application Deployment
![Wisecow Kubernetes deployment](docs/screenshots/kubernetes-deployment.png)

Kubernetes deployment showing ready Wisecow pods and the Service exposing port 4499.

### 3. GitHub Repository – Project Structure
![Wisecow GitHub repository](docs/screenshots/github-repository.png)

GitHub repository showing the project files and latest commit on the main branch.

## Repository structure

```text
.
├── Dockerfile
├── wisecow.sh
├── .dockerignore
├── .gitignore
├── README.md
├── k8s/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── ingress.yaml
│   └── README.md
├── .github/workflows/build-push.yml
├── scripts/
│   ├── system-health.sh
│   ├── application-health-check.sh
│   └── application_health.py
├── tests/test_application_health.py
└── docs/problem-2.md
```

## Docker

Build and run:

```bash
docker build -t wisecow:local .
docker run --rm -p 4499:4499 wisecow:local
```

The application listens on port 4499. The container runs as a non-root user.

## Kubernetes

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl -n wisecow get pods,svc
```

The Deployment uses two replicas, TCP readiness and liveness probes, resource requests and limits, and a non-root security context. The Service exposes port 4499.

## Ingress and HTTPS

The Ingress resource is included, but an NGINX Ingress Controller must be installed separately. TLS terminates at the Ingress; the application itself serves HTTP on port 4499. The repository contains only a placeholder hostname and TLS Secret name. Create the TLS Secret from your own certificate and key. Self-signed certificates are suitable for local testing only and are not publicly trusted.

## CI/CD

The workflow builds and publishes the image, then deploys through the self-hosted runner on pushes to `main`. Deployment uses the full commit SHA tag, not `latest`. Verified run:

https://github.com/Hhari1234/accuknox-wisecow-devops/actions/runs/47683152638

## Problem Statement 2

The assessment objective uses two Bash objectives. The Python health checker is an additional implementation.

- `scripts/system-health.sh`: CPU, memory, disk and process monitoring with configurable thresholds.
- `scripts/application-health-check.sh`: curl-based HTTP/HTTPS health checks.
- `scripts/application_health.py`: Python standard-library health checker.

## Testing

Run Python tests:

```bash
python -m unittest discover -s tests -v
```

## Troubleshooting

- If `fortune` returns no data, ensure `fortunes-min` is installed.
- If Kubernetes pods fail to pull the image, verify GHCR visibility and cluster network access.
- If Ingress routing fails, verify the controller, DNS and TLS Secret.

## Cleanup

```bash
kubectl delete namespace wisecow
docker rmi wisecow:local
```

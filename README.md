# Wisecow on Kubernetes — AccuKnox DevOps Trainee Assessment

This repository contains the Wisecow shell application, its container image definition, Kubernetes deployment resources, a GitHub Actions build/push workflow, and two Linux automation scripts for Problem Statement 2.

## Application

Wisecow is a small shell-based HTTP server. It uses `fortune`, `cowsay`, and Netcat and listens on TCP port `4499`.

## Repository layout

```text
.
├── wisecow.sh
├── Dockerfile
├── .dockerignore
├── k8s/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── ingress.yaml
│   └── README.md
├── .github/
│   └── workflows/
│       └── build-push.yml
├── scripts/
│   ├── system-health.sh
│   └── application-health-check.sh
└── docs/
    └── problem-2.md
```

## 1. Build and run locally

Requirements: Docker.

```bash
docker build -t wisecow:local .
docker run --rm -p 4499:4499 wisecow:local
```

Open `http://localhost:4499`.

Quick HTTP check:

```bash
curl --max-time 5 http://localhost:4499/
```

## 2. Kubernetes deployment

Requirements: a working Kubernetes cluster, kubectl, and an Ingress controller (for example ingress-nginx).

Update the image in `k8s/deployment.yaml` to the image published by your GitHub Actions workflow, or apply the workflow's image tag using `kubectl set image`.

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

For external TLS access:

1. Point a DNS name (for example `wisecow.example.com`) to your ingress controller's external address.
2. Install an Ingress controller in the cluster.
3. Create a TLS Secret named `wisecow-tls` in namespace `wisecow` using a certificate and private key for that DNS name:

```bash
kubectl -n wisecow create secret tls wisecow-tls \
  --cert=fullchain.pem \
  --key=privkey.pem
```

4. Replace `wisecow.example.com` in `k8s/ingress.yaml` with your real DNS name and apply it:

```bash
kubectl apply -f k8s/ingress.yaml
kubectl -n wisecow get pods,svc,ingress
```

The Ingress terminates TLS and forwards traffic to the application Service over the cluster network. The original Wisecow process itself continues to speak HTTP on port 4499. Do not commit certificate or private-key files.

For a local-only test, use port-forwarding:

```bash
kubectl -n wisecow port-forward svc/wisecow 4499:4499
```

Then browse to `http://localhost:4499`.

## 3. GitHub Actions: build and push

The workflow at `.github/workflows/build-push.yml` builds on pushes to `main` and publishes the image to GitHub Container Registry (GHCR).

Configure these repository settings before expecting a successful publish:

- Actions permission to publish packages (repository Settings → Actions → General → Workflow permissions; allow read and write permissions).
- The workflow uses the built-in `GITHUB_TOKEN`; no manually created registry password is needed for GHCR.
- After the first successful run, check that the package is visible to the account and that the cluster can pull it. For a private GHCR package, create an imagePullSecret in the cluster. For a public package, an imagePullSecret is normally not required.

The workflow publishes both a commit-SHA tag and `latest`.

## 4. Optional continuous deployment

The assessment describes Kubernetes continuous deployment as a challenge goal. Image build-and-push is automated in this repository. Actual cluster deployment requires a reachable cluster and deployment credentials.

Do not put a kubeconfig, client certificate, or cluster token in the repository. A later CD job can securely consume a kubeconfig stored as a GitHub Actions secret (for example, `KUBE_CONFIG`) and run `kubectl set image` / `kubectl rollout status`. The exact setup depends on where your Kubernetes cluster runs. See `k8s/README.md`.

## 5. Problem Statement 2

Two Bash objectives are implemented:

- `scripts/system-health.sh`: CPU, memory, disk, and process checks with configurable thresholds.
- `scripts/application-health-check.sh`: HTTP status and optional expected-content check.

Usage details and examples: `docs/problem-2.md`.

## 6. Evidence to capture for submission

Capture your own results after running the commands:

1. Successful Docker build and running container / Wisecow response.
2. `kubectl get pods,svc,ingress -n wisecow` showing ready resources.
3. Browser showing the app served over HTTPS with a valid certificate.
4. Successful GitHub Actions run and the published GHCR image.
5. Output from both Problem 2 scripts.

Do not claim TLS, cluster deployment, or pipeline success until you have actually run and verified those steps in your environment.

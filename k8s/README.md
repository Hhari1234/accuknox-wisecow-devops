# Kubernetes notes

## Resources

- `namespace.yaml`: isolates the app in namespace `wisecow`.
- `deployment.yaml`: runs two Wisecow replicas and defines TCP readiness/liveness probes.
- `service.yaml`: exposes port 4499 inside the cluster.
- `ingress.yaml`: routes HTTPS traffic to the Service and redirects HTTP to HTTPS (NGINX Ingress annotation).

## Prerequisites for TLS

- Kubernetes cluster.
- NGINX Ingress Controller installed and accepting the `nginx` IngressClass.
- DNS A/AAAA record for the hostname pointing at the Ingress controller.
- A valid TLS certificate and private key for that hostname.

Create the TLS secret in the same namespace as the Ingress:

```bash
kubectl create namespace wisecow --dry-run=client -o yaml | kubectl apply -f -
kubectl -n wisecow create secret tls wisecow-tls \
  --cert=fullchain.pem --key=privkey.pem
kubectl apply -f k8s/ingress.yaml
```

Replace `wisecow.example.com` in ingress.yaml before applying.

The TLS endpoint is the Ingress. TLS terminates there; the upstream connection from Ingress to the Wisecow Service is HTTP. For end-to-end TLS inside the cluster, the application would also need an HTTPS listener and corresponding certificate configuration, which the supplied shell application does not implement.

## Verify

```bash
kubectl get pods,svc,ingress -n wisecow
kubectl describe ingress wisecow -n wisecow
kubectl logs deployment/wisecow -n wisecow
```

Use `curl -Iv https://wisecow.example.com` and a browser to verify the certificate after DNS and ingress are configured.

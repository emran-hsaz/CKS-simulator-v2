#!/bin/bash
echo "Setting up Q3 — Cilium Ingress TLS..."
kubectl create namespace cilium-tls --dry-run=client -o yaml | kubectl apply -f -

# Generate TLS cert
mkdir -p /root/cks/cilium-tls
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /root/cks/cilium-tls/tls.key \
  -out    /root/cks/cilium-tls/tls.crt \
  -subj "/CN=app.example.com/O=example" 2>/dev/null

# Create TLS secret
kubectl create secret tls cilium-tls-secret \
  --cert=/root/cks/cilium-tls/tls.crt \
  --key=/root/cks/cilium-tls/tls.key \
  -n cilium-tls --dry-run=client -o yaml | kubectl apply -f -

# Deploy app
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tls-app
  namespace: cilium-tls
spec:
  replicas: 1
  selector:
    matchLabels:
      app: tls-app
  template:
    metadata:
      labels:
        app: tls-app
    spec:
      containers:
        - name: web
          image: nginx:alpine
          ports:
            - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: tls-app-svc
  namespace: cilium-tls
spec:
  selector:
    app: tls-app
  ports:
    - port: 80
      targetPort: 80
YAML

kubectl rollout status deploy/tls-app -n cilium-tls --timeout=60s 2>/dev/null
echo ""
echo "Done."
echo "TLS secret 'cilium-tls-secret' exists in namespace cilium-tls."
echo "Deployment 'tls-app' and Service 'tls-app-svc' are running."
echo ""
echo "Task: Create a Cilium Ingress with TLS termination that redirects HTTP → HTTPS (301)."

# Answer — Cilium Ingress TLS with HTTP→HTTPS Redirect

## Step 1 — Find the correct Cilium annotation

The exam gives you a URL to find the annotation list. The Cilium Ingress annotations are documented at:
```
https://docs.cilium.io/en/stable/network/servicemesh/ingress/
```

The force-HTTPS annotation for Cilium is:
```
ingress.cilium.io/force-https: "enabled"
```

## Step 2 — Create the Ingress

```bash
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: cilium-tls-ingress
  namespace: cilium-tls
  annotations:
    ingress.cilium.io/force-https: "enabled"
spec:
  ingressClassName: cilium
  tls:
    - hosts:
        - app.example.com
      secretName: cilium-tls-secret
  rules:
    - host: app.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: tls-app-svc
                port:
                  number: 80
YAML
```

## Step 3 — Verify HTTP redirects to HTTPS (301)

```bash
kubectl get ingress cilium-tls-ingress -n cilium-tls

# Get the Ingress IP
INGRESS_IP=$(kubectl get ingress cilium-tls-ingress -n cilium-tls \
  -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

# Test HTTP → HTTPS redirect
curl -v -H "Host: app.example.com" http://$INGRESS_IP/
# Look for: < HTTP/1.1 301 Moved Permanently
# And:      < Location: https://app.example.com/
```

## Key Differences: Cilium vs nginx Ingress

```yaml
# nginx Ingress:
annotations:
  nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  ingressClassName: nginx

# Cilium Ingress:
annotations:
  ingress.cilium.io/force-https: "enabled"
spec:
  ingressClassName: cilium
```

## Key Concepts

- `ingressClassName: cilium` = routes the Ingress to the Cilium controller
- The annotation list for Cilium is different from nginx — always check the docs
- `curl -v` shows the full HTTP response headers including the `301` status and `Location` header
- TLS termination happens at the Cilium Ingress — backend only receives plain HTTP

## 📚 Documentation

- https://docs.cilium.io/en/stable/network/servicemesh/ingress/
- https://kubernetes.io/docs/concepts/services-networking/ingress/#tls
- https://docs.cilium.io/en/stable/network/servicemesh/tls-termination/

# Cilium Ingress TLS with HTTP→HTTPS Redirect

## Context

Namespace: `cilium-tls`

The following resources exist:
- Deployment `tls-app`
- Service `tls-app-svc` on port `80`
- TLS Secret `cilium-tls-secret`

Cilium is the CNI plugin and also acts as the Ingress controller.

## Task

Create an Ingress named `cilium-tls-ingress` in namespace `cilium-tls` that:

- Uses `ingressClassName: cilium`
- Routes host `app.example.com`
- Path `/` with `pathType: Prefix`
- Backend: `tls-app-svc` on port `80`
- TLS termination using secret `cilium-tls-secret`
- Enforces HTTP → HTTPS redirect with annotation:
  ```
  ingress.cilium.io/force-https: "enabled"
  ```

## Verify

```bash
kubectl get ingress cilium-tls-ingress -n cilium-tls

# HTTP must redirect to HTTPS (301)
curl -v http://app.example.com/
# Expected: < HTTP/1.1 301 Moved Permanently

# Or test via the Ingress IP directly
INGRESS_IP=$(kubectl get ingress cilium-tls-ingress -n cilium-tls \
  -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
curl -v -H "Host: app.example.com" http://$INGRESS_IP/
```

## Note on Cilium Ingress vs nginx Ingress

| Feature | nginx Ingress | Cilium Ingress |
|---|---|---|
| `ingressClassName` | `nginx` | `cilium` |
| ssl-redirect annotation | `nginx.ingress.kubernetes.io/ssl-redirect: "true"` | `ingress.cilium.io/force-https: "enabled"` |

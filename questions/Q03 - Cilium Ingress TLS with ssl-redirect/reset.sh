#!/bin/bash
kubectl delete ingress cilium-tls-ingress -n cilium-tls --ignore-not-found
kubectl delete namespace cilium-tls --ignore-not-found
rm -rf /root/cks/cilium-tls
echo "Q3 reset done."

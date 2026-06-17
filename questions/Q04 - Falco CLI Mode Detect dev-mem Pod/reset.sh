#!/bin/bash
kubectl delete namespace sensors --ignore-not-found
rm -f /tmp/dev-mem-rule.yaml
echo "Q4 reset done."

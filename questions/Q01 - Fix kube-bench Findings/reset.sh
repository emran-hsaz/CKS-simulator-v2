#!/bin/bash
[ -f /var/lib/kubelet/config.yaml.bak.q1 ] && cp /var/lib/kubelet/config.yaml.bak.q1 /var/lib/kubelet/config.yaml
[ -f /etc/kubernetes/manifests/etcd.yaml.bak.q1 ] && cp /etc/kubernetes/manifests/etcd.yaml.bak.q1 /etc/kubernetes/manifests/etcd.yaml
[ -f /etc/kubernetes/manifests/kube-scheduler.yaml.bak.q1 ] && cp /etc/kubernetes/manifests/kube-scheduler.yaml.bak.q1 /etc/kubernetes/manifests/kube-scheduler.yaml
systemctl restart kubelet 2>/dev/null || true
echo "Q1 reset done."

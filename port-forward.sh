#!/usr/bin/env bash
# Starts port-forwards for services not already exposed via NodePort/Ingress.
# Run once after cluster is up. Safe to re-run (kills stale forwards first).

set -euo pipefail

pkill -f "kubectl port-forward" 2>/dev/null || true
sleep 1

kubectl port-forward svc/prometheus    -n monitoring 9090:9090 &>/tmp/pf-prometheus.log &
kubectl port-forward svc/alertmanager  -n monitoring 9093:9093 &>/tmp/pf-alertmanager.log &

sleep 2
echo ""
echo "============================================================"
echo "  DoctorOnCall — Local Access URLs"
echo "============================================================"
echo ""
echo "  Frontend (Docker Compose)   http://localhost:3001"
echo "  Frontend staging (k8s)      http://localhost:80  (Host: staging.localhost)"
echo "  Frontend prod    (k8s)      http://localhost:80  (Host: prod.localhost)"
echo ""
echo "  ArgoCD UI                   http://localhost:30080"
echo "    user: admin"
echo "    pass: $(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)"
echo ""
echo "  Grafana                     http://localhost:30300"
echo "    user: admin"
echo "    pass: changeme123"
echo ""
echo "  Prometheus                  http://localhost:9090"
echo "  AlertManager                http://localhost:9093"
echo ""
echo "  NOTE: For staging/prod ingress hostnames to resolve in browser,"
echo "  add this line to /etc/hosts (requires sudo):"
echo "    127.0.0.1  staging.localhost prod.localhost grafana.doctor-on-call.com"
echo "============================================================"

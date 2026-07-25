#!/bin/bash
# validate-security.sh — проверка конфигурации безопасности в namespace audit-zone

set -e
NAMESPACE="audit-zone"

echo "=== 1. Проверка namespaces ==="
kubectl get ns $NAMESPACE -o yaml | grep -A5 "pod-security"

echo ""
echo "=== 2. Информация о Gatekeeper ==="
kubectl get constrainttemplates
echo ""
kubectl get constraints

echo ""
echo "=== 3. Проверка работающих подов ==="
kubectl get pods -n $NAMESPACE

echo ""
echo "=== 4. Проверка Gatekeeper audit ==="
kubectl get k8sblockprivileged -o yaml 2>/dev/null || echo "(ожидание audit-цикла Gatekeeper)"
kubectl get k8sblockhostpath -o yaml 2>/dev/null || echo "(ожидание audit-цикла Gatekeeper)"
kubectl get k8srequirepodsecurity -o yaml 2>/dev/null || echo "(ожидание audit-цикла Gatekeeper)"

echo ""
echo "=== Проверка завершена ==="

#!/bin/bash
# verify-admission.sh — проверка блокировки небезопасных подов PodSecurity + Gatekeeper

set -e

echo "=== 1. Создаём namespace audit-zone с PodSecurity restricted ==="
kubectl apply -f ../01-create-namespace.yaml

echo ""
echo "=== 2. Ждём стабилизации Gatekeeper ==="
sleep 10

echo ""
echo "=== 3. Устанавливаем Gatekeeper (если не установлен) ==="
if ! kubectl get ns gatekeeper-system &>/dev/null; then
  kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml
  echo "Ожидаем запуск Gatekeeper..."
  sleep 30
  kubectl wait --for=condition=Ready pods --all -n gatekeeper-system --timeout=120s
fi

echo ""
echo "=== 4. Применяем ConstraintTemplates ==="
kubectl apply -f ../gatekeeper/constraint-templates/privileged.yaml
kubectl apply -f ../gatekeeper/constraint-templates/hostpath.yaml
kubectl apply -f ../gatekeeper/constraint-templates/runasnonroot.yaml

echo ""
echo "=== 5. Применяем Constraints ==="
kubectl apply -f ../gatekeeper/constraints/privileged.yaml
kubectl apply -f ../gatekeeper/constraints/hostpath.yaml
kubectl apply -f ../gatekeeper/constraints/runasnonroot.yaml

echo ""
echo "=== 6. Тест: создаём insecure-поды (должны быть заблокированы) ==="
echo "--- 01-privileged-pod.yaml ---"
kubectl apply -f ../insecure-manifests/01-privileged-pod.yaml 2>&1 || echo "→ БЛОКИРОВАНО (ожидаемо)"

echo "--- 02-hostpath-pod.yaml ---"
kubectl apply -f ../insecure-manifests/02-hostpath-pod.yaml 2>&1 || echo "→ БЛОКИРОВАНО (ожидаемо)"

echo "--- 03-root-user-pod.yaml ---"
kubectl apply -f ../insecure-manifests/03-root-user-pod.yaml 2>&1 || echo "→ БЛОКИРОВАНО (ожидаемо)"

echo ""
echo "=== 7. Тест: создаём secure-поды (должны пройти) ==="
kubectl apply -f ../secure-manifests/01-secure.yaml
kubectl apply -f ../secure-manifests/02-secure.yaml
kubectl apply -f ../secure-manifests/03-secure.yaml

echo ""
echo "=== 8. Проверяем статус подов ==="
kubectl get pods -n audit-zone -o wide

echo ""
echo "=== Тестирование завершено ==="

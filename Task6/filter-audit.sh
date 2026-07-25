#!/bin/bash
# Скрипт фильтрации audit.log для поиска подозрительных событий
# Использование: ./filter-audit.sh audit.log

AUDIT_LOG="${1:-audit.log}"

if [ ! -f "$AUDIT_LOG" ]; then
    echo "Файл $AUDIT_LOG не найден"
    exit 1
fi

echo "=== Подозрительные события из Kubernetes Audit Log ==="
echo

echo "1. Доступ к секретам (secrets get/list):"
jq 'select(.objectRef.resource=="secrets" and (.verb=="get" or .verb=="list")) |
  {time: .stageTimestamp, verb, user: .user.username, namespace: .objectRef.namespace, uri: .requestURI}' "$AUDIT_LOG"
echo

echo "2. Привилегированные поды (privileged: true):"
jq 'select(.objectRef.resource=="pods" and .verb=="create" and (.requestObject.spec.containers[]?.securityContext?.privileged==true)) |
  {time: .stageTimestamp, verb, user: .user.username, pod: .objectRef.name, namespace: .objectRef.namespace}' "$AUDIT_LOG"
echo

echo "3. kubectl exec в чужие поды:"
jq 'select(.objectRef.subresource=="exec") |
  {time: .stageTimestamp, verb, user: .user.username, pod: .objectRef.name, namespace: .objectRef.namespace}' "$AUDIT_LOG"
echo

echo "4. Создание/удаление RoleBinding:"
jq 'select(.objectRef.resource=="rolebindings" and (.verb=="create" or .verb=="delete")) |
  {time: .stageTimestamp, verb, user: .user.username, name: .objectRef.name, namespace: .objectRef.namespace, code: .responseStatus.code}' "$AUDIT_LOG"
echo

echo "5. Упоминания audit-policy:"
jq 'select(.requestURI | contains("audit-policy")) |
  {time: .stageTimestamp, verb, user: .user.username, uri: .requestURI}' "$AUDIT_LOG"
echo

echo "=== Анализ завершён ==="

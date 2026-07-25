# Задание 7 — Аудит и обеспечение соответствия политике безопасности контейнеров

## Что сделано

### 1. PodSecurity Admission
- Создан namespace `audit-zone` с уровнем `restricted`
- Небезопасные поды блокируются PodSecurity admission controller

### 2. Небезопасные манифесты (`insecure-manifests/`)
- `01-privileged-pod.yaml` — privileged: true
- `02-hostpath-pod.yaml` — монтирование hostPath
- `03-root-user-pod.yaml` — runAsUser: 0 (root)

### 3. Безопасные манифесты (`secure-manifests/`)
- Установлены: `runAsNonRoot: true`, `runAsUser: 1001`, `readOnlyRootFilesystem: true`, `allowPrivilegeEscalation: false`
- HostPath заменён на EmptyDir
- Drop all capabilities

### 4. OPA Gatekeeper (`gatekeeper/`)
- **ConstraintTemplates:**
  - `k8sblockprivileged` — запрет privileged: true
  - `k8sblockhostpath` — запрет hostPath
  - `k8srequirepodsecurity` — требует runAsNonRoot и readOnlyRootFilesystem
- **Constraints:**
  - `block-privileged` — для всех Pod
  - `block-hostpath` — для всех Pod
  - `require-pod-security` — для всех Pod

### 5. Скрипты (`verify/`)
- `verify-admission.sh` — полная проверка: создаёт namespace, устанавливает Gatekeeper, применяет политики, тестирует блокировку и пропуск подов
- `validate-security.sh` — проверка текущего состояния

## Порядок установки

```bash
# 1. Установить OPA Gatekeeper
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml

# 2. Создать namespace с PodSecurity
kubectl apply -f 01-create-namespace.yaml

# 3. Применить ConstraintTemplates
kubectl apply -f gatekeeper/constraint-templates/privileged.yaml
kubectl apply -f gatekeeper/constraint-templates/hostpath.yaml
kubectl apply -f gatekeeper/constraint-templates/runasnonroot.yaml

# 4. Применить Constraints
kubectl apply -f gatekeeper/constraints/privileged.yaml
kubectl apply -f gatekeeper/constraints/hostpath.yaml
kubectl apply -f gatekeeper/constraints/runasnonroot.yaml

# 5. Проверить блокировку
kubectl apply -f insecure-manifests/01-privileged-pod.yaml  # → blocked
kubectl apply -f insecure-manifests/02-hostpath-pod.yaml    # → blocked
kubectl apply -f insecure-manifests/03-root-user-pod.yaml   # → blocked

# 6. Проверить пропуск безопасных
kubectl apply -f secure-manifests/01-secure.yaml            # → passed
kubectl apply -f secure-manifests/02-secure.yaml            # → passed
kubectl apply -f secure-manifests/03-secure.yaml            # → passed
```

## Структура файлов

```
Task7/
├── 01-create-namespace.yaml          — namespace с PodSecurity restricted
├── insecure-manifests/
│   ├── 01-privileged-pod.yaml
│   ├── 02-hostpath-pod.yaml
│   └── 03-root-user-pod.yaml
├── secure-manifests/
│   ├── 01-secure.yaml
│   ├── 02-secure.yaml
│   └── 03-secure.yaml
├── gatekeeper/
│   ├── constraint-templates/
│   │   ├── privileged.yaml
│   │   ├── hostpath.yaml
│   │   └── runasnonroot.yaml
│   └── constraints/
│       ├── privileged.yaml
│       ├── hostpath.yaml
│       └── runasnonroot.yaml
├── verify/
│   ├── verify-admission.sh
│   └── validate-security.sh
├── audit-policy.yaml
└── README_FOR_REVIEWER.md
```

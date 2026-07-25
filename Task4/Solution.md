| Роль | Права роли | Группы пользователей |
| --- | --- | --- |
| cluster-admin | Полный доступ ко всем ресурсам кластера, включая управление секретами. Все разрешённые действия (create, delete, get, list, patch, update, watch, exec). | DevOps-инженер |
| sre-cluster-editor | Полный CRUD (create, delete, get, list, patch, update, watch) на pods, deployments, services. Разрешён exec в поды. ConfigMaps — только чтение (get, list, watch). Secrets — без доступа. | Инженеры по эксплуатации |
| dev-viewer | Только чтение (get, list, watch) pods, deployments, services, pods/log. Доступ ограничен namespace'ами конкретных команд разработки (Role + RoleBinding, не ClusterRole). | Разработчики |
| security-viewer | Только чтение (get, list, watch) всех ресурсов кластера, включая Secrets, Events, Nodes, Namespaces. Запрещены create, update, patch, delete, exec. ClusterRole на весь кластер. | Специалист по ИБ |

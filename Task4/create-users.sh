declare -a users=("devops-user" "sre-user" "dev-user" "security-user")
declare -a groups=("devops" "sre" "dev" "security")

for index in "${!users[@]}"
do
    user="${users[$index]}"
    group="${groups[$index]}"

    # Создаём закрытый ключ
    openssl genrsa -out "$user.key" 2048

    openssl req -new -key "$user.key" \
    -out "$user.csr" \
    -subj "/CN=$user/O=$group"

    # Кодируем CSR в base64 и создаём объект CertificateSigningRequest
    cat <<EOF | kubectl apply -f -
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $user
spec:
  request: $(cat $user.csr | base64 | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages:
  - client auth
EOF
    kubectl certificate approve $user

    kubectl get csr $user -o jsonpath='{.status.certificate}' | base64 -D > $user.crt

    kubectl config set-credentials $user \
      --client-certificate=$user.crt \
      --client-key=$user.key

    kubectl config set-context $user-context \
      --cluster=minikube \
      --user=$user
done

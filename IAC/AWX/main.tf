provider "kubernetes" {
  host     = var.k8s_host
  token    = var.k8s_token
  insecure = true
}

resource "kubernetes_namespace" "awx" {
  metadata { name = var.awx_namespace }
}

resource "null_resource" "install_awx_operator" {
  provisioner "local-exec" {
    command = <<EOT
kubectl apply -k https://github.com/ansible/awx-operator/config/default -n ${var.awx_namespace}
echo "Waiting for AWX CRD to register..."
for i in $(seq 1 10); do
  kubectl get crd awxes.awx.ansible.com && break || sleep 10
done
EOT
  }

  depends_on = [kubernetes_namespace.awx]
}

output "operator_status" {
  value       = "AWX Operator installed in namespace '${var.awx_namespace}'. Now apply the AWX CR YAML manually."
  description = "Run the kubectl apply shown in the next step."
}


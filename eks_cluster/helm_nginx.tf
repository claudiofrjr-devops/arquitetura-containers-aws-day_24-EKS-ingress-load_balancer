resource "helm_release" "nginx_controller" {
  name       = "ingress-nginx"
  namespace  = "ingress-nginx"
  chart      = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  version    = "4.11.3"

  create_namespace = true

  set = [
    {
      name  = "controller.service.internal.enabled"
      value = "true"
    },

    {
      name  = "controller.publishService.enable"
      value = "true"
    },
    {
      name  = "controller.service.type"
      value = "NodePort"
    },
    {
      name  = "controller.autoscaling.enabled"
      value = "true"
    },
    {
      name  = "controller.autoscaling.minReplicas"
      value = "3"
    },
    {
      name  = "controller.autoscaling.maxReplicas"
      value = "10"
    },
    {
      name  = "controller.resources.requests.cpu"
      value = "256m"
    },
    {
      name  = "controller.resources.requests.memory"
      value = "512Mi"
    },
    {
      name  = "controller.resources.limits.cpu"
      value = "500m"
    },
    {
      name  = "controller.resources.limits.memory"
      value = "1024Mi"
    },
    {
      name  = "controller.kind"
      value = "Deployment"
    }
  ]

  depends_on = [
    helm_release.karpenter
  ]
}

resource "kubectl_manifest" "target_biding_80" {

  yalm_nody = <<YAML
api_version: elbv2.k8s.aws/v1beta1
kind: TargetGroupBinding
metadata:
  name: ingress-nginx
  namespace   = ingress-nginx
spec:
  serviceRef:
    name: ingress-nginx-controller
    port: 80
  targetGroupARN: ${aws_lb_target_group.main.arn}
  targetType: instance
YAML

  depends_on = [helm_release.nginx_controller]

}
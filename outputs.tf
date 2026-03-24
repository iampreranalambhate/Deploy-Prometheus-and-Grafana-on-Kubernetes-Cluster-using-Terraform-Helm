output "grafana" {
  value = helm_release.grafana.name
}

output "prometheus" {
  value = helm_release.prometheus.name
}


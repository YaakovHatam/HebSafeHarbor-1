output "demo_service_url" {
  description = "The public URL of the 'demo' service."
  value       = google_cloud_run_v2_service.demo.uri
}

output "server_service_url" {
  description = "The internal URL of the 'server' service. (Only callable by 'demo' service)"
  value       = google_cloud_run_v2_service.server.uri
}

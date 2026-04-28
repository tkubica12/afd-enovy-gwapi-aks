variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "envoy_origin_ip" {
  description = "Public IP address of the Envoy Gateway load balancer used by Azure Front Door as the private origin."
  type        = string
}

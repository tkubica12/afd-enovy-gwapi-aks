resource "azurerm_cdn_frontdoor_profile" "main" {
  name                = "afd-envoy-gwapi"
  resource_group_name = azurerm_resource_group.main.name
  sku_name            = "Standard_AzureFrontDoor"
}

resource "azurerm_cdn_frontdoor_endpoint" "main" {
  name                     = "envoy-gwapi-ep"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
}

resource "azurerm_cdn_frontdoor_origin_group" "envoy" {
  name                     = "envoy-origin-group"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id

  load_balancing {
    sample_size                 = 4
    successful_samples_required = 3
  }

  health_probe {
    path                = "/"
    protocol            = "Https"
    interval_in_seconds = 30
  }
}

resource "azurerm_cdn_frontdoor_origin" "svc1" {
  name                           = "envoy-origin-svc1"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.envoy.id
  enabled                        = true
  certificate_name_check_enabled = true

  host_name  = trimsuffix(azurerm_dns_a_record.envoy_origin.fqdn, ".")
  http_port  = 80
  https_port = 443
}

resource "azurerm_cdn_frontdoor_origin" "svc2" {
  name                           = "envoy-origin-svc2"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.envoy.id
  enabled                        = true
  certificate_name_check_enabled = true

  host_name  = trimsuffix(azurerm_dns_a_record.envoy_origin.fqdn, ".")
  http_port  = 80
  https_port = 443
}

# Custom domain for svc1
resource "azurerm_cdn_frontdoor_custom_domain" "svc1" {
  name                     = "svc1-domain"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  dns_zone_id              = data.azurerm_dns_zone.tomasdemo.id
  host_name                = "svc1.tomasdemo.org"

  tls {
    certificate_type    = "ManagedCertificate"
    minimum_tls_version = "TLS12"
  }
}

# Custom domain for svc2
resource "azurerm_cdn_frontdoor_custom_domain" "svc2" {
  name                     = "svc2-domain"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  dns_zone_id              = data.azurerm_dns_zone.tomasdemo.id
  host_name                = "svc2.tomasdemo.org"

  tls {
    certificate_type    = "ManagedCertificate"
    minimum_tls_version = "TLS12"
  }
}

# Route for svc1
resource "azurerm_cdn_frontdoor_route" "svc1" {
  name                          = "svc1-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.main.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.envoy.id
  cdn_frontdoor_origin_ids      = [azurerm_cdn_frontdoor_origin.svc1.id]

  cdn_frontdoor_custom_domain_ids = [azurerm_cdn_frontdoor_custom_domain.svc1.id]

  supported_protocols    = ["Http", "Https"]
  patterns_to_match      = ["/*"]
  forwarding_protocol    = "HttpsOnly"
  https_redirect_enabled = false
  link_to_default_domain = false
}

# Route for svc2
resource "azurerm_cdn_frontdoor_route" "svc2" {
  name                          = "svc2-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.main.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.envoy.id
  cdn_frontdoor_origin_ids      = [azurerm_cdn_frontdoor_origin.svc2.id]

  cdn_frontdoor_custom_domain_ids = [azurerm_cdn_frontdoor_custom_domain.svc2.id]

  supported_protocols    = ["Http", "Https"]
  patterns_to_match      = ["/*"]
  forwarding_protocol    = "HttpsOnly"
  https_redirect_enabled = false
  link_to_default_domain = false
}

# Domain associations
resource "azurerm_cdn_frontdoor_custom_domain_association" "svc1" {
  cdn_frontdoor_custom_domain_id = azurerm_cdn_frontdoor_custom_domain.svc1.id
  cdn_frontdoor_route_ids        = [azurerm_cdn_frontdoor_route.svc1.id]
}

resource "azurerm_cdn_frontdoor_custom_domain_association" "svc2" {
  cdn_frontdoor_custom_domain_id = azurerm_cdn_frontdoor_custom_domain.svc2.id
  cdn_frontdoor_route_ids        = [azurerm_cdn_frontdoor_route.svc2.id]
}

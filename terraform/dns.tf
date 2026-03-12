# Validation TXT records for AFD custom domains
resource "azurerm_dns_txt_record" "svc1_validation" {
  name                = "_dnsauth.svc1"
  zone_name           = data.azurerm_dns_zone.tomasdemo.name
  resource_group_name = data.azurerm_dns_zone.tomasdemo.resource_group_name
  ttl                 = 3600

  record {
    value = azurerm_cdn_frontdoor_custom_domain.svc1.validation_token
  }
}

resource "azurerm_dns_txt_record" "svc2_validation" {
  name                = "_dnsauth.svc2"
  zone_name           = data.azurerm_dns_zone.tomasdemo.name
  resource_group_name = data.azurerm_dns_zone.tomasdemo.resource_group_name
  ttl                 = 3600

  record {
    value = azurerm_cdn_frontdoor_custom_domain.svc2.validation_token
  }
}

# CNAME records pointing to AFD endpoint
resource "azurerm_dns_cname_record" "svc1" {
  name                = "svc1"
  zone_name           = data.azurerm_dns_zone.tomasdemo.name
  resource_group_name = data.azurerm_dns_zone.tomasdemo.resource_group_name
  ttl                 = 3600
  record              = azurerm_cdn_frontdoor_endpoint.main.host_name
}

resource "azurerm_dns_cname_record" "svc2" {
  name                = "svc2"
  zone_name           = data.azurerm_dns_zone.tomasdemo.name
  resource_group_name = data.azurerm_dns_zone.tomasdemo.resource_group_name
  ttl                 = 3600
  record              = azurerm_cdn_frontdoor_endpoint.main.host_name
}

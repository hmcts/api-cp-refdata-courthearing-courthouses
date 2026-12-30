api_mgmt_rg   = "rg-sps-platform-aat"
api_mgmt_name = "sps-api-mgmt-aat"

apim_product = {
  name                          = "cp-refdata-courthearing"
  subscription_required         = true
  subscriptions_limit           = 20
  approval_required             = false
  published                     = true
  product_access_control_groups = ["developers", "administrators", "guests"]
}

entra_tenant_id = "db827888-77df-4707-b3d9-24a3dfe32889"
entra_client_id = "946c647f-3703-4974-9657-6984f959c131"

apis = {
  courthouse = {
    openapi_spec_path = "../src/main/resources/openapi/openapi-spec.yml"
    display_name      = "Crime Ref Data Court Hearing Courthouse API (rcc)"
    path              = "amp/rcc"
    service_host      = "ccp-marketplace.prp.lv.cjscp"
    service_path      = "/rcc"
    revision          = "1"
  }
}

# Swap the consumer's stg token for a CP live token before calling prp, which trusts CP live tokens only.
token_exchange = {
  tenant_id = "77f54315-6dde-4fe7-9e17-74762c3eb096" # CP live (mpd), serves prp
  audience  = "53e4c84a-9a0e-4cb6-b409-7ac33c93a142" # spn_amp_api_rcc_publisher (mpd)
  clients = {
    amp-test-external-client = {
      amp_client_id_ext_entra = "e5b947ce-a761-4373-a437-2e21447d4808" # stg
      amp_client_id_cnp_entra = "ef4a0734-74dc-463f-80e0-a960cac8054b"
      cp_access_app_name      = "amp-cpaccess-consumer-aat"
    }
  }
  # No per-client subscriptions here yet. Add consumers and subscription_key_vault_name, give clients
  # their keys, then remove this line.
  require_own_key = false
  # Live directory: never forward an unmapped consumer's stg token to prp; answer 403 instead.
  reject_unmapped = true
}

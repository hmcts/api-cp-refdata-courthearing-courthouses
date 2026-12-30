api_mgmt_rg   = "rg-sps-platform-sbox"
api_mgmt_name = "sps-api-mgmt-sbox"

# Where consumer subscription keys are stored (subscriptions.tf).
subscription_key_vault_name = "kvspsplatformsbox"

apim_product = {
  name                          = "cp-refdata-courthearing"
  subscription_required         = true
  subscriptions_limit           = 20
  approval_required             = false
  published                     = true
  product_access_control_groups = ["developers", "administrators", "guests"]
}

entra_tenant_id = "d44f885c-4fac-47bf-afde-d7d861ec4d7b"
entra_client_id = "eab839a8-e3da-44c7-bef6-ba87c95b67e5"

apis = {
  courthouse = {
    openapi_spec_path = "../src/main/resources/openapi/openapi-spec.yml"
    display_name      = "Crime Ref Data Court Hearing Courthouse API (rcc)"
    path              = "amp/rcc"
    service_host      = "ccp-marketplace.dev.nl.cjscp"
    service_path      = "/rcc"
    revision          = "1"
    # One API-scoped subscription per consumer, key stored in kvspsplatformsbox.
    consumers = ["amp-test-external-client", "amp-hmpps-client", "amp-case-readiness-client"]
  }
}

# APIM swaps the consumer's token for a CP token (shared token-exchange fragment), so the backend
# behind the CP oauth gateway accepts it.
token_exchange = {
  tenant_id = "e2995d11-9947-4e78-9de6-d44e0603518e" # CP nonlive (mdv)
  audience  = "1fb2930f-4e13-4b72-83c8-ff5a504d5f28" # spn_amp_api_rcc_publisher (mdv)
  clients = {
    amp-test-external-client = {
      amp_client_id_ext_entra = "378a2954-c99b-4f8d-a35b-e0e70ecd3ea5"
      amp_client_id_cnp_entra = "6e2b811a-29f0-40a3-9af8-2ad42c62d0cd"
      cp_access_app_name      = "amp-cpaccess-consumer-poc-sbox"
    }
    amp-hmpps-client = {
      amp_client_id_ext_entra = "e00d965d-b6f6-4e9a-8310-a45d3afd35ff"
      amp_client_id_cnp_entra = "8907e6a8-bde5-471b-bbf4-5116e51e503e"
      cp_access_app_name      = "amp-cpaccess-hmpps-sbox"
    }
    amp-case-readiness-client = {
      amp_client_id_ext_entra = "2b567a2d-4fc6-408f-afbe-ee11b93bf5cd"
      amp_client_id_cnp_entra = "f89ec8a4-edfe-4d82-9b2a-c014077cae37"
      cp_access_app_name      = "amp-cpaccess-case-readiness-sbox"
    }
  }
  # Every client must call with its own subscription key (see consumers above), otherwise it gets 403.
  require_own_key = true
}

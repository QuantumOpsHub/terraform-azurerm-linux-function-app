- Check how this works.

```
  storage_account_access_key                     = lookup(module.storage_account[each.value.storage_account], each.value.storage_account, { primary_access_key : "tempaccesskey" }).primary_access_key
  storage_account_name                           = lookup(module.storage_account[each.value.storage_account], each.value.storage_account, { name : "tempname" }).name
```
```
    app_settings = {
      AZURE_CLIENT_ID             = "@microsoft.KeyVault(SecretUri=https://kv-app-sp-dev-cus-01.vault.azure.net/secrets/cpq-sp-azure-client-id)"
      AZURE_CLIENT_SECRET         = "@microsoft.KeyVault(SecretUri=https://kv-app-sp-dev-cus-01.vault.azure.net/secrets/cpq-sp-azure-client-secret)"
      COSPOS_KV_URL               = "@microsoft.KeyVault(SecretUri=https://kv-app-sp-dev-cus-01.vault.azure.net/secrets/cpq-cospos-kv-url)"
    }
```
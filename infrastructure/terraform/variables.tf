variable "subscription_id" {
  description = "Authorized Azure lab subscription ID."
  type        = string
  sensitive   = true
}

variable "tenant_id" {
  description = "Azure directory tenant ID."
  type        = string
  sensitive   = true
}

variable "key_vault_name" {
  description = "Globally unique Azure Key Vault name."
  type        = string
}

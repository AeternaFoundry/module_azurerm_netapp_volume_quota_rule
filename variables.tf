variable "netapp_volume_quota_rules" {
  description = <<EOT
Map of netapp_volume_quota_rules, attributes below
Required:
    - location
    - name
    - quota_size_in_kib
    - quota_type
    - volume_id
Optional:
    - quota_target
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location          = string
    name              = string
    quota_size_in_kib = number
    quota_type        = string
    volume_id         = string
    quota_target      = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_quota_rules : (
        can(regex("^[a-zA-Z][-_\\da-zA-Z]{0,63}$", v.name))
      )
    ])
    error_message = "must be between 1 and 64 characters in length and start with letters and contains only letters, numbers, underscore or hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_quota_rules : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_quota_rules : (
        can(regex("^(/[^/]+/[^/]+)+$", v.volume_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_quota_rules : (
        contains(["DefaultGroupQuota", "DefaultUserQuota", "IndividualGroupQuota", "IndividualUserQuota"], v.quota_type)
      )
    ])
    error_message = "must be one of: \"DefaultGroupQuota\", \"DefaultUserQuota\", \"IndividualGroupQuota\", \"IndividualUserQuota\""
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_quota_rules : (
        v.quota_size_in_kib >= 4
      )
    ])
    error_message = "must be at least 4"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_quota_rules : (
        v.quota_target == null || (length(v.quota_target) > 0)
      )
    ])
    error_message = "must not be empty"
  }
}


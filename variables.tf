variable "container_registry_tasks" {
  description = <<EOT
Map of container_registry_tasks, attributes below
Required:
    - container_registry_id
    - name
Optional:
    - agent_pool_name
    - enabled
    - is_system_task
    - log_template
    - tags
    - timeout_in_seconds
    - agent_setting (block):
        - cpu (required)
    - base_image_trigger (block):
        - enabled (optional)
        - name (required)
        - type (required)
        - update_trigger_endpoint (optional)
        - update_trigger_payload_type (optional)
    - docker_step (block):
        - arguments (optional)
        - cache_enabled (optional)
        - context_access_token (required)
        - context_path (required)
        - dockerfile_path (required)
        - image_names (optional)
        - push_enabled (optional)
        - secret_arguments (optional)
        - target (optional)
    - encoded_step (block):
        - context_access_token (optional)
        - context_path (optional)
        - secret_values (optional)
        - task_content (required)
        - value_content (optional)
        - values (optional)
    - file_step (block):
        - context_access_token (optional)
        - context_path (optional)
        - secret_values (optional)
        - task_file_path (required)
        - value_file_path (optional)
        - values (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - platform (block):
        - architecture (optional)
        - os (required)
        - variant (optional)
    - registry_credential (block):
        - custom (optional, block):
            - identity (optional)
            - login_server (required)
            - password (optional)
            - username (optional)
        - source (optional, block):
            - login_mode (required)
    - source_trigger (block):
        - authentication (optional, block):
            - expire_in_seconds (optional)
            - refresh_token (optional)
            - scope (optional)
            - token (required)
            - token_type (required)
        - branch (optional)
        - enabled (optional)
        - events (required)
        - name (required)
        - repository_url (required)
        - source_type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - timer_trigger (block):
        - enabled (optional)
        - name (required)
        - schedule (required)
EOT

  type = map(object({
    container_registry_id = string
    name                  = string
    agent_pool_name       = optional(string)
    enabled               = optional(bool)
    is_system_task        = optional(bool)
    log_template          = optional(string)
    tags                  = optional(map(string))
    timeout_in_seconds    = optional(number)
    agent_setting = optional(object({
      cpu = number
    }))
    base_image_trigger = optional(object({
      enabled                     = optional(bool)
      name                        = string
      type                        = string
      update_trigger_endpoint     = optional(string)
      update_trigger_payload_type = optional(string)
    }))
    docker_step = optional(object({
      arguments            = optional(map(string))
      cache_enabled        = optional(bool)
      context_access_token = string
      context_path         = string
      dockerfile_path      = string
      image_names          = optional(list(string))
      push_enabled         = optional(bool)
      secret_arguments     = optional(map(string))
      target               = optional(string)
    }))
    encoded_step = optional(object({
      context_access_token = optional(string)
      context_path         = optional(string)
      secret_values        = optional(map(string))
      task_content         = string
      value_content        = optional(string)
      values               = optional(map(string))
    }))
    file_step = optional(object({
      context_access_token = optional(string)
      context_path         = optional(string)
      secret_values        = optional(map(string))
      task_file_path       = string
      value_file_path      = optional(string)
      values               = optional(map(string))
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    platform = optional(object({
      architecture = optional(string)
      os           = string
      variant      = optional(string)
    }))
    registry_credential = optional(object({
      custom = optional(list(object({
        identity     = optional(string)
        login_server = string
        password     = optional(string)
        username     = optional(string)
      })))
      source = optional(object({
        login_mode = string
      }))
    }))
    source_trigger = optional(list(object({
      authentication = optional(object({
        expire_in_seconds = optional(number)
        refresh_token     = optional(string)
        scope             = optional(string)
        token             = string
        token_type        = string
      }))
      branch         = optional(string)
      enabled        = optional(bool)
      events         = list(string)
      name           = string
      repository_url = string
      source_type    = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    timer_trigger = optional(list(object({
      enabled  = optional(bool)
      name     = string
      schedule = string
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        can(regex("^[\\w-]*$", v.name))
      )
    ])
    error_message = "must match ^[\\w-]*$"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.platform == null || (contains(["Linux", "Windows"], v.platform.os))
      )
    ])
    error_message = "must be one of: Linux, Windows"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.platform == null || (v.platform.architecture == null || (contains(["amd64", "arm", "arm64", "386", "x86"], v.platform.architecture)))
      )
    ])
    error_message = "must be one of: amd64, arm, arm64, 386, x86"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.platform == null || (v.platform.variant == null || (contains(["v8", "v7", "v6"], v.platform.variant)))
      )
    ])
    error_message = "must be one of: v8, v7, v6"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.docker_step == null || (length(v.docker_step.dockerfile_path) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.docker_step == null || (length(v.docker_step.context_path) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.docker_step == null || (length(v.docker_step.context_access_token) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.docker_step == null || (v.docker_step.target == null || (length(v.docker_step.target) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.file_step == null || (length(v.file_step.task_file_path) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.file_step == null || (v.file_step.value_file_path == null || (length(v.file_step.value_file_path) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.file_step == null || (v.file_step.context_path == null || (length(v.file_step.context_path) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.file_step == null || (v.file_step.context_access_token == null || (length(v.file_step.context_access_token) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.encoded_step == null || (length(v.encoded_step.task_content) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.encoded_step == null || (v.encoded_step.value_content == null || (length(v.encoded_step.value_content) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.encoded_step == null || (v.encoded_step.context_path == null || (length(v.encoded_step.context_path) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.encoded_step == null || (v.encoded_step.context_access_token == null || (length(v.encoded_step.context_access_token) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.base_image_trigger == null || (length(v.base_image_trigger.name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.base_image_trigger == null || (contains(["All", "Runtime"], v.base_image_trigger.type))
      )
    ])
    error_message = "must be one of: All, Runtime"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.base_image_trigger == null || (v.base_image_trigger.update_trigger_endpoint == null || (length(v.base_image_trigger.update_trigger_endpoint) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.base_image_trigger == null || (v.base_image_trigger.update_trigger_payload_type == null || (contains(["Default", "Token"], v.base_image_trigger.update_trigger_payload_type)))
      )
    ])
    error_message = "must be one of: Default, Token"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.source_trigger == null || alltrue([for item in v.source_trigger : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.source_trigger == null || alltrue([for item in v.source_trigger : (alltrue([for x in item.events : contains(["commit", "pullrequest"], x)]))])
      )
    ])
    error_message = "must be one of: commit, pullrequest"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.source_trigger == null || alltrue([for item in v.source_trigger : (contains(["Github", "VisualStudioTeamService"], item.source_type))])
      )
    ])
    error_message = "must be one of: Github, VisualStudioTeamService"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.source_trigger == null || alltrue([for item in v.source_trigger : (length(item.repository_url) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.source_trigger == null || alltrue([for item in v.source_trigger : (item.authentication == null || (contains(["OAuth", "PAT"], item.authentication.token_type)))])
      )
    ])
    error_message = "must be one of: OAuth, PAT"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.source_trigger == null || alltrue([for item in v.source_trigger : (item.authentication == null || (length(item.authentication.token) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.source_trigger == null || alltrue([for item in v.source_trigger : (item.authentication == null || (item.authentication.refresh_token == null || (length(item.authentication.refresh_token) > 0)))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.source_trigger == null || alltrue([for item in v.source_trigger : (item.authentication == null || (item.authentication.scope == null || (length(item.authentication.scope) > 0)))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.timer_trigger == null || alltrue([for item in v.timer_trigger : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.timer_trigger == null || alltrue([for item in v.timer_trigger : (length(item.schedule) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: UserAssigned, SystemAssigned, SystemAssigned, UserAssigned"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.registry_credential == null || (v.registry_credential.source == null || (contains(["Default", "None"], v.registry_credential.source.login_mode)))
      )
    ])
    error_message = "must be one of: Default, None"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.registry_credential == null || (v.registry_credential.custom == null || alltrue([for item in v.registry_credential.custom : (length(item.login_server) > 0)]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.registry_credential == null || (v.registry_credential.custom == null || alltrue([for item in v.registry_credential.custom : (item.username == null || (length(item.username) > 0))]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.registry_credential == null || (v.registry_credential.custom == null || alltrue([for item in v.registry_credential.custom : (item.password == null || (length(item.password) > 0))]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.agent_setting == null || (contains([2], v.agent_setting.cpu))
      )
    ])
    error_message = "must be one of: 2"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.agent_pool_name == null || (length(v.agent_pool_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.log_template == null || (length(v.log_template) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.timeout_in_seconds == null || (v.timeout_in_seconds >= 300 && v.timeout_in_seconds <= 28800)
      )
    ])
    error_message = "must be between 300 and 28800"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_tasks : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 8 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}


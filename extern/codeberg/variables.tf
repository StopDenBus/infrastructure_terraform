variable "vault_address" {
    type    = string
    default = "https://vault.gusek.info"
}

variable "codeberg_base_url" {
    type    = string
    default = "https://codeberg.org"
}

variable "codeberg_secret_mount" {
    type    = string
    default = "secrets"
}

variable "codeberg_secret_name" {
    type    = string
    default = "codeberg"
}

variable "codeberg_secret_key" {
    type    = string
    default = "terraform_token"
}

variable "codeberg_owner" {
    type    = string
    default = "Malefitz"
}

variable "import_repositories" {
    type    = set(string)
    default = []
}

variable "import_branch_protections" {
    type    = set(string)
    default = []
}

variable "repositories" {
    type = map(object({
        description                       = optional(string, "")
        private                           = optional(bool, false)
        default_branch                    = optional(string, "main")
        auto_init                         = optional(bool, true)
        has_releases                      = optional(bool, true)
        has_packages                      = optional(bool, true)
        allow_fast_forward_only_merge     = optional(bool, true)
        default_merge_style               = optional(string, "merge")
        default_delete_branch_after_merge = optional(bool, false)
        default_allow_maintainer_edit     = optional(bool, false)
        has_issues                        = optional(bool, true)
        has_pull_requests                 = optional(bool, true)
        has_actions                       = optional(bool, true)
        has_wiki                          = optional(bool, false)
        has_projects                      = optional(bool, false)
        allow_merge_commits               = optional(bool, true)
        allow_rebase                      = optional(bool, true)
        allow_rebase_explicit             = optional(bool, true)
        allow_squash_merge                = optional(bool, true)
        allow_rebase_update               = optional(bool, true)
        default_update_style              = optional(string, "merge")
        ignore_whitespace_conflicts       = optional(bool, false)
        internal_tracker = optional(object({
            enable_time_tracker                   = optional(bool, true)
            allow_only_contributors_to_track_time = optional(bool, true)
            enable_issue_dependencies             = optional(bool, true)
        }), {})
        branch_protection = optional(object({
            enabled                  = optional(bool, false)
            allow_push               = optional(bool, false)
            push_whitelist_usernames = optional(set(string), [])
            required_approvals       = optional(number, 0)
            require_signed_commits   = optional(bool, false)
            status_check_contexts    = optional(list(string), [])
        }), {})
        collaborators                     = optional(map(string), {})
        action_variables                  = optional(map(string), {})
    }))
    default = {}
}

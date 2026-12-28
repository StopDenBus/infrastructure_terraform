variable "name" {
    type = string
}

variable "description" {
    type    = string
    default = ""
}

variable "private" {
    type    = bool
    default = false
}

variable "default_branch" {
    type    = string
    default = "main"
}

variable "auto_init" {
    type    = bool
    default = true
}

variable "has_releases" {
    type    = bool
    default = true
}

variable "has_packages" {
    type    = bool
    default = true
}

variable "default_delete_branch_after_merge" {
    type    = bool
    default = false
}

variable "default_allow_maintainer_edit" {
    type    = bool
    default = false
}

variable "branch_protection" {
    type = object({
        enabled                  = optional(bool, false)
        allow_push               = optional(bool, false)
        push_whitelist_usernames = optional(set(string), [])
        required_approvals       = optional(number, 0)
        require_signed_commits   = optional(bool, false)
        status_check_contexts    = optional(list(string), [])
    })
    default = {}
}

variable "allow_fast_forward_only_merge" {
    type    = bool
    default = true
}

variable "collaborators" {
    type    = map(string)
    default = {}
}

variable "default_merge_style" {
    type    = string
    default = "merge"
}

variable "action_variables" {
    type    = map(string)
    default = {}
}

variable "has_issues" {
    type    = bool
    default = true
}

variable "has_pull_requests" {
    type    = bool
    default = true
}

variable "has_actions" {
    type    = bool
    default = true
}

variable "has_wiki" {
    type    = bool
    default = false
}

variable "has_projects" {
    type    = bool
    default = false
}

variable "allow_merge_commits" {
    type    = bool
    default = true
}

variable "allow_rebase" {
    type    = bool
    default = true
}

variable "allow_rebase_explicit" {
    type    = bool
    default = true
}

variable "allow_squash_merge" {
    type    = bool
    default = true
}

variable "allow_rebase_update" {
    type    = bool
    default = true
}

variable "default_update_style" {
    type    = string
    default = "merge"
}

variable "ignore_whitespace_conflicts" {
    type    = bool
    default = false
}

variable "internal_tracker" {
    type = object({
        enable_time_tracker                   = optional(bool, true)
        allow_only_contributors_to_track_time = optional(bool, true)
        enable_issue_dependencies             = optional(bool, true)
    })
    default = {}
}

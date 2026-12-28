resource "forgejo_repository" "this" {
    name           = var.name
    description    = var.description
    private        = var.private
    default_branch = var.default_branch
    auto_init      = var.auto_init

    has_issues        = var.has_issues
    has_pull_requests = var.has_pull_requests
    has_releases      = var.has_releases
    has_packages      = var.has_packages
    has_actions       = var.has_actions
    has_wiki          = var.has_wiki
    has_projects      = var.has_projects

    internal_tracker = {
        enable_time_tracker                   = var.internal_tracker.enable_time_tracker
        allow_only_contributors_to_track_time = var.internal_tracker.allow_only_contributors_to_track_time
        enable_issue_dependencies             = var.internal_tracker.enable_issue_dependencies
    }

    allow_merge_commits           = var.allow_merge_commits
    allow_rebase                  = var.allow_rebase
    allow_rebase_explicit         = var.allow_rebase_explicit
    allow_squash_merge            = var.allow_squash_merge
    allow_fast_forward_only_merge = var.allow_fast_forward_only_merge
    allow_rebase_update           = var.allow_rebase_update

    default_merge_style               = var.default_merge_style
    default_update_style              = var.default_update_style
    default_delete_branch_after_merge = var.default_delete_branch_after_merge
    default_allow_maintainer_edit     = var.default_allow_maintainer_edit
    ignore_whitespace_conflicts       = var.ignore_whitespace_conflicts
}

resource "forgejo_branch_protection" "this" {
    count = var.branch_protection.enabled ? 1 : 0

    repository_id = forgejo_repository.this.id
    branch_name   = var.default_branch

    enable_push               = var.branch_protection.allow_push
    enable_push_whitelist     = var.branch_protection.allow_push ? length(var.branch_protection.push_whitelist_usernames) > 0 : null
    push_whitelist_usernames  = var.branch_protection.allow_push ? var.branch_protection.push_whitelist_usernames : null
    required_approvals        = var.branch_protection.required_approvals
    require_signed_commits    = var.branch_protection.require_signed_commits
    enable_status_check       = length(var.branch_protection.status_check_contexts) > 0
    status_check_contexts     = var.branch_protection.status_check_contexts
}

resource "forgejo_collaborator" "this" {
    for_each = var.collaborators

    repository_id = forgejo_repository.this.id
    user          = each.key
    permission    = each.value
}

resource "forgejo_repository_action_variable" "this" {
    for_each = var.action_variables

    repository_id = forgejo_repository.this.id
    name          = each.key
    data          = each.value
}

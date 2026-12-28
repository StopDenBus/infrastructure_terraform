module "codeberg_secret" {
    source = "../../modules/vault_secret_ephemeral"

    mount = var.codeberg_secret_mount
    name  = var.codeberg_secret_name
}

module "repository" {
    source   = "./modules/repository"
    for_each = var.repositories

    name                              = each.key
    description                       = each.value.description
    private                           = each.value.private
    default_branch                    = each.value.default_branch
    auto_init                         = each.value.auto_init
    has_releases                      = each.value.has_releases
    has_packages                      = each.value.has_packages
    allow_fast_forward_only_merge     = each.value.allow_fast_forward_only_merge
    default_merge_style               = each.value.default_merge_style
    default_delete_branch_after_merge = each.value.default_delete_branch_after_merge
    default_allow_maintainer_edit     = each.value.default_allow_maintainer_edit
    has_issues                        = each.value.has_issues
    has_pull_requests                 = each.value.has_pull_requests
    has_actions                       = each.value.has_actions
    has_wiki                          = each.value.has_wiki
    has_projects                      = each.value.has_projects
    allow_merge_commits               = each.value.allow_merge_commits
    allow_rebase                      = each.value.allow_rebase
    allow_rebase_explicit             = each.value.allow_rebase_explicit
    allow_squash_merge                = each.value.allow_squash_merge
    allow_rebase_update               = each.value.allow_rebase_update
    default_update_style              = each.value.default_update_style
    ignore_whitespace_conflicts       = each.value.ignore_whitespace_conflicts
    internal_tracker                  = each.value.internal_tracker
    branch_protection                 = each.value.branch_protection
    collaborators                     = each.value.collaborators
    action_variables                  = each.value.action_variables
}

import {
    for_each = var.import_repositories

    to = module.repository[each.key].forgejo_repository.this
    id = "${var.codeberg_owner}/${each.key}"
}

import {
    for_each = var.import_branch_protections

    to = module.repository[each.key].forgejo_branch_protection.this[0]
    id = "${var.codeberg_owner}/${each.key}/${var.repositories[each.key].default_branch}"
}

---
name: git-pr-workflow
description: >-
  Use this skill whenever creating a branch, staging changes, writing commits,
  or opening a pull request in this repository to enforce clean branching,
  atomic Conventional Commits, pre-commit validation, and structured PR
  descriptions.
---

# Git Branch, Commit, and Pull Request Best Practices

Follow this workflow whenever preparing changes for review in this repository.

## 1. Branching

- Create a focused, descriptive branch from the current integration base before committing:
  - `feat/<short-kebab-summary>` for new capabilities or resources
  - `refactor/<short-kebab-summary>` for structural/layout improvements
  - `fix/<short-kebab-summary>` for bug fixes
  - `docs/<short-kebab-summary>` for documentation or skill updates
- Never commit directly to `main`.

## 2. Pre-Commit Verification

Before staging or committing Terraform changes:

1. Run `terraform fmt -check -recursive` from the repository root.
2. Run `terraform validate` in every modified workspace.
3. Review `git status` and `git diff` to ensure untracked local assets, `.terraform/` caches, `*.tfstate*`, or unrelated files are **not** staged.

## 3. Atomic Conventional Commits

Split logically distinct work into clean, self-contained commits using [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<scope>): <imperative summary under 72 chars>
```

- Common types: `feat`, `refactor`, `fix`, `docs`, `chore`, `ci`.
- Common scopes: `terraform`, `platform`, `landing-zones`, `tenant-root`, `entra-rbac`, `skills`, `ci`.
- Keep infrastructure/code commits separate from documentation/skills commits when practical so reviewers can inspect each cleanly.

## 4. Opening the Pull Request

1. Push the branch with upstream tracking: `git push -u origin <branch-name>`.
2. Open the PR (using `gh pr create` when GitHub CLI is available, or the repository's GitHub compare URL) targeting the appropriate base branch.
3. Include a structured PR description with:
   - **Summary**: Concise bullets of what changed and why.
   - **Changes by Workspace / Scope**: Key files and conventions introduced.
   - **Verification**: Exact commands run (`terraform fmt -check -recursive`, `terraform validate`, etc.) and their observed results, noting anything not run (e.g., live `terraform plan`/`apply` without Azure credentials).

---
name: pr-description
description: "Drafts the pull request description in the team format from the current branch diff. Manual only: run /pr-description when the branch is ready."
disable-model-invocation: true
allowed-tools: Bash(git diff *) Bash(git log *)
---

## Branch changes
!`git diff --stat origin/main...HEAD || true`

## Commits
!`git log --oneline origin/main..HEAD || true`

## Instructions
Write a concise PR description from the data above:
- **What and why** (1–3 sentences, link the issue if known)
- **Changed endpoints / events / tables** (list)
- **Risks and rollback**
- **Tests added**
- **Assumptions made** (anything the task did not specify)

If the data above is empty, say there is nothing to describe.

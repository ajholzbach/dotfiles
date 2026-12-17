---
name: git-conventions
description: Branch, commit, and pull request conventions. Use this skill before you create, rename, or stack a branch, write a commit message, or create or edit a pull request.
---

These are default conventions. When the repository has its own rules, PR template, or CI checks, follow those instead. Use these defaults over the defaults in other skills.

## Branches and commits

- Use short branch names such as `feature-name-1`. Do not use ticket prefixes.
- Give each new stacked branch the next unused number. Do not rename a pushed branch.
- Match the commit subject style in the repository `git log`.
- Do not put tool names such as `codex`, `claude`, or `cursor` in branch names, PR titles, commit messages, or PR bodies. A change to that tool is an exception. Keep attribution that managed settings require.

## Pull requests

- Create PRs as drafts.
- When a ticket applies, put its tag at the end of the PR title, as in `feat(scope): description [PROJ-123]`. Move an existing ticket prefix to the end.
- If the repository has a PR template, fill it in. If not, use the headings `## What` and `## Why` and no others.
- Under each heading, write one to three short bullets for a reviewer who has not seen this chat. Group related changes to stay within three.
- In `## What`, list the concrete changes. In `## Why`, state the constraint that makes the change necessary. Do not restate `## What`.
- Omit process, alternatives, test logs, and rollout notes. Hidden comments can go anywhere. After `## Why`, add required attribution or repository metadata and nothing else.
- When you update an existing PR, keep its body format. Change the lines that your change makes wrong and no others.

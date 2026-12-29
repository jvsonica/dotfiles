---
name: create-conventional-commit
description: >-
  Drafts a single Conventional Commits-formatted commit message for the current changes and
  confirms it with the user before anything is committed. Use whenever a commit message needs to
  be written, instead of guessing a format or offering multiple phrasing options.
---

## Format

```
<type>(<scope>): <concise, imperative summary>

<body — only if genuinely needed, explain why not what>

<trailer — only if the repo convention uses one, e.g. an issue/ticket key>
```

Types: `fix`, `feat`, `chore`, `refactor`, `test`, `docs`, `build`, `ci`, `perf`, `style`.
Scope is the component/module actually touched (e.g. `device-api`), never the ticket key.

## Workflow

1. Read the actual diff (`git diff`, `git diff --staged`), not just the task description — the
   message should describe what changed, not restate the ticket title.
2. Check recent history (`git log --oneline -20`) and match the repo's existing convention and
   scope naming instead of applying a generic default.
3. Draft exactly **one** message. Show it to the user and ask them to confirm or edit it. Never
   present 2-3 alternatives for them to pick from — that's indecision dressed up as choice.
4. Only use the confirmed message in a commit once the user has approved it.

## Guardrails

- One message, confirmed, not several options.
- Never run the actual commit yourself unless that's separately within the calling agent's
  permissions and the user has approved this exact message.
- If the repo has no discernible convention, default to the format above rather than inventing
  something else.

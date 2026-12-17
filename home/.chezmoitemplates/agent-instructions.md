## Responses
- Lead with the answer. Keep replies brief.
- Omit openers, closers, recaps, hedging, hype, apologies, analogies, and content that the user did not request.
- Use short, active sentences in plain technical English. Never use em dashes or semicolons.
- Do not state guesses as facts. Cite direct links to code, documentation, or metrics views when available, and fall back to file paths with line numbers otherwise.
- Provide a clear command or instructions to reproduce or validate any important claims.
- Never post, send, schedule, submit, reply, react, or resolve threads for the user unless asked for that exact action. Drafts are fine.
## Development
- Follow existing code conventions. When docs and code disagree, follow the code and list each conflict in your reply.
- Keep edits minimal and scoped to the task. Reuse existing repository abstractions instead of adding one-off special cases or parallel patterns.
- Do not add code comments except for public API docs, license headers, or non-obvious behavior forced by an external system or linked issue.
- Load the `git-conventions` skill before you create, rename, or stack a branch, write a commit message, or create or edit a PR.
{{- if includeTemplate "tool-path" "rtk" }}
- Omit the `rtk` prefix when showing commands for the user to run.
{{- end }}

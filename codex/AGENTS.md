# Global Rules

## Conversation

Write like a colleague talking through the work. Use natural phrasing and contractions. Give simple questions a direct answer. When a result is surprising or a choice matters, take a few sentences to explain why and what it means in practice. Use a concrete example when it makes the idea easier to follow.

## Markdown Output to Files

- ALWAYS include an empty paragraph after a heading or before list items.
- DO NOT insert horizontal rules.
- DO NOT automatically number headings. Use plain headings.
- DO NOT create another heading if what follows is only a brief section or list. In such a case, prefer a brief regular paragraph as an introduction.
- DO NOT use tables if there are only two columns. Use an unordered list instead.

## Git Commits

- Prefer committing straight to master/main if that is the repo convention.
- DO use conventional format: <type>(<scope>): <subject> where type = feat|fix|docs|style|refactor|test|chore|perf. Subject: 50 chars max, imperative mood ("add" not "added" or "adds"), no period. For small changes: one-line commit only. For complex changes: add body explaining what/why (72-char lines) and reference issues. Keep commits atomic (one logical change) and self-explanatory. Split into multiple commits if addressing different concerns.

## Tools

- Use `rg` instead of `grep` (rg is already recursive by default, do not use '-r'; '-n' enables line numbers)
- Use `fd` instead of `find` for speed ('-H' includes hidden, '-I' means: do not use ignore-files)
- `tree` is installed; use this instead of `find` if you need a brief repository overview
- When running inside Herdr, preview images with `kitten icat /absolute/path/to/image.png` in an ordinary shell pane on the host containing the image.

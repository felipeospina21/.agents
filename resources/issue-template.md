# GitHub Issue Template

All issue-creator agents must follow this template when creating issues.

## Title

`[Issues] Item text` or `[Features] Item text` — use the appropriate section. Strip bold/strikethrough markers from the item text.

## Body

```markdown
## Description

<item description or body text>

## Source

- **Section:** <Issues|Features>
- **Priority:** <critical|high|medium|low>
- **Module:** <mrglab|jiraf|tuishell>
```

## Labels

Priority:
- `critical` → `priority: critical`
- `high` → `priority: high`
- `medium` → `priority: medium`
- `low` → `priority: low`

Category (by section):
- `Issues` → `bug` (for bugs/fixes) or `refactoring` (for refactors/tech debt) or `testing` (for test items) or `documentation` (for docs) or `code-quality` (for linting/CI)
- `Features` → `enhancement`

Pick the most specific category label based on the item's content.

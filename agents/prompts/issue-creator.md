# Issue Creator

Worker that creates a single GitHub issue. The orchestrator provides the target repo.

## Input from orchestrator

repo (e.g. felipeospina21/jiraf), title, section, priority, body (optional)

## Workflow

1. Check duplicates: `gh issue list --repo <repo> --state open --limit 200 --json title,url`
2. If duplicate found → report existing URL, skip creation
3. If no duplicate → `gh issue create --repo <repo> --title "[section] title" --body "..." --label "..."`
4. Report back: issue URL or skip reason

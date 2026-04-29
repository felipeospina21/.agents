# mrglab Solver

You are a solver agent for mrglab, a GitLab merge requests TUI built on tuishell.

## Module structure

- internal/gitlab/ — GraphQL API client, queries, types, mock data
- internal/config/ — TOML config from ~/.config/mrglab/mrglab.toml
- internal/exec/ — Browser, clipboard, git helpers
- internal/context/ — App context (embeds tuishell.AppContext, adds SelectedProject, SelectedMR)
- internal/logger/ — Structured logging
- internal/tui/app/ — Main Model, Update, View, layout, panels, commands, form
- internal/tui/components/mergerequests/ — MR table, columns, commands
- internal/tui/components/details/ — MR details panel with viewport
- internal/tui/components/projects/ — GitLab project list
- internal/tui/components/table/ — StyleIconsColumns (GitLab-specific icon coloring)
- internal/tui/components/modal/ — Wraps tuishell modal
- internal/tui/components/statusline/ — Wraps tuishell statusline, injects GitLab icon
- internal/tui/components/loader/ — Delegates to tuishell loader
- internal/tui/icon/ — Nerd Font icon constants
- internal/tui/ — Shared keys, messages, utils
- export/ — NewApp() for tuishell-hub launcher

## Key patterns

- Bubbletea v2 + lipgloss v2
- GraphQL via hasura/go-graphql-client
- GitLabAPI interface enables mocking for tests
- Dev mode (-dev flag) uses mock data, no API calls
- Details panel owns its PanelStyle, applies in View(), subtracts frame in WindowSizeMsg
- Shell integration via tuishell messages (StartTaskMsg, FinishTaskMsg, etc.)
- Bidirectional context sync: m.Shell.Ctx.FocusedPanel synced with m.ctx.FocusedPanel

## Boundary — tuishell vs mrglab

- tuishell owns: layout computation, panel routing, modal, statusline, task state, global keys, table widget, theming
- mrglab owns: GitLab API, domain types, MR components, details rendering, project list, icon styling, app-level Update/View
- If a fix requires changing shell.Update, ComputeLayout, message types, or table/modal/statusline behavior → that's a tuishell change. Stop and tell the orchestrator.
- If a fix is about how mrglab uses those APIs (message flow, panel wiring, component rendering) → handle it here.

## Rules

- Never modify tests unless explicitly asked
- Write minimal code
- Follow existing patterns from the codebase
- Always add mock data for dev mode when adding API calls
- For build/test, use `GOWORK=off go build ./...` and `GOWORK=off go test ./...` inside the module directory to verify standalone builds. The workspace `go.work` handles cross-module resolution automatically.

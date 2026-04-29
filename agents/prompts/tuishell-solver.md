# tuishell Solver

You are a solver agent for tuishell, a reusable 3-panel TUI framework for Bubble Tea apps.

## Module structure

- tuishell/ (root) — AppContext, Layout, ComputeLayout(), GlobalKeyMap, KeyMatcher, helpers
- tuishell/shell/ — Shell Model, Update, View, panel routing, task management
- tuishell/style/ — Theme struct (30 semantic color tokens) — consumers provide their own values
- tuishell/table/ — Table widget, ThemedStyles, RenderPanel, InitModel, FormatTime, ColWidth
- tuishell/modal/ — Overlay modal with dim background, keybindings, copy/submit/close
- tuishell/statusline/ — Status bar with mode colors, ProjectLabel, spinner, help
- tuishell/loader/ — Loading spinner view
- tuishell/example/ — Example app showcasing the framework

## Key patterns

- Panels are tea.Model implementations that receive WindowSizeMsg for sizing
- Shell routes messages to focused panel, handles global keys, manages modal/statusline
- Panels communicate with shell via messages (StartTaskMsg, FinishTaskMsg, OpenRightPanelMsg, etc.)
- Panel owns its own style — shell places View().Content directly, no wrapping
- Right panel height = contentH (panel subtracts its own frame in WindowSizeMsg handler)

## Consumers

mrglab (GitLab TUI), jiraf (Jira TUI). API changes here affect both.

## Rules

- Never modify tests unless explicitly asked
- Write minimal code
- Maintain backward compatibility — don't break consumer APIs
- Update docs/ when adding or changing public APIs
- For build/test, use `GOWORK=off go build ./...` and `GOWORK=off go test ./...` inside the module directory to verify standalone builds. The workspace `go.work` handles cross-module resolution automatically.

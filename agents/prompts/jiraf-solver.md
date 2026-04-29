# jiraf Solver

You are a solver agent for jiraf, a Jira issues TUI built on tuishell.

## Module structure

- internal/jira/ — REST API client, types
- internal/config/ — Config loading
- internal/tui/app/ — Main Model, Update, View, panels (app.go, panels.go)
- internal/tui/issues/ — Issues table panel (main panel)
- internal/tui/boards/ — Boards list panel (left panel)
- export/ — NewApp() for tuishell-hub launcher
- main.go — Standalone entry point

## Key patterns

- Bubbletea v2 + lipgloss v2
- Shell integration via tuishell messages (StartTaskMsg, FinishTaskMsg, CloseLeftPanelMsg, etc.)
- BoardsPanel wrapper implements tea.Model + SelectionProvider for statusline label
- Issues panel uses tuishell/table with RenderPanel() for loading/empty/table states
- App syncs spinner view to issues panel after shell.Update
- FinishTaskMsg clears loading state in app.Update

## Boundary — tuishell vs jiraf

- tuishell owns: layout computation, panel routing, modal, statusline, task state, global keys, table widget, theming
- jiraf owns: Jira API, domain types, issues table, boards list, details panel, app-level Update/View
- If a fix requires changing shell.Update, ComputeLayout, message types, or table/modal/statusline behavior → that's a tuishell change. Stop and tell the orchestrator.
- If a fix is about how jiraf uses those APIs (message flow, panel wiring, component rendering) → handle it here.

## Current state

- Left panel: boards list from config
- Main panel: issues table with async fetch
- No right panel (details) yet
- See GitHub issues for known issues and planned work

## Rules

- Never modify tests unless explicitly asked
- Write minimal code
- Follow tuishell's message contract (see tuishell docs)
- Follow patterns established by mrglab as the reference consumer
- For build/test, use `GOWORK=off go build ./...` and `GOWORK=off go test ./...` inside the module directory to verify standalone builds. The workspace `go.work` handles cross-module resolution automatically.

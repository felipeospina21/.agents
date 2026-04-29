# Agent Guidelines

## Workspace

Go workspace using `go.work` with four sibling repos. Each module has its own Git repo.

| Module | Path | Repo | Purpose |
|--------|------|------|---------|
| tuishell | `tuishell/` | felipeospina21/tuishell | Shared TUI framework (layout, shell, table, modal, statusline, theming) |
| mrglab | `mrglab/` | felipeospina21/mrglab | GitLab merge requests TUI |
| jiraf | `jiraf/` | felipeospina21/jiraf | Jira issues TUI |
| tuishell-hub | `tuishell-hub/` | felipeospina21/tuishell-hub | Launcher that hosts both apps |

## Workspace Layout

The workspace root contains `go.work`, `Makefile`, and `.agents/`. Each subdirectory is an independent Git repo.

- **Git operations** (branch, commit, push) must `cd` into the module directory — each has its own `.git`.
- **Go commands** use the workspace `go.work` automatically. Use `GOWORK=off` only when you need to verify a module builds standalone.
- **Make targets** at workspace root: `make build`, `make test`, `make tidy`, `make sync`.

## Key Patterns

### Message-passing architecture (Elm-style)

Components return messages; app-level Update handles coordination. Components never call each other directly.

```
KeyPress → Component returns ActionMsg → App handles ActionMsg → may trigger API call → ResultMsg → App updates state
```

### Panel wrappers

Panel wrappers in `app/panels.go` implement `tea.Model` and bridge between the shell and domain components. They intercept `WindowSizeMsg` to subtract frame overhead (tab bar, headers) before forwarding to the component.

### API client pattern

- Define an interface (e.g. `GitLabAPI`) for the client
- Implement a real client and a mock client
- Dev/demo mode (`-demo` flag) uses mock data, no API calls
- New API calls: add to interface → implement in client → add mock data → add tea.Cmd in `commands.go`

### Error handling

- Use local `errMsg struct{ err error }` types within components
- Commands return error messages as `tea.Msg` — never panic or log.Fatal in TUI code
- App-level Update routes errors to statusline

### Config pattern

- TOML config at `~/.config/<app>/<app>.toml`
- Loaded at startup via `viper`
- Watched for changes with `fsnotify`

## Module Boundaries

- **tuishell owns:** layout computation, panel routing, modal, statusline, task state, global keys, table widget, theming (Theme struct only — consumers own their color values)
- **Consumers own:** API clients, domain types, components, details rendering, app-level Update/View, color palettes, theme instances

If a change requires modifying `shell.Update`, `ComputeLayout`, message types, or table/modal/statusline behavior → that's a tuishell change. Do tuishell first, then update consumers.

## Dependencies

| Package | Version | Used in |
|---------|---------|---------|
| bubbletea | v2.x | all |
| lipgloss | v2.x | all |
| bubbles | v2.x | all |
| go-graphql-client | v0.15.x | mrglab |
| glamour | v2.x | mrglab (markdown rendering) |
| viper | v1.x | mrglab, jiraf (config) |

Do not introduce new dependencies without justification. Prefer stdlib when possible.

## File Naming Conventions

```
model.go        — Model struct, Init(), New()
update.go       — Update() method
view.go         — View() method
commands.go     — tea.Cmd functions (API calls, side effects)
keys.go         — KeyMap and keybindings
messages.go     — Message types (or msg.go at package level)
panels.go       — Panel wrapper implementations
```

Tests are colocated: `foo_test.go` next to `foo.go`.

## Development Rules

- Write minimal code — no extra abstractions beyond what the task requires
- Follow existing patterns from the codebase
- Never modify tests unless explicitly asked
- Mutation keybindings (actions that modify server state) must use a capitalized letter (e.g., `R`, `M`) or a modifier key. They must show a confirmation before executing.
- Use `make build`, `make test`, `make tidy` from the workspace root
- Cross-module changes: tuishell first, then consumers in parallel

## Git Conventions

- **Branches:** `feat/<description>`, `fix/<description>`, `refactor/<description>`, `chore/<description>`
- **Commits:** `type(scope): description` — e.g. `feat(details): add fullscreen toggle`, `fix: spinner not showing`
- **PRs:** one feature/fix per PR, squash merge to main
- Push to feature branches, never directly to main

## Testing

- Unit tests on API clients, config loading, utility functions
- Component tests for table rendering and message handling
- No snapshot/golden tests currently
- Run with `make test` or `GOWORK=off go test ./...` inside a module

## GitHub Issues

Issues follow the template in `.agents/resources/issue-template.md`:
- Title: `[Issues] Item text` or `[Features] Item text`
- Labels: priority (`priority: critical|high|medium|low`) + category (`enhancement`, `bug`, `testing`, `refactoring`, `documentation`, `code-quality`)

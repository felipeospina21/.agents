# .agents

Portable AI agent configurations, skills, and resources. Symlinked into projects via `install.sh`.

## Install

```bash
./install.sh <project-path> <target> [target...]
```

Targets: `kiro`, `codex`, `gemini`

## Uninstall

```bash
./install.sh --uninstall <project-path> <target> [target...]
```

## Structure

```
agents/
├── prompts/        # Shared prompts (target-agnostic)
│   ├── orchestrator.md
│   ├── solver.md   # Templated — uses {{PLACEHOLDERS}}
│   └── issue-creator.md
├── kiro/           # Kiro agent configs (.json)
├── codex/          # Codex agent configs (.toml)
└── gemini/         # Gemini agent configs (.md with YAML frontmatter)
skills/
├── issue-management/
│   └── SKILL.md
└── release-check/
    └── SKILL.md
resources/
└── issue-template.md
```

## How targets map

| Target | Agents destination | Skills destination | Format |
|--------|-------------------|-------------------|--------|
| kiro | `.kiro/agents/` | `.kiro/skills/` | JSON |
| codex | `.codex/agents/` | `.agents/skills/` | TOML |
| gemini | `.gemini/agents/` | `.agents/skills/` | Markdown (YAML frontmatter) |

Shared prompts are always linked to `<agents-dest>/prompts/`.

## Templated solver prompt

`agents/prompts/solver.md` uses placeholders (`{{MODULE_NAME}}`, `{{MODULE_STRUCTURE}}`, etc.) that the orchestrator fills when spawning a solver for a specific module. The per-module solver prompts (`mrglab-solver.md`, `jiraf-solver.md`, `tuishell-solver.md`) remain in `agents/prompts/` for reference.

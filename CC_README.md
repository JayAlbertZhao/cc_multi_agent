# Claude Code Multi-Agent Prompt System

A minimal, command-style prompt architecture for Claude Code based on the **Planner-Generator-Evaluator** pattern.

## Philosophy

- **For advanced models** — no hand-holding, no redundant instructions
- **Command-style** — directives, not explanations
- **Minimal constraints** — only what must be constrained
- **Role isolation** — agents cannot overstep boundaries

Inspired by [Anthropic's Harness Design for Long-Running Apps](https://www.anthropic.com/engineering/harness-design-long-running-apps).

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                        User                             │
│                          │                              │
│                          ▼                              │
│  ┌─────────────────────────────────────────────────┐   │
│  │                    Planner                       │   │
│  │  • Understands user goal                        │   │
│  │  • Selects mode (Single/Multi)                  │   │
│  │  • Writes plan.md, sprint-contract.md           │   │
│  │  • Spawns and coordinates agents                │   │
│  └─────────────────────────────────────────────────┘   │
│                    │           │                        │
│          ┌────────┘           └────────┐               │
│          ▼                             ▼               │
│  ┌───────────────┐             ┌───────────────┐      │
│  │   Generator   │             │   Evaluator   │      │
│  │               │◄───────────►│               │      │
│  │ • Implements  │  feedback   │ • Verifies    │      │
│  │ • Commits     │             │ • Reports     │      │
│  └───────────────┘             └───────────────┘      │
│                                                        │
│                    Max 3 rounds per sprint             │
└─────────────────────────────────────────────────────────┘
```

## File Structure

```
CLAUDE.md                    # Entry point — Planner reads this
.agents/
├── single.md               # Single Mode instructions
├── generator.md            # Generator instructions
├── evaluator.md            # Evaluator instructions
├── preference.md           # [gitignored] Your local env/tooling prefs
│
│  # Runtime files (gitignored, created during work):
├── plan.md                 # Product spec
├── sprint-contract.md      # Current sprint acceptance criteria
├── progress.md             # Generator's append-only log
├── feedback.md             # Evaluator's review
└── status.md               # User-facing progress report (中文)
```

## Modes

### Single Mode

For small tasks (≤3 files, bug fixes, config changes, questions).

Planner reads `.agents/single.md` and handles directly.

### Multi Mode

For larger work (new projects, 5+ files, architecture decisions).

Planner orchestrates Generator and Evaluator through iterative sprints.

## User Commands

Write `>>` anywhere in files to give instructions:

```markdown
>> Stop and explain the current approach before continuing

>>gen: Use async/await instead of callbacks

>>eval: Pay special attention to error handling in the API layer
```

Targets: `planner`, `gen`/`generator`, `eval`/`evaluator` (spelling flexible).

## Usage

1. **Clone or copy** these files into your project root.
2. **Edit `.agents/preference.md`** with your local environment preferences (conda envs, tooling, etc.).
3. **Start Claude Code** in the project directory — it reads `CLAUDE.md` automatically.
4. **Describe your goal** — Planner will select mode and begin.

## Customization

| File | What to customize |
|------|-------------------|
| `preference.md` | Your conda envs, package management, local tooling |
| `evaluator.md` | Add domain-specific evaluation dimensions |
| `generator.md` | Adjust project structure standards |
| `single.md` | Modify single-mode workflow |

## Key Design Decisions

| Decision | Rationale |
|----------|-----------|
| No User Preferences in main prompts | Advanced models don't need coding style reminders |
| Evaluator cannot suggest fixes | Role isolation — reports problems, Generator decides solutions |
| Generator cannot self-evaluate | Avoids LLM self-rating bias |
| `>>` command protocol | User can inject instructions at any point without breaking flow |
| Context injection on spawn | "What we're building" is dynamic, not hardcoded |
| 3-round max per sprint | Prevents infinite loops, escalates to user |

## License

Do whatever you want with it.

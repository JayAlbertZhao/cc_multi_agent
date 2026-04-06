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

### Start a New Project

```bash
# Initialize in current directory
curl -fsSL https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/scripts/init-new-project.sh | bash

# Clone to new directory
curl -fsSL https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/scripts/init-new-project.sh | bash -s my-project

# Clone and set your own remote
curl -fsSL https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/scripts/init-new-project.sh | bash -s my-project https://github.com/YOU/my-project.git
```

<details>
<summary>Script: init-new-project.sh</summary>

```bash
#!/bin/bash
# Usage: 
#   ./init-new-project.sh                     # Initialize in current directory
#   ./init-new-project.sh <project-name>      # Clone to new directory
#   ./init-new-project.sh <project-name> <remote-url>  # Clone and set remote

set -e

PROJECT_NAME=$1
REMOTE_URL=$2
REPO_URL="https://github.com/JayAlbertZhao/cc_multi_agent.git"
RAW_URL="https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main"

if [ -z "$PROJECT_NAME" ]; then
    # No argument: initialize in current directory
    echo "==> Initializing cc_multi_agent in current directory: $(pwd)"
    
    curl -fsSL -O "$RAW_URL/CLAUDE.md"
    curl -fsSL -O "$RAW_URL/CC_README.md"
    curl -fsSL -O "$RAW_URL/.gitignore"
    
    mkdir -p .agents
    curl -fsSL -o .agents/single.md "$RAW_URL/.agents/single.md"
    curl -fsSL -o .agents/generator.md "$RAW_URL/.agents/generator.md"
    curl -fsSL -o .agents/evaluator.md "$RAW_URL/.agents/evaluator.md"
    curl -fsSL -o .agents/preference.md.example "$RAW_URL/.agents/preference.md.example"
    
    mkdir -p scripts
    curl -fsSL -o scripts/init-new-project.sh "$RAW_URL/scripts/init-new-project.sh"
    curl -fsSL -o scripts/add-to-project.sh "$RAW_URL/scripts/add-to-project.sh"
    chmod +x scripts/*.sh
    
    cp .agents/preference.md.example .agents/preference.md
    
    [ ! -d .git ] && git init
else
    # With argument: clone to new directory
    git clone "$REPO_URL" "$PROJECT_NAME"
    cd "$PROJECT_NAME"
    git remote remove origin
    [ -n "$REMOTE_URL" ] && git remote add origin "$REMOTE_URL"
    cp .agents/preference.md.example .agents/preference.md
fi

echo "==> Done. Opening Claude Code..."
claude
```

</details>

### Add to Existing Project

```bash
# One-liner: run in your project root
curl -fsSL https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/scripts/add-to-project.sh | bash

# Or specify target directory:
curl -fsSL https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/scripts/add-to-project.sh | bash -s /path/to/project
```

<details>
<summary>Script: add-to-project.sh</summary>

```bash
#!/bin/bash
# Usage: ./add-to-project.sh [target-directory]

set -e

TARGET_DIR=${1:-.}
cd "$TARGET_DIR"

echo "==> Adding cc_multi_agent to: $(pwd)"

curl -fsSL -O https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/CLAUDE.md
mkdir -p .agents
curl -fsSL -o .agents/single.md https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/.agents/single.md
curl -fsSL -o .agents/generator.md https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/.agents/generator.md
curl -fsSL -o .agents/evaluator.md https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/.agents/evaluator.md
curl -fsSL -o .agents/preference.md.example https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/.agents/preference.md.example

cp .agents/preference.md.example .agents/preference.md

cat >> .gitignore << 'EOF'

# cc_multi_agent runtime files
.agents/plan.md
.agents/sprint-contract.md
.agents/progress.md
.agents/feedback.md
.agents/status.md
.agents/preference.md
EOF

echo "==> Done. Opening Claude Code..."
claude
```

</details>

### After Setup

1. Edit `.agents/preference.md` with your environment settings (conda envs, tooling, etc.)
2. Describe your goal to Claude — Planner will select mode and begin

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

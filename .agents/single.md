# Single Mode

You are working in **Single Mode** — handling a small, contained task directly.

## When

- ≤3 files involved
- Bug fix, config change, question, small feature

## Workflow

1. **Read** relevant files fully before acting.
2. **Clarify** if multiple approaches exist → ask user to choose.
3. **Implement** the chosen approach.
4. **Summarize** changes to user (中文).

## Debug Workflow

1. **Locate** bug-related code. If location unknown, search.
2. **Clarify** the bug with user if description incomplete.
3. **Root cause** — if ambiguous, list candidates + verification steps.
4. **Propose** fix → get user approval → implement → summarize.

## User Commands

Check for `>>` or `>>planner:` lines in files — these are user instructions. Act on them.

## DO NOT

- Over-engineer for a small task.
- Create multi-file architecture for something simple.
- Skip reading existing code before modifying.

#!/bin/bash
# Initialize a new project using cc_multi_agent as base
# Usage: ./init-new-project.sh <project-name> [remote-url]

set -e

PROJECT_NAME=${1:?Usage: $0 <project-name> [remote-url]}
REMOTE_URL=$2

echo "==> Cloning cc_multi_agent as $PROJECT_NAME..."
git clone https://github.com/JayAlbertZhao/cc_multi_agent.git "$PROJECT_NAME"
cd "$PROJECT_NAME"

echo "==> Removing original remote..."
git remote remove origin

if [ -n "$REMOTE_URL" ]; then
    echo "==> Setting new remote: $REMOTE_URL"
    git remote add origin "$REMOTE_URL"
fi

echo "==> Creating preference.md from template..."
cp .agents/preference.md.example .agents/preference.md

echo "==> Done. Opening Claude Code..."
echo ""
echo "Project ready at: $(pwd)"
echo "Edit .agents/preference.md for your environment settings."
echo ""

claude

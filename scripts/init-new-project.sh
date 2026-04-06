#!/bin/bash
# Initialize a new project using cc_multi_agent as base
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
    
    echo "==> Downloading files..."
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
    
    if [ ! -d .git ]; then
        echo "==> Initializing git..."
        git init
    fi
else
    # With argument: clone to new directory
    echo "==> Cloning cc_multi_agent as $PROJECT_NAME..."
    git clone "$REPO_URL" "$PROJECT_NAME"
    cd "$PROJECT_NAME"
    
    echo "==> Removing original remote..."
    git remote remove origin
    
    if [ -n "$REMOTE_URL" ]; then
        echo "==> Setting new remote: $REMOTE_URL"
        git remote add origin "$REMOTE_URL"
    fi
    
    cp .agents/preference.md.example .agents/preference.md
fi

echo ""
echo "==> Done. Project ready at: $(pwd)"
echo "Edit .agents/preference.md for your environment settings."
echo ""
echo "==> Opening Claude Code..."
claude

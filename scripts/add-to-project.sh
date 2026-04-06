#!/bin/bash
# Add cc_multi_agent prompt system to an existing project
# Usage: ./add-to-project.sh [target-directory]
# If no target specified, uses current directory

set -e

TARGET_DIR=${1:-.}
cd "$TARGET_DIR"

echo "==> Adding cc_multi_agent to: $(pwd)"

echo "==> Downloading CLAUDE.md..."
curl -fsSL -O https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/CLAUDE.md

echo "==> Creating .agents directory..."
mkdir -p .agents

echo "==> Downloading agent instruction files..."
curl -fsSL -o .agents/single.md https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/.agents/single.md
curl -fsSL -o .agents/generator.md https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/.agents/generator.md
curl -fsSL -o .agents/evaluator.md https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/.agents/evaluator.md
curl -fsSL -o .agents/preference.md.example https://raw.githubusercontent.com/JayAlbertZhao/cc_multi_agent/main/.agents/preference.md.example

echo "==> Creating preference.md from template..."
cp .agents/preference.md.example .agents/preference.md

echo "==> Adding .agents runtime files to .gitignore..."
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
echo ""
echo "Files added to: $(pwd)"
echo "Edit .agents/preference.md for your environment settings."
echo "Review .gitignore additions if needed."
echo ""

claude

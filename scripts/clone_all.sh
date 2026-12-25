#!/usr/bin/env bash
# Clone the eight portfolio repositories side by side so their optional
# sibling extras resolve. Usage: scripts/clone_all.sh [target-directory]
set -euo pipefail

owner="alpeshrocks"
target="${1:-..}"

repos=(
  agent-eval-harness
  coding-agent-from-scratch
  fpga-toolchain-mcp
  durable-agent-orchestrator
  pytorch-gpt-tool-calling
  agentic-rag-ablation-benchmark
  agent-memory-system
  prompt-injection-redteam-guardrails
)

mkdir -p "$target"
for repo in "${repos[@]}"; do
  if [ -d "$target/$repo/.git" ]; then
    echo "present: $repo"
  else
    git clone "https://github.com/$owner/$repo" "$target/$repo"
  fi
done

echo "Done. In any repository: make setup && make check"

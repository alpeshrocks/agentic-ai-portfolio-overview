#!/usr/bin/env bash
# Create the nine GitHub repositories and push the local history.
#
# Requirements: the GitHub CLI (`brew install gh`, then `gh auth login`), and
# the nine folders side by side in the parent of this repository, each with
# its commits on `main`.
#
# Usage:
#   scripts/publish.sh            # public repositories
#   scripts/publish.sh --private  # private repositories (the integration
#                                 # workflows then need access to the siblings)
#   scripts/publish.sh --dry-run  # print what would be done
#
# The harness is published first because every other repository's
# integration workflow checks it out.
set -euo pipefail

visibility="--public"
dry_run=0
for arg in "$@"; do
  case "$arg" in
    --private) visibility="--private" ;;
    --dry-run) dry_run=1 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

command -v gh >/dev/null || { echo "The GitHub CLI (gh) is not installed." >&2; exit 1; }

expected_owner="alpeshrocks"
owner="$(gh api user --jq .login)"
if [ "$owner" != "$expected_owner" ]; then
  echo "Signed in as '$owner' but the READMEs link to '$expected_owner'." >&2
  echo "Sign in as '$expected_owner' or update the links before publishing." >&2
  exit 1
fi

root="$(cd "$(dirname "$0")/../.." && pwd)"

# name|description|comma-separated topics
repos=(
  "agent-eval-harness|Run any agent against a task suite, score it with confidence intervals, and track regressions between runs.|llm-evaluation,ai-agents,evals,benchmark,python"
  "coding-agent-from-scratch|A terminal coding agent written from scratch: hand-written loop, typed tools, sandbox, compaction and a verification gate. No agent framework.|ai-agents,coding-agent,llm,mcp,python"
  "fpga-toolchain-mcp|Model Context Protocol server for open-source FPGA tools: lint, simulate, synthesise and place-and-route with typed results.|mcp,model-context-protocol,fpga,verilog,yosys,nextpnr"
  "durable-agent-orchestrator|Hand-written durable execution engine for multi-agent workflows: checkpoints, idempotent side effects, retries and human gates.|ai-agents,durable-execution,workflow-engine,multi-agent,python"
  "pytorch-gpt-tool-calling|A GPT in plain PyTorch with hand-written BPE, rotary embeddings, key-value cache, LoRA, quantisation and schema-constrained tool calling.|transformer,gpt,pytorch,lora,constrained-decoding,tool-calling"
  "agentic-rag-ablation-benchmark|Agentic retrieval over open FPGA tool documentation, with every retrieval stage measured in one ablation table.|rag,retrieval,information-retrieval,evals,fpga,python"
  "agent-memory-system|Long-term memory for agents with explicit write, recall and forget policies over Markdown, vector and graph back ends.|ai-agents,agent-memory,llm,mcp,python"
  "prompt-injection-redteam-guardrails|Prompt-injection evaluation suite and guardrails toolkit: paired scenarios on mock tools and a reproducible defence matrix.|prompt-injection,ai-safety,ai-agents,guardrails,evals"
  "agentic-ai-portfolio-overview|Overview of an eight-repository agentic AI and LLM engineering portfolio: master plan, integration contract and shared standards.|portfolio,ai-agents,llm"
)

for entry in "${repos[@]}"; do
  IFS='|' read -r name description topics <<<"$entry"
  dir="$root/$name"

  if [ ! -d "$dir/.git" ]; then
    echo "skip $name: $dir is not a Git repository" >&2
    continue
  fi
  if [ -z "$(git -C "$dir" rev-parse --verify --quiet HEAD)" ]; then
    echo "skip $name: no commits yet" >&2
    continue
  fi
  if [ -n "$(git -C "$dir" status --porcelain)" ]; then
    echo "skip $name: uncommitted changes" >&2
    continue
  fi

  if [ "$dry_run" -eq 1 ]; then
    echo "would create $owner/$name ($visibility) and push main"
    continue
  fi

  if gh repo view "$owner/$name" >/dev/null 2>&1; then
    echo "exists: $owner/$name (pushing)"
    git -C "$dir" remote get-url origin >/dev/null 2>&1 \
      || git -C "$dir" remote add origin "https://github.com/$owner/$name.git"
    git -C "$dir" push -u origin main
  else
    gh repo create "$owner/$name" "$visibility" --source "$dir" --remote origin \
      --description "$description" --push
  fi

  topic_flags=()
  IFS=',' read -ra topic_list <<<"$topics"
  for topic in "${topic_list[@]}"; do
    topic_flags+=(--add-topic "$topic")
  done
  gh repo edit "$owner/$name" "${topic_flags[@]}"
done

if [ "$dry_run" -eq 1 ]; then
  echo "Dry run only: nothing was created or pushed."
else
  echo "Published. Pin the eight project repositories on the profile page."
fi

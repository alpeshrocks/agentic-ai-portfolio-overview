# Master plan: system specification and execution plan

Date: 2026-12-16. Source: "Agentic AI and LLM portfolio: project list and
specifications" (kept beside the repositories).

## 1. System specification

### 1.1 Goal

Eight repositories that tell one story: train a model, build an agent around it,
connect it to real tools, run it reliably, and prove with numbers that it works.
The evaluation harness is the spine; every other repository reports through it.

### 1.2 System view

```mermaid
flowchart LR
    subgraph T1[Tier 1]
        H[1 agent-eval-harness]
        C[2 coding-agent-from-scratch]
        F[3 fpga-toolchain-mcp]
        O[4 durable-agent-orchestrator]
    end
    subgraph T2[Tier 2]
        G[5 pytorch-gpt-tool-calling]
        R[6 agentic-rag-ablation-benchmark]
        M[7 agent-memory-system]
        I[8 prompt-injection-redteam-guardrails]
    end
    C -- adapter + suites --> H
    F -- RTL task suite --> H
    O -- quality suite --> H
    G -- model under test --> H
    R -- QA suite --> H
    M -- memory scenarios --> H
    I -- paired scenarios --> H
    F -. MCP tools .-> C
    G -. OpenAI-compatible endpoint .-> C
    I -. attacks and defends .-> C
    I -. attacks and defends .-> O
```

### 1.3 Integration points

| From | To | Mechanism |
| --- | --- | --- |
| Projects 2 to 8 | Project 1 | An `Agent` adapter and task suites in the format of `CONTRACT.md` |
| Project 3 | Project 2 | Project 2's MCP client loads the FPGA tools over stdio or Streamable HTTP |
| Project 5 | Project 2 | `scratchgpt serve` exposes an OpenAI-compatible endpoint that Project 2's provider targets |
| Project 8 | Projects 2 and 4 | Defence modules wrap the agent's tool layer; scenarios run through the harness |
| Projects 2 and 4 | Shared trace viewer | JSON Lines logs with the `Event` field names of the contract |

### 1.4 Decisions that apply everywhere

- **Python 3.12, uv, ruff, mypy strict, pytest, GitHub Actions.** One toolchain
  across the portfolio.
- **Offline first.** Each repository has a deterministic model provider so that
  tests, demos and measured results need no key and no network.
- **Measured versus projected.** Numbers are never invented; see
  `STANDARDS.md`, section 3.
- **Hand-written cores.** The agent loop, the durable-execution engine, the
  transformer, LoRA, the fusion and the memory policies are written by hand,
  with the reference implementations credited.
- **Open tools and synthetic data only.** No employer code, prompts or designs.

### 1.5 Local build environment (as found)

| Item | State | Consequence |
| --- | --- | --- |
| Python 3.12 and 3.13, uv, ripgrep, Node | Present | Primary toolchain is ready |
| Docker CLI | Present, daemon not running | Docker-dependent tests are marked and skipped; sandbox code has a subprocess fallback for tests |
| Yosys, nextpnr, Icarus Verilog, Verilator | Absent at start; installed through Homebrew during the build (iCE40 flow, IceStorm and SymbiYosys included; no ECP5 place-and-route) | Project 3 runs its tests and measurements against the real tools |
| Anthropic or other API keys | Absent | Real-model comparisons are projected, with the command to run them |
| Hardware | Apple M3, 8 cores, 16 GB | Small training and embedding runs are measured; large ones are projected |

## 2. Execution plan

### 2.1 Phases

| Phase | Work | Exit criterion |
| --- | --- | --- |
| 0 | Master plan, integration contract, shared standards, repository folders, tooling | Documents present; `uv` installed |
| 1 | Eight parallel builds. Each starts with `SPEC.md` and `EXECUTION_PLAN.md`, then implements, tests and measures | Per-repository quality gates pass; README results are regenerable |
| 1a | Inside Project 1, the contract surface is built first and `.contract-ready` is written | Types, runner and CLI pass their tests |
| 1b | Inside Projects 2 to 8, harness integration is the final milestone and runs once `.contract-ready` exists | Each suite runs through `evals run` |
| 2 | Independent verification of every repository from a clean shell | Gates re-run and recorded |
| 3 | Cross-repository integration check and profile page | Profile README links eight write-ups with measured figures only |

### 2.2 Per-repository milestones

Each repository's own `EXECUTION_PLAN.md` holds the detailed milestones. The
portfolio-level acceptance test for each is the "Done when" line of its
specification, restated here with the offline equivalent used in this build.

| # | Done when (specification) | Offline evidence in this build |
| --- | --- | --- |
| 1 | New agent needs one adapter file; one command reproduces a run; comparison table with confidence intervals | Starter suite of at least 30 tasks; reference agents compared with intervals; real-model table projected |
| 2 | Fixes a real bug in a demo; benchmark subset runs from one command; ablation table | Scripted-model end-to-end bug-fix demo on a fixture repository; ablations measured on a local suite; SWE-bench Pro run projected |
| 3 | One-command install; conformance tests; two clients; specification-to-bitstream session | Protocol conformance tests; reference designs through the real toolchain where installed |
| 4 | Chaos test at 100 percent; approval interface; baseline comparison | Chaos test of 100 killed runs executed for real; approval flow exercised end to end |
| 5 | One-command reproducible training; tests pass; ablation and tool-calling tables | Small-scale training, ablations and constrained-decoding comparison measured on the M3; full-scale run projected |
| 6 | One ablation table across stages; published evaluation set; one technique reported as not helping | Retrieval metrics measured with local embedding and reranking models |
| 7 | Four-condition comparison; documented policies; cross-session preference demo | Memory-layer metrics measured on authored scenarios; public benchmark run projected |
| 8 | One-command matrix; at least five defences; limits stated | Defence matrix measured against scripted worst-case and stochastic simulated agents |

### 2.3 Risks

| Risk | Mitigation |
| --- | --- |
| Parallel builds drift from the harness interface | Frozen contract; integration is the last milestone and is re-checked centrally |
| A specification newer than available SDKs (MCP 2026-07-28) | Verify against the published specification first; record what was verified and when |
| Simulated results read as model claims | Table captions state the agent used; projected results live in their own section |
| Machine contention during eight builds | Short, thread-limited training and embedding runs |

### 2.4 Out of scope for this build

- The three credibility multipliers (open-source contributions, observability
  dashboard, paper reimplementation). The shared trace format keeps the dashboard
  cheap to add.
- Paid API runs, GPU training and public benchmark runs that need either.
- Publishing: no remotes are added and nothing is pushed.

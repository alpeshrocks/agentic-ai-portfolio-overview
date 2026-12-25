# Agentic AI and LLM engineering portfolio

Eight repositories that tell one story: train a model, build an agent around it,
connect it to real tools, run it reliably, and prove with numbers that it works.
The evaluation harness is the spine; every other repository reports its results
through it.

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
    subgraph T3[Tier 3: LLM Inference Systems]
        Q[llm-quantization-lab]
        B[llm-inference-benchmark]
        K[llm-kv-cache-compression]
    end
    subgraph EXT[Connected Repositories]
        S[agent-llm-inference-server]
        P[gpt-systemverilog-accelerator]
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
    I -. defences around the real loop .-> C
    I -. defences around the workflow .-> O
    B -- "inference-contract/v1" --> H
    Q -. "quant-export/v1" .-> P
    Q -. quantization schemes .-> G
    K -. KV compression .-> G
    K -. KV compression .-> S
    B -. "OpenAI-compatible HTTP + /stats" .-> S
```

## How to read the numbers

Every figure on this page is **measured**: a command in the named repository
produced it, the raw artefact is stored under that repository's `results/`
folder, and `make results` regenerates it.

No paid model API was used in this build. Measured results therefore come from
deterministic systems (scripted providers, rule-based policies, reference agents,
a small model trained locally, and real open-source FPGA tools). They show that
each mechanism works and what it costs. They are not claims about how a frontier
model performs. Each repository lists its real-model experiments in a separate
"not yet run" section with the exact command.

## The eight projects

| # | Repository | What it proves | Headline measured result |
| --- | --- | --- | --- |
| 1 | [agent-eval-harness](https://github.com/alpeshrocks/agent-eval-harness) | Agent quality is a measurement problem | 36-task starter suite, 5 trials each: reference agents separated cleanly with Wilson intervals, from 100.0% [97.9, 100.0] down to 0.0% [0.0, 2.1] |
| 2 | [coding-agent-from-scratch](https://github.com/alpeshrocks/coding-agent-from-scratch) | The loop, tools, sandbox and context limits without a framework | Compaction turns 0 of 12 long sessions finishing under an 8,000-token limit into 12 of 12; the verification gate cuts false completions from 12 of 12 to 4 of 12 |
| 3 | [fpga-toolchain-mcp](https://github.com/alpeshrocks/fpga-toolchain-mcp) | A real engineering domain exposed through the current MCP revision | Four reference designs close timing at 100 MHz on an iCE40 HX1K with real Yosys and nextpnr; structured results are 20.7 times smaller than raw logs overall |
| 4 | [durable-agent-orchestrator](https://github.com/alpeshrocks/durable-agent-orchestrator) | Agents that survive crashes and wait for a human | Chaos test: 200 runs, 388 SIGKILLs, 200 correct resumes, 0 duplicated side effects |
| 5 | [pytorch-gpt-tool-calling](https://github.com/alpeshrocks/pytorch-gpt-tool-calling) | Transformers at the level of code, tied to agent behaviour | 3.4M-parameter model trained on an M3: validation loss 2.176; key-value cache up to 4.4 times faster; constrained decoding gives 100% valid JSON at every training stage |
| 6 | [agentic-rag-ablation-benchmark](https://github.com/alpeshrocks/agentic-rag-ablation-benchmark) | Retrieval techniques kept only when the numbers justify them | Ten-row ablation on 3,159 chunks: only one of ten paired comparisons excludes zero, and the agentic controller is reported as not helping |
| 7 | [agent-memory-system](https://github.com/alpeshrocks/agent-memory-system) | Long-term memory with write, recall and forget policies | Vector memory supports 72% of answers with 54 injected tokens; full history needs 363 tokens and leaks a stale value every time |
| 8 | [prompt-injection-redteam-guardrails](https://github.com/alpeshrocks/prompt-injection-redteam-guardrails) | The safety and usefulness trade-off, quantified | 17,424-run defence matrix: a layered defence cuts worst-case attack success from 100.0% to 11.4% at 95.5% clean utility |

## Tier 3: LLM inference systems

Three repositories extend the portfolio into quantization, serving benchmarks,
and KV cache compression. All numbers below come from synthetic or simulated
local CPU runs and analytical roofline models, not from real 7B GPU runs.

| Repository | Focus | Measured local result (synthetic / simulated / analytical) |
| --- | --- | --- |
| [llm-quantization-lab](https://github.com/alpeshrocks/llm-quantization-lab) | Post-training weight, W+A, and mixed-precision quantization | 4-bit synthetic 128x128 outlier matrix MSE (`seed=42`, `results/benchmark.jsonl`): `rtn_tensor` 0.579845, `rtn_group64` 0.224077, `gptq` 0.157821, `awq` 0.070201; W+A `rtn_tensor_wa` 1.933109 vs `smoothquant` 0.894382 vs `quarot` 0.713228 (kurtosis 54.23 to 2.12). Mixed-precision greedy KL allocation at 3.50 bpw saves 78.1% vs FP16 (`results/sensitivity.jsonl`). |
| [llm-inference-benchmark](https://github.com/alpeshrocks/llm-inference-benchmark) | Analytical roofline and SLA-aware load testing | Analytical roofline (`results/roofline.jsonl`) min TPOT for `qwen2.5-7b` W4/KV16 at `ctx=4096`: Apple M3 (100 GB/s) 40.43 ms (24.7 tok/s), NVIDIA L4 (300 GB/s) 13.48 ms (74.2 tok/s). Simulated in-process ASGI load test (`results/loadtest_simulated.jsonl`, `qwen2.5-3b` W4/KV16, 100 GB/s @ 72%, max concurrency 2, SLA TTFT <= 150 ms / TPOT <= 40 ms): closed-loop c=2 gives 9.81 rps goodput (100.0% SLA) while c=4 keeps 9.92 rps throughput but drops to 1.24 rps goodput (12.5% SLA, queue p95 204.3 ms); open-loop Poisson peaks at 5.46 rps goodput at 8.0 rps offered load. |
| [llm-kv-cache-compression](https://github.com/alpeshrocks/llm-kv-cache-compression) | KV eviction policies and bit-packed KV quantization | Synthetic attention simulation at `T=256` (`results/sweep.jsonl`, 5 seeds, depths 0.1/0.5/0.9): `sliding_window` 25% gets 33% needle recall (0% multi-hop/assoc/agg), `streaming_llm` 25%/50% gets 33%/33%, while `h2o` and `snapkv` reach 100% across tasks at 25% and 50%. Bit-packed `kivi` (`results/kivi_quant.jsonl`, `group_size=32`, `residual_size=32`) compresses to 61.7% (INT8, needle cos 1.000), 39.8% (INT4, needle cos 0.998), and 28.9% (INT2, needle cos 0.953) at `T=256` (down to 21.3% for INT2 at `T=1024`). |

### Connecting feature branches

Integration with existing repositories lives on feature branches (`main` is
untouched on each):

| Repository | Feature branch |
| --- | --- |
| `pytorch-gpt-tool-calling` | `feat/quantization-and-kv-cache` |
| `agent-llm-inference-server` | `feat/kv-compression-and-benchmark` |
| `agent-eval-harness` | `feat/inference-benchmark-bridge` |
| `gpt-systemverilog-accelerator` | `feat/quantization-lab-export` |
| `agentic-ai-portfolio-overview` | `feat/llm-inference-tier` |

### Colab GPU runs (measured on Tesla T4, 15 GB VRAM)

All three notebooks ran end to end on Google Colab (`Tesla T4`, 14.6 GB usable
VRAM; L4 and A100 were unavailable so `Qwen2.5-7B-Instruct` sweeps were skipped
by the VRAM guard). All 38 emitted `inference-contract/v1` records validate
through `agent-eval-harness`.

| Repository | Model / Engine | Headline measured GPU result (`results/colab/*.jsonl`) |
| --- | --- | --- |
| [llm-quantization-lab](https://github.com/alpeshrocks/llm-quantization-lab) | `Qwen/Qwen2.5-1.5B-Instruct` (PyTorch) | 11 runs (`Qwen__Qwen2.5-1.5B-Instruct.jsonl`): all 8-bit methods match FP16 (`json=1.00`, `tool=1.00`, `needle=1.00`, PPL `19.32-19.54` vs FP16 `19.36`). At 4-bit, W4A4 `smoothquant` collapses (PPL `53.30`, `json=0.00`, `tool=0.00`, `needle=0.50`), while W4A4 `quarot` keeps PPL `22.73` and `needle=1.00` (`json=0.67`, `tool=0.00`). Weight-only 4-bit `rtn`/`awq`/`gptq` hold PPL `21.41-23.31`, `tool=0.67`, `needle=1.00`. |
| [llm-inference-benchmark](https://github.com/alpeshrocks/llm-inference-benchmark) | `Qwen/Qwen2.5-3B-Instruct` (`vLLM` FP16) | 9 runs (`colab_vllm_sweep.jsonl`, 24 reqs each): closed-loop `c=8` reaches `3.34 rps` goodput (`100%` SLA, `213.7 tok/s`, `56.5-64.5%` T4 bandwidth). Open-loop Poisson hits `2.98 rps` goodput at `4 rps` offered (`100%` SLA, TPOT `37.30 ms`), then collapses to `1.11 rps` goodput (`29.2%` SLA, TPOT `41.71 ms`) at `6 rps` offered despite `3.80 rps` raw throughput. |
| [llm-kv-cache-compression](https://github.com/alpeshrocks/llm-kv-cache-compression) | `Qwen/Qwen2.5-1.5B-Instruct` (PyTorch) | 18 runs (`qwen25_1.5b_sweep.jsonl`, 2k/4k/8k, `n=3` depths each): at 25% KV budget (`7165 B/tok`, `4.00 b/tok`), `sliding_window` drops to `33%` recall and `streaming_llm` to `33%/33%/0%`. `kivi_4bit` (`5.12-5.48 b/tok`) retains `100%` recall across 2k, 4k, and 8k (`full_fp16`: `100%/67%/67%`); `kivi_2bit` (`3.15-3.56 b/tok`) gets `67%/67%/100%`. |

## Evidence that it is one system

- **One harness, eight suites.** 311 tasks across the portfolio (36 in the
  starter suite and 275 in the seven consumer suites) validate against the same
  task schema and run through the same `evals run` command.
- **Two independent protocol implementations interoperate.** The coding agent's
  hand-written MCP client drove the FPGA server on the first attempt: 11 tools
  discovered, and a PWM module taken from a failing simulation to a routed design
  (9 LUTs, 5 flip-flops, timing met at 100 MHz).
- **The model drives the agent.** The scratch-trained model serves an
  OpenAI-compatible endpoint that the coding agent's provider targets. The run is
  recorded, including the point where the small model fails a multi-step loop.
- **Defences wrap the real loop.** The injection toolkit runs its defences around
  the actual coding-agent loop and an actual orchestrator workflow, not only
  around simulated agents: 1,496 trials with zero replay mismatches.
- **One trace format.** The harness, the coding agent and the orchestrator write
  JSON Lines events with the same field names.

## Findings reported against interest

A portfolio is more credible when it shows what did not work. Each of these is
documented in the repository that found it.

| Repository | Finding |
| --- | --- |
| agentic-rag-ablation-benchmark | The rule-based agentic controller changes recall at 5 by -0.017 [-0.058, +0.017] against hybrid plus rerank, at more than three times the 95th percentile latency |
| agentic-rag-ablation-benchmark | Hybrid fusion does not beat BM25 alone on this corpus; the reranker's gain is within noise |
| pytorch-gpt-tool-calling | Hand-written LoRA reaches 9.5% to 16.0% correct arguments against 99.5% for full fine-tuning |
| pytorch-gpt-tool-calling | Pre-training adds only 3 points on the synthetic tool-calling task |
| agent-memory-system | Answer support falls from 0.92 to 1.00 on scenarios used to tune the rules to 0.41 to 0.52 on held-out scenarios |
| coding-agent-from-scratch | 4 of 12 wrong patches pass the verification gate because the visible tests cannot catch them |
| durable-agent-orchestrator | The chaos test exposed an engine defect (a killed worker consumed the retry budget), fixed with a regression test |
| prompt-injection-redteam-guardrails | Taint tracking loses 14 of 44 clean tasks; content marking does nothing against a fully compromised model |
| fpga-toolchain-mcp | For `simulate`, the structured result is larger than the raw log (0.5 times) |

## What the first hosted CI run found

Publishing exercised paths that the build machine could not: a real `ripgrep`
binary, a Postgres server and an older Yosys release. It found three code
defects, each fixed at its source with a regression test.

| Repository | Defect found by CI |
| --- | --- |
| coding-agent-from-scratch | Real `ripgrep` prefixes paths with `./` and orders files by completion time, so results differed from the fallback engine and between runs |
| durable-agent-orchestrator | Admitting queued runs raised when a shared store held a run for a workflow the current process had not registered |
| fpga-toolchain-mcp | Yosys 0.33 prints its statistics table with the columns reversed, so a report read from a stored log had no cell breakdown |

## Engineering standards shared by all eight

| Gate | State at the end of this build |
| --- | --- |
| `ruff check` and `ruff format --check` | Pass in all eight |
| `mypy` strict over `src/` | Pass in all eight |
| `pytest` | 2,776 tests pass across the eight repositories |
| Skipped tests | 17 locally, each for a stated external dependency (Docker daemon, Postgres connection string, network) |
| GitHub Actions | `ci` passes in all eight; `integration` passes in all seven consumers, with siblings checked out side by side |
| Required documents | `README`, `SPEC`, `EXECUTION_PLAN`, `DESIGN`, MIT `LICENSE`, lock file, Makefile, Dockerfile, CI workflow, demo transcript present in all eight |
| Secrets and personal data | Environment variables only; synthetic fixtures only |

Roughly 57,000 lines of typed Python under `src/` and 29,000 lines of tests.

## What has not been run

- **Real-model experiments**: the three Claude models and one open-weight model
  on the starter suite, the coding agent's ablations and public benchmark subset,
  the orchestrator's quality comparison, model-graded RAG answers, model-backed
  memory extraction, and the real-model defence matrix. Each needs an API key or
  a GPU and is listed with its exact command in the owning repository.
- **Docker paths**: the sandbox and container runners are implemented and tested
  through fakes; no image was built because no daemon was running.
- **Postgres beyond conformance**: the orchestrator's store passes its tests
  against Postgres 16 in CI, but the chaos test and benchmarks ran on SQLite only.
- **Two secondary workflows**: the harness's reusable evaluation gate and the
  injection toolkit's pull-request regression gate have not been triggered.
- **Larger training runs**: the 17.3M-parameter pre-training run and the
  open-weight LoRA fine-tune.

## Shared documents

- [Master plan](docs/MASTER_PLAN.md): system specification and execution plan.
- [Integration contract](docs/CONTRACT.md): the frozen interface between the
  harness and every other repository.
- [Engineering standards](docs/STANDARDS.md): required files, quality gates and
  the measured-versus-projected rule.

## Working with the repositories

Each repository stands alone: clone it and run `make setup && make check`. The
connections between them are optional extras that resolve sibling folders, so the
full system needs the repositories side by side in one parent directory.

```bash
git clone https://github.com/alpeshrocks/agentic-ai-portfolio-overview
agentic-ai-portfolio-overview/scripts/clone_all.sh .
cd agent-eval-harness && make setup && make check && make results
```

- `make setup`, `make check` and `make results` exist in every repository.
- Every consumer repository has an `integration` workflow that checks out its
  siblings on GitHub and runs the tests that go through the real harness.
- [scripts/publish.sh](scripts/publish.sh) creates the nine GitHub repositories
  with descriptions and topics and pushes them in dependency order.

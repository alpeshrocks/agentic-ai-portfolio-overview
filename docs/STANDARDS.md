# Shared engineering standards

These standards apply to all eight repositories so that the portfolio reads as the
work of one disciplined engineer. They refine the "Shared standards for every
repository" section of the portfolio specification.

## 1. Required files

| File | Content |
| --- | --- |
| `README.md` | In this order: one-sentence description, results table, demo transcript, architecture diagram (Mermaid), quick start, design decisions, limitations, roadmap |
| `SPEC.md` | Purpose, scope, functional requirements (numbered), non-functional requirements, interfaces, data models, acceptance tests mapped to "Done when" |
| `EXECUTION_PLAN.md` | Ordered milestones with deliverables, verification command per milestone, risks and mitigations, and a status column that reflects what was actually completed |
| `DESIGN.md` | Alternatives considered, trade-offs, what would change with more time |
| `LICENSE` | MIT; copyright holder is the output of `git config --global user.name`, year 2026 |
| `pyproject.toml`, `uv.lock`, `.python-version` | Python 3.12, hatchling build backend, `src/` layout, pinned lock file |
| `Makefile` | `setup`, `lint`, `typecheck`, `test`, `check` (all three gates), `results` (regenerates every measured number), `demo` |
| `Dockerfile`, `.dockerignore` | Reproducible runtime image based on a slim Python 3.12 image with uv |
| `.env.example`, `.gitignore` | Environment variables only; no secrets in the tree |
| `.github/workflows/ci.yml` | ruff, mypy and pytest on push and pull request, using `astral-sh/setup-uv` |
| `.pre-commit-config.yaml` | ruff, ruff-format, and gitleaks secret scanning |
| `results/` | Machine-generated artefacts behind every measured number in the README |
| `docs/demo.txt` | Captured terminal transcript of the offline demo |

## 2. Quality gates

All of the following must pass before a repository is called finished, and the
exact commands and counts are reported:

- `uv run ruff check .` and `uv run ruff format --check .`
- `uv run mypy` in strict mode over `src/`
- `uv run pytest` with a meaningful suite: unit tests for every module, at least
  one end-to-end test, and property or edge-case tests for parsers and state
  machines. Tests requiring Docker, a network or an external tool are marked
  (`docker`, `network`, `toolchain`, `integration`) and skip cleanly when the
  dependency is absent.

## 3. Results integrity

This is the most important rule in the portfolio.

- Every number shown in a README or document is either **Measured** or
  **Projected**, and the two never share a table.
- **Measured** means a command in the repository produced it in this build, the
  raw artefact is stored under `results/`, and `make results` regenerates it. The
  README states the exact conditions (which agent or model, which suite, how many
  trials, which hardware).
- **Projected** means the experiment needs paid API access, a GPU or many hours.
  Projected values sit in a separate section titled "Projected results (not yet
  measured)", each with the reasoning behind the estimate and the exact command
  that will produce the real value. Prefer leaving a cell as "not yet run" to
  inventing a precise figure.
- Results obtained with scripted, rule-based or simulated models are labelled as
  such in the table caption. They validate the system and its statistics; they do
  not claim anything about a real model.
- Every repository documents at least one real failure case observed during the
  build.

## 4. Code standards

- Typed Python 3.12 (`from __future__ import annotations` not required), Pydantic
  v2 for data crossing a boundary, `Protocol` for interfaces, dataclasses for
  internal values.
- Small modules with one responsibility; no module above roughly 400 lines
  without a reason.
- Errors that a model must act on are returned as structured data, not raised.
- No shell string interpolation of model-supplied or user-supplied values; pass
  argument vectors.
- Deterministic by default: fixed seeds, injected clocks and random sources in
  anything that is tested.
- Logging through the standard `logging` module; no print statements outside CLI
  entry points.
- No placeholders of any kind: no TODO or FIXME markers, no stub functions, no
  "your-username", no lorem ipsum, no empty test bodies.
- Docstrings explain why, not what. Comments are rare and useful.

## 5. Claude API usage

Read the bundled `claude-api` skill before writing any Anthropic client code
(invoke the skill, then read `python/claude-api/README.md` and
`python/claude-api/tool-use.md` under its base directory). The points that most
often go wrong:

- Use the official `anthropic` SDK. Default model `claude-opus-5-5`.
- `thinking={"type": "adaptive"}`; never `budget_tokens`; never `temperature`,
  `top_p` or `top_k` on current models.
- Effort goes in `output_config={"effort": ...}`.
- No forced `tool_choice` (`any` or `tool`); use `auto` with `strict: true` tools.
- No assistant prefill; use `output_config.format` for structured output.
- Always inspect `stop_reason` (including `refusal`, `max_tokens`, `pause_turn`)
  before reading content.
- Append `response.content` unchanged to the history; return every
  `tool_result` of a turn in one user message; failed tools return
  `is_error: true`.
- Use prompt caching with a stable prefix (tools, system, then messages) and
  verify with `usage.cache_read_input_tokens`.
- Catch typed SDK exceptions from most to least specific; rely on the SDK's
  built-in retries rather than a hand-written retry loop around the client.

## 6. Security and data

- Synthetic fixtures only. No real personal data, resumes, contact details or
  scraped content anywhere in the tree.
- Secrets come from environment variables and are never logged.
- Untrusted input (model output, tool arguments, fetched documents) is validated
  before use and confined to a workspace directory.
- Third-party code and datasets are credited in the README with their licences.

## 7. Git

- `git init -b main` in the repository folder. Do not commit; the owner reviews
  and commits. Do not add a remote and do not push.
- `.gitignore` excludes virtual environments, caches, run outputs that are not
  results artefacts, model weights and downloaded corpora.

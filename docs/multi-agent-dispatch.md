# Multi-Agent Dispatch

English · [简体中文](multi-agent-dispatch.zh-CN.md)

**How one orchestrator routes a task across domain agents — with deterministic rules, not model judgment.**

Heavy Coding gates a single delegated session. This layer answers a different question: *when a task touches more than one domain, who does the work, and how do the agents coordinate?*

## The problem

An orchestrator agent asked "should I delegate this?" will eventually answer from vibes. Vibes drift: the same task gets dispatched on Monday and self-handled on Friday. The fix is to make the dispatch decision a **deterministic rule** — path match in, domain out, exit code as the verdict.

## The mechanism

Three layers, each testable on its own:

### 1. Service registry (routing)

Each domain agent registers itself at startup:

```python
registry.register(ServiceInfo(
    id="skim",
    name="skim",
    capabilities=["Ozon", "listing", "product cards"],
    metadata={"roots": ["I:/SkuForge"]}
))
```

Routing is a normalized path-prefix match (`\\` → `/`, lowercased) against every agent's `roots`. **No path matches any registered root → refuse to route (fail-closed).** No confidence thresholds, no semantic similarity — a threshold you can't justify with evidence is a threshold you invented.

Why a registry instead of a config file? Both were tested and passed. The registry wins because **new agents need no config edit**: `register()` at startup and the router picks them up immediately. Config-file-driven routing was tested and works, but every new domain is a manual edit — a step that gets skipped at 2am.

### 2. Cross-domain detection (sub-cards)

Task description is scanned against per-domain marker lists (deterministic substring match, no thresholds):

```python
CROSS_DOMAIN_MARKERS = {
    "skim":  ["Ozon", "listing", "product card", "1688"],
    "trade": ["trading", "exchange", "K-line", "backtest"],
    "pixel": ["pixel art", "sprite", "animation"],
}
```

Primary domain leads; cross-domain needs become **sub-cards** (`--parent <primary-card>`), not extra sessions. The sub-card consults, the primary card implements.

### 3. Dependency gating (Kanban-native)

The Kanban board enforces the ordering. A sub-card with a parent that isn't done sits in `dependency_wait`:

```
status: todo
events:
  dependency_wait {'reason': 'parent_not_done', 'parent': 't_16fd3d33'}
```

When the parent completes, the child auto-promotes and its agent is spawned. **No custom scheduler needed** — the gate is the board's own state machine.

## Conflict handling

Two agents editing the same file is a merge problem, not a conversation problem.

- **Design partitioning**: sub-cards get disjoint file ownership (checked at card creation).
- **Worktree isolation**: each card gets its own git worktree/branch.
- **Merge-time resolution**: standard `git merge`; conflicts resolved on merge, primary domain wins.

Tested with a real content conflict (`CONFLICT (content): Merge conflict in api.py`, `UU api.py`) — 4/4 scenarios passed.

## Verified run (real task, 2026-12-22)

Task: *"Revise Ozon product card description, needs trading API spec"*

| Step | Result |
|---|---|
| Route `I:/SkuForge/src/listing.py` | `skim` |
| Cross-domain detection | `trade` |
| Primary card `t_16fd3d33` (skim) | created, dispatched |
| Sub-card `t_e89db538` (trade, `--parent`) | `dependency_wait` |
| Primary done | child auto-unlocks, trade agent spawned |
| Sub-card done | full chain complete (03:52–03:57) |

## Exit codes at a glance

| Check | Pass | Fail |
|---|---|---|
| Route match | `rc=0`, domain id printed | `rc=1`, no registered root matched |
| Sub-card gating | `dependency_wait` while parent open | child promoted early = gate broken |
| Registry test suite | `rc=0`, 4/4 | any assertion fails |
| Full chain | both cards `done` | any card stuck ≠ expected |

## What this does NOT do

- It does not replace Heavy Coding's gates — those verify a *single* task's artifacts. This layer only decides *who gets the task*.
- It does not use semantic similarity for routing. Deterministic rules only; embeddings were tested and rejected for the same reason invented thresholds were: untestable failure modes.
- It does not allow sub-cards to spawn their own sub-cards (recursion guard).
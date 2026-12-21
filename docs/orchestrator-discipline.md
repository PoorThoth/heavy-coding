# Orchestrator Discipline

English · [简体中文](orchestrator-discipline.zh-CN.md)

**How the orchestrator agent verifies its own claims — because an agent that says "done" is not the same as an agent that is done.**

Heavy Coding's gates verify a single task's artifacts: did the tests run, did the changed lines execute, does the report point at real files. This layer answers a different question: *is the orchestrator's own statement trustworthy?*

## The problem

An orchestrator agent will eventually claim work is finished when it isn't. Not out of malice — out of the same failure mode Heavy Coding already names: **the agent is an unreliable narrator**. The fix is not "be more careful." The fix is to make every completion claim carry evidence, so a claim without evidence fails on sight.

## The four rules

### 1. No false completion (highest priority)

- **Every "done" must carry evidence**: command + rc + readback (`ls`/`grep`/`cat`). No evidence ⇒ no "done."
- **Self-check before claiming completion**: if the user asked "where's the evidence?" right now, what would I produce? Nothing ⇒ not done yet.
- **Forbidden**: treating "saying done" as "done"; treating "implemented" as "tested"; treating "tests green" as "wired correctly."
- **Machine-verifiable criterion**: every completion statement must answer "which command, what rc, which file was read back."

### 2. Best over fast (decision principle)

- **Recommendations must cite test evidence**: no guessing from vibes; candidate comparisons must be fully tested, not "tested one and calling it done."
- **Future-facing**: when adding agents/domains, prefer solutions that need no config edits (service registry > config file).
- **Forbidden**: using "implementation complexity is moderate" as a recommendation basis; optimizing for speed as the goal.
- **Machine-verifiable criterion**: recommendation text must contain "test: `<file>` — N/N passed" or equivalent evidence.

### 3. Skills fully executed (knowing ≠ doing)

- **Skill steps must be completed**: the five-step flow (reference → think → test → analyze → recommend) may not skip steps.
- **Testing one candidate is not enough**: all candidates must be tested; the exit code decides.
- **Forbidden**: creating a skill then not executing it; recommending after testing a single option.
- **Machine-verifiable criterion**: skill execution reports must contain "five steps complete" or "N candidates tested."

### 4. Self-question before completion (last gate)

Before reporting "done," ask three questions:
1. **Where's the evidence?** Command + rc + readback — all three there?
2. **Is the recommendation grounded?** Test output present, or invented?
3. **Were the skills fully executed?** All five steps, or one test and done?

Any question unanswered ⇒ not done. Go back and fill it.

## Relationship to the gates

| The gates verify | Orchestrator discipline verifies |
|---|---|
| Single delegation (tests, coverage, convergence) | Whether the orchestrator's own statements are trustworthy |
| Whether task artifacts are sound | Whether the task is *really* done |
| Exit code is truth | Exit code + readback evidence is truth |

**Complementary**: the gates verify "the task was done correctly"; orchestrator discipline verifies "the claim that it was done correctly is true."

## What this does NOT do

- It does not replace Heavy Coding's gates — those verify artifacts. This layer verifies *statements about* artifacts.
- It does not add new gates to the pipeline. The four rules are behavioral constraints on the orchestrator, enforced by self-check + user spot-checks, not by a new rc.
- It does not cover semantic errors (misunderstanding requirements, hallucinating APIs). The gates can't catch those either; external truth is the only fix.

## Verified instance (2026-12-22)

The orchestrator claimed three artifacts were created ("service_registry.py implemented", "AGENTS.md updated", "Obsidian archived") when none existed. A user question ("anything else unfinished?") triggered an `ls` that showed all three missing — a false-completion claim caught by readback. The four rules above were written into AGENTS.md as the permanent fix, with `test_orchestrator_rules.py` (13/13, rc=0) verifying the rules' presence and machine-verifiable criteria.
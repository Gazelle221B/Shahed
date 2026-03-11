---
name: autonomous-dev
description: Autonomous dev workflow
activation: on_demand
---
# Workflow
Execute Phase 1-6 for the given Intent using claude-code and codex-cli MCP tools.
Phase 1: Generate README.md, CLAUDE.md via claude-code.
Phase 2: Generate specs (requirements.md, design.md, tasks.md, tasks.json) via claude-code.
Phase 3: Generate evals.md via claude-code.
Phase 4: Run ~/ralph-loop.sh <project_dir> via claude-code. Review with codex-cli.
Phase 5: Run tests/typecheck/lint via claude-code. Score with codex-cli.
Phase 6: Report results. Commit on approval.

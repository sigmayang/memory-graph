---
description: Disable memory-graph for the current project — removes the .enabled flag and the knowledge block from CLAUDE.md.
allowed-tools: [Bash, Read, Edit]
---

# /memory-graph off — Disable tracking

Disable memory-graph auto-tracking for this project. Existing data files are preserved.

## Process

Ask the user to confirm first. If confirmed:

1. Remove the enable flag:
```bash
rm .claude/memory-graph/.enabled
```

2. Clean up CLAUDE.md — Read `.claude/CLAUDE.md`, find the `<!-- memory-graph:start -->` ... `<!-- memory-graph:end -->` block, Edit to remove it (keep the rest of the file intact).

3. Report:
- Auto-tracking is off
- Knowledge block removed from CLAUDE.md
- Data preserved at `.claude/memory-graph/`
- `/memory-graph on` to re-enable and restore the CLAUDE.md injection

---
description: Enable memory-graph for the current project — creates the .enabled flag so hooks start tracking.
allowed-tools: [Read, Bash, Edit]
---

# /memory-graph on — Enable tracking

Enable memory-graph auto-tracking for this project.

## Process

```bash
mkdir -p .claude/memory-graph && touch .claude/memory-graph/.enabled
```

If `.claude/memory-graph/knowledge-graph.md` already exists:
- Read it
- Read `.claude/CLAUDE.md` (if exists)
- Insert/update the marked block: `<!-- memory-graph:start -->` ... `<!-- memory-graph:end -->` with the knowledge graph content
- If CLAUDE.md doesn't exist, create it with just the block
- Summarize what has been tracked so far

If nothing exists yet, suggest `/memory-graph-init`.

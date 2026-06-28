# memory-graph

Auto-build a project knowledge graph and visual mind map from every Claude Code session.

<img width="100%" alt="screenshot" src="https://img.shields.io/badge/Claude%20Code-plugin-blue" />

## What it does

- **Auto-extracts** decisions, file changes, bugs, and risks from every session
- **Injects into CLAUDE.md** — every new session starts with full project awareness
- **Publishes an interactive SVG mind map** via the Artifact tool — open in browser, keep visible
- **Tracks project evolution** — trace how your project was built, conversation by conversation

## Install

```bash
git clone https://github.com/sigma-yang/memory-graph.git ~/.claude/skills/memory-graph
```

Restart Claude Code. The plugin loads automatically.

## Usage

In any project, run:

```
/memory-graph-init
```

This scans all past session transcripts, extracts knowledge, generates the knowledge graph and mind map, injects context into your project's `.claude/CLAUDE.md`, and opens the mind map in your browser.

After initialization, every session with code changes is auto-summarized (via `Stop` hook). No manual action needed.

### Commands

| Command | Description |
|---------|-------------|
| `/memory-graph-init [--force]` | One-click initialize from all past sessions |
| `/memory-graph on` | Enable auto-tracking (injects into CLAUDE.md) |
| `/memory-graph off` | Disable auto-tracking (removes from CLAUDE.md) |
| `/mindmap` | Show or regenerate the mind map |

## How it works

```
Session Start → CLAUDE.md loads project knowledge graph
Session runs  → Claude works with full context
Session ends  → Stop hook triggers → Claude summarizes
              → Updates knowledge graph + decisions log + mind map + CLAUDE.md
Next session  → Everything is up to date
```

## Requirements

- Claude Code with claude.ai login (required for the Artifact tool)
- macOS / Linux

## Project data (per-project)

```
<project>/.claude/memory-graph/
├── knowledge-graph.md            # Full knowledge graph
├── decisions-log.md              # Time-ordered session log
├── mindmap.html                  # SVG mind map
├── .artifact-url                 # Stable Artifact URL
└── .enabled                      # Enable flag
```

## License

MIT

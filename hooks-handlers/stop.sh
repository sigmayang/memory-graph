#!/usr/bin/env bash
# memory-graph: Stop hook
# Blocks session exit when there are unsummarized project changes,
# feeding a knowledge-extraction prompt back to Claude.
set -euo pipefail

HOOK_INPUT=$(cat)
SESSION_ID=$(echo "$HOOK_INPUT" | python3 -c "import json,sys; print(json.load(sys.stdin).get('session_id',''))")
TRANSCRIPT_PATH=$(echo "$HOOK_INPUT" | python3 -c "import json,sys; print(json.load(sys.stdin).get('transcript_path',''))")

INSIGHT_DIR="${CLAUDE_PROJECT_DIR}/.claude/memory-graph"
LAST_SUMMARY_FILE="${INSIGHT_DIR}/.last-summary"

mkdir -p "$INSIGHT_DIR"

# not enabled?
if [ ! -f "${INSIGHT_DIR}/.enabled" ]; then exit 0; fi

if [ -f "$LAST_SUMMARY_FILE" ]; then
  LAST_ID=$(cat "$LAST_SUMMARY_FILE")
  if [ "$LAST_ID" = "$SESSION_ID" ]; then exit 0; fi
fi

KG_FILE="${INSIGHT_DIR}/knowledge-graph.md"
if [ -f "$KG_FILE" ]; then
  NOW=$(date +%s)
  KG_MTIME=$(stat -f %m "$KG_FILE" 2>/dev/null || stat -c %Y "$KG_FILE" 2>/dev/null || echo "0")
  if [ $((NOW - KG_MTIME)) -lt 120 ]; then exit 0; fi
fi

TOOL_COUNT="0"
if [ -f "$TRANSCRIPT_PATH" ]; then
  TOOL_COUNT=$(grep -cE '"tool_name"\s*:\s*"(Write|Edit|MultiEdit|NotebookEdit)"' "$TRANSCRIPT_PATH" 2>/dev/null || echo "0")
fi
BASH_COUNT="0"
if [ -f "$TRANSCRIPT_PATH" ]; then
  BASH_COUNT=$(grep -cE '"tool_name"\s*:\s*"Bash"' "$TRANSCRIPT_PATH" 2>/dev/null || echo "0")
fi
if [ "$TOOL_COUNT" = "0" ] && [ "$BASH_COUNT" = "0" ]; then exit 0; fi

export SESSION_ID TRANSCRIPT_PATH INSIGHT_DIR CLAUDE_PLUGIN_ROOT

python3 << 'PYEOF'
import json, os

session_id = os.environ["SESSION_ID"]
transcript_path = os.environ["TRANSCRIPT_PATH"]
insight_dir = os.environ["INSIGHT_DIR"]
plugin_root = os.environ.get("CLAUDE_PLUGIN_ROOT", "")

reason = f"""## Session Summary (memory-graph)

Read `{transcript_path}` and extract the knowledge that matters.

### Extract

**1. Decisions & rationale**
What did we decide? What were the alternatives? Why this choice?

**2. File changes as consequences**
What files changed? Link each to the decision that drove it.

**3. Open issues, bugs fixed, ideas explored**

### Update these files

**`{insight_dir}/knowledge-graph.md`** — update the relevant sections with new findings.

**`{insight_dir}/decisions-log.md`** — append ONE entry:
```
### <date> — <one-line session intent>
- **决策：** <each with rationale>
- **文件变更：** <files + why>
- **遗留：** <open issues>
```

**`.claude/CLAUDE.md`** — sync the updated knowledge-graph.md into the marked block:
- Read the file. Find the `<!-- memory-graph:start -->` ... `<!-- memory-graph:end -->` block.
- If found: Edit to replace the content between markers with the updated knowledge-graph.md content.
- If not found: append `\\n<!-- memory-graph:start -->\\n<knowledge-graph.md content>\\n<!-- memory-graph:end -->` at the end.

**`{insight_dir}/mindmap.html`** — Edit the existing HTML file:
1. Find `<script id="data">` — that JSON drives everything.
2. Add new knowledge under existing domain branches. Create a new first-level branch only if truly new domain.
3. Every new leaf node MUST have \\n subtitle (rationale + session date).
4. New decisions go under the module branch they belong to — never create a standalone "decisions" branch.
5. File changes as children of the decision/module that caused them.
6. Only modify the JSON in `<script id="data">`. NEVER touch CSS, JS, or SVG.

If mindmap.html doesn't exist yet, first copy template:
```bash
cp {plugin_root}/templates/mindmap.html {insight_dir}/mindmap.html
```
then Edit to replace PROJECT_NAME and fill the data JSON.

### Publish

Call `Artifact`: file_path=`{insight_dir}/mindmap.html`, favicon="🧠", label=today.
If `{insight_dir}/.artifact-url` exists pass as `url` to redeploy.

Save URL → `{insight_dir}/.artifact-url`.
Write `{session_id}` → `{insight_dir}/.last-summary`."""

output = {"decision":"block","reason":reason,"systemMessage":"📊 memory-graph: Extracting knowledge from this session..."}
print(json.dumps(output, ensure_ascii=False))
PYEOF
exit 0

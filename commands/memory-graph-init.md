---
description: One-click initialize the MemoryGraph knowledge graph — parse all past session transcripts, extract knowledge, generate the knowledge graph and mind map, and publish via the Artifact tool.
argument-hint: [--force]
allowed-tools: [Read, Glob, Grep, Bash, Write, Edit, WebFetch, Artifact]
---

# /memory-graph-init — 一键初始化项目图谱

使用 `--force` 覆盖已有数据。

## Step 1: 检查已有数据

Read `.claude/memory-graph/knowledge-graph.md` → 有实质内容且无 `--force` → 跳过。否则继续。

## Step 2: 发现所有历史对话

```bash
PROJECT_SLUG=$(echo "$CWD" | sed 's|/|--|g')
ls ~/.claude/projects/"$PROJECT_SLUG"/ 2>/dev/null
```

## Step 3: 精读每个 transcript

逐段读每个 `.jsonl`（最多 30 个），提取：**对话意图**、**决策及理由**、**文件变更**、**遗留/风险**。

## Step 4: 归纳分类（关键）

⚠️ **分类质量决定图谱质量。** 不要用固定模板。

**硬规则：**
- 一级分支必须**互斥**：一个知识点只放一个分支，不能这边放了那边也提
- 不能出现「其他」「杂项」这种兜底分类
- 决策必须**挂在它所属的模块分支下**，不要单独建「💡 关键决策」分支
- 如果有 3 个以上已废弃/已搁置的模块 → 单独建一个分支放，不要混在活跃代码里
- 分支命名：建议用中文描述 + emoji 前缀，如「🗺️ 架构」「⚠️ 风险」「📦 已废弃」

**归纳思路：** 问自己——读完所有对话，这个项目自然裂变成哪几个领域？各领域之间是否有清晰界限？

## Step 5: 写 knowledge-graph.md 和 decisions-log.md

## Step 6: 生成 mindmap.html

### 6a. 复制模板

```bash
cp ${CLAUDE_PLUGIN_ROOT}/templates/mindmap.html .claude/memory-graph/mindmap.html
```

### 6b. 构建 JSON 数据

**硬规则：**
- 树深度 **3-4 层**，不要全扁平（全塞一层）也不要一层只有一个节点（过度嵌套）
- **每个叶子节点必须有 `\n` 副标题**，包含一句话理由 + 对话日期，不允许只有标题没有副标题
- 各分支的内部**分组风格一致**（比如都按「主题」分组，不要这边按时间、那边按功能）
- `style` 字段不需要写（颜色自动分配）

**反面例子（不要这样写）：**
```json
{ "topic": "前后端分离" }
{ "topic": "贴纸模式" }
```
→ 太短，没上下文，看到的人不知道这是什么。

**正面例子：**
```json
{ "topic": "前后端分离\n— Express API + React SPA，通过 fetch 通信 · 对话 6/24" }
{ "topic": "贴纸模式\n— 贴纸墙首页默认模式，自由拖拽排列贴纸 · 对话 6/25" }
```

### 6c. 用 Edit 工具只改两处

1. `<title>PROJECT_NAME — Memory Graph</title>` → 换实际项目名
2. `<script id="data">` 里的 JSON → 换成你的 JSON

**绝不修改 HTML/CSS/JS 的任何其他部分。**

## Step 7: 注入 CLAUDE.md

把知识图谱写入**项目级** `.claude/CLAUDE.md`，用一个标记块包裹，不动用户原有内容。

**如果是全新文件或没有标记块：**
```
（用户原有内容）

<!-- memory-graph:start -->
（knowledge-graph.md 的完整内容）
<!-- memory-graph:end -->
```

**如果已有标记块：** 用 Edit 替换标记块之间的内容。

## Step 8: 发布 + 打开 + 启用

```bash
ARTIFACT_URL=$(cat .claude/memory-graph/.artifact-url)
open "$ARTIFACT_URL"
touch .claude/memory-graph/.enabled
```

## Step 9: 汇报

告知：对话数、知识域、决策数、思维导图 URL。

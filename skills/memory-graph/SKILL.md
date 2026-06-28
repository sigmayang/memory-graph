---
name: memory-graph
description: This skill should be used when the user asks about the project's architecture, design decisions, project history, technology choices, requirements understanding, bugs fixed, or open issues. Also when the user asks to "show the mind map", "view project knowledge", "what has been done", "what did we decide", "how does the project work", or "why did we choose X". Provides deep project understanding via accumulated knowledge graph and visual mind map.
user-invocable: true
---

# memory-graph — 项目记忆图谱

## 核心理念

把 Claude Code 对话中积累的项目知识组织成**可检索的记忆**。

不是文件管理器，不是对话列表 — 而是按**项目真实的知识域**组织的概念网络。分类由模型从对话中自然归纳，每个项目的图谱结构都不同。

对话日期只作为信息来源标注，不作为组织结构。

## 数据文件

所有数据在 `.claude/memory-graph/`：

| 文件 | 内容 |
|------|------|
| `knowledge-graph.md` | 项目概览、架构全景、关键决策（附理由）、文件索引 |
| `decisions-log.md` | 按时间排列的对话摘要（决策+文件变更+遗留问题） |
| `mindmap.html` | SVG 思维导图（通过 Artifact 发布到浏览器） |
| `.artifact-url` | 思维导图的稳定 URL |

## 何时使用知识图谱

- 用户问项目架构、技术选型、设计决策
- 用户问「为什么选 X」「之前怎么做 Y」
- 你需要理解项目全貌再做修改

## /mindmap — 查看思维导图

读 `.claude/memory-graph/.artifact-url` → 告知用户 URL。如用户要刷新 → 重新生成 → Artifact 发布 → open 打开浏览器。

## /memory-graph-init — 一键初始化

扫描项目结构和所有历史对话 → 按知识域提取知识 → 生成 `mindmap.html` → 发布 Artifact → 自动打开浏览器。

## 自动更新

Stop hook 在每次有代码变更的会话结束时自动触发知识提取和思维导图更新。

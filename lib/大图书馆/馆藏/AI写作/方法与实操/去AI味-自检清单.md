---
id: lib-AI写作-aiwei-checklist
title: 去AI味自检清单（4 项 pass/fail 判据）
domain: AI写作
subtype: 方法
tags: [去AI味, 自检清单, 写作诊断, 验收, AI辅助写作]
source_type: article
source_url: https://mp.weixin.qq.com/s/DY3niOcRhM_FEC-vmE-Rlw
source_path: {{LIB_ROOT}}/原始素材/2026-07-14_番茄去AI味指南_原始.md
ingested_at: 2026-07-14
confidence: high
expiry: none
related: [lib-AI写作-quaAIwei-4guide, lib-AI写作-aiwei-rootmodel]
summary: 针对已写好的 AI 辅助文本，4 项可程序化判定的去AI味检查项（不均匀/专属锚点/安全段落/对话减法），每项含 pass/fail 判据与对应修复入口。
status: published
---

# 去AI味自检清单（4 项 pass/fail 判据）

> 用途：拿到一篇已生成的文本，逐条跑判据，定位"味儿出在哪儿"，再回链方法条目取修复步骤。
> 与 `lib-AI写作-quaAIwei-4guide`（怎么写）互补：本清单是"怎么查"。

## 检查项 1 · 不均匀（破稳定感）
- **判定点**：全文节奏是否过于均匀？
- **PASS**：存在明显长短章（如冲突章 ~3100 字 / 过渡章 ~2400 字）、段落长短交错、转折位不固定。
- **FAIL**：每章字数、每段长短、转折位置雷同 → 修复：`lib-AI写作-quaAIwei-4guide` 方法①

## 检查项 2 · 专属锚点（破稳定通用性）
- **判定点**：全文是否有 ≥1 个你独有的写作怪癖/习惯痕迹？
- **PASS**：有稳定个人标记（如固定用"…………"、特定小动作、不用破折号）。
- **FAIL**：通篇无个人痕迹、像"通用 AI 文" → 修复：`lib-AI写作-quaAIwei-4guide` 方法②

## 检查项 3 · 安全段落（破无聚焦）
- **判定点**：环境/过渡段是否绑定了角色情绪或视线？
- **PASS**：环境是"特写镜头"（角色视角、情绪投射），非全景罗列。
- **FAIL**：环境"全景罗列"（月亮/路灯/树影/风声全写、无聚焦） → 修复：`lib-AI写作-quaAIwei-4guide` 方法③

## 检查项 4 · 对话减法（破完整感）
- **判定点**：对话是否每句有头有尾、逻辑闭环？
- **PASS**：存在半截话 / 反问 / 突然转移话题 / 沉默留白。
- **FAIL**：每句完整清晰、信息全闭环 → 修复：`lib-AI写作-quaAIwei-4guide` 方法④

## 关联
- `lib-AI写作-quaAIwei-4guide`：各项 FAIL 的修复步骤来源。
- `lib-AI写作-aiwei-rootmodel`：本清单判据对应的根因模型。

## 溯源
- 来源：https://mp.weixin.qq.com/s/DY3niOcRhM_FEC-vmE-Rlw
- 原文：`{{LIB_ROOT}}/原始素材/2026-07-14_番茄去AI味指南_原始.md`

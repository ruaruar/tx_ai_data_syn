# 命名与 frontmatter 规范

> 学者写出的每一篇馆藏 MD 都必须机器可读、便于其他 agent 理解调用。严格照此执行。

## 文件命名
- 路径：`{{LIB_ROOT}}/馆藏/<领域>/<知识类型>/<slug>.md`
  - `<领域>`：受控枚举（见 `分类法.md`），如 `AI写作`、`营销`
  - `<知识类型>`：受控枚举，如 `概念与框架`、`方法与实操`、`案例与数据`、`人物与观点`
  - `<slug>`：短标识（ascii 或中文均可，建议 ≤ 20 字，能表达主题），如 `rag检索增强.md`
- 同名冲突：追加 `-2` / `-3` 或在 slug 加限定词。

## frontmatter（12 字段，必填）
```yaml
---
id: lib-<domain>-<slug>        # 全局唯一，建议与文件名 slug 对应
title:                         # 条目标题
domain: AI写作|营销|投资|法律|产品|运营|其它   # 受控枚举
subtype: 概念|框架|方法|案例|数据|观点      # 受控枚举
tags: [..]                     # 自由标签，助跨域检索
source_type: article|video|audio|pdf|doc|web|image|oral  # 来源形态
source_url:                    # 来源链接（有则填）
source_path:                   # 来源本地路径 / 原始素材留存位置（有则填）
ingested_at: YYYY-MM-DD        # 摄入日期
confidence: high|medium|low    # 学者对保真度自信
expiry: YYYY-MM-DD|none        # 时效分级
related: [id1, id2]            # 关联条目 id（构建谱系）
summary:                       # 一句话摘要（其他 agent 先看这句）
status: draft|published        # 草稿 / 已发布
---
```

## 正文结构（建议）
1. **摘要**：`summary` 的展开（2–4 句）。
2. **核心内容**：按 subtype 组织——概念写定义+边界；方法写步骤+要点；案例写情境+结果；数据写指标+来源。
3. **关键要点 / 金句**：提炼可复用结论。
4. **学者注**（可选）：学者补充的解读、推断、跨域联想——**须显式标注，不与事实混写**。
5. **关联**：列出 `related` 条目与理由。
6. **溯源**：重申 `source_url` / `source_path` + 原文在 `原始素材/` 的位置。

## 硬规则
- 事实与推断分离；推断必须标「学者推断 / 学者注」。
- 无 `source_url` 或 `source_path` 不入库。
- `id` 全局唯一，重名即冲突，需处理。

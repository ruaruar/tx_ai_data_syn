# plugin.json 格式 · 单专家型（技术规范）

> 来源：真实文件 `error-detector` / `proofreading-expert` 校验。

## 必须字段
| 字段 | 说明 |
|---|---|
| `name` / `version` / `description` | 基础元信息 |
| `author` | `{name, email}` |
| `agents[]` | 仅一条：该专家自己的 `.md` 路径（如 `["./agents/error-detector.md"]`） |
| `expertType` | `"agent"` |
| `agentName` | 该专家 id（与 `agents[]` 里那唯一一个一致） |
| `displayName` / `profession` | `{en, zh}` |
| `displayDescription` | `{en, zh}` |
| `avatar` | `avatars/expert.png` |
| `categoryId` | 如 `"10-ProjectQuality"` |
| `defaultInitPrompt` | `{zh, en}` 启动话术模板 |
| `plugin` | 同 `name` |
| `tags[]` / `quickPrompts[]` | `{en, zh}` 数组 |

> ⚠️ **字段映射铁律（易踩坑）**：专家列表卡片的**标题栏取自 `profession.zh`，不是 `displayName.zh`**。要让卡片显示特定名字，必须写对 `profession.zh`；建议 `displayName` 与 `profession` 保持一致。详见 `plugin.json字段映射-卡片标题取自profession.md`。改完元信息须重启 WorkBuddy 才刷新。

## 注意
- **无** `teamInfo` / `members[]` / 团长相关字段；
- `agentName` 直接指向唯一专家；
- 头像用 `avatars/expert.png`（非 `team.png`）。

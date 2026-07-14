# plugin.json 格式 · Team 型（技术规范）

> 来源：经验教训三 + 磁盘真实文件（`channel-differentiation-team` / `content-production-team`）校验。

## 必须字段
| 字段 | 说明 |
|---|---|
| `name` / `version` / `description` | 基础元信息 |
| `author` | `{name, email}` |
| `agents[]` | **所有成员 .md 的相对路径数组，含团长 .md** |
| `expertType` | `"team"` |
| `agentName` | 团长 agent 的 id（如 `channel-team-lead`） |
| `teamInfo.leadAgent` | 团长 id（与 `agentName` 一致） |
| `teamInfo.memberAgents[]` | **仅非团长成员** id 数组（团长不进这里） |
| `displayName` / `profession` | `{en, zh}` |
| `displayDescription` | `{en, zh}` |
| `avatar` | `avatars/team.png` |
| `categoryId` | 如 `"06-ContentCreative"` |
| `defaultInitPrompt` | `{zh, en}` 启动话术模板 |
| `plugin` | 同 `name` |
| `tags[]` / `quickPrompts[]` | `{en, zh}` 数组 |
| `members[]` | 每个成员一条：`id` / `displayName` / `profession` / `avatar` / `role`（`"lead"`/|`"member"`），**含团长（role:"lead"）** |

> ⚠️ **字段映射铁律**：成员卡片的标题栏取自 `members[].profession.zh`，团长卡片取自顶层 `profession.zh`。详见 `plugin.json字段映射-卡片标题取自profession.md`。

## 一致性校验清单（曾因此翻车）
- `members[].id` 必须与 `agents/*.md` 的 frontmatter `name` **逐字一致**（members 含团长，agents 路径也含团长 .md）；
- `agents[]` 里的 `.md` 路径、文件名、`members[]` 的 `id`、`avatars/` 文件名 **四者要能对应上**（团长额外对应 `<lead-id>.png` 与 `team.png`）；
- 团长在 `agentName` + `teamInfo.leadAgent` 单列（两者值相同），且 `teamInfo.memberAgents[]` **只放非团长成员、不放团长**。

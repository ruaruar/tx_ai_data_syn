# plugin.json 字段映射 · 卡片标题取自 profession（技术规范）

> 来源：2026-07-10 实测翻车（创造者二代目命名）。
> 实证依据：用户附图显示专家卡片标题为「专家与专家团创造者」——这正是 `profession.zh` 的旧值；而 `displayName.zh` 写的「创造者二代目」并未出现在标题栏。
> ⚠️ **复发记录**：2026-07-10 首犯（创造者二代目）→ 2026-07-14 再犯（学者）。两次均因落地未核对 `profession.zh`。故本规则由「建议」**升级为「强制」**，已纳入五绿必查（`版本管理与五绿校验.md` 绿5）。

## 一、现象
用户明确要求新专家实例命名为「创造者二代目」，创造者把该名字写进了 `displayName.zh`，但专家列表卡片的**标题栏显示的是旧值「专家与专家团创造者」**，名字"没改过来"。

## 二、根因（关键）
**WorkBuddy 专家列表卡片的标题栏，实际取自 `profession.zh`，而非 `displayName.zh`。**

- `displayName.zh / displayName.en`：展示名——**卡片标题栏并不读取它**（至少在已验证版本中如此）。
- `profession.zh / profession.en`：职业 / 身份描述——**卡片标题栏实际显示这一项**。
- `displayDescription.zh / displayDescription.en`：卡片副标题 / 描述。

创造者当时只改了 `displayName.zh`，`profession.zh` 仍是旧文案，所以标题栏没变。

## 三、铁律（创造者造专家 / 专家团时必须遵守）
1. **想让卡片标题显示特定名字 → 必须写对 `profession.zh`**（Team 型同理，`members[].profession` 决定成员卡片标题）。
2. **`displayName` 与 `profession` 建议保持一致**（都写目标名字），避免"我以为改名了但标题没动"的认知错位。
3. 单专家型与 Team 型通用此规则；Team 型成员标题取各自 `members[].profession.zh`。

## 四、配套陷阱：元数据不热刷新
改完 `profession.zh` 等 `plugin.json` 元信息后，**卡片不会热刷新**——必须**完全退出并重启 WorkBuddy** 才能看到新标题。这与"注册新插件需重启才可见"是同一类铁律（见 `插件注册与可见性.md`）。

## 五、五绿校验必须含此项（已强制）
原有五绿 = JSON 合法 / agent 齐全 / frontmatter name 与 id 一致 / 头像全在 / profession.zh==展示名。
**强制追加（绿5）**：`profession.zh`（及 Team 型各 `members[].profession.zh`）== 用户期望的展示名——命名类缺陷不像 JSON 错误会报错，纯靠肉眼复查极易漏，必须作为五绿必检项（详见 `版本管理与五绿校验.md`）。

## 六、强制自查清单（落地必过，漏查=缺陷）
- [ ] `profession.zh` == 用户要求的展示名？（卡片标题实际取此字段）
- [ ] `displayName.zh` 是否与 `profession.zh` 一致（避免后续维护混乱）？
- [ ] Team 型：每个 `members[].profession.zh` 是否都正确？
- [ ] 改完元信息 → 已告知用户需重启 WorkBuddy 才能看到新标题？

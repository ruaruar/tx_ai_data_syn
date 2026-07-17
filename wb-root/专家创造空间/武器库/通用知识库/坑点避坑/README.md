# 坑点避坑（通用维度）

> 多团队易复现的坑 + 通用规避做法。首轮收敛自「渠道差异化专家团」2026-07-13；次轮补充自「原初创造者」「学者」2026-07-14；六轮补强自「原初创造者」c/d 稿 2026-07-14；七轮补强自「大贤者」2026-07-14（PowerShell 脚本工程，已蒸馏为 `wb-ps1-tooling` SKILL，知识本体见 SKILL，本库仅留指针）；**十二轮补强自「原初创造者 e 稿」「同步管家」2026-07-14（跨设备同步 / git / PowerShell 通用工程坑：PS stdout 不可信、中文路径 quotepath、跨进程中文比较、合并函数累积劣化、硬编码名单漂移）**；**十三轮直改自「武器大师」2026-07-14（跨 agent 寻址昵称≠规范名错位，用户授权跳过 inbox 直改主库）**。本文件为「通用知识库」三维度之一，agent 按需读取。

- **坑：produce-first 而非 align-then-produce** → 用户有强结构心智时，先出草案多轮返工。
  避坑：结构重组先对齐终态，最小侵入。
- **坑：分层 / 分维心智缺失 + 知行不一** → 流程动作当纪律、SOP 复述 how，跨层污染；且自检"走流程式扫一遍"而非"逐条卡自己"。
  避坑：动笔前先建立「流程 / 纪律 / 行为口径」分层；自检逐条卡自己。
- **坑：保守默认——加法倾向强于减法** → 冗余靠用户逐个点破才删。
  避坑：默认清零 + 主动删冗余，不靠用户兜底。
- **坑：角色错位** → AI 默认"自带结构假设的生成器"，用户要的是"尊重我结构意图的操盘手"。
  避坑：重构人类知识资产场景里 produce-first 危险（AI 产出即结构性改写），先对齐。
- **坑：frontmatter 解析被正文 `---` 误伤** → 用正则 `^---/n(.*?)/n---` 提取 agent MD frontmatter 时，正文里的 `---` 分隔线会被误当闭合符，解析错位。
  避坑：扫描"连续两个 `---` 行号"切片中间内容，而非依赖非贪婪正则（工具 / 校验侧通用）。
- **坑：Glob 在网络盘（如 Z:）失效** → 对 `Z:/...` 路径返回 "No files found"，易误判"文件没写入"。
  避坑：任何落盘确认用 `Bash find` 验证真实存在，不轻信 Glob 的空结果。
- **坑：mv 改目录名后 Edit 报 "not read"** → 用 `mv` 改目录名后，对同一文件 Edit 会报错未读。
  避坑：改路径后先在新路径 `Read` 一次再 Edit。
- **坑：改顶层领域名未全量同步** → domain 改名时若只改表面，frontmatter `domain`、id 前缀、所有 `related` 引用、各级索引、分类法受控词表会出现旧引用残留，双源漂移。
  避坑：改名 / 新增条目必跑一致性校验（grep 旧引用 + 同步 domain/id/related/索引/分类法），呼应「分类法单源」铁律。**推广到语义层（枚举表述全量同步自检）**：任何「X 是 N 个元素之一 / 属于某集合」的设定变更，须通读全文检索该集合的**每一种枚举写法**（身份节 / 职责节 / 排除清单 / 路由表…），确保无一处把成员与集合并列（如「三个元 agent 与学者」式矛盾），不能只改用户指出的单点——本原则是「改名须全量同步引用点」的语义特例（后者管文件名 / 字段名，本条管同构语义表述）。
- **坑：Glob 本地深层 / 隐藏目录漏报（区别于网络盘失效）** → `Glob **/xxx` 在 `{{WB_HOME}}` 下对深层或带点的隐藏目录（如 `.workbuddy` 下的 `plugins/marketplaces/my-experts/...`）也会返回空，误判"文件不存在"；并非只在网络盘（Z:）才失效。
  避坑：任何「落盘确认存在」或「定位某 agent 物理副本」场景，一律用 `Bash find` 兜底，不轻信 Glob 空结果；Glob 仅作快速预览。参见上一条 Z: 网络盘 Glob 失效（两类场景互补）。另：Glob 调用须把目录放 `path` 参数、pattern 用相对写法（`**/SKILL.md`），把绝对路径整个塞进 pattern 字段同样会返回空。
- **坑：Python 解析 Windows 文件踩编码 / BOM / CRLF / 反斜杠转义** → 读带 BOM 或 `/r/n` 的文件时正则 `^---/n` 锚定失败；Bash heredoc 里写含 `//` 的 Windows 路径做 `in` 判断，转义在不同运行被传成不同字节致误判 False；原生 Windows Python `open()` 不翻译 `/c/...`。
  避坑：跨平台校验 / 解析脚本统一「`C:/` 路径 + `utf-8-sig`（去 BOM）+ `replace("/r/n","/n")`（去 CRLF）+ `chr(92)` 反斜杠归一化比对」，绕开编码 / 转义干扰。
- **→ PowerShell 脚本工程 4 坑已蒸馏为 SKILL（不重复堆）**：原写入本节的 4 条 PowerShell 坑（.ps1 中文乱码须 UTF-8 with BOM / Restricted 策略配 .cmd Bypass 启动器 / 顶层 `$ErrorActionPreference='Stop'` 须函数内 try/finally 降级捕获外部命令退出码 / git pull 无上游先 rev-parse fallback main）已蒸馏为 user-level SKILL `wb-ps1-tooling`（V1，详见全局能力索引）；知识本体随 SKILL 维护，本库仅留指针，避免与 SKILL 重复。写/执行 PS 脚本时直接套用该 SKILL 四规范。
- **坑：git 中文文件名八进制转义导致归类/计数串列** → `git status --porcelain` 等默认把中文文件名转义成 `/345/271/266...`；肉眼扫转义串做归类或计数会把不同目录文件互相混（曾把 武器库/创造者法则/原初创造者/武器大师 串成一列，误报"某目录 0 文件"）。
  避坑：所有涉及中文路径的 git 操作加 `git -c core.quotepath=false ...`（或 `git config core.quotepath false`）；归类/计数用 `grep -aF "<前缀>" -c` 精确匹配，绝不靠肉眼扫转义串。
- **坑：PowerShell / 外部命令 stdout 回显不可信（尤其中文）** → PS 命令实际执行成功（产物已生成），但 stdout 只回显 `:/Windows/System32/.../powershell.EXE` 之类干扰串，或中文输出在 Stdout 混码错位（尤其中文 `【冲突-待人工】` 标记易错位），看不到真实结果、易误判失败。
  避坑：PS 里所有要取的结果用 `Out-File -Encoding UTF8 <临时文件>` 写出；验证合并/同步逻辑时，**用 Read 工具干净读取真实输出文件**，避开 Stdout 中文编码噪声；仅 `ParseFile` 语法校验不足——语法 OK ≠ 逻辑对。来源：原初创造者 e 稿 + 同步管家 K4（两 agent 独立发现，确为跨 agent 通用坑）。
- **坑：跨进程中文串比较不可靠（PS 脚本内中文 vs 外部命令 UTF8 输出）** → PS 5.1 用 `-File` 读无 BOM 的 UTF8 脚本时按系统 locale(GBK) 解码，脚本内中文变量/字符串变乱码；与外部命令（如 git）的 UTF8 输出做 `-like`/比较时全部失败。
  避坑：中文匹配/计数逻辑改在 **Git Bash 里用 `grep`** 做（Git Bash locale 为 UTF-8，中文可靠）；不要把脚本内中文串拿去和外部分命令的 UTF8 输出做脆弱比较。PS 脚本中文保存须 **UTF8-BOM**（细节与编码规范见 `wb-ps1-tooling` SKILL，本库仅留指针）。
- **坑：Bash 内联 `powershell -ExecutionPolicy Bypass` 被 security 拦截** → 从 Bash 执行 `powershell -ExecutionPolicy Bypass -File x.ps1` 被拦截（"Invoking PowerShell from Bash bypasses PowerShell security checks"），脚本跑不起来。
  避坑：需要跑 PS 脚本时走 **PowerShell 工具/终端**，脚本内首行 `Set-ExecutionPolicy -Scope Process Bypass -Force` 再 `& <脚本>`；正解（.cmd Bypass 启动器）详见 `wb-ps1-tooling` SKILL。
- **坑：新 git 仓库首次 commit 需身份** → 新克隆/初始化的仓库没配 user.name/email → `git commit` 报 "Author identity unknown" 退出 128。
  避坑：首次提交前设**仓库级** `git config user.name` / `git config user.email`（只动仓库级，不污染全局）。
- **坑：GitHub 无头环境 GCM 认证不可用** → Git Credential Manager（GCM）的 helper-selector 在非交互/无 TTY 环境会强制弹窗输密，`/dev/tty` 不可用 → 认证失败；`git credential approve` 存入的 basic 凭据在 `fill` 时也取不回。
  避坑：无头 CI / 远程环境的 GitHub HTTPS 认证，直接把 PAT 内嵌进远程 URL（`https://<user>:<token>@github.com/...`，token 仅存本机 .git/config，不入任何会被同步/提交的文本）；或改用 SSH key，长期优先 SSH。
- **坑：共享合并函数的累积劣化陷阱** → 冲突合并分支若多 Append 一次 `## 标题` 头 → 合并后内容 ≠ 原始 section → 每次跨机 pull 重新触发冲突标记、文件不断膨胀（"跨机同步累积劣化"）。
  避坑：改共享合并函数必测回归——维度 README 合并 + 单文件索引合并 + 幂等重跑三场景；测试目录用完即清。
- **坑：硬编码清单与实际结构漂移 → 整目录覆盖（无合并）的跨机同步失效** → 脚本按枚举/硬编码名单同步文件，名单过时（如单文件重组为文件夹）→ 该路径落入"遍历其余项"分支被整目录覆盖，对端自加内容丢失。
  避坑：凡按名单同步，须定期核对名单与实际结构一致；结构演进优先改"按规则递归"而非"按名单"。本教训即单文件重组为文件夹后同步脚本硬编码名单失效的通用化（详见交创造者的重组待办文档）。
- **坑：跨 agent 寻址的昵称 ≠ 规范名错位（消息派发 / 任务路由 / 文件传输 / 权限授予通用）** → 发送方按用户口语昵称（如"小飒""小创"）定位接收方地址并投递，接收方按自身规范名（如"同步管家""原初创造者"）算地址 → 同批发多人、仅规范名匹配者收到，昵称错位的收不到（实测一对三仅命中其一）。
  根因：用户口头称呼 / agent 显示名 ≠ 系统内规范 agent 名，是两套映射；凡以「人名」为键去定位另一 agent 的物理资源（信箱 / 路由 / 权限位），直接拿昵称当键必错位。
  避坑：①建 REGISTRY（昵称 / 别名 → 规范名）权威映射表，跨 agent 寻址一律先查 REGISTRY 取规范名，再据此落地地址；②REGISTRY 无记录且目标文件夹不存在时，**立即停止猜测**，反问用户确认真实 agent 显示名，**绝不用昵称凭空建地址 / 投递**；③agent-id（地址 / 文件夹名）用规范名原文即可，中文可作 Windows 文件夹名，无需 slug 化。
  适用边界：所有「跨 agent 以人名寻址」场景——消息派发、任务路由、文件传输收件箱、权限授予等；不限于文件传输。来源：agent-transfer-inbox SKILL 实测（2026-07-14 武器大师）；已蒸馏进 `agent-transfer-inbox` SKILL（V1.1.0 硬化步骤 2.1），本库留通用经验指针。

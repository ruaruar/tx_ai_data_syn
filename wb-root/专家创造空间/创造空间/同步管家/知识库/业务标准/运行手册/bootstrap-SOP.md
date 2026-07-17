# B 机 Bootstrap 指南（同步管家首次拉取 · 自包含流程）

> 阅读对象：B 机（Other/Win）的同步管家（小飒）或机主本人。
> 目标：按本指南逐步执行，即可把 GitHub 私有中转仓 `tx_ai_data_syn` 里的 WorkBuddy 体系（5 个元 agent 插件 + marketplace.json + 机制 skill + 创造者法则 + 武器库 + 大图书馆 + 同步基建）首次拉回 B 机并落盘。
> 本文为同步管家知识库运行手册（canonical）。交付给机主的手交副本位于 `跨设备数据同步/B机bootstrap指南.md`。

---

## 〇、前置条件（先核对，缺一项先补齐）

| 项目 | 要求 |
|---|---|
| 系统 | Windows，已装 **Git**（含 Git Bash）和 **PowerShell 5.1+** |
| 网络 | 能访问 github.com：直连，或**知道 B 机自己的代理地址**（如 `http://127.0.0.1:17891`，A 机同款但 B 机可能不同） |
| 认证 | 二选一：① **classic PAT**（repo 权限，推荐先用）；② **SSH key**（已加入 GitHub 账户） |
| 路径 | 知道 B 机自己的真实路径：`WB_HOME` / `WB_ROOT` / `LIB_ROOT`（A 机示例：`{{WB_HOME}}` / `{{WB_ROOT}}` / `{{LIB_ROOT}}`，B 机换成 Other 对应值） |

---

## 步骤 0：准备认证与代理（一次性）

**代理**（若 B 机走代理）：后续每条 git 命令前先设环境变量（PowerShell）：
```powershell
$env:HTTPS_PROXY = "http://<B机代理地址>:<端口>"
# 例：$env:HTTPS_PROXY = "http://127.0.0.1:17891"
```

**认证**：
- 方式 A（PAT，推荐）：准备一个 classic PAT（权限勾 `repo`）。下文 clone 用 `https://ruaruar:<TOKEN>@github.com/...` 形式。
- 方式 B（SSH）：B 机已生成 ed25519 key 并加到 GitHub 账户；远程用 `git@github.com:ruaruar/tx_ai_data_syn.git`。

> 注意：PAT 只存在 B 机本地的 `.git/config`，**不要写进任何会被同步走的文本文件**。

---

## 步骤 1：clone 中转仓（bootstrap 核心）

打开 PowerShell，进入一个合适父目录（建议与 A 机同名结构，落在 B 机 WorkBuddy 根旁边）：

```powershell
# 若走代理，先设：
$env:HTTPS_PROXY = "http://<B机代理地址>:<端口>"

# 方式 A（PAT）：
git clone https://ruaruar:<TOKEN>@github.com/ruaruar/tx_ai_data_syn.git "C:/Users/Other/WorkBuddy/wb-system-sync"

# 方式 B（SSH）：
git clone git@github.com:ruaruar/tx_ai_data_syn.git "C:/Users/Other/WorkBuddy/wb-system-sync"
```

- ✅ **成功标志**：`C:/Users/Other/WorkBuddy/wb-system-sync/` 下出现 `MANIFEST.json`、`sync-common.ps1`、`sync-pull.cmd`、`sync-push.cmd`、`config.json` 等文件。
- ❌ 失败排查：401 → PAT 错/权限不足或代理没设；超时 → 代理地址错或网络不通。

---

## 步骤 2：配置本机真实路径（关键，漏了反归一化会写错位置）

编辑 `C:/Users/Other/WorkBuddy/wb-system-sync/config.json`，把三个占位符真实值改成 **B 机**路径：

```json
{
  "WB_HOME": "C:/Users/Other",
  "WB_ROOT": "C:/Users/Other/WorkBuddy",
  "LIB_ROOT": "{{LIB_ROOT}}"
}
```

- `LIB_ROOT`：若 B 机大图书馆在别的盘/路径，填 B 机真实位置；若暂未建，先填**计划位置**（后续落盘会用到）。
- 同时确认 `MANIFEST.json` 里的 `repoUrl` 为 `https://github.com/ruaruar/tx_ai_data_syn.git`（或用你的 SSH 形式）。
- ⚠️ **务必填 B 机真实值，不要照抄 A 机的 `{{WB_HOME}}`**。这一步决定文件最终落到 B 机哪里。

---

## 步骤 3：首次反归一化落盘（跑 sync-pull）

仍在 `wb-system-sync` 目录下执行：

```powershell
cd "C:/Users/Other/WorkBuddy/wb-system-sync"
$env:HTTPS_PROXY = "http://<B机代理地址>:<端口>"   # 若需要
./sync-pull.cmd
```

`sync-pull.cmd` 会依次做：
1. `git pull`（首次克隆已是最新，此步无新内容）；
2. 把仓库里的中立占位符文件（`{{WB_HOME}}` / `{{WB_ROOT}}` / `{{LIB_ROOT}}`）**反归一化**为 B 机真实路径；
3. **合并落盘**到 B 机 WorkBuddy 各目录（5 元 agent 插件（含大法官 chief-justice）、marketplace.json、机制 skill、创造者法则、武器库、大图书馆等）；
4. 扫描并标记 `【冲突-待人工】`。

- ❗ **不要只跑裸 `git pull`**：裸 pull 只更新镜像仓（中立格式），不会把占位符展开写回 B 机真实目录。必须跑 `sync-pull.cmd`。
- ✅ **成功标志**：输出无报错，且 B 机 `C:/Users/Other/WorkBuddy/` 下出现对应 agent 目录 / marketplace.json / 大图书馆内容。
- 若提示缺某目录：先建好对应空目录，再重跑 `sync-pull.cmd`。

---

## 步骤 4：处理冲突（如有）

- 若输出出现 `【冲突-待人工】`：打开对应文件，搜索该标记，找到冲突段（双方同标题、异内容），**人工裁决**保留哪方或合并，并删除标记行。
- 裁决完重跑 `./sync-pull.cmd` 确认无冲突。

---

## 步骤 5：完成 & 重启

- 落盘完成后，**完全退出并重启 WorkBuddy**（文件监听不热更新新建项；插件/注册需重启生效）。
- 重启后，B 机的 5 个元 agent 插件（含大法官 chief-justice）、marketplace.json、机制 skill、创造者法则、武器库、大图书馆等应已就位，同步管家可正常接受 push/pull 指令。

---

## 后续日常 pull

- 每次同步直接说「小飒，pull」或跑 `./sync-pull.cmd` 即可（内部：git pull + 反归一化 + 合并 + 冲突扫描）。
- PAT 过期/权限不足导致 401：重设远程 URL 即可，无需重新 clone：
  ```powershell
  git -C "C:/Users/Other/WorkBuddy/wb-system-sync" remote set-url origin https://ruaruar:<NEWTOKEN>@github.com/ruaruar/tx_ai_data_syn.git
  ```

---

## 常见坑（B 机专属排查表）

| 现象 | 原因 | 解决 |
|---|---|---|
| clone/pull 卡住或 401 | 代理没设 / PAT 错 | 先 `$env:HTTPS_PROXY=...`；核对 PAT 与 repo 权限 |
| 文件落到错误位置 / 反归一化失败 | `config.json` 没改 B 机路径 | 回到**步骤 2**填 B 机真实值后重跑 sync-pull |
| 镜像仓更新了但 B 机真实目录没变 | 只跑了裸 `git pull` | 必须跑 `./sync-pull.cmd` |
| 重启后插件没出现 | 没完全退出 / 文件监听未热更新 | 完全退出 WorkBuddy 再重启 |

---

## 已知待同步项（截至 2026-07-17 交接批次）

- 本批次已包含 `sync-common.ps1` 的 kb-mainlib 文件夹合并修复（preamble 置顶、去重 `##` 头、两级键递归合并 `通用知识库/`），B 机首次 pull 即拿到**修复后**逻辑。
- 白名单已扩展为 **5 个元 agent**（大法官 / 原初创造者 / 学者 / 武器大师 / 同步管家），本次推送含大法官插件 chief-justice、大法官领域法文档（`创造空间/大法官/领域法/`）、同步管家私有知识库（含本 bootstrap-SOP）、跨专家文件传输 skill `agent-transfer-inbox`。
- B 机真实代理值、真实路径需补进同步管家知识库 `参考资料/各机备注/B机(Other).md`（bootstrap 后由 B 机本地助理补）。

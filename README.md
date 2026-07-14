# WorkBuddy 体系跨设备同步 · 操作手册

> 仓库地址：`https://github.com/ruaruar/tx_ai_data_syn.git`（GitHub 私有仓）
> 体系：创造者 + 武器大师 + 学者 三个元 agent + 大图书馆 + 机制 skill + 同步管家，跨两台 Windows 设备增量互通。

---

## 一、本仓库是什么

本仓库是**设备无关的中性镜像**：里面存的是 `{{WB_HOME}}` / `{{WB_ROOT}}` / `{{LIB_ROOT}}` 占位符格式，不绑定任何一台机器的真实路径。每台机器持一份 `config.json` 写自己的真实值。

`config.json` 与 `LAST_SYNC_STATE` **不进仓**（已在 `.gitignore`），各机自持。

---

## 二、A 机（已就绪，Tang）日常

A 机已建好本地镜像工作区 `C:/Users/Tang/WorkBuddy/wb-system-sync/`，`config.json` 已填好。

- **发出更新**：唤「同步管家」执行 push（脚本 `sync-push.ps1`）。
- **接收更新**：唤「同步管家」执行 pull（脚本 `sync-pull.ps1`）。

---

## 三、B 机首次对齐（bootstrap）

B 机（用户名不同、大图书馆盘符可能不同）首次：

1. 确保已装 git（`winget install Git.Git`），并生成 GitHub PAT（classic，`repo` 权限）；
2. 开 WorkBuddy 对话唤**本地助理（默认助手）**，让它运行 `bootstrap.ps1`：
   - 克隆中转仓到本机；
   - 运行首拉 `sync-pull.ps1`；
   - **首拉会询问「大图书馆放在哪个路径？」**——回答（如 `D:/大图书馆`），写入 B 的 `config.json`；
3. 完全退出并重启 WorkBuddy，验证三个元 agent + 同步管家均可见（四绿校验）；
4. 此后 B 机也有同步管家，日常与 A 机一致。

> 若你已手动 clone 进某个目录，直接在该目录运行 `sync-pull.ps1` 亦可（脚本会检测到已在仓库内）。

---

## 四、日常同步节律（两机时间错开）

- **换设备前**：旧机唤同步管家 push 备份；
- **新机开机后**：唤同步管家 pull 获取；
- 几乎无并发冲突；合并逻辑仅兜底 KB / 索引的追加。

---

## 五、代理提示（GitHub 拉不到时）

本机访问 GitHub 需开本地代理（`127.0.0.1:17891`，开关式）。脚本自动 export 代理变量。若仍失败，会提示：

> ⚠️ 无法连接 GitHub。请确认本地代理(127.0.0.1:17891)已开启，开启后重新运行同步管家/同步脚本。

开启代理后重跑即可。**绝不会静默失败。**

---

## 五之二、重要：脚本必须用 .cmd 启动

本机 PowerShell 执行策略为 **Restricted**，`powershell sync-push.ps1` 会直接报错"无法加载文件…禁止运行脚本"。仓库已配好三个启动器（`sync-push.cmd` / `sync-pull.cmd` / `bootstrap.cmd`），它们内部用 `powershell -ExecutionPolicy Bypass -File` 调起 .ps1。

**请一律通过 `.cmd` 触发**（同步管家本身也应调用 `.cmd`），不要直接跑 .ps1 本体。若必须手跑 .ps1，用：`powershell -ExecutionPolicy Bypass -File sync-push.ps1`。

---

## 六、文件清单

| 文件 | 作用 |
|---|---|
| `MANIFEST.json` | 同步白名单 + 合并策略 + 占位符 |
| `config.schema.json` | 占位符模板（各机据此填 config.json） |
| `config.json` | 本机真实路径（**不进仓**） |
| `sync-common.ps1` | 共享模块（占位符/重写/合并/git+代理） |
| `sync-push.ps1` | 采集→归一化→提交→推送 |
| `sync-pull.ps1` | 拉取→反归一化→合并→落盘→提示重启 |
| `bootstrap.ps1` | B 机首拉引导 |
| `sync-push.cmd` / `sync-pull.cmd` / `bootstrap.cmd` | **启动器**：用 `powershell -ExecutionPolicy Bypass -File` 调起对应 .ps1（本机 PS 策略为 Restricted，必须用 .cmd 而非直接跑 .ps1） |
| `SYNC_STEWARD_HANDOVER.md` | 同步管家上岗交接文档（它读这个就知道在干啥） |

详见 `SYNC_STEWARD_HANDOVER.md`。

# push 预览 SOP（运行手册）

> 对应提示词第五章。预览阶段**绝不 git add / commit / push**，仅出清单等用户确认。

## 预览（不提交）命令细节
1. 读 `sync-common.ps1`（路径见各机备注的 wb-system-sync 目录）后 **dot-source** 它。
2. 调用其中函数复现与 push 相同的「采集本机最新 + 归一化为中性格式」：
   - `Load-Config` / `Load-Manifest`
   - `Expand-Placeholders`
   - `Copy-Dir-ToPlaceholder` / `Rewrite-File-ToPlaceholder`
3. 写入本地镜像仓后，取出变更清单：
   - `git -C <repo> status --porcelain`
   - `git -C <repo> diff --stat`
   （`<repo>` 即本机 wb-system-sync 目录，路径见各机备注）

## 提交推送
- 用户回『无误』后，调 `sync-push.cmd`（路径见各机备注）→ 脚本再次归一化（幂等）+ commit + push。

## 取消处理
- 用户未确认（取消 / 修改）：`git -C <repo> reset --hard && git -C <repo> clean -fd` 将镜像仓恢复到干净状态（仅影响同步镜像仓，不动用户数据）。

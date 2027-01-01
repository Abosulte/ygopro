# 408 先攻抽卡补丁

本分支为 [408 合服](https://github.com/Abosulte/ygopro-ftd) 构建 ygopro 的客户端产物。录像的决斗选项位 `0x8000` 开启先攻首回合抽卡，`0x4000` 禁用额外怪兽区。带封区标记的录像需要同版规则包中的 `expansions/script/special.lua`。使用与客户端架构、内核家族相符的产物。

**录像版本**　升级前的 408 录像使用 `0x200` 和 `0x400`。新版不把这两个位解释为 408 房规，请用录制时的旧版补丁和资源回放。 [升级前的发布版](https://github.com/Abosulte/ygopro/releases/tag/ftd-e2b0f5c0313a) 可单独保留。4082 轮抽录像仅使用封区位，回放只装纯封区脚本，勿装服务端轮抽脚本。

## 下载与同步

[经典 YGOPro Releases](https://github.com/Abosulte/ygopro/releases) 提供 6 个 `YGOPro-windows-*.zip` 及 `ftd-replay-rule.zip`。两个依赖源码包只供 Actions 使用。

上游为[Fluorohydride/ygopro 的 master](https://github.com/Fluorohydride/ygopro/tree/master)。客户端另检查 `ocgcore` 源码及构建文件、合服的 `CORE` 和 `SCRIPT` 版本锁、核心和回放补丁及 `special.lua`。服务端的无关提交不会推进 `.ftd-server`。构建从获批提交读取 `.ftd-server` 和 `ocgcore`，并核对内核与服务端补丁是否一致。

[同步工作流](.github/workflows/sync-ftd.yml) 每天北京时间 04:43 检查一次，也可手动运行。Actions 摘要列出同步、镜像及 PR 结果，失败时附作业链接和步骤。有变化时创建或更新同一个 PR。请用 **Create a merge commit** 合并，保留上游历史。合并后 `master` 只快进到 [`.ftd-upstream`](.ftd-upstream) 对应的原始提交，`ftd` 保留本仓库的补丁和构建配置。历史分叉或补丁冲突时检查会报错，需人工处理。

[构建工作流](.github/workflows/build-ftd.yml) 在人工合并到 `ftd` 后构建并按提交发布。手动运行只构建当前 `ftd`，不会拉取待审核的变更。已发布的同一版本不会被覆盖。

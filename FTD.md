# 408 先攻抽卡补丁

本分支为 [408 合服](https://github.com/Abosulte/ygopro-ftd) 构建 ygopro 的客户端产物。录像的决斗选项位 `0x200` 开启先攻首回合抽卡，其他规则和普通录像沿用各自内核行为。使用与客户端架构、内核家族相符的产物。

## 下载与同步

[经典 YGOPro Releases](https://github.com/Abosulte/ygopro/releases) 提供 6 个 `YGOPro-windows-*.zip` 及 `ftd-replay-rule.zip`。两个依赖源码包只供 Actions 使用。

上游为[Fluorohydride/ygopro 的 master](https://github.com/Fluorohydride/ygopro/tree/master)。客户端另检查 `ocgcore` 源码及构建文件、合服的 `CORE` 和 `SCRIPT` 版本锁、核心和回放补丁及 `special.lua`。服务端的无关提交不会推进 `.ftd-server`。构建从获批提交读取 `.ftd-server` 和 `ocgcore`，并核对内核与服务端补丁是否一致。

[同步工作流](.github/workflows/sync-ftd.yml) 每六小时检查一次。有变化时创建或更新同一个 PR。请用 **Create a merge commit** 合并，保留上游历史。合并后 `master` 只快进到 [`.ftd-upstream`](.ftd-upstream) 对应的原始提交，`ftd` 保留本仓库的补丁和构建配置。历史分叉或补丁冲突时检查会报错，需人工处理。

[构建工作流](.github/workflows/build-ftd.yml) 在人工合并到 `ftd` 后构建并按提交发布。手动运行只构建当前 `ftd`，不会拉取待审核的变更。已发布的同一版本不会被覆盖。

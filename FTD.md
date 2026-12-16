# 408 YRP2 v1 测试构建

仅用于隔离测试。到本仓库 Actions 选择 test/yrp2-408 分支，下载对应提交的 Artifacts。此分支没有 Release 作业，不要合并测试工作流覆盖正式发布流程。

从 YGOPro-windows-* 下载符合本机架构的 EXE。经典客户端静态链接由 ocgcore 子模块指定的 mycard 测试内核，构建前对照 .ftd-server 锁定的补丁还原并逐文件核对。

房规从八个原始种子字读取，官方选项照常传递。无标记时按普通局处理，遇校验有效但规则未知时停止。本测试不需要禁区脚本。旧 408 录像可能静默错播，须保留旧版程序、DLL、卡库和脚本。请先备份客户端并在副本中验证。

[测试指南](https://github.com/Abosulte/ygopro-ftd/blob/develop/docs/clients.md) · [服务器输入版本](.ftd-server)

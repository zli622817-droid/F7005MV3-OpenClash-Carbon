# F7005MV3 OpenClash Carbon 自动打包

这个仓库只面向 **ZTE ZXHN F7005MV3**，用来自动编译带 OpenClash 和 Carbon 默认主题的固件，并发布到 GitHub Release。

## 固件里固定的内容

- OpenClash 及运行依赖；
- Carbon 主题作为出厂默认主题；
- 从 F7005 镜像包列表移除 Design；
- 关闭 Ruby YJIT，避免额外编译 Rust/LLVM；
- 保留 initramfs 救砖镜像；
- Release 压缩包包含 sysupgrade、initramfs、SHA256 和 buildinfo。

外部源码版本锁定在 `configs/external-packages.conf`：

- OpenClash：`e553e82e01c697aefbe1555261a503f425e00ccd`
- Carbon：`a65c3a75c9db68d7dabb62a1e9b34a0fb730e846`

## 自动构建

`poll-upstream.yml` 每小时检查一次 `fxfall/ZWRT@next`。只有同时满足以下条件才会触发编译：

- 上游出现新的 commit；
- 当前没有正在运行的构建；
- 该 commit 还没有对应 Release；
- 轮询缓存没有记录已触发。

构建完成后，`build-firmware.yml` 会把固件压缩包和校验文件发布到 Release。

## 手动构建

进入 GitHub 仓库的 **Actions** 页面，选择 **Build F7005MV3 OpenClash Carbon**，点击 **Run workflow**。

默认使用 `next` 分支；也可以在 `zwrt_ref` 里填指定分支、tag 或完整 commit SHA。

## 当前状态

- 本地 WSL 已用同一套 OpenClash/Carbon 配置成功编译并刷入 F7005MV3。
- 云端 Actions 工作流尚未进行首次实际运行验证。
- 首次云端构建需要生成工具链缓存，耗时会比后续命中缓存时长。

刷机前仍需备份原厂关键分区，并确认 TTL/TFTP 救砖方式。

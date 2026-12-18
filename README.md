# F7005MV3 Print Server（精简纯打印分支）

这个分支只面向 **ZTE ZXHN F7005MV3**，编译一套精简的纯打印服务器固件（9100 RAW），并发布到 GitHub Release。

> 说明：本分支是独立的打印变体，**main 基线仍保留原来的 OpenClash + Carbon 固件**，后续默认构建不受本分支影响。

## 固件里固定的内容

- USB 打印内核驱动 `kmod-usb-printer`（usblp.ko）；
- 9100 RAW 打印服务 `p910nd`（后端），LuCI 界面为官方原生 `luci-app-p910nd`；
- USB 枚举工具 `usbutils`（lsusb 等）；
- Carbon 主题（原版，未打补丁）作为出厂默认主题；
- 保留 initramfs 救砖镜像；
- Release 压缩包包含 sysupgrade、initramfs、SHA256 和 buildinfo。

## 已移除的内容

- OpenClash 及全部代理依赖（ruby / coreutils / nft-tproxy / npu-tun 等；dnsmasq-full、ip-full 板级网络组件保留）；
- USB 手机共享网卡驱动（RNDIS / CDC-ECM / NCM / EEM / ipheth）；
- ZTE 业务管理页（PON / NPU 智能 SQM / CPUFreq）与 Design 主题；
- 板级 SoC 驱动、防火墙、网络栈、拨号协议、SSH/Web 与存储工具保留（起机和提供 9100 打印所必需）。

外部源码版本锁定在 `configs/external-packages.conf`：

- Carbon 主题：`a65c3a75c9db68d7dabb62a1e9b34a0fb730e846`

## 手动构建

进入 GitHub 仓库的 **Actions** 页面，选择 **Build F7005MV3 Print Server (lean)**，点击 **Run workflow**。

- 构建分支为 `print-server`；上游默认使用 `fxfall/ZWRT@next`，也可在 `zwrt_ref` 里填指定分支、tag 或完整 commit SHA。
- 首次云端构建需要生成工具链缓存，耗时会比后续命中缓存时长。

刷机前仍需备份原厂关键分区，并确认 TTL/TFTP 救砖方式。

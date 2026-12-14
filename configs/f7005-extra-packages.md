### 额外内置软件包与依赖

> 以下为 F7005MV3 定制固件额外启用的插件、主题、运行依赖和 USB 共享驱动；均已写入固件，不是在线 APK 源中的可选包。

| 分类 | 包名 / 配置项 | 版本或来源 | 状态 | 用途 |
| --- | --- | --- | --- | --- |
| 代理插件 | `luci-app-openclash` | `0.48.002`，锁定 `e553e82` | 已内置 | OpenClash LuCI 管理界面与核心运行环境 |
| 策略路由 | `luci-app-prism` | `2.0.0-12`，随 ZWRT 源码 | 已内置 | LuCI 智能策略路由、Mihomo/sing-box 管理与 NPU 桥接 |
| 主题 | `luci-theme-carbon` | `1.2.4`，锁定 `a65c3a7` | 已内置 | Carbon 默认主题 |
| 主题语言 | `luci-i18n-carbon-zh-cn` | 随 Carbon 主题 | 已内置 | Carbon 主题简体中文翻译 |
| 中文界面 | `luci-i18n-base-zh-cn` | 随 LuCI | 已内置 | LuCI 基础界面简体中文翻译 |
| 兼容层 | `luci-compat` | 随 LuCI | 已内置 | 兼容旧版 LuCI 插件，OpenClash 依赖 |
| DNS / DHCP | `dnsmasq-full` | 随 ZWRT / ImmortalWrt | 已内置 | 完整 DNS、DHCP、DNSSEC、DHCPv6 等功能 |
| DNS / nftables | `dnsmasq_full_nftset` | `dnsmasq-full` 编译选项 | 已内置 | 启用 nftables 集合，供 OpenClash DNS 分流使用 |
| TUN 网络 | `kmod-npu-tun` | ZTE 定制内核模块 | 已内置 | 提供 `kmod-tun`，支持 OpenClash TUN 模式 |
| 透明代理 | `kmod-nft-tproxy` | 随内核 | 已内置 | nftables TPROXY 透明代理支持 |
| 网络诊断 | `kmod-inet-diag` | 随内核 | 已内置 | 提供 socket、连接状态诊断能力 |
| Ruby 运行时 | `ruby` | 随 ZWRT / ImmortalWrt | 已内置 | OpenClash 部分脚本和接口的 Ruby 运行环境 |
| Ruby YAML | `ruby-yaml` | 随 Ruby | 已内置 | YAML 配置解析，OpenClash 配置处理依赖 |
| Shell | `bash` | 随 ZWRT / ImmortalWrt | 已内置 | 更完整的 Bash 脚本执行环境 |
| 网络下载 | `curl` | 随 ZWRT / ImmortalWrt | 已内置 | 订阅链接、固件和资源下载 |
| 证书 | `ca-bundle` | 随 ZWRT / ImmortalWrt | 已内置 | HTTPS 证书校验 |
| 网络工具 | `ip-full` | 随 ZWRT / ImmortalWrt | 已内置 | 完整 iproute2 网络管理命令 |
| 解压工具 | `unzip` | 随 ZWRT / ImmortalWrt | 已内置 | 解压订阅、插件或固件相关压缩包 |
| 核心工具 | `coreutils` | 随 ZWRT / ImmortalWrt | 已内置 | 完整 GNU coreutils 命令集 |
| 后台运行 | `coreutils-nohup` | 随 coreutils | 已内置 | 支持后台常驻运行 |
| 权限工具 | `libcap` | 随 ZWRT / ImmortalWrt | 已内置 | Linux capabilities 运行库 |
| 权限工具 | `libcap-bin` | 随 ZWRT / ImmortalWrt | 已内置 | `setcap`、`getcap` 等权限管理工具 |
| 进程锁 | `flock` | 随 ZWRT / ImmortalWrt | 已内置 | 防止 OpenClash 或维护脚本重复执行 |
| USB 网卡 | `kmod-usb-net` | 随内核 | 已内置 | USB 网卡基础驱动 |
| USB 手机共享 | `kmod-usb-net-cdc-ether` | 随内核 | 已内置 | CDC ECM 以太网，兼容部分手机 USB 共享 |
| USB 手机共享 | `kmod-usb-net-cdc-subset` | 随内核 | 已内置 | CDC Ethernet subset 兼容驱动 |
| USB 手机共享 | `kmod-usb-net-cdc-eem` | 随内核 | 已内置 | CDC EEM 兼容驱动 |
| USB 手机共享 | `kmod-usb-net-rndis` | 随内核 | 已内置 | Android RNDIS USB 网络共享 |
| USB 手机共享 | `kmod-usb-net-cdc-ncm` | 随内核 | 已内置 | CDC NCM 网络共享 / USB 网卡 |
| USB 手机共享 | `kmod-usb-net-ipheth` | 随内核 | 已内置 | iPhone USB 网络共享 |
| USB 调试 | `usbutils` | 随 ZWRT / ImmortalWrt | 已内置 | 提供 `lsusb` 等 USB 设备查看工具 |

手机开启 USB 共享后，路由器通常会生成 `usb0` 接口并通过 DHCP 获取地址；若未自动获取，可在 LuCI 的网络接口中为 `usb0` 新建 DHCP 客户端。

> 注：`luci-app-fwupdate` 是 ZTE/ZWRT 上游默认组件，不属于本次额外添加；`luci-app-zte-iptv` 仍保持未启用。

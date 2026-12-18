### 纯打印固件内置软件包与依赖

> 本分支为 F7005MV3 精简纯打印固件（9100 RAW）。下列包均已写入固件，不是在线 APK 源中的可选包。

| 分类 | 包名 / 配置项 | 来源 | 状态 | 用途 |
| --- | --- | --- | --- | --- |
| USB 打印驱动 | `kmod-usb-printer` | 上游 ZWRT 内核模块（usblp.ko） | 已内置 | USB 打印机内核驱动，生成 `/dev/usb/lp*` 字符设备 |
| 打印服务 | `p910nd` | immortalwrt packages（net/p910nd） | 已内置 | 轻量无假脱机 9100 RAW 打印守护进程 |
| 打印后台 | `luci-app-p910nd` | 官方 LuCI feed | 已内置 | p910nd 原生 LuCI 配置页（启用/双向模式/端口/设备节点） |
| USB 调试 | `usbutils` | ZWRT / ImmortalWrt | 已内置 | 提供 `lsusb` 等 USB 设备查看工具 |
| 中文界面 | `luci-i18n-base-zh-cn` | 随 LuCI | 已内置 | LuCI 基础界面简体中文 |
| 固件升级 | `luci-app-fwupdate` | ZTE/ZWRT 上游默认 | 已内置 | 固件在线升级页面 |
| 网页终端 | `luci-app-ttyd` | 随 LuCI | 已内置 | 浏览器内终端，便于排障救砖 |
| 进程查看 | `htop` | 随 ZWRT | 已内置 | 进程/资源查看 |
| 下载工具 | `curl` | 随 ZWRT | 已内置 | 命令行下载与连通性测试 |
| 证书 | `ca-bundle` | 随 ZWRT | 已内置 | HTTPS 证书校验 |
| 主题 | `luci-theme-carbon` | 外部源 mrjoechen/luci-theme-carbon | 已内置 | Carbon 默认主题 |
| 主题语言 | `luci-i18n-carbon-zh-cn` | 随 Carbon 主题 | 已内置 | Carbon 简体中文翻译 |
| 进程锁 | `flock` | 随 Carbon 主题依赖 | 已内置 | 防止维护脚本重复执行 |

#### 已移除（相对原 OpenClash+Carbon 基线）

- OpenClash 及代理依赖：`luci-app-openclash`、`ruby`、`ruby-yaml`、`coreutils`、`libcap`、`libcap-bin`、`kmod-nft-tproxy`、`kmod-npu-tun`、`kmod-inet-diag`、`dnsmasq_full_nftset`、`bash`、`unzip`、`luci-compat` 等（`dnsmasq-full`、`ip-full` 为板级网络组件，保留）。
- USB 手机共享网卡：`kmod-usb-net`、`kmod-usb-net-cdc-ether`、`cdc-subset`、`cdc-eem`、`rndis`、`cdc-ncm`、`ipheth`。
- ZTE 业务管理页与 NPU SQM/QoS：`luci-app-zte-pon`、`luci-i18n-zte-pon-zh-cn`、`luci-app-zte-sqm`、`luci-i18n-zte-sqm-zh-cn`、`npu-qos`、`sqm-npu-policy`、`zte-pon-tools`、`luci-app-cpufreq`、`luci-theme-design`。

> 板级 SoC 驱动、防火墙4、nftables、TCP/IP 网络栈、PPP/PPPoE/IPv6 拨号协议、dropbear/uhttpd 与 mtd/ubi/nand 存储工具为起机和提供 9100 打印所必需，予以保留。

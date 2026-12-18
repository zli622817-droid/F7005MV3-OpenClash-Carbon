# F7005MV3 Print Server（上游基线 + 打印叠加分支）

这个分支只面向 **ZTE ZXHN F7005MV3**，基于 `fxfall/ZWRT@next` 上游基线编译，在其上只叠加打印服务器所需内容，并发布到 GitHub Release。

## 基线原则

上游 ZWRT 默认的包、业务页、SoC 驱动、防火墙、网络栈和网口角色**全部保留，不做裁剪**；唯一例外是移除上游 Design 主题，界面仅使用 Carbon。本分支在出厂基线上叠加以下三样：

- 品牌主机名改为 **打印机共享器**（保留 Carbon/上游默认 logo，不做自定义图标）；
- 增加 **Carbon 主题**（原版，未打补丁）作为出厂默认主题；
- 增加 USB 打印插件：内核驱动 `kmod-usb-printer`（usblp.ko）、9100 RAW 服务 `p910nd`、官方原生 LuCI 界面 `luci-app-p910nd`、USB 枚举工具 `usbutils`。

## 固件里固定叠加的内容

- USB 打印内核驱动 `kmod-usb-printer`（usblp.ko）；
- 9100 RAW 打印服务 `p910nd`（后端），LuCI 界面为官方原生 `luci-app-p910nd`；
- USB 枚举工具 `usbutils`（lsusb 等）；
- Carbon 主题（原版，未打补丁）作为出厂默认主题；
- 中文界面、fwupdate、ttyd、htop、curl 等基础排障/升级工具；
- 保留 initramfs 救砖镜像；
- Release 压缩包包含 sysupgrade、initramfs、SHA256 和 buildinfo。

上游默认自带的 Bootstrap 主题、ZTE 业务管理页、CPUFreq、NPU/PON 模块等均按上游原样保留；上游 Design 主题已从本固件移除，界面仅使用 Carbon。

外部源码版本锁定在 `configs/external-packages.conf`：

- Carbon 主题：`a65c3a75c9db68d7dabb62a1e9b34a0fb730e846`

## 手动构建

进入 GitHub 仓库的 **Actions** 页面，选择 **Build F7005MV3 Print Server**，点击 **Run workflow**。

- 构建分支为 `print-server`；上游默认使用 `fxfall/ZWRT@next`，也可在 `zwrt_ref` 里填指定分支、tag 或完整 commit SHA。
- 首次云端构建需要生成工具链缓存，耗时会比后续命中缓存时长。

刷机前仍需备份原厂关键分区，并确认 TTL/TFTP 救砖方式。

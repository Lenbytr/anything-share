# Code signing policy / 代码签名政策

Release code signing is **not** configured for `anything-share` at this time.

`anything-share` 当前尚未配置正式代码签名证书。

## English

**Current status:** `anything-share` installers are unsigned / local builds. Windows SmartScreen may warn. Always verify the source repository and SHA-256 checksum before running any installer; never bypass verification for untrusted downloads.

### What is signed

No external signing service is integrated in `anything-share`. Installers should be built from this repository or obtained only from [GitHub Releases](https://github.com/Lenbytr/anything-share/releases) with a verified SHA-256 digest.

If Setup finds no supported AirDrop adapter, it selects LAN-only mode and skips the AirDrop driver and its signing certificate.

On the AirDrop path, Setup creates a separate certificate on your PC and adds it to the local machine's Trusted Root Certification Authorities and Trusted Publishers stores. Setup signs the register-proxy catalog and DLL. If the installer includes the WinUSB driver package, Setup also signs its catalog. Setup then deletes the private key. See the [user guide](USAGE.md).

See the [desktop proxy staging and removal test](REGPROXY-TEST.md).

### Team roles

Maintained in [`Lenbytr/anything-share`](https://github.com/Lenbytr/anything-share).

### Privacy policy

This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it. See [`docs/anything-share/PRIVACY.md`](anything-share/PRIVACY.md). Bundled third-party components are listed in the [credits](CREDITS.md).

### Report a problem

If an installer has an invalid checksum or seems to have been tampered with, do not run it, and [open an issue](https://github.com/Lenbytr/anything-share/issues).

## 中文

**目前状态：** `anything-share` 当前尚未配置正式代码签名证书，本地或未签名构建可能会触发 Windows SmartScreen 提示。运行前请务必核对来源仓库与 SHA-256 摘要，不要跳过对未验证文件的检查。

### 签名的内容

`anything-share` 未集成外部签名服务。安装包请从本仓库自行构建，或仅从 [GitHub Releases](https://github.com/Lenbytr/anything-share/releases) 获取并核对 SHA-256 摘要。

如果安装程序没有检测到受支持的 AirDrop 网卡，就会进入仅局域网共享模式，跳过 AirDrop 驱动程序的安装，也不会为该驱动程序创建签名证书。

安装 AirDrop 驱动程序时，安装程序会在你的电脑上单独生成一个证书，并将它添加到本地计算机的“受信任的根证书颁发机构”和“受信任的发布者”证书存储中。安装程序会为寄存器代理驱动程序的目录文件和 DLL 签名。如果安装包包含 WinUSB 驱动程序包，还会为该驱动程序包的目录文件签名。随后，安装程序会删除私钥。详见[使用指南](USAGE.zh-CN.md)。

参见[桌面版代理驱动程序的暂存和移除测试（英文）](REGPROXY-TEST.md)。

### 团队分工

由 [`Lenbytr/anything-share`](https://github.com/Lenbytr/anything-share) 维护。

### 隐私政策

除非用户明确要求，本程序不会把任何信息发送到外部服务器。详见 [`docs/anything-share/PRIVACY.md`](anything-share/PRIVACY.md)。打包的第三方组件见[致谢与代码来源](CREDITS.zh-CN.md)。

### 报告问题

如果安装包的摘要无效，或者看起来被改动过，请不要运行，并[提交 issue](https://github.com/Lenbytr/anything-share/issues)。

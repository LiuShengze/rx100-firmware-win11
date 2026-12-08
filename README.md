# Sony DSC-RX100 firmware 1.10 — Windows 11 update guide

Unofficial guide and verification scripts. **Not affiliated with Sony.**

This repository hosts **no Sony binaries**. Sony's download agreement does not
allow redistributing the firmware/updater, so the scripts here download the
official file from Sony's own CDN and verify it before you run it.

---

## 中文说明

### 这是什么

第一代 RX100（DSC-RX100）的最后一个固件是 **C 1.10（2015-01-20）**，只修复
「自动对焦时镜头偶尔异响/振动」这一项，没有功能更新。官方更新器是 Windows
程序，页面标注支持到 Windows 8.1（部分地区页面标到 Windows 10）。

不少人卡在两件事上：

1. 索尼的下载域名 `support.d-imaging.sony.co.jp` 在中国大陆经常连不上；
2. 2015 年的更新器能不能在 Windows 11 上跑，没有现成答案。

这个仓库给你可复现的下载与校验步骤，以及 Windows 11 上的操作顺序。

### 为什么仓库里没有固件文件

索尼在中国区下载页面的《在线下载协议》明确禁止复制、传播、反向工程该软件。
把 119 MB 的官方 exe 传到 GitHub 属于再分发，会被下架，也可能违反许可。
所以这里只放：**官方 CDN 直链、大小与 SHA-256、数字签名校验脚本、操作步骤**。

### 下载（两个官方区域版本任选其一）

| 区域 | 直链 | 大小 | SHA-256 |
| --- | --- | --- | --- |
| 中国区（Sony China 00000185） | `https://di.update.sony.net/IMT/Update_DSCRX100V110.exe` | 119,461,904 B | `7FC73AD23F5E1872FEAB55B4BAA774B969ADB52775BBA5A2365D15035BFFA155` |
| 日本区（Sony JP） | `https://di.update.sony.net/DSC/hekyNbsViU/Update_DSCRX100V110.exe` | 87,437,400 B | `0FC233E9CD6C582A39386838E255C92232DD7B057080EAF79EC2D1D79AE1DD8B` |

说明：官方页面（如 `service.sony.com.cn/download/firm/00000185.html`）里的按钮
最终指向 `support.d-imaging.sony.co.jp`，该域名在国内常不可达。同一个文件在
索尼的 Akamai CDN `di.update.sony.net` 上可直连，路径就是把官方链接里的
`/download/` 前缀去掉。两个区域版本都是官方正品，签名者均为 **Sony
Corporation**；中国区那份的 PE 时间戳是 2022-07-07（索尼后来重新打包过）。

一键下载并校验：

```powershell
powershell -ExecutionPolicy Bypass -File .\download-firmware.ps1 -Region cn
```

### 校验

脚本会依次检查：

1. 文件大小与上表一致；
2. Authenticode 签名为 `Valid`，签名者包含 `Sony Corporation`；
3. SHA-256 与上表一致。

手动校验：

```powershell
powershell -ExecutionPolicy Bypass -File .\verify-firmware.ps1 -Path .\downloads\Update_DSCRX100V110.exe
```

### Windows 11 上更新的步骤

> 未在实机验证（本仓库作者当时没有数据线）。下面按官方流程 + Windows 11
> 兼容性设置编写；风险自负。

1. 相机电池充满（至少 3 格，建议满电）；**取出 SD 卡**；
2. 相机：MENU → 设置（第 3 页）→ **USB 连接 → 大容量存储（Mass Storage）**；
3. 用**原装 USB 线**连接相机与电脑，等 Windows 识别；
4. 右键 `Update_DSCRX100V110.exe` → 属性 → 兼容性 → 勾选
   「以兼容模式运行这个程序：Windows 8」+「以管理员身份运行」；
5. 按更新器提示：确认版本 1.00 → 确认重启相机 → 进度条约 10–15 分钟；
6. **全程不要关机、拔线、让电脑休眠**；
7. 完成后相机会自动重启，可能显示「数据修复中」，属正常；
8. 更新后：MENU → 设置（第 3 页）→ 版本，应显示 **Ver.1.10**。

### 如果官方更新器在 Windows 11 上不工作

- **PMCA-RE RELOADED**（开源，Rust，Windows/macOS/Linux）：
  <https://github.com/masterflai/pmca-re-reloaded> — 可导入索尼官方更新器文件并
  通过 USB 刷机。刷固件是它标注的最危险操作，务必满电、不要中断。
- 或者用 VirtualBox / VMware 装一个 Windows 7 / 8.1 虚拟机，把 USB 直通进去，
  跑官方更新器。
- 或者借一台 Windows 7/8.1 的旧电脑 / 旧 Mac。

### 风险

- 刷机中断可能让相机无法开机；电池电量不足时不要开始；
- 更新到 1.10 后无法回退到 1.00；
- 这个更新只改善对焦噪音，不是功能升级，请自行判断是否值得。

---

## English summary

The first-generation Sony RX100 (DSC-RX100) has one firmware update, **C 1.10**
(2015-01-20), which only reduces lens noise/vibration during autofocus.

Sony's download host `support.d-imaging.sony.co.jp` is often unreachable from
mainland China. The same official files are served by Sony's Akamai CDN:

- China build (119,461,904 B):
  `https://di.update.sony.net/IMT/Update_DSCRX100V110.exe`
- Japan build (87,437,400 B):
  `https://di.update.sony.net/DSC/hekyNbsViU/Update_DSCRX100V110.exe`

This repository hosts no Sony binaries because Sony's download agreement
forbids redistribution. It provides `download-firmware.ps1` (downloads from
Sony's CDN and verifies size, SHA-256 and the Authenticode signature of
**Sony Corporation**) and `verify-firmware.ps1`, plus the Windows 11 procedure
(compatibility mode "Windows 8" + Run as administrator, camera in Mass Storage
mode, SD card removed, fully charged battery).

If the official updater refuses to run on Windows 11, try
[PMCA-RE RELOADED](https://github.com/masterflai/pmca-re-reloaded) or a
Windows 7/8.1 virtual machine. Flashing is risky; do not interrupt it.

## License

MIT for the scripts and text in this repository. The firmware and updater are
Sony's, are not included here, and remain subject to Sony's terms.

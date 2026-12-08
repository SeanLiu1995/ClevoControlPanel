<div align="center">

<img src="assets/icon.svg" width="72" height="72" alt="Clevo Control Panel">

# Clevo Control Panel

为蓝天（Clevo）模具笔记本打造的原生控制中心：性能模式、风扇散热、RGB 键盘、电池养护、MUX 与系统开关，一个窗口全部搞定。

![Platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011%20x64-0078D4?style=flat-square)
![Version](https://img.shields.io/badge/version-2.0.0-success?style=flat-square)
![License](https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square)
![Runtime](https://img.shields.io/badge/runtime-none%20required-lightgrey?style=flat-square)

[下载](#下载与安装) · [功能](#功能一览) · [兼容性](#兼容性) · [常见问题](docs/faq.md) · [English](README.en.md)

</div>

---

## 简介

蓝天模具（Clevo / 同方准系统）笔记本的原厂控制中心普遍体积大、依赖 WebView 与 .NET 运行时、后台常驻多个服务，而且机型一变就装不上。

**Clevo Control Panel 把这些能力重新做成了一个原生小程序**：单文件启动、无运行时依赖、直接对话 EC，界面用 Rust 渲染，托盘静默驻留。原厂 Control Center 能做的核心调节，这里都能做；原厂做不到的诊断与联动（能力矩阵、温度趋势、风扇曲线示意），这里补上了。

> 本项目为第三方独立实现，与蓝天电脑（Clevo）及任何整机品牌无隶属关系。

## 功能一览

界面按「性能模式 / 散热与风扇 / 键盘灯效 / 设备与电池 / 系统与设置」五个分区组织，顶部常驻实时遥测。

| 分区 | 能力 |
| --- | --- |
| **性能模式** | 安静、省电、娱乐、性能四档电源策略切换；**Turbo 强冷**一键把风扇拉满，用于高负载快速降温或清灰后除尘 |
| **散热与风扇** | 自动 / 静音 / 无噪 / 最大 / Max-Q / 自定义风扇策略；转速偏移按 ±10% 步进叠加在 EC 原厂曲线上；**风扇除尘**脉冲；**高温应急强冷**（CPU ≥ 94 °C 或 GPU ≥ 86 °C 自动介入）；实时风扇曲线示意（出厂曲线 / 当前曲线 / 偏移量） |
| **键盘灯效** | 单色背光与整区 RGB 双模式；16 色预设 + 自定义 RGB；常亮、呼吸、循环、波浪、律动、闪烁等动态灯效及速率调节；四档亮度；无操作自动休眠（30 秒 / 1 分钟 / 常亮）；实时背光预览 |
| **设备与电池** | 电池充电上限 80% / 90% / 100% / 关闭，起充点独立调节；显卡输出（MUX）仅核显 / 混合 / 独显直连，切换后重启生效；屏幕刷新率快速切换；Fn 锁定、禁用 Win 键防误触、Win / Fn 键位互换（写入 NVRAM）；精确触控板开关 |
| **系统与设置** | 护眼蓝光滤镜四档（关 / 轻 / 中 / 高）；浅色与深色主题、背景通透度无级调节；开机自启（登录后静默驻留托盘）；关闭窗口驻留后台；全局唤起快捷键（预设 `Ctrl+Q`、`Ctrl+Alt+C`，支持任意组合键录制）；原厂 `CCDCHUService` 挂起 / 恢复，避免两边抢 EC |
| **实时遥测** | CPU / GPU 温度、CPU / GPU 风扇转速、CPU 利用率、内存占用、AC 供电状态，附温度趋势曲线 |
| **诊断** | 硬件能力矩阵：逐项标明当前机型 EC 支持哪些指令；**模拟模式**在无蓝天硬件时也能完整预览界面与联调 |

所有调节项都遵循同一原则：**先探测机型能力，再决定是否下发**。EC 不支持的项会直接标注为不可用并给出原因，而不是静默失败或让风扇乱转。

## 下载与安装

1. 打开 [Releases](../../releases) 页面，下载最新版 `ClevoControlPanel-v2.0.0-win-x64.zip`。
2. 解压到任意固定目录，**不要单独移动 `clevo-app.exe`**——它与 `InsydeDCHU.dll` 必须放在同一层。
3. 右键 `clevo-app.exe` → **以管理员身份运行**（程序清单已声明 `requireAdministrator`，正常情况下会直接弹 UAC）。
4. 首次启动会做硬件探测，右上角显示当前连接通道与机型；识别成功即可开始调节。
5. 想让它常驻：设置里打开「开机自启」，之后启动时静默驻留托盘，点托盘图标唤起窗口。

详细的安装、卸载与迁移步骤见 [docs/install.md](docs/install.md)。

> **运行要求**：Windows 10 / 11 64 位，管理员权限，蓝天（Clevo）模具且 EC 暴露 Insyde ACPI / WMI 控制接口。无需安装 .NET 或 VC++ 运行时。

## 兼容性

程序通过两条通道与 EC 通信，按优先级自动探测：

1. `InsydeDCHU.dll` + **AcpiBridge**（WMI 类 `CLEVO_GET`）——机型能力最全
2. `ACPI\CLV0001` 设备节点上的 AcpiBridge 通道——无 DLL 时的备选
3. 两者都不可用时进入**模拟模式**，仅用于界面预览，不下发任何硬件指令

| 项目 | 说明 |
| --- | --- |
| 系统 | Windows 10 / 11 x64 |
| 权限 | 必须管理员（直接读写 EC / ACPI） |
| 蓝天硬件 | 需具备 Insyde ACPI 或 `CLEVO_GET` WMI 接口；非蓝天模具会明确提示「未检测到蓝天 ACPI/WMI 控制接口」 |
| 原厂软件 | 建议挂起 `CCDCHUService`；两者同时占用 EC 时，部分指令会被拒绝（返回码 121） |
| 已验证机型 | 见 [docs/compatibility.md](docs/compatibility.md)，欢迎在 Issue 里补充你的机型与 EC 版本 |

各功能的可用性**按机型逐项判定**：比如老模具没有 MUX、没有 RGB 整区背光、EC 不提供电池充电上限，对应开关会显示为不可用，不影响其余功能。
原项目链接：https://github.com/xukuncai-hub/ClevoControlPanel

## 常见问题

**提示「未找到 InsydeDCHU.dll」？**
DLL 必须与 `clevo-app.exe` 同目录。若原厂控制中心已安装，程序也会尝试 `C:\Windows\System32`、`DriverStore\FileRepository` 与 `Program Files (x86)\ControlCenter` 下的副本。

**切换 MUX 或某些开关返回 121 / 被拒绝？**
先确认以管理员身份运行；仍失败时在设置里挂起原厂 `CCDCHUService` 后重试。个别指令（如 MUX）在部分机型上只能在 BIOS 内修改。

**风扇调节没反应？**
多半是该机型 EC 不支持软件侧风扇策略，去「诊断 → 硬件能力矩阵」看具体哪一项不可用。

**会不会把机器搞坏？**
所有写入都限定在 EC 公开的调节接口内（电源模式、风扇策略、灯效、充电阈值等），不涉及 BIOS 刷写与电压/功耗墙改写。但风扇策略与充电阈值属于硬件层设置，请自行评估风险，详见下方免责声明。

更多问题见 [docs/faq.md](docs/faq.md)。

## 工作原理

```
clevo-app.exe  ──►  InsydeDCHU.dll  ──►  AcpiBridge (WMI: CLEVO_GET)  ──►  EC
       │                    └────────►  ACPI\CLV0001 通道
       └──►  Win32 API：电源方案、显示模式、刷新率、Gamma、注册表、触摸板
```

- 机型识别读取 `HARDWARE\DESCRIPTION\System\BIOS` 下的 `SystemManufacturer` / `SystemProductName` / `BaseBoardProduct`，映射到对应的能力表。
- 配置保存在 `%APPDATA%\ClevoControlPanel`，自启项写入当前用户 `Run` 注册表键。
- 程序内含单实例互斥体与快捷键守护进程（`--hotkey-daemon`），保证托盘、全局热键、后台驻留互不冲突。

## 命令行与托盘

托盘菜单与命令行共用同一套入口，方便脚本调用：

```powershell
clevo-app.exe show                    # 唤起控制面板
clevo-app.exe mode quiet              # 安静模式（saving / entertainment / performance 同理）
clevo-app.exe mode turbo              # Turbo 强冷
clevo-app.exe quit                    # 退出后台
```

## 目录结构

```
ClevoControlPanel/
├── README.md                  # 项目说明（中文）
├── README.en.md               # 项目说明（English）
├── CHANGELOG.md               # 版本记录
├── LICENSE                    # GPL-3.0
├── NOTICE.md                  # 第三方组件与授权说明
├── SECURITY.md                # 安全披露
├── assets/                    # 图标与静态资源（icon.svg）
├── docs/
│   ├── install.md             # 安装、升级、卸载、与原厂服务共存
│   ├── features.md            # 各分区功能细节与配置文件说明
│   ├── compatibility.md       # EC 通道、能力矩阵、已实测机型
│   └── faq.md                 # 常见问题
├── scripts/
│   └── make-release.ps1       # 打包发行包（exe + dll → zip + SHA-256）
└── .github/ISSUE_TEMPLATE/    # 反馈模板（Bug / 机型兼容性 / 功能建议）
```

发行包结构：

```
ClevoControlPanel-v2.0.0-win-x64/
├── clevo-app.exe        # 主程序（约 38 MB，静态链接，无运行时依赖）
└── InsydeDCHU.dll       # Insyde EC 访问中间层（与主程序同级）
```

## 关于源码

本仓库目前用于**版本发布与文档**，暂不包含程序源代码。若你计划自行分发预编译二进制，请注意 GPL-3.0 要求同时提供对应的完整源代码（或有效的书面要约），发布前请补齐源码仓库或调整许可策略。

## 参与贡献

- **反馈 Bug**：用 [Bug 模板](.github/ISSUE_TEMPLATE/bug_report.yml) 提交，务必填写机型、EC 版本、系统版本，以及「诊断 → 硬件能力矩阵」的截图或导出。
- **补充兼容性**：告知机型与各功能实测结果，会汇总进兼容性表。
- **提交代码**：欢迎 PR，请保持一处改动一件事，并在描述里说明测试机型。

## 许可与第三方组件

- 本项目文档与代码以 **GNU GPL-3.0** 发布，详见 [LICENSE](LICENSE)。
- `InsydeDCHU.dll` 为 Insyde 随原厂控制中心分发的组件，**不适用本项目的 GPL-3.0 许可**，仅作为运行时依赖原样附带，版权归其各自权利人所有。详见 [NOTICE.md](NOTICE.md)。
- Clevo、蓝天、Insyde 等名称与商标归各自权利人所有，本项目与其无隶属或背书关系。

## 免责声明

本软件按「现状」提供，不附带任何明示或暗示担保。风扇策略、电源模式、充电阈值、MUX 与 NVRAM 键位等设置直接作用于硬件层，**使用风险由使用者自行承担**。若因此造成硬件异常、数据丢失或保修争议，作者不承担责任。不确定的选项，建议先看「硬件能力矩阵」再动手。

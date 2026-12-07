# 兼容性与硬件

## EC 通信通道

程序按优先级探测三条路径，成功一条即停：

| 优先级 | 通道 | 说明 |
| --- | --- | --- |
| 1 | `InsydeDCHU.dll` + **AcpiBridge**（WMI 类 `CLEVO_GET`） | 能力最全，绝大多数蓝天模具走这条 |
| 2 | `ACPI\CLV0001` 设备节点上的 AcpiBridge | 有 ACPI 设备但缺 DLL 时的备选 |
| 3 | 模拟模式 | 都没有时进入，仅供界面预览，**不下发任何硬件指令** |

`InsydeDCHU.dll` 的搜索顺序：

```
程序同级目录  →  C:\Windows\System32
              →  C:\Windows\System32\DriverStore\FileRepository\dchuclevoinsydeacpibridge*
              →  C:\Program Files (x86)\ControlCenter\InsydeDCHU.dll
              →  C:\Program Files (x86)\ControlCenter\DCHU\InsydeDCHU.dll
              →  C:\Program Files\ControlCenter\InsydeDCHU.dll
```

机型识别读取 `HARDWARE\DESCRIPTION\System\BIOS` 下的 `SystemManufacturer`、`SystemProductName`、`BaseBoardProduct` 三个值，再映射到能力表。因此**同模具不同品牌（蓝天、神舟、机械革命、雷神、未来人类等）通常能通用**，只要主板方案一致。

## 能力矩阵

功能是否可用由 EC 指令集决定，而不是由品牌决定。程序内「诊断 → 硬件能力矩阵」会逐项列出：

| 能力项 | 依赖 | 常见不支持原因 |
| --- | --- | --- |
| 电源模式四档 | 蓝天 EC 电源模式指令 | 老模具只实现部分档位 |
| 风扇策略 / 偏移 | 风扇策略指令 + 温控表 | EC 只读，软件侧不可写 |
| 风扇除尘 | 除尘专用指令 | 2018 年前后的部分模具未实现 |
| RGB 键盘 | 分区 RGB 指令 + 键盘型号 | 单色背光机型只有亮度控制 |
| 电池充电上限 / 起充点 | 充电阈值指令 | 部分模具仅 BIOS 内置 |
| 显卡 MUX | MUX 切换指令 | 无 MUX 硬件的机型；或仅允许 BIOS 内修改 |
| 刷新率切换 | 显示模式枚举 | 面板/驱动不支持热切换 |
| Fn 锁定 / Win 键 / Win-Fn 互换 | 键盘 EC 指令 + NVRAM | 个别模具无 NVRAM 键位区 |
| 蓝光滤镜 | Gamma 控制 | 开启 HDR 时系统禁止修改 |

## 已实测机型

| 机型 | 主板 / BIOS | 通道 | 原厂服务 | 备注 |
| --- | --- | --- | --- | --- |
| 神舟 HASEE `NH5x_7xRCx,RDx`（蓝天 NH5x 系列） | INSYDE `1.07.13wTHZX4`（2019-08-21） | InsydeDCHU + AcpiBridge（`ACPI\CLV0001`、`ACPI\CLV0002` 在线） | `CCDCHUService` 运行中 | 未提供 `root\WMI\CLEVO_GET` 类，走 AcpiBridge 通道 |

> 上表为通道层实测结论；各功能项的实际可用性请在程序内查看「硬件能力矩阵」，那里读取的是你的 EC 实时回执，比表格更准。

## 提交你的机型

请新建 Issue（选择 **机型兼容性反馈** 模板），或在讨论区附上：

1. `Win32_ComputerSystem` / `Win32_BaseBoard` / `Win32_BIOS` 三个信息（厂商、型号、BIOS 版本）；
2. 程序右上角显示的连接状态文字；
3. 「硬件能力矩阵」截图；
4. 逐项实测结果（哪些能用、哪些灰掉、有没有异常）。

快速取机型信息的命令：

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer,Model
Get-CimInstance Win32_BaseBoard | Select-Object Manufacturer,Product
Get-CimInstance Win32_BIOS | Select-Object Manufacturer,SMBIOSBIOSVersion,ReleaseDate
```

汇总后会更新到上表，帮助同模具用户判断可用性。

## 已知限制

- **不支持非蓝天模具**：其他方案（如部分广达、仁宝准系统）没有 `CLV0001` ACPI 设备，程序只会进入模拟模式。
- **不能替代 BIOS 设置**：MUX、部分功耗墙、风扇曲线的默认值仍由 BIOS 决定；软件层只能在 EC 允许的范围内调整。
- **不写 BIOS、不改电压**：不做 BIOS 刷写、不做 undervolt/超频，避免不可恢复的风险。
- **同一时刻只应有一个软件控制 EC**：与原厂 ControlCenter 并用时先挂起 `CCDCHUService`。
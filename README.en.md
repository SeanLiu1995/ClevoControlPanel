<div align="center">

<img src="assets/icon.svg" width="72" height="72" alt="Clevo Control Panel">

# Clevo Control Panel

A native control center for Clevo (Tongfang / "蓝天") barebone laptops — power modes, fan control, RGB keyboard, battery care, MUX and system switches in one small window.

![Platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011%20x64-0078D4?style=flat-square)
![Version](https://img.shields.io/badge/version-2.0.0-success?style=flat-square)
![License](https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square)
![Runtime](https://img.shields.io/badge/runtime-none%20required-lightgrey?style=flat-square)

[中文说明](README.md) · [Download](#install) · [Features](#features) · [Compatibility](#compatibility)

</div>

---

## Why

OEM control centers for Clevo-based laptops are heavy: they pull in a WebView, ship a .NET stack, keep several background services alive, and often refuse to install on a rebadged model.

**Clevo Control Panel re-implements the useful 10%** as a single native binary — no runtime, no installer, no background services — that talks to the embedded controller directly and lives quietly in the tray.

> Independent third-party project. Not affiliated with or endorsed by Clevo or any laptop brand.

## Features

| Area | What you get |
| --- | --- |
| **Power modes** | Quiet, Power Saving, Entertainment, Performance; one-click **Turbo** for maximum cooling |
| **Fan & thermals** | Auto / Silent / Noiseless / Max / Max-Q / Custom fan profiles; fan offset in ±10% steps layered on the stock EC curve; dust-removal pulse; emergency cooling triggered at CPU ≥ 94 °C or GPU ≥ 86 °C; live fan curve chart (stock / current / offset) |
| **Keyboard lighting** | Single-zone and full per-zone RGB; 16 presets plus custom RGB; static, breathing, cycle, wave, rhythm, flash effects with speed control; four brightness levels; idle timeout (30 s / 1 min / always on); live preview |
| **Devices & battery** | Charge limit 80% / 90% / 100% / off with separate start threshold; GPU MUX (iGPU only / hybrid / discrete, reboot to apply); display refresh-rate switching; Fn lock, Win-key disable, Win/Fn swap (stored in NVRAM); precision touchpad toggle |
| **System** | Blue-light filter in four levels; light/dark theme with adjustable glass opacity; start with Windows (silent tray); keep running when the window closes; global hotkey (`Ctrl+Q`, `Ctrl+Alt+C` presets, any combo via recording); suspend/resume the OEM `CCDCHUService` to stop both apps fighting over the EC |
| **Telemetry** | CPU / GPU temperature, fan RPM, utilization, memory usage, AC state, plus a temperature trend chart |
| **Diagnostics** | Hardware capability matrix showing exactly which EC commands this model answers, and a simulation mode for UI work without Clevo hardware |

Every control is **capability-gated**: unsupported features are marked unavailable with a reason instead of silently failing.

## Install

1. Grab `ClevoControlPanel-v2.0.0-win-x64.zip` from [Releases](../../releases).
2. Extract to a permanent folder — `clevo-app.exe` and `InsydeDCHU.dll` must stay side by side.
3. Run `clevo-app.exe` **as administrator** (the manifest requests elevation, so UAC should prompt).
4. Install details, uninstall and migration: [docs/install.md](docs/install.md) (Chinese).

**Requirements:** Windows 10 / 11 x64, administrator rights, a Clevo barebone whose EC exposes the Insyde ACPI or `CLEVO_GET` WMI interface. No .NET or VC++ runtime needed.

## Compatibility

Two EC channels are probed automatically, in order:

1. `InsydeDCHU.dll` + **AcpiBridge** (WMI class `CLEVO_GET`) — full feature set
2. AcpiBridge through the `ACPI\CLV0001` device node — fallback without the DLL
3. Simulation mode when neither is present (UI only, no hardware writes)

Feature availability is decided **per model**: older barebones without a MUX, per-zone RGB or a battery charge limit simply show those switches as unavailable. Model and EC tables live in [docs/compatibility.md](docs/compatibility.md) (Chinese); feel free to open an issue with your model and EC version.

## Command line

```powershell
clevo-app.exe show                    # open the panel
clevo-app.exe mode quiet              # also: saving / entertainment / performance
clevo-app.exe mode turbo              # turbo / max cooling
clevo-app.exe quit                    # exit the tray app
```

## Source code

This repository currently hosts **releases and documentation** only; the application source is not included yet. Note that GPL-3.0 requires the corresponding source to be made available when you distribute prebuilt binaries.

## License

- Documentation and code in this repository: **GNU GPL-3.0** — see [LICENSE](LICENSE).
- `InsydeDCHU.dll` is an Insyde component distributed with the OEM control center. It is **not** covered by GPL-3.0 and is bundled unmodified as a runtime dependency. See [NOTICE.md](NOTICE.md).

## Disclaimer

Provided "as is", without warranty of any kind. Fan profiles, power modes, charge thresholds, MUX and NVRAM key remapping act directly on hardware — use at your own risk. Check the capability matrix before changing anything you are unsure about.

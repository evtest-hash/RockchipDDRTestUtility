# Rockchip DDR Test Utility

Identify the memory on a Rockchip board, check DDR soldering, and measure signal margins over USB. Use the macOS app or the command-line tool (CLI) on macOS and Linux.

[Download from GitHub Releases](https://github.com/evtest-hash/RockchipDDRTestUtility/releases) · [Supported chips](#supported-chips) · [Installation](#download-and-install) · [macOS app](#use-the-macos-app) · [Command line](#use-the-command-line)

![The macOS app showing a successful DDR soldering test](assets/screenshot.png)

| What you want to check | macOS app | macOS and Linux CLI |
| --- | --- | --- |
| Identify DDR type, capacity, and channel layout | Enable **自动探测配置** (Auto-detect) in soldering mode | `--detect` |
| Check the solder joints and DDR connections | **焊接** (Soldering) | `--solder` |
| Measure receive and transmit margins for each data line | **眼图** (Eye scan) | `--eyescan` |

## Supported chips

All chips in the table support soldering tests. The CLI requires automatic detection for `--solder`. For chips without automatic detection, select the configuration manually in the macOS app.

| SoC | USB PID | 焊接 | 自动探测 | 眼图 |
|-----|---------|:----:|:-------:|:----:|
| RK3588 | 0x350B | ✅ | ✅ | ✅ |
| RK3576 | 0x350E | ✅ | ✅ | ✅ |
| RK3568 / RK3566 | 0x350A | ✅ | ✅ | ✅ |
| RK3288 | 0x320A | ✅ | ✅ | — |
| RK3562 | 0x350C | ✅ | — | — |
| RK3399 | 0x330C | ✅ | — | — |
| RK3368 | 0x330A | ✅ | — | — |
| RK3326 / PX30 / RK3326S / PX30S | 0x330D | ✅ | — | — |
| RK3328 / rk322xh | 0x320C | ✅ | — | — |
| RK322X | 0x320B | ✅ | — | — |
| RK3308 | 0x3308 | ✅ | — | — |
| RK3188 | 0x310B | ✅ | — | — |
| RK3168 | 0x300B | ✅ | — | — |
| RK3128 | 0x310C | ✅ | — | — |
| RK3126 / RK3126C | 0x310D | ✅ | — | — |
| RK3066 / RK3066A | 0x300A | ✅ | — | — |
| RK3036 | 0x301A | ✅ | — | — |
| RK3026 / RK3028A | 0x292C | ✅ | — | — |
| RK2926 / RK2928 | 0x292A | ✅ | — | — |
| RK29 | 0x290A | ✅ | — | — |
| RV1126 | 0x110C | ✅ | — | — |

The tool can identify RK3506 but has no test configuration for it. Configurations are included for RK3028, RK3528, RV1126B, and RV1126BP, but the tool cannot identify these chips automatically over USB.

## Download and install

Choose a file from [Releases](https://github.com/evtest-hash/RockchipDDRTestUtility/releases) for the **computer running the test**. For Linux, choose `v3.2` or later.

| Host computer | Interface | File |
| --- | --- | --- |
| macOS 12 or later, Apple silicon or Intel | Desktop app | `RockchipDDRTestUtility.dmg` |
| macOS 12 or later, Apple silicon or Intel | CLI | `RockchipDDRTestUtilityCLI-macos.tar.gz` |
| Linux ARM64 (`aarch64`) | CLI | `RockchipDDRTestUtilityCLI-linux-arm64.tar.xz` |
| Linux Intel or AMD (`x86_64`) | CLI | `RockchipDDRTestUtilityCLI-linux-x86_64.tar.xz` |

Each CLI archive contains one executable with the test configurations built in. You can move it anywhere without copying a separate `DDRTestFiles` folder.

### macOS

For the desktop app, open the DMG and drag **Rockchip DDR Test Utility** to **Applications**.

For the CLI, open Terminal in the download folder and extract the archive.

```sh
tar -xzf RockchipDDRTestUtilityCLI-macos.tar.gz
./RockchipDDRTestUtilityCLI --help
```

### Linux

Run `uname -m` to check your computer's architecture. On Debian or Ubuntu, install the USB and compression libraries and the archive tools. Run these commands in the download directory, replacing `arm64` with `x86_64` if needed.

```sh
sudo apt install libusb-1.0-0 liblzma5 xz-utils
tar -xJf RockchipDDRTestUtilityCLI-linux-arm64.tar.xz
./RockchipDDRTestUtilityCLI --help
```

Allow about 90 MiB of temporary space per active test.

**USB permissions** — Your account needs read and write access to the board's USB device. If access is denied, check the udev rules for Rockchip vendor ID `2207` and your board's [product ID](#supported-chips). Reconnect the board after updating permissions.

## Use the macOS app

1. Put the board in **Maskrom** mode using the instructions for your board. Connect its USB download port to the Mac with a data cable.
2. Open the app. If several boards are connected, choose the target by USB port in the toolbar.
3. Choose a test.
   - **焊接** (Soldering) — Leave **自动探测配置** (Auto-detect) enabled to select a matching configuration automatically. For manual selection, turn it off and use **请选择配置** (Select configuration).
   - **眼图** (Eye scan) — The scan selects its own settings. **开始** stays disabled if the chip does not support eye scans.
4. Click **开始** (Start). Keep the board connected until the result appears at the bottom of the window.
5. Click **保存测试日志** (Save test log) or **保存眼图日志** (Save eye scan log) to save the result.

| Soldering test | Eye scan |
| :---: | :---: |
| ![Soldering mode with the configuration menu](assets/solder-idle.png) | ![Eye scan mode](assets/eyescan-idle.png) |

## Use the command line

Put the board in **Maskrom** mode and connect its USB download port to the computer. Open a terminal in the folder containing the extracted CLI. Check that the board appears in the list.

```sh
./RockchipDDRTestUtilityCLI --list
```

With one board connected, choose one command.

| Check | Command |
| --- | --- |
| Identify memory and find a matching configuration | `./RockchipDDRTestUtilityCLI --detect` |
| Detect memory and test soldering in one step | `./RockchipDDRTestUtilityCLI --solder` |
| Scan signal margins | `./RockchipDDRTestUtilityCLI --eyescan` |

Each check requests a reset back to Maskrom. Wait for the board to reappear before starting another check. Use `--quiet` to hide progress messages or `--help` to see all options.

### Select a board when several are connected

List the boards and copy the `deviceID` of the one you want to test.

```sh
./RockchipDDRTestUtilityCLI --list --json
```

Pass that ID to each test with `--device-id`. Replace the example ID below with the one you copied.

```sh
./RockchipDDRTestUtilityCLI --solder --device-id 001-1.1-2207-350A-NA
```

Keep the board on the same USB port. The device ID is enough for normal use.

**Optional address check** — Add `--usb-address` with the listed `usbAddress` to check the current USB address. After a reset, use `returnedAddress` for the next check or list the boards again.

## JSON output and exit codes

Add `--json` to write one JSON object to standard output. Progress messages go to standard error, so you can save the result directly to a file.

```sh
./RockchipDDRTestUtilityCLI --solder --json > solder.json
```

Here is an excerpt from a sample soldering result.

```json
{
  "mode": "solder",
  "pass": true,
  "deviceID": "001-1.1-2207-350A-NA",
  "detect": {
    "type": "LPDDR4",
    "capacityMB": 2048,
    "channels": 1
  }
}
```

The full result can include the chip's `serial` and `chipVariant`, the soldering log in `solder.log`, or the scan output in `eyescan.transcript`.

| Exit code | JSON result | Meaning |
| :---: | --- | --- |
| `0` | `pass: true` | The check passed, or `--list` found at least one board. |
| `1` | `pass: false` with `errorCode` | No verdict. Read `errorMessage`, resolve the issue, and retry. |
| `2` | `pass: false` without `errorCode` | The check failed. Review the result for the requested test. |

## Understand the results

The app displays **测试通过** (Passed), **测试失败** (Failed), or **未测出结论** (No verdict). A USB interruption or timeout can leave a board untested. Check the connection and repeat the test before judging the board.

- **Detection** passes when the memory matches exactly one configuration. The CLI returns `2` if no configuration matches. If several match, it returns `1` with `ambiguousCfg`. Use the macOS app to select the correct configuration manually.
- **Soldering** passes when the board reports a successful test. If detection stopped before the test began, check the detection result first.
- **Eye scan** passes when the scan finishes and every channel reports a pass. The [eye scan log](assets/eyescan-pass.png) shows the receive and transmit margins for individual data lines.

| If you see | What to do |
| --- | --- |
| `noDevice` | Check the USB cable and confirm the board is in Maskrom mode. Loader and ADB devices do not appear in the list. With several boards attached, check the selected ID. |
| `unsupportedSoc` | Check the [supported chips](#supported-chips) for the selected test. Some chips require manual configuration in the macOS app. |
| `deviceWedged` | Disconnect the board, reconnect it in Maskrom mode, and retry. |
| `scanIncomplete` | If the scan needs more time, increase the default 120-second limit with `--eye-timeout 240`. |

## Release notes and licenses

[Changelog](CHANGELOG.md) · [Third-party notices and licenses](THIRD-PARTY-NOTICES.md)

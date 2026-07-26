# SignalRGB support for LANGTU T99

Adds wired, per-key SignalRGB support for the LANGTU T99 tri-mode keyboard
without redistributing SignalRGB's plugin source.

## What works

- USB wired mode: 99 independently addressable LEDs driven by the SignalRGB
  canvas.
- SignalRGB effects, per-key LED overrides, sleep/idle shutdown color, and
  normal canvas restoration after wake.
- Tested with SignalRGB 2.5.72 on Windows 11.

## Known limitation

The 2.4 GHz receiver (`3554:FA09`) can receive configuration commands for the
keyboard's built-in firmware effects, which is why the LANGTU application can
select colorful animations wirelessly. SignalRGB's current wireless plugin,
however, exposes only one controllable LED zone. True live, per-key SignalRGB
canvas streaming is therefore available only in USB wired mode with this patch.

## Install

1. Connect the keyboard by USB and switch it to wired mode.
2. Close the LANGTU T99 application (`OemDrv.exe`) so it does not compete for
   the HID interface.
3. Download or clone this repository.
4. Run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

5. Restart SignalRGB.

SignalRGB should show **LANGTU T99** with **99 LEDs**. The installer copies the
Sinowealth controller from your own SignalRGB installation into SignalRGB's
user-plugin directory, then adds only the T99 model mapping.

If you already maintain a customized Sinowealth user plugin, the installer
stops instead of overwriting it. Review the included
[`patches/Sinowealth_Keyboard_Controller.langtu-t99.patch`](patches/Sinowealth_Keyboard_Controller.langtu-t99.patch)
or rerun with `-Force` after reviewing the automatic backup behavior.

## Remove

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

The script moves the user plugin into a timestamped `Plugins-disabled` backup;
it does not delete it. Restart SignalRGB afterward to return to the built-in
plugin.

## Technical details

| Property | Value |
| --- | --- |
| Keyboard | LANGTU T99 (driver UI: LANGTU L18) |
| Wired VID:PID | `258A:010C` |
| Firmware model ID | `173` / `0xAD` |
| SignalRGB layout | `F99` |
| LED count | 99 |
| HID endpoint | interface 1, usage page `FF00`, usage `0001`, collection `0006` |

The existing Sinowealth controller already implements the device handshake and
per-key 520-byte color transport. The keyboard was previously detected, but an
unknown model ID caused the controller to return before sending colors. Mapping
model `173` to the existing `F99` layout enables the already-implemented
transport.

See [`docs/VERIFICATION.md`](docs/VERIFICATION.md) for the validation record.

## Upstreaming

The minimal patch is intended for the official
[SignalRGB signal-plugins repository](https://gitlab.com/signalrgb/signal-plugins).
The official repository currently uses the `Development` branch for incoming
plugin changes.

## 中文说明

这个补丁让狼途 T99 在 **USB 有线模式**下被 SignalRGB 识别为 99 个独立
灯珠，可正常运行 SignalRGB 的逐键动态效果。安装器不会打包或覆盖
SignalRGB 原始安装文件，而是从本机安装目录复制 Sinowealth 插件到用户
插件目录，再加入 `型号 173 → F99 布局` 映射。

2.4G 下原厂驱动仍可选择键盘固件自带的彩色动画，但 SignalRGB 现有无线
插件只开放单区颜色，因此实时逐键同步需要使用有线模式。

## License and attribution

The installer, removal script, documentation, and original patch metadata in
this repository are MIT licensed. SignalRGB and its plugin source are not
included and remain the property of their respective owners. This project is
not affiliated with SignalRGB or LANGTU.

# Verification record

Tested on 2026-07-26 with SignalRGB 2.5.72 and a LANGTU T99 tri-mode
keyboard.

## Device identity

- Product shown by Windows in wired mode: `T99-USB`
- USB VID:PID: `258A:010C`
- Original driver product string: `LANGTU L18`
- Original driver firmware protocol: `24`
- Original driver model descriptor: `03 00 00 00 01 AD`
- Model byte used by the SignalRGB Sinowealth controller: `0xAD` / `173`

No USB serial number, machine identifier, account data, or original-driver
configuration file is included in this repository.

## Why the mapping is sufficient

The existing SignalRGB Sinowealth controller:

1. Opens interface 1, usage page `FF00`, usage `0001`, collection `0006`.
2. Reads the keyboard model byte from the firmware response.
3. Looks that byte up in `LEDLibrary`.
4. Stops color transmission when the model is unknown.
5. Already contains the matching 99-key `F99` LED matrix and per-key transport.

Adding model `173` with layout `F99` therefore enables the existing transport;
it does not introduce or guess a new USB protocol.

## Runtime validation

After loading the user plugin, SignalRGB reported:

```text
Device model found: LANGTU T99
Created Leds: 99
```

The device settings API returned:

```text
name: LANGTU T99
driver: Plugin: Sinowealth_Keyboard_Controller.js
enabled: enabled
led_count: 99
```

A temporary physical test set:

- `Esc` to red
- `F1` to green
- `F2` to blue
- the remaining canvas background to black

The test commands completed successfully, the user confirmed that display was
normal, and the keyboard was restored to the SignalRGB canvas afterward.

## Wireless behavior

The 2.4 GHz receiver enumerates as `3554:FA09`. The original LANGTU application
can configure firmware-resident multicolor effects through that channel.
SignalRGB's current OEM wireless controller exposes a single LED zone and sends
one global RGB color. This repository does not claim wireless, live per-key
canvas support.

## Safety

- No firmware was flashed.
- No persistent per-frame writes to keyboard flash were used.
- The patch changes only a SignalRGB model-to-layout mapping.
- Removal is performed by moving the user plugin to a backup location.

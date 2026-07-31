# Codex Fuel Gauge

[English](README.md) | [日本語](README.ja.md)

A tiny, click-through fuel gauge for your weekly Codex quota on macOS.

Codex Fuel Gauge draws a full-height, laboratory-style sight glass at the far right edge of every display. It stays visible across Spaces and full-screen apps while allowing every click, drag, and scroll event to pass through to the app underneath.

![Codex Fuel Gauge preview: a full-height chemical-style quota sight glass at the far-right display edge](Docs/images/codex-fuel-gauge-preview.png)

_The preview is a clean 18% sample rendered from the production gauge view; it contains no real desktop content, account data, or usage history._

## Why

CodexBar is excellent for detailed usage information. Codex Fuel Gauge is the ambient version: no menu and no interaction—just a glanceable weekly fuel level with a live readout.

## Requirements

- macOS 14 or newer
- [CodexBar](https://github.com/steipete/CodexBar) with the CLI installed
- A working Codex login in CodexBar
- Xcode 26 and [XcodeGen](https://github.com/yonaskolb/XcodeGen) to build from source

Install the CodexBar CLI from **CodexBar → Settings → Advanced → Install CLI**. The app reads only the JSON printed by:

```sh
codexbar usage --provider codex --source auto --format json
```

No credentials, cookies, or usage history are stored by Codex Fuel Gauge.

## Build and run

```sh
brew install xcodegen
./Scripts/build-app.sh
open "DerivedData/Build/Products/Release/CodexFuelGauge.app"
```

The app is agent-only: it has no Dock icon and its overlay ignores mouse events. Quit it from Activity Monitor or with:

```sh
pkill -x CodexFuelGauge
```

## Gauge

The overlay spans from immediately below the macOS menu bar to the bottom of the display. Its fixed calibration scale is marked at 100%, 80%, 60%, 40%, 20%, and 0%, with smaller ticks between them. The fluorescent cyan reagent level is filled from the bottom, and the acid-lime pointer shows the current remaining quota as an independent real value such as `18%` or `24%`.

The live reagent, liquid surface, pointer, readout, and glass-edge reflections share one continuous reserve color: cyan at 100%, green through the healthy range, acid-lime and amber as the reserve shrinks, red at 10%, then deep red at 0%.

When the value changes, the liquid briefly blooms at the meniscus and the micro-bubbles rise once. It then settles into a slightly dimmer ambient state so the overlay stays quiet over bright apps; the next value change brings it back to full brightness. Near a fixed 20% division, the live label automatically steps aside while its pointer remains at the exact measured level.

If usage is temporarily unavailable, the sight glass stays visible with a muted center marker instead of a stale value.

The gauge refreshes once per minute. Detailed usage and reset information remain available in CodexBar. All connected displays receive their own gauge.

## Privacy

Codex Fuel Gauge launches the local CodexBar CLI and parses its standard output. It does not read Codex credentials directly, run a server, or send analytics.

## License

MIT. Codex Fuel Gauge is an unofficial community project and is not affiliated with OpenAI. CodexBar is a separate MIT-licensed project by Peter Steinberger.

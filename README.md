# Codex Fuel Gauge

A tiny, click-through fuel gauge for your weekly Codex quota on macOS.

Codex Fuel Gauge draws five 20% segments at the right edge of every display. It stays visible across Spaces and full-screen apps while allowing every click, drag, and scroll event to pass through to the app underneath.

## Why

CodexBar is excellent for detailed usage information. Codex Fuel Gauge is the ambient version: no menu, no numbers, and no interaction—just a glanceable weekly fuel level.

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

Each segment represents 20% of the weekly quota remaining. The active segment can be partially filled.

- Green: 60–100% remaining
- Yellow: 40–59%
- Orange: 20–39%
- Red: below 20%
- Gray: usage unavailable

The gauge refreshes once per minute. Detailed usage and reset information remain available in CodexBar. All connected displays receive their own gauge.

## Privacy

Codex Fuel Gauge launches the local CodexBar CLI and parses its standard output. It does not read Codex credentials directly, run a server, or send analytics.

## License

MIT. Codex Fuel Gauge is an unofficial community project and is not affiliated with OpenAI. CodexBar is a separate MIT-licensed project by Peter Steinberger.

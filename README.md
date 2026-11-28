# NetSpeedLite

NetSpeedLite is a deliberately tiny macOS menu-bar app that displays current
download and upload throughput:

```text
↓ 2.4 MB/s  ↑ 86 KB/s
```

## Design

- Native Objective-C and AppKit
- Three-second sampling interval
- No Dock icon
- No graphs, history, updater, analytics, or background helper
- Reads cumulative byte counters from active, non-loopback interfaces
- Handles counter resets after sleep or interface changes

The number shown is live traffic through the Mac, not the maximum capacity of
the internet connection and not a speed test.

## Requirements

- Apple-silicon Mac
- macOS 14 or later
- Apple command-line developer tools (`xcode-select --install`)

## Build and run

```bash
git clone https://github.com/jeetbhdr/NetSpeedLite.git
cd NetSpeedLite
./build.sh
open NetSpeedLite.app
```

The build script creates an ad-hoc-signed `NetSpeedLite.app` in the repository
directory. To start it automatically, add the app under **System Settings →
General → Login Items**.

## Resource use

On the Mac used during development, the app settled at approximately 0% CPU
while idle in a short observation. Resource use varies by system; measure it in
Activity Monitor for your own setup.

## License

MIT

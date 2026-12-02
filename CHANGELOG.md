# Changelog

## 2026-11-29

- Show exact rates below 10 KB/s again (B/s or KB/s).
- Removed the `<10 KB/s` idle label. It was a stupid idea when your net speed
  sucks: on a slow connection, traffic under 10 KB/s is exactly what you need
  to see.
- Trade-off: idle background traffic changes the text on almost every tick,
  so CPU use is higher. In a 5-minute side-by-side test on the same traffic,
  exact rates used about 1.3% CPU versus about 0.3% with the `<10 KB/s` label.

## 2026-11-28

- Refresh every 2 seconds (was 3).
- Skip the status-item redraw when the text has not changed. Each title change
  makes AppKit re-render the item and send it to the menu bar, which was most
  of the app's CPU use.
- Pause sampling while the displays are asleep.
- Added a `<10 KB/s` idle label to cut redraws (removed on 2026-11-29).

## Initial release

- Menu-bar download and upload throughput, native Objective-C and AppKit.

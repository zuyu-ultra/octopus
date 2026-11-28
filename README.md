<p align="center">
  <img src="assets/icon.svg" width="84" height="84" alt="Octopus">
</p>

<h1 align="center">Octopus</h1>

<p align="center">
  A lightweight, native SwiftUI macOS menu bar subscription calendar.
</p>

<p align="center">
  <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a> · <a href="https://octopus.zhuyu.wang">Website</a> · <a href="https://github.com/zuyu-ultra/octopus/releases/latest">Download</a>
</p>

---

## Overview

Octopus lives quietly in your macOS menu bar so every recurring subscription—renewal dates, billing cycles, and normalized monthly spend—is one click away, with no Dock icon, no account wall, and no Electron overhead.

## Features

- **Menu bar calendar popover**: Monday-first monthly grid, warm highlight for today, subtle hatch pattern for adjacent months, color dots for monthly vs. yearly cycles, and clean multi-subscription stacking.
- **Full subscription management**: Click any date to inspect, edit, or add renewals due that day; includes 29+ built-in global and Chinese service templates, automatic website favicon fetching with local disk cache, Emoji, and SF Symbols.
- **Multi-currency totals**: Track subscriptions across `USD`, `CNY`, `HKD`, `EUR`, `JPY`, `GBP`, `TWD`, and `SGD` with customizable exchange rates and live monthly/annual conversion.
- **Search, insights & JSON backup**: Filter by name, cycle, or currency; view upcoming 30-day renewal countdowns; export and import standard JSON snapshots (merge or replace).
- **Native macOS integration**: Local renewal notifications via `UserNotifications` (0/1/3/7 days ahead + per-item overrides + test notification), Launch at Login via `SMAppService`, and Light / Dark / System appearance support.
- **Conflict-free iCloud Drive sync**: Coordinated reads and writes via `NSFileCoordinator` with record-level `updatedAt` timestamps and deletion tombstones, gracefully falling back to local storage offline.

## Install

### Option 1: Download Prebuilt App

Download `Octopus-1.0.1-macOS.zip` from [GitHub Releases](https://github.com/zuyu-ultra/octopus/releases/latest) or [octopus.zhuyu.wang](https://octopus.zhuyu.wang), unzip it, and drag `Octopus.app` into `/Applications`.

> Requires **macOS 14 Sonoma** or later (Apple Silicon).

### Option 2: Build from Source

```bash
git clone https://github.com/zuyu-ultra/octopus.git
cd octopus

# Run unit tests (OctopusCore)
swift test

# Build & sign Release .app bundle
./scripts/build-app.sh release

# Launch Octopus in your menu bar
open build/Octopus.app
```

## Data Storage

- **Local data**: `~/Library/Application Support/Octopus/data.json`
- **iCloud Drive sync (optional)**: `~/Library/Mobile Documents/com~apple~CloudDocs/Octopus/data.json` (or app ubiquity container when provisioned)
- **Favicon cache**: `~/Library/Caches/Octopus/favicons/`

## License

[MIT](LICENSE)

# Changelog

Versions below track development milestones. The marketplace can list a different commit.

## 0.9.9 — 2026-12-29

- Bundle Coinpaper Core 0.1.6. In Landscape, moonlit rock faces stand out more clearly against distant slopes and mist, with smoother contrast at twilight.
- Dim only the part of the Moon covered by clouds.
- Restart Omarchy Shell after updating to load the new lighting.

## 0.9.8 — 2026-12-28

- Bundle Coinpaper Core 0.1.5. Aurora adds a halo to the latest point and keeps sharp fill edges.
- Add a price scale and a brief price highlight to Terminal. Keep Blueprint labels clear of the reticle.
- Update Landscape mountain lighting, stars, moonlight and beacon brightness.
- Finish chart color transitions immediately on pause.
- Restart Omarchy Shell after updating to load the new scenes.

## 0.9.7 — 2026-12-28

- Bundle Coinpaper Core 0.1.3. Landscape now faces north for cities south of the equator.
- Suggest checking the system date and time in the menu and panel tooltip when exchanges indicate a clock mismatch and no fresh quote is available.
- Restart Omarchy Shell after updating to load the new code.

## 0.9.6 — 2026-12-25

- Bundle Coinpaper Core 0.1.2. Draw the Landscape clouds faster and, with a city selected, update the sky about every five seconds. Restart Omarchy Shell after the update to load the new Landscape.

## 0.9.5 — 2026-12-21

- Restore Omarchy’s standard diff and confirmation prompt for updates from the Coinpaper menu.

## 0.9.4 — 2026-12-21

- Restore scene thumbnails and translated labels in the menu and the stale data warning on the wallpaper. Refresh both QML entry points on upgrade from 0.9.3.

## 0.9.3 — 2026-12-21

- Load the new menu and quote logic in an already running Omarchy Shell when upgrading from 0.9.2.
- Bundle Coinpaper Core 0.1.1. Try the next exchange after five minutes of confirmed zero trading volume and restore 24H refreshes after long pauses.
- Mark quotes more than a minute ahead of the system clock as stale and allow a valid quote to replace them.
- Ask once before updating from the menu, with Cancel selected by default. The manual Omarchy command still shows the full diff.

## 0.9.2 — 2026-12-19

- Bundle Coinpaper Core 0.1.0 for scenes, quotes, shaders and city search. Keep the existing plugin ID, display settings and price cache.
- Wait for Hyprland to identify a reconnected monitor before selecting its wallpaper to avoid briefly showing the default scene.
- Load the new service and bar widget from distinct QML paths so an update from 0.9.1 can restore the wallpaper without restarting Omarchy Shell.

## 0.9.1 — 2026-12-17

- Refresh active price feeds when connectivity returns. Retry once after five seconds if the initial or reconnect request fails. Keep the one-minute refresh interval and respect paused feeds.
- Added a reconnect regression test, security and privacy documentation, automated security checks and Dependabot configuration.
- Updated the marketplace slideshow to use nine full scenes without blurred transitions.

## 0.9.0 — 2026-12-16

- Added 1H, 24H, 7D and 30D ranges per display across all five scenes. Matching screens share a feed and cache. Coinbase can refresh just the latest candles.
- Added three bar color modes. The full quote follows the local trend by default, with symbol-only and neutral alternatives.
- Added a two-second focus transition between scenes, assets and ranges. Kept the previous wallpaper visible while the next feed loads.
- Removed rain and dimming of celestial objects during market declines in Landscape.
- Clarified mixed selections in the All displays menu. Added English and Russian screenshots of the display controls.

## 0.8.0 — 2026-12-15

- Added a daily check for stable GitHub releases regardless of the active theme. All displays share the result.
- Added a bar indicator, installed version, release notes and an interactive Omarchy update action.

## 0.7.2

- Consolidated installation around the standard Omarchy plugin command.
- Made first-run theme copying retryable after an interruption. Existing user themes are preserved.
- Stopped animation when a display has no usable quote after a failed request.
- Refreshed the bilingual guide and all five previews. Added a reproducible gallery of seasonal scenes and two simultaneous displays.

## 0.7.1

- Kept the same animation timing on battery and AC power. Removed power profiles and the UPower dependency.
- Retained per-display motion, pause when covered, session lock handling and cached landscape layers.

## 0.7.0

- Added per-display assets, scenes, motion settings and bar quotes. Select one output or all connected displays.
- Shared requests across displays using the same asset. Stopped polling unused assets.

## 0.6.1

- Added Kraken and Bitstamp fallback for Coinbase Exchange. Each snapshot uses one venue and carries its source label.

## 0.6.0

- Added seasonal vegetation, mist and snow on ridges and foreground pine branches using local climate classes and hemisphere.

## 0.5.0

- Added offline city search, solar and lunar positions, twilight, lunar phases and moonlight in Landscape.

## 0.4.0

- Cached Landscape layers, reduced idle animation work and paused rendering under covering windows and during session lock.
- Added automatic power profiles, subsequently removed in 0.7.1.
- Fixed Aurora’s HIGH and LOW colours.

## 0.3.2

- Replaced the bar icon with the selected asset symbol and USD quote.

## 0.3.1

- Fixed switching between pairs, cache ordering, lock handling and chart transitions.

## 0.3.0

- Added manual BTC, ETH and SOL selection, per-asset caches and crossfades.

## 0.2.0

- Separated the mountain price beacon from the daily solar cycle in Landscape.

## 0.1.0

- Introduced Aurora, Landscape, Zen, Terminal and Blueprint with a single Omarchy bar selector.

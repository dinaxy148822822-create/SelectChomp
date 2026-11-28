# SelectChomp

Select `pacman`, `pac-man` or `пакман` in a supported text field to open a native maze-chase game. The selected word flies into the heading; Reduce Motion uses a short fade. This is an original implementation inspired by classic maze-chase gameplay, not an arcade ROM emulator.

207 connected walkable cells, pellets and power pellets, four ghosts with chase/scatter targets, frightened ghost chains (200/400/800/1600), three lives, one extra life at 10,000 points, side tunnel and increasing level speed. Swipe or use the bottom D-pad. Top PAUSE/PLAY, confirmed RESET, saved EXIT, SND/OFF. Saves about every five seconds and on pause/background/exit; restored games start paused. Each host app has independent saves and records.

## Install

sayadev: `https://raw.githubusercontent.com/dinaxy148822822-create/selectblocks/apt/` for rootless iOS 15+. Rootful iOS 14+: append `rootful/`. Legacy iOS 12–13 arm64: append `legacy/`. A compatible functioning jailbreak and tweak injection are required; these package ranges do not certify every device/iOS/jailbreak combination. Restart the host app after installation.

UITextView, UITextField and ordinary WKWebView selection are supported. Custom text renderers may not work. Secure entry, SpringBoard, Settings and extensions are excluded. All Objective-C classes, package identifiers, save keys and trigger words are separate from SelectBlocks.

No networking, telemetry, passwords or background daemon. Only a bounded current selection is checked; the web adapter returns only recognized game names and geometry. The intro renders the word, never a surrounding screenshot. Saves and locally synthesized original WAV cues remain in the host app container. Rendering targets 30 fps and pauses in background/on pause; no zero-heat claim.

## Build and validation

GitHub Actions creates three real DEB variants using Theos on macOS. Locally: `bash scripts/build.sh rootless`. Portable maze tests run with a standard C compiler. Native visual, touch, audio, restore, background and coexistence tests still need a real device. Uninstall via Sileo/Zebra. If an app fails to launch, disable tweak injection using your jailbreak's recovery mode and remove SelectChomp.

Original procedural art, custom maze and synthesized effects; no copied ROMs, game assets or theme recordings. MIT license for this implementation. Not affiliated with the original game rights holders.

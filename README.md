# MiniKatTone

iPhone app (iOS 26+) with knob settings for the Boss Katana Mini, the original 7-watt model. Work in progress.

It started as a copy of [MiniACTone](https://github.com/ancientcomputing/miniactone), the same idea for the Vox AC Mini, without that repo's history. The two apps are kept in separate repos; shared fixes are copied across by hand.

## Status

Working in the simulator: the Katana Mini panel (Clean / Crunch / Brown, Gain, Bass, Middle, Treble, Delay Time, Delay Level, Volume to taste), 13 starting sounds grouped by type, four nudge pairs (Cleaner/Dirtier, Darker/Brighter, Less/More mids, Drier/Wetter), saving named tones, the My tones list, pickup adjustment and CSV export. Still to do:

1. App icon (still MiniACTone's).
2. Privacy and support pages for `thisbrain.ai/minikattone/` (Settings already links to them).
3. App Store listing, screenshots and a TestFlight build.
4. Check every sound on a real Katana Mini.

Type, Gain, Bass, Middle and Treble come from a ChatGPT cheat sheet; each sound's delay comes from its delay table by playing style.

## Layout

- `MiniKatTone.xcodeproj`: the app. Open in Xcode and run.
- `Packages/ToneKit`: the Katana Mini settings model, the sounds, nudges, pickup adjustment and CSV export. Test with `swift test`.
- `tools/make_icon.swift`: CoreGraphics app icon generator (still draws the MiniACTone icon).

## Building

Simulator builds work as cloned. To run on an iPhone or archive, create `Config/Signing.local.xcconfig` (git ignores it) with your own values:

```
DEVELOPMENT_TEAM = <your team ID>
PRODUCT_BUNDLE_IDENTIFIER = <your bundle ID>
```

All settings are starting points, not tested on the amp. Apache License 2.0. Not affiliated with or endorsed by Boss or Roland.

# MiniKatTone

iPhone app (iOS 26+) with knob settings for the Boss Katana Mini, the original 7-watt model. Work in progress.

It started as a copy of [MiniACTone](https://github.com/ancientcomputing/miniactone), the same idea for the Vox AC Mini, without that repo's history. The two apps are kept in separate repos; shared fixes are copied across by hand.

## Status

The code is still MiniACTone's apart from the names: the AC Mini settings model (Gain, Tone, Reverb, Boost, Clean/Drive), its presets and its 1,000-song library. Next:

1. Katana Mini settings model in ToneKit: Clean / Crunch / Brown, Gain, Bass, Middle, Treble, Delay Time, Delay Level, with Volume to taste. No Boost, no reverb.
2. Panel with seven knobs and a three-way mode selector.
3. The 13 starting sounds (10 general plus classic, thrash and modern metal), with a delay setting for each.
4. Nudges: Cleaner/Dirtier (Gain), Darker/Brighter (Treble), Drier/Wetter (Delay Level), Less/More mids (Middle).
5. Remove the song library and Songs tab; pickup adjustment by type (single-coil, P-90, humbucker, high-output humbucker).
6. App icon, privacy and support pages, App Store listing.

## Layout

- `MiniKatTone.xcodeproj`: the app. Open in Xcode and run.
- `Packages/ToneKit`: `AmpMapper` (settings model, mapper) and `ToneLibrary` (song search, CSV export). Test with `swift test`.
- `tools/make_icon.swift`: CoreGraphics app icon generator (still draws the MiniACTone icon).

## Building

Simulator builds work as cloned. To run on an iPhone or archive, create `Config/Signing.local.xcconfig` (git ignores it) with your own values:

```
DEVELOPMENT_TEAM = <your team ID>
PRODUCT_BUNDLE_IDENTIFIER = <your bundle ID>
```

All settings are starting points, not tested on the amp. Apache License 2.0. Not affiliated with or endorsed by Boss or Roland.

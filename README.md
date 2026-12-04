# 3 Lines Mono

A daily coding monospace typeface crafted for **[3 lines studio](https://github.com/3-lines-studio)** — built on [Iosevka](https://github.com/be5invis/Iosevka) and inspired by [IoskeleyMono](https://github.com/ahatem/IoskeleyMono), **Berkeley Mono**, **Helvetica Neue**, and **[Hermit](https://github.com/pcaro90/hermit)**.

![3 Lines Mono v0.1.0 Specimen](assets/specimen.png)

## Design

- **Industrial monospace chassis:** 600-unit advance width, strict terminal cell alignment (`spacing = "term"`), grounded operator axis (`symbolMid = 315`), square dots, and an architectural flat-top `3`.
- **Neo-grotesque Swiss clarity:** generous x-height (`532`), smoother shoulder curvature (`archDepth = 166/170`), clean serifless `C`/`c`, spurred `G`, standing-leg `R`, closed `4`, double-storey `a`, and a mechanical **10° Oblique** instead of cursive italics.
- **Coding ergonomics:** unmistakable `0` (square-dotted), `1` (base), `I` (short-serifed), `l` (flat-tailed), `i` (asymmetric), architectural flat-hook `g`, prominent punctuation (`periodSize = 150`), optical Regular weight (`415`) tuned for dark terminals at `14px`, and breathable `1245` leading.
- **Ligatures & Nerd Fonts by default:** ships patched with complete Nerd Font symbols under the clean family name `3 Lines Mono`, with curated programming ligatures (`===` as triple bars `≡`, `!==` as `≢`, `///`, `::`, `</> `, `->`, `=>`).

## Weights

5 weights × 2 slopes (10 faces): `Light` (300), `Regular` (400), `Medium` (500), `SemiBold` (600), and `Bold` (700) — each in Upright and 10° Oblique.

## Install

Download the latest release zip from **[Releases](https://github.com/3-lines-studio/3lines-mono/releases)** and extract the `.ttf` files into your fonts directory:

```bash
# Linux
mkdir -p ~/.local/share/fonts/3LinesMono
unzip 3LinesMono-v0.1.0.zip -d ~/.local/share/fonts/3LinesMono
fc-cache -f ~/.local/share/fonts/3LinesMono
```

Then set `3 Lines Mono` in your terminal or editor (e.g. Ghostty / herdr at `14px`).

## Build from Source

Requirements: `git`, `node` + `npm`, and `docker` (for Nerd Font icon patching).

```bash
# Build all 10 TTFs + patch Nerd Font icons
./build.sh

# Install into ~/.local/share/fonts/3LinesMono
./build.sh install

# Optional: build trimmed WOFF2 webfont subset
./build.sh web
```

All glyph choices, ligatures, weights, and metrics live in [`private-build-plans.toml`](private-build-plans.toml).

## License

Licensed under the **SIL Open Font License, Version 1.1** ([`LICENSE`](LICENSE)).  
Built on [Iosevka](https://github.com/be5invis/Iosevka) (Renzhi Li / Belleve Invis) and inspired by [IoskeleyMono](https://github.com/ahatem/IoskeleyMono) (Ahmed Hatem).

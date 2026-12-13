# quran_madina_kit

Renders Quran pages **visually identical to the printed Madina Mushaf — without images**. Every
glyph is real, selectable, copyable text, laid out from pre-computed JSON databases.

A Flutter port of [`quran-madina-html`](https://github.com/tarekeldeeb/quran-madina-html). It
consumes that project's JSON databases **byte-for-byte**; only the runtime half is reimplemented.

## Quick start

**1. Depend on it.** The kit lives in the `flutter_kits` monorepo, so pin a ref:

```yaml
dependencies:
  quran_madina_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: quran_madina_kit
      ref: v3.0.0        # a tag or commit SHA — bump deliberately, per app
```

Developing the kit alongside your app? Override locally and leave the committed
pubspec pointing at git:

```yaml
# pubspec_overrides.yaml   (git-ignored)
dependency_overrides:
  quran_madina_kit:
    path: ../flutter_kits/quran_madina_kit
```

**2. Wrap your app once.** `MadinaScope` carries the font, size and data source
for every view under it:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:quran_madina_kit/quran_madina_kit.dart';

void main() => runApp(
      MadinaScope(
        config: const MadinaConfig(font: 'Hafs', fontSize: 16),
        child: MaterialApp(home: MushafPage()),
      ),
    );
```

**3. Drop views wherever you need them.** No controller, no manual loading, no
state to wire — each view boots the DB itself and shares it with the others:

```dart
class MushafPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(
        body: PageView.builder(
          reverse: true,                       // Mushaf pages turn right-to-left
          itemCount: 604,
          itemBuilder: (_, i) => Center(
            child: SingleChildScrollView(
              child: QuranMadinaView(page: i + 1, headless: true),
            ),
          ),
        ),
      );
}
```

That is the whole integration. Nothing else is required: the fonts and all ten
databases ship inside the kit, so it works offline on first launch.

### Platform notes

- **Rendering works on every platform** Flutter targets — nothing in the layout
  is platform-specific.
- The **in-app browser** behind the translate action needs `webview_flutter`
  (Android and iOS). Elsewhere it falls back to a copy-link page, or you can
  hand translation to your own browser with `onTranslate`.
- Nothing is needed in `AndroidManifest.xml` or `Info.plist` for rendering.
- The kit adds ~19 MB of assets to your app bundle. If you only ship one font,
  fork the `assets:` list in the kit's `pubspec.yaml`.

### Recipes

```dart
// A verse inside your own card
QuranMadinaView(sura: 2, aya: '255', headless: true)

// A quiz prompt: show 14 words, mark the wrong one
QuranMadinaView(sura: 1, aya: '7', words: '1-14', error: '9', notitle: true)

// A memorisation aid: the whole page with the current aya highlighted
QuranMadinaView(page: 106, highlight: '12-18')

// Let the reader pick the font and size at runtime
MadinaScope(
  config: MadinaConfig(font: userFont, fontSize: userSize),
  child: ...,
)
```

`MadinaScope` can be nested — a view under an inner scope uses that scope's
config, so a settings preview can show a different font from the rest of the app.

### Links stay inside your app

Tapping the translate icon opens quran.com on a full-screen page **inside** the
app; the reader closes it and is back on the same line of the Mushaf. Nothing is
handed off to an external browser.

If your app already has its own in-app browser, router or bottom sheet, point the
kit at it and the built-in page is never used:

```dart
MadinaConfig(
  onTranslate: (context, url) => context.push('/browser?url=$url'),
)
```

The built-in page uses `webview_flutter` (Android and iOS). On any other
platform — macOS, Windows, Linux, or a widget test — it degrades to showing the
link with a copy button rather than failing, so the verse stays reachable.

## Reference

### Parameters

| Parameter | Type | What it does |
|---|---|---|
| `page` | `int?` | 1-based page, 1..604. Renders the whole page. |
| `sura` | `int?` | 1-based sura, 1..114. Needs `aya`. |
| `aya` | `String?` | 1-based, `"n"` or `"n-m"`. |
| `words` | `String?` | 1-based inclusive, `"n"` / `"n-m"` / `"n:m"`. Counted from `sura`/`aya`, may run past it across page **and** sura boundaries, wrapping An-Nas → Al-Fatiha. Ignored with `page`. Capped at 500 words. |
| `highlight` | `String?` | Same range format; marks words in soft yellow. Works in **every** mode. |
| `error` | `String?` | Same, soft red. Wins over `highlight` on overlap. |
| `headless` | `bool` | Drop the header and gutter chrome, keep only the text. |
| `quotes` | `bool` | Quote marks around an inline (single-line) render. Default true. |
| `inline` | `MadinaInline` | `auto` (default) / `no` (force the multiline frame). `yes` is not implemented and warns. |
| `notitle` | `bool` | Blank a crossed-into sura's name while keeping its decorated line. `words` path only. |
| `loading` | `Widget?` | Shown while the DB and font load. |

`page` and `sura`/`aya` are mutually exclusive: **`sura`/`aya` wins** and `page` is ignored with a
warning.

Bad input never throws. A malformed `words` falls back to the normal verse render; a malformed or
out-of-bounds `highlight`/`error` is dropped and the render continues. Both log to `debugPrint`.

### Word indexing

Every sura carries two decoration slots before its real ayas: the **title** (never counted) and the
**basmala** (counted as **4 real words**, matching the flat Tanzil indexing most consumers use).
Al-Fatiha is inverted — its basmala *is* real aya 1 — and At-Tawba has none.

Display follows the printed Mushaf: when all 4 basmala words are shown, they collapse to the `﷽`
ligature; a partial selection or a mark cutting into only some of them renders the 4 words instead.
Either way the basmala occupies 4 word indices.

### Themes

```dart
MadinaScope(
  theme: const MadinaTheme(
    background: Color(0xFFF5F5DC),
    header: Color(0xFF000000),
    highlight: Color(0xFFFFF3B0),
    error: Color(0xFFF5C6CB),
    highlightText: Color(0xFF1A1A1A),
    errorText: Color(0xFF1A1A1A),
  ),
  ...
)
```

Mark colours auto-swap to a dark-background pair when the host's ambient text colour is light
(WCAG relative luminance > 0.5), so `highlight`/`error` stay legible however the host implements
dark mode.

## Justification and fidelity

### Not every line is stretched — that is the Mushaf, not a bug

A line whose stored `s` is `-1` is **centred, not justified**: the sura title, the basmala, and a
surah's final line when it is naturally short. The printed Madina Mushaf does exactly this, and so
does the web runtime. On page 106 that is 2–3 of the 15 lines depending on the font, which is why
those lines legitimately start and end short of the frame.

### How exactly the justified lines fill the frame

The stored stretch factors were measured in headless Chrome. `test/fidelity_test.dart` re-measures
every justified line of the whole Mushaf, per font, with Flutter's own text engine:

| Font | median | p95 | max | lines over 2% |
|---|---|---|---|---|
| Hafs | 0.63% | 0.77% | 2.67% | 1 / 8788 |
| Amiri Quran | 0.67% | 1.04% | 2.46% | 17 / 8779 |
| Amiri Quran Colored | 0.67% | 1.04% | 2.46% | 17 / 8779 |
| me_quran | 0.71% | 1.18% | 7.99% | 31 / 8781 |
| **Uthman** | 0.71% | **3.09%** | **8.62%** | **1055 / 8788** |

*(Flutter 3.44.8 / macOS, 16px.)*

Half of all lines land within 1% for every font — under 3 physical pixels on a 270px frame. The
**tail** is what differs: Uthman drifts over 2% on 12% of its lines, up to 8.6% (≈23px), which is
visible as a ragged left edge.

### Choosing a stretch mode

```dart
MadinaConfig(stretchMode: MadinaStretchMode.measured)  // default
MadinaConfig(stretchMode: MadinaStretchMode.stored)
```

- **`measured`** (default) derives `scaleX = lineWidth / measuredWidth` per line, so **every
  justified line fills the frame exactly** — verified at 0.0000% max drift for all five fonts. It
  also makes the font-size interpolation correction unnecessary.
- **`stored`** replays the DB's factors verbatim — byte-for-byte the web runtime's geometry,
  including the drift in the table above. Use it when matching the web output exactly matters more
  than flush edges.

Both modes measure each line once (**78µs**, ~1.2ms for a 15-line page on an M-series Mac): the
measurement supplies the line's natural size, which the layout needs in either mode. Results are
memoised by text + style in a bounded module-level cache, so every rebuild after the first (scroll,
theme change, any `setState` above the view) is free.

### How a line is positioned

Each line is laid out at its **natural** width inside an `OverflowBox` that pins it to the frame
edge, then scaled about that edge. It is deliberately *not* handed to a fixed-width box with
`textAlign`, and *not* positioned with `Align` or `Stack`:

- An RTL paragraph asked to right-align inside a narrower box is inconsistent — a line wider than
  the box lands flush right, a narrower one flush **left**.
- `Align` and `Stack` cap the child at the parent's width, which re-clamps a line that must overflow
  before being scaled back.

Together those produced lines of the correct width painted up to 23px off-position, spilling outside
the frame. `test/edge_audit_test.dart` rasterises a page and measures the real inked left/right edge
of every line against its own box, so the geometry cannot regress silently.

## Data sources

```dart
MadinaConfig(source: MadinaAssetSource())            // default: bundled, offline
MadinaConfig(source: MadinaNetworkSource(
  base: 'https://your-cdn/',
  cacheDir: someDirectory,                           // optional disk cache
))
```

The DB loads sharded: a small `manifest.json` first, then each juz' shard on demand as pages render.
A monolithic `<stem>.json` is the fallback. Concurrent requests for the same shard are coalesced, and
a changed `content_hash` purges stale cached shards.

> **`MadinaNetworkSource` and fonts:** the published `quran-madina-html` CDN serves `.woff2`, which
> Flutter cannot parse. Point `base` at a mirror serving `.ttf`, or keep the fonts bundled.

### Bundled assets

Everything ships in the kit — **all five fonts at both anchor sizes**, ≈19 MB of JSON plus ≈650 KB of
converted `.ttf`. Nothing to download, nothing to configure: it works offline out of the box and any
font/size combination below is available immediately.

| `font` | 16px frame | 24px frame | Notes |
|---|---|---|---|
| `Hafs` (default) | 270 | 410 | |
| `Uthman` | 270 | 400 | |
| `Amiri Quran` | 270 | 410 | carries U+FDFD itself |
| `Amiri Quran Colored` | 270 | 410 | COLRv0 tajweed colouring, verified rendering |
| `me_quran` | 300 | 450 | doubled line box |

The frame widths are hand-tuned per font and size, **not** proportional — which is exactly why an
in-between size is fitted rather than scaled.

> Release builds tree-shake nothing from `assets/`, so all 19 MB lands in every app that depends on
> this kit. If that matters for a given app, fork the pubspec's `assets:` list down to the fonts it
> actually offers.

`tool/convert_fonts.py` regenerates the `.ttf` files from the upstream `.woff2` (fontTools + brotli).
woff2 is only a compressed sfnt container, so the conversion is lossless and the glyph advances the
DB was measured against are preserved exactly.

## Known limitations

- **Basmala ligature.** Hafs, Uthman and me_quran do not contain U+FDFD. A browser silently falls
  back across every installed system font; Flutter only consults families you name, so the kit loads
  Amiri Quran as a dedicated fallback for that one glyph. Its shape differs slightly from whatever
  font a given browser picks.
- **Amiri Quran Colored** renders its COLRv0 tajweed colouring correctly (verified by
  `test/colour_font_probe_test.dart`, which rasterises a page and counts distinct chromatic pixels).
  Verified on macOS with Flutter 3.44.8; other engines should behave the same but are untested.
- **Arbitrary font sizes** (anything other than 16/24) render the nearest anchor's data with the
  interpolated `line_width` and a global stretch correction — same approach as the web.
- `inline: MadinaInline.yes` is accepted but not implemented, matching upstream.

## Architecture

Pure Dart, no Flutter widget imports: `models`, `source`, `repository`, `interpolation`, `ranges`,
`layout`, `render_plan`. Rendering: `theme`, `line`, `widget`, `chrome`.

Each visual line is **one `Text.rich` with one `TextSpan` per whitespace token**. Words outside a
`words` selection are painted transparent rather than removed, so the pre-computed Madina
justification survives untouched — the same trick the web version plays with `visibility:hidden`.

### Paper-curl reader

The `example` app includes the direction-A Arabic reader with a native corner curl,
light/dark appearance and access to the original technical demo. The same page
transition is available as an additive component:

```dart
final turns = MadinaPageTurnController(); // own one per mounted reader

// Inside a bounded area under your existing MadinaScope:
MadinaPageTurnView(
  page: currentPage,
  onPageChanged: (page) => updateCurrentPage(page),
  controller: turns,
  paperColor: Theme.of(context).colorScheme.surface,
  reverseColor: Theme.of(context).colorScheme.surfaceContainerLow,
)
// From navigation callbacks: turns.next() / turns.previous().
```

The caller owns the page number. Pages stop at 1 and 604. The reader preloads the
adjacent pages, keeps live Quran widgets at rest and uses temporary snapshots
only during the fold. OS reduced motion uses an immediate page replacement.
`QuranMadinaView.onRendered` optionally signals that loaded text has painted.

## Licence

The fonts, databases and ported runtime in this kit are not covered by the
repository's MIT licence, and one font is free for non-commercial use only. See
[THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md#quran_madina_kit) before
shipping it.

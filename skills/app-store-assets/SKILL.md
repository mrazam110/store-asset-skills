---
name: app-store-assets
description: Create Apple App Store screenshots, app preview videos and icon guidance for an iOS app. Use when asked to make, redo, localise or validate App Store listing visuals, screenshots, captions, app previews, iPad screenshots, or to benchmark competitors' listings. Captures from the iOS Simulator, composes marketing screenshots with captions, builds a 15-30s preview video, validates sizes against Apple's official specs, and gives upload steps.
---

# App Store screenshots and app previews

Goal: a listing where the first screenshots sell the app on their own, every asset passes App Store Connect first time, and the set looks like one designed system.

Before designing read `references/research.md` (why strong listings work) and, before exporting, `references/official-specs.md` (exact Apple specs, verified 2026-11-21 from developer.apple.com). Apple adds device classes every year: re-check the two spec pages linked there and update `scripts/validate.sh` if they moved.

## Spec summary (full tables in `references/official-specs.md`)

| Asset | Official requirement |
|---|---|
| Screenshots | .png/.jpg/.jpeg, **no alpha**, 1-10 per device size. **Required:** at least one for iPhone with Dynamic Island (medium display), **1206x2622** or 1179x2556; and for iPad apps one for iPad 13", **2064x2752** or 2048x2732. Large display **1320x2868** (also 1290x2796, 1260x2736) is the highest iPhone class; Connect scales down if your UI is consistent. Ship both 1206x2622 and 1320x2868 to be safe (the page is ambiguous about which alone satisfies the requirement). |
| App preview | Optional, up to 3 per size and language, **15-30 s**, <=500 MB, .mov/.m4v/.mp4 H.264 (High L4.0, 10-12 Mbps target) or .mov ProRes 422 HQ, **<=30 fps**, AAC stereo 256 kbps 44.1/48 kHz. Accepted sizes: iPhone **886x1920** (landscape 1920x886), home-button iPhones 1080x1920, iPad 13" **1200x1600** (landscape 1600x1200). Autoplays **muted** on product page and in search results; shown before screenshots. |
| App icon | **1024x1024** master, square, unmasked, **opaque** for the default icon (alpha fails upload, ITMS-90717); Dark variant transparent, Tinted grayscale. Delivered inside the build, not an App Store Connect upload. `scripts/icon.sh`. |
| Text limits | Name 30, subtitle 30, promo text 170, keywords 100. |

## Connected style (default for a new set)

The recommended look, as seen on some top listings: every screenshot has a headline **and** imagery, and screenshot 2 continues screenshot 1. Propose it first; use the plain one-screen-at-a-time layout only if asked.

- **Work in pairs (1+2, 3+4, ...).** One sentence split across two headlines, joined with an ellipsis: "Shrink big videos …" / "… without losing **quality**". Each half should still make sense alone.
- **The first of a pair shows the app** (a real capture, in a phone frame or as a card); **the second shows what the user gets** (the output, the finished result, real-life photos), built from real app UI wherever possible.
- **Something crosses every cut inside a pair:** a photo, card, or shape half on each side, over one continuous background. Keep headlines and anything that must be readable away from the cuts, because stores show a gap between screenshots.
- **Layer and decorate:** overlapping tilted photos or cards, a few hand-drawn stars, sparkles or arrows, one short handwritten note. Two weights in one headline (regular plus bold key words).
- **Imagery** must be yours, licence-free, or generated for this app, with rights for any recognisable person. Never reuse another listing's artwork.

### Pop-outs, badges, floating icons and selections (use on every set)

Aim for impact, not flat captures (reference: a cleaner app's blue set with a one-word title, rows lifted out of the phone and check/cross badges). Each screenshot gets one clear focal point:

- **Big title:** `"title": "Delete", "head": "Duplicate videos"` gives one huge word over a smaller line. Saturated solid background, white text.
- **Pop-outs:** `popouts` on a phone or card layer lifts real rows, tiles or buttons out of the same capture, larger than the phone, in place. `crop` is `[x, y, w, h]` as fractions of the capture (read the PNG to measure); `scale` 1.08-1.2; `dy` moves a piece up if it would fall off the bottom edge.
- **Soften the rest:** `blur` regions behind the pop-outs, so the eye goes to the lifted pieces.
- **Badges:** `badge` with `kind` `check` or `cross` on the corner of what is kept or removed.
- **Floating icons:** `icon` with `name` video, photo, compress, trash, lock, share, sparkle, check. Vary size and tilt; let one cross a cut.
- **Selections:** `chip` with `selected: true` beside unselected chips shows a choice being made.

Restraint: 2-3 pop-outs and 2-4 floating pieces per screenshot, nothing over the headline or the number being sold. Everything must exist in the app: pop-outs come from real captures, chips name real options, numbers are real (no invented "Best" labels or sizes). Localise chip text and captures.

```bash
$S/panorama.sh 1080x1920 out/en/phone spec.en.json phone          # Play
$S/panorama.sh 1320x2868 out/en/iphone-large spec.en.json shot    # App Store
```
Write `spec.<locale>.json` from `templates/panorama.example.json` (`**bold**` in headlines; image paths relative to the spec; layer types `phone`, `card`, `photo`, `doodle`, `note`, `badge`, `icon`, `chip`). The example's image paths are placeholders: replace them. Then read `preview/strip.png`: does each pair read as one picture, is anything important cut in half, is any headline covered? Re-render per locale, since translated sentences break differently.

## Workflow

### 1. Intake and competitor read
- Read `README.md`, `PLAN.md`, `STORE_LISTING.md` or equivalent: the single promise, 3 differentiators, languages, pricing/trial, allowed claims.
- Pull competitor listings (no key needed):
  ```bash
  curl -s "https://itunes.apple.com/search?term=<keyword>&country=us&entity=software&limit=8" | python3 -c "import json,sys;[print(a['trackId'],a['trackName'],a.get('averageUserRating'),a.get('userRatingCount')) for a in json.load(sys.stdin)['results']]"
  curl -s "https://itunes.apple.com/lookup?id=<id>&country=us" > l.json   # screenshotUrls, ipadScreenshotUrls
  ```
  Download each `screenshotUrls[i]` with the size suffix swapped for `/460x996bb.jpg`, tile with `ffmpeg -framerate 1 -i s_%d.jpg -vf "scale=-1:700,tile=Nx1"`, and look. Note what is common (expected) and what nobody does (your opening).
- Pick the one-sentence promise and 6-8 screen jobs from the table in `references/research.md`.

### 2. Storyboard
Write `screens.<locale>.tsv` (tab separated: `raw_png<TAB>headline<TAB>subline<TAB>badge`).
- Headline: benefit, max 2 lines, max 6 words per line. Optional badge: 1-2 caps words.
- Scroll-stopping layout (see `references/research.md`, last sections): bright colour on screens 1, 3 and last with a dark one between, 2-4 word headlines with one key word or number large, phone tilted a few degrees with UI elements breaking out past the frame edge, screens linked as one panorama. Test old vs new with product page optimization.
- Apple shows the first one to three screenshots in search results when there is no preview, so screens 1-3 = outcome, differentiator, trust. Proof (rating, counts) at 5-7 and only if real.
- Include a dark-mode screenshot if the app supports Dark Mode (Apple's advice).
- No competitor names, no trademarks without rights, no unverifiable superlatives, no specific prices (they vary by region and go stale), no claims the app does not meet. Screenshots must show the app in use, not just splash or login, and must follow App Review Guidelines.
- Localise per language of the listing; German and French run about 30% longer than English.

### 3. Prepare the simulator
```bash
S=${SKILL_DIR:-.claude/skills/app-store-assets}/scripts   # set SKILL_DIR to wherever this skill folder lives
$S/capture.sh devices                        # find UDIDs
$S/capture.sh boot <iPhone-17-Pro-udid>      # captures 1206x2622 (medium DI, REQUIRED set)
$S/capture.sh status-bar                     # 9:41, full battery/signal, no carrier
$S/capture.sh appearance dark                # or light
$S/capture.sh seed ./fixtures                # licence-free, varied, attractive media into Photos
```
Repeat on iPhone 17 Pro Max (1320x2868, large set) and iPad Pro 13-inch (M5) (2064x2752) for the other classes. Seed believable data; no debug banners, errors, keyboards or permission alerts (pre-grant permissions). Set language/region per locale (`xcrun simctl spawn booted defaults write -g AppleLanguages '(de)'`, relaunch). Drive the app with the iOS Simulator control tool (`tap`, `swipe`, `text`, `screenshot`) or XCUITest; wait for animations to settle.

### 4. Capture raw screens
```bash
SIM=<udid> RAW_DIR=raw/en/iphone-17-pro $S/capture.sh shot 01_home
```
One full-screen PNG per storyboard row at native resolution. iPad needs its own layouts (do not stretch phone shots).

### 5. Compose the marketing screenshots
Output size must be an accepted size exactly:
```bash
$S/compose.sh 1206x2622 out/en/iphone-medium screens.en.tsv "%231b1146" "%230a0a1f" "%237c5cff" "%23ffffff"
$S/compose.sh 1320x2868 out/en/iphone-large  screens.en.tsv "%231b1146" "%230a0a1f" "%237c5cff" "%23ffffff"
$S/compose.sh 2064x2752 out/en/ipad-13       screens.ipad.en.tsv
FRAME=none $S/compose.sh ...                  # no device bezel, full-bleed content style
```
`templates/shot.html` draws headline, subline, badge, device frame and accent glow on one grid. Colour args are URL-encoded hex (`%23` = `#`); take them from the app brand; light listings use `b1=%23ffffff b2=%23f3f3f7 fg=%23111111`. Read every output PNG: legible at 120 px wide, nothing clipped, consistent. Change the look by editing `templates/shot.html`, never by hand-editing PNGs.

### 6. App preview video
Apple's rules: footage captured in the app only; **no people, hands or fingers**; touch hotspots, captions and simple dissolves/fades are fine; no prices or seasonal wording; disclose if features need in-app purchase, subscription or login; autoplays muted, so open with the result and caption every beat; choose a strong poster frame (default is 5 s).
```bash
$S/capture.sh rec-start flow1 ; <drive the app with the simulator tool> ; $S/capture.sh rec-stop
{ printf 'raw/flow1.mov\tScan your library\t8\t0\n'; printf 'raw/flow2.mov\tChoose quality\t8\t0\n'; printf 'raw/flow3.mov\tCompare before and after\t8\t0\n'; } > clips.tsv
$S/promo-video.sh out/en/preview-886x1920.mp4 886x1920 clips.tsv
$S/promo-video.sh out/en/preview-ipad-1200x1600.mp4 1200x1600 clips-ipad.tsv
```
The script fits each recording in the canvas, overlays a fading caption (Chrome-rendered PNG), crossfades, forces 30 fps, encodes H.264 High L4.0 with AAC 256k 44.1 kHz stereo (silent). Keep total 15-30 s. Record the simulator at its native size, then let the script scale.

### 7. Icon
- One 1024x1024 master feeds every size and variant (Xcode). Square, unmasked, no pre-rounded corners, no baked shadows/bevels/glows, key content centred, no thin lines or photos.
- The default (Any) icon must be **opaque**: alpha in the compiled 1024 icon fails upload with ITMS-90717. Only the optional Dark variant is transparent (Apple); Tinted is grayscale.
```bash
$S/icon.sh brand/icon-master.png out/icon.png 311b92    # scale to 1024, flatten on a background colour, verify no alpha
```
- Prefer a layered Icon Composer file (full-bleed opaque background plus foreground layers, with default/dark/mono variants). If Icon Composer builds still report alpha, remove blur/oversized layers touching the canvas edge and inspect the compiled PNG.
- It ships inside the build (asset catalog iOS 1,024pt well); this skill does not upload icons.

### 8. Validate
```bash
$S/validate.sh out/en/iphone-medium; $S/validate.sh out/en/iphone-large; $S/validate.sh out/en/ipad-13; $S/validate.sh out/en
```
Fix every FAIL (size, alpha, duration, fps, codec, audio, resolution). Then run the checklist below.

### 9. Upload
- Manual: App Store Connect > the app version > Media (screenshots and previews), choose the language and device size, drag in order. Previews always show before screenshots. Up to 24 h processing for previews.
- Automated (fastlane is installed): `fastlane/screenshots/<locale>/` and `fastlane/app_previews/<locale>/`, then `fastlane deliver --skip_binary_upload --skip_metadata --force` only after the user approves. Uploading is outward-facing: ask first; never `--submit_for_review` unless told.

## Quality checklist (all must be yes)
- [ ] Screens 1-3 alone explain what the app does and why to trust it.
- [ ] Benefit headlines, 6 words per line max, 2 lines, correct per locale, no typos.
- [ ] Real UI, believable data, 9:41 status bar, no debug UI, no permission dialogs.
- [ ] One visual system across the set; dark-mode shot if supported.
- [ ] No prices, no unverifiable claims, no trademarks, no competitor names.
- [ ] Icon master 1024x1024, opaque, unmasked (`icon.sh`).
- [ ] Required classes present (iPhone Dynamic Island medium, plus iPad 13" if iPad); `validate.sh` clean.
- [ ] Preview: 15-30 s, 886x1920 (iPhone) or 1200x1600 (iPad), <=30 fps, in-app footage only, captioned, strong first 3 s, IAP/login disclosed if relevant.
- [ ] Localised sets match the listing languages.

## Gotchas
- Headless Chrome needs `--virtual-time-budget` (set). If a PNG has no image the raw path was wrong; use absolute paths.
- `ffmpeg` here has no `drawtext`; captions come from Chrome (`templates/caption.html`).
- `ffmpeg` inside a `while read` loop needs `-nostdin` (set) or it eats the TSV.
- Simulator video is variable frame rate; the script normalises to 30 fps.
- Output sizes must match exactly: `ffprobe -v error -show_entries stream=width,height -of csv=p=0 file` (or run `$S/validate.sh <dir>`).
- The device frame is a generic bezel. Use `FRAME=none` if the user or App Review prefers none.

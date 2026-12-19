---
name: play-store-assets
description: Create Google Play listing graphics for an Android app: phone, tablet and foldable screenshots, the 1024x500 feature graphic, the 512x512 store icon and a promo video. Use when asked to make, redo, localise or validate Play Store visuals, screenshots, feature graphic, icon or promo video, or to benchmark competitors' Play listings. Captures from an emulator or device over adb, composes captioned screenshots, builds the video, validates against Google's official rules, and gives upload steps.
---

# Google Play screenshots, feature graphic, icon and promo video

Goal: a listing that converts on the search card and product page, is eligible for Play's recommendation surfaces, and passes Play Console and policy first time.

Before designing read `references/research.md`; before exporting read `references/official-specs.md` (exact Google rules, verified 2026-11-21 from support.google.com and developer.android.com). Re-check the page linked there if a rule seems to have moved, and update `scripts/validate.sh`.

## Spec summary (full detail in `references/official-specs.md`)

| Asset | Official requirement |
|---|---|
| Store icon | **512x512, 32-bit PNG (alpha allowed), <=1024 KB.** Full-square art; Play adds mask and shadow, so no rounded corners or outer shadow. No rank/price/category badges or text. |
| Feature graphic | **1024x500, JPEG or 24-bit PNG, no alpha.** Required. Focal point centred, no device imagery, vibrant (not white/black/dark grey), no store badges. |
| Phone screenshots | 2-8, PNG/JPEG no alpha, <=8 MB, each side 320-3840, **long side <= 2.3x short side**, 9:16 and/or 16:9. For recommendation eligibility: at least 4 at >=1080 px (min 1080x1920 or 1920x1080). Use **1080x1920**. |
| Tablet / Chromebook | **Minimum 4**, each side 1080-7680, 16:9 or 9:16 (1920x1080 or 1080x1920). |
| Foldable | 3-8, each side 960-3840; include 1:1 inner, plus 4:3 inner and 10:16 outer for apps. |
| Wear OS / TV / Auto / XR | Own rules (Wear: 1:1 min 384, no frames or extra text). See `official-specs.md`. |
| Promo video | YouTube URL only (video, not playlist/channel, no timecode params), **public or unlisted, ads off, not age-restricted, embeddable**. Landscape or portrait both fine; no black side bars on portrait. First 30 s autoplays muted. |
| Short description | 80 chars, no emoji, no all-caps emphasis, no rank/award/price words, no CTA. |

Content rules for every graphic and the video: **no rankings, awards, testimonials, prices or promo words** ("Best", "#1", "Top", "New", "Free", "Discount", "Sale", "Million Downloads"), **no calls to action** ("Download now", "Install now"), **no fingers/people on the device**, device frames only by choice (Google's "highly recommended" list advises against device imagery; it is not a requirement, and Wear OS alone bans frames), no store badges, no third-party trademarks without permission, taglines only if necessary and **at most 20% of the screenshot**, **clean status bar** (no carrier name, no notifications, full battery/Wi-Fi/cell icons), localise taglines, alt text <=140 characters per asset, do not repeat the same message across short description, screenshots, feature graphic and video.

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
- Read `README.md`, `PLAN.md`, `STORE_LISTING.md`: the promise, differentiators, claims allowed, listing languages (for example en/fr/es/de).
- Look at competitors in a browser (or fetch the pages if you have no browser tool) (`https://play.google.com/store/search?q=<keyword>&c=apps`), screenshot the first 3 images of the top 5, note patterns. Cross-check with the iTunes lookup in the `app-store-assets` skill.
- Choose the promise and screen sequence from the table in `references/research.md`. Do not copy iOS-style award or rating badges: Play forbids them.

### 2. Storyboard
Write `screens.<locale>.tsv` (tab separated: `raw_png<TAB>headline<TAB>subline<TAB>badge`).
- Scroll-stopping layout (see `references/research.md`, last sections): bright colour on screens 1, 3 and last with a dark one between, 2-4 word headlines with one key word or number large, one UI card tilted a few degrees with a chip overlapping the edge (no fingers on Play). Test old vs new with a Play store listing experiment.
- Max 6 words per line, 2 lines; keep the whole text block under 20% of the image height. Skip the subline and badge when space is tight.
- Screens 1-3 = outcome, differentiator, trust; UI should dominate the first three. Real numbers from seeded data. Proof cards with "million downloads" or award badges are not allowed on Play.
- Translate each locale and check it fits.

### 3. Prepare the device
```bash
S=${SKILL_DIR:-.claude/skills/play-store-assets}/scripts   # set SKILL_DIR to wherever this skill folder lives
adb devices; export ANDROID_SERIAL=<id>       # if several
$S/capture.sh info
$S/capture.sh demo-on                          # 12:00, full battery/wifi/cell, no notifications
$S/capture.sh theme dark                       # match the design
```
- Phone: Pixel 8/9 class AVD, API 35+, 1080x2400. Tablet: Pixel Tablet AVD. Foldables: emulator profiles "Foldable (1:1 inner display)" and "Foldable (4:3 inner display)".
- Seed attractive, varied, licence-free media (generate or download test media and push it with `adb push`; use real-looking photos/videos for marketing). Pre-grant permissions (`adb shell pm grant <your.package.name> android.permission.READ_MEDIA_VIDEO`). Set app locale per language: `adb shell cmd locale set-app-locales <your.package.name> --locales de`.
- Drive the UI with `adb shell input tap/swipe/text`, `uiautomator dump` for coordinates, or an instrumented test; wait for animations.

### 4. Capture raw screens
```bash
RAW_DIR=raw/en $S/capture.sh shot 01_home
```
One PNG per storyboard row, full screen, native resolution; reject frames with a keyboard, toast, debug overlay or empty state.

### 5. Compose screenshots
Connected sets use `panorama.sh` (above). For single screens:
```bash
FRAME=none $S/compose.sh 1080x1920 out/en/phone    screens.en.tsv "%236a4cff" "%23311b92" "%2300d4ff" "%23ffffff"
FRAME=none $S/compose.sh 1920x1080 out/en/tablet-landscape screens.tablet.en.tsv
```
Name outputs by role for the validator (`phone_*.png`, `tablet_*.png`, `foldable_*.png`, `feature.jpg`, `icon.png`). Colour args are URL-encoded hex (`%23` = `#`); use brand colours; avoid pure white, black or dark grey backgrounds on the feature graphic. Read every PNG after rendering: legible at thumbnail width, tagline block under 20%, UI first, consistent.

### 6. Feature graphic
```bash
$S/feature-graphic.sh out/en/feature.jpg raw/en/01_home.png "Shrink videos. Keep memories." "Private. On-device."
```
Layout is fixed to Google's official safe zone: the cut-off zones are the outer 15% of every side (measured from the diagram on Google's help page), so all text and UI sit inside x 154-870, y 76-424 on the 1024x500 canvas; only the gradient and glow reach the edges. Headline up to 5 words, one cropped UI card (no device frame), vibrant brand colours (avoid pure white, black, dark grey), no badges, rankings, prices or CTA, and do not repeat the short description verbatim. Output is a flat 1024x500 JPEG. Also write alt text (<=140 chars).

### 7. Store icon
```bash
$S/icon.sh brand/icon-master.png out/icon.png 311b92   # 512x512 32-bit PNG, flattened on a brand colour, verified
```
Full-square art, no rounded corners, no outer drop shadow (Play masks and shadows it), no text or badges implying rank, price or category, <=1024 KB. Do not confuse with the adaptive launcher icon inside the app (108x108 dp layers, logo inside the 66x66 dp safe zone, outer 18 dp reserved).

### 8. Promo video
Official guidance: real in-app UI within the first 10 s, at least 80% representative of the experience, few title cards or logos, short (only the first 30 s autoplays, muted), captions, no fingers on the device, no award/price/CTA text, localised.
```bash
$S/capture.sh rec-start flow1 ; <drive the app> ; $S/capture.sh rec-stop      # 180 s cap per segment
{ printf 'raw/flow1.mp4\tScan your library\t8\t0\n'; printf 'raw/flow2.mp4\tChoose quality\t8\t1\n'; } > clips.tsv
$S/promo-video.sh out/en/promo-1080x1920.mp4 1080x1920 clips.tsv        # portrait matches a phone app
$S/promo-video.sh out/en/promo-1920x1080.mp4 1920x1080 clips.tsv        # landscape alternative
```
Portrait suits a phone app and avoids side bars. For landscape, compose each recording into a branded 16:9 scene rather than letting it pillarbox. Upload to YouTube (ads off, public or unlisted, not age-restricted), paste the plain video URL (no timecode). Uploading is outward-facing: ask the user first.

### 9. Validate
```bash
$S/validate.sh out/en
```
Fix every FAIL and read every WARN. Raw adb captures are not valid uploads (they have alpha); only composed outputs are.

### 10. Upload
- Manual: Play Console > Grow users > Store presence > Main store listing > Graphics; per-language under Translate; add alt text; the video goes in as a URL.
- Automated (fastlane installed): `fastlane/metadata/android/<locale>/images/{phoneScreenshots,sevenInchScreenshots,tenInchScreenshots}/`, `featureGraphic.jpg`, `icon.png`, then `fastlane supply --skip_upload_apk --skip_upload_aab --skip_upload_changelogs --skip_upload_metadata` only after approval. Never touch release tracks. Assets show on every test track as soon as they are added.

## Quality checklist
- [ ] Screens 1-3 explain the app and build trust without swiping; UI first.
- [ ] Headlines <=6 words per line, tagline block <=20% of image, correct per locale.
- [ ] Real UI, seeded believable content, clean status bar (no carrier or notifications), no permission dialogs or debug UI.
- [ ] No fingers; phone frames only if you chose them; no rankings/awards/testimonials/prices/CTA, no badges, no trademarks.
- [ ] Phone set >=4 shots at 1080x1920; tablet set >=4 if tablets are supported; `validate.sh` clean.
- [ ] Feature graphic 1024x500, all text/UI inside the 15% safe margin, vibrant background, no device imagery.
- [ ] Icon 512x512 32-bit PNG <=1024 KB (`icon.sh`), full square, no shadow or rounded corners.
- [ ] Video hooks within 10 s with real UI, captioned, YouTube ads off, public/unlisted, only uploaded with approval.
- [ ] Alt text (<=140 chars) written for each asset.

## Gotchas
- 1080x2400-class captures are within 2.3:1 but compose into a fixed 1080x1920 canvas anyway; never upload raw captures.
- `ffmpeg` here has no `drawtext`; captions go through Chrome (`templates/caption.html`).
- `ffmpeg` inside `while read` needs `-nostdin` (set).
- `screenrecord` stops at 180 s and can be flaky on emulators; record per-flow clips.
- Re-run `capture.sh demo-on` after every emulator reboot.

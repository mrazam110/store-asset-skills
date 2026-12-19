# Google Play official specs (verified 2026-11-21 against the live pages)

Re-verify before each release. If a number here disagrees with the live page, the live page wins; update this file and `scripts/validate.sh`.

Sources
- Preview assets (all graphics and video rules): https://support.google.com/googleplay/android-developer/answer/9866151
- Icon design specification: https://developer.android.com/distribute/google-play/resources/icon-design-specifications
- Adaptive launcher icon (in the APK/AAB): https://developer.android.com/develop/ui/views/launch/icon_design_adaptive
- Metadata policy (rankings, prices, CTAs): https://support.google.com/googleplay/android-developer/answer/9898842

Console location: Grow users > Store presence > Main store listing > Graphics. Assets are visible across all test tracks as soon as they are added.

## App icon (store listing, not the launcher icon)
- **512x512 px, 32-bit PNG (alpha allowed), max 1024 KB.** Required to publish.
- Full square artwork; Google Play applies the rounded mask and drop shadow dynamically. **Do not add rounded corners or an outer drop shadow.** Shading inside the artwork is fine.
- Prefer an opaque background that suits the brand; transparent areas show the Play UI background colour.
- No badges or text that suggest ranking, price, Play categories, or otherwise mislead.
- Launcher icon in the app: adaptive icon layers sized **108x108 dp**; logo at least 48x48 dp and no larger than **66x66 dp** safe zone; the outer 18 dp per side is reserved for masking and effects.

## Feature graphic
- **1024x500 px, JPEG or 24-bit PNG, no alpha.** Required to publish. It is also the cover for the preview video, with a play button overlaid.
- **Safe zone (measured from the red-zone diagram on Google's help page, 2026-11-21):** the cut-off zones are the outer **15%** on every side (corners darkest). Everything that matters (logo, name, slogan, main UI) must sit inside the central 70% x 70%, which on 1024x500 is **x 154-870, y 76-424**. Background shapes and glows may use the edges. `scripts/feature-graphic.sh` uses exactly this box.
- Highly recommended: keep the focal point and key elements (logo, name, slogan, main UI) in the centre, outside the cut-off zones; background elements at the edges; avoid fine detail; vibrant colours, avoid pure white, black or dark grey (they blend into the Play background); colours and style consistent with the icon and app; do not use prominent branding that duplicates the icon; localise; avoid time-sensitive content.
- Do not include: performance/ranking/awards/testimonials/price or promo words ("Best", "#1", "Top", "New", "Free", "Discount", "Sale", "Million Downloads"), **device imagery**, third-party trademarks without permission, any store badge or icon.
- Add alt text (<=140 characters, no "image of") for each asset.
- Avoid repeating the same message across the short description, screenshots, feature graphic and video; they can be shown side by side.

## Screenshots
- JPEG or 24-bit PNG, **no alpha**, up to 8 MB each, each side 320-3840 px, and for standard phone/tablet shots the longer side must be **no more than 2.3x the shorter side**.
- A minimum of **two** screenshots across device types is required to publish. Up to **8 per device type**.
- Phones: 2-8; 9:16 portrait, 16:9 landscape, or both.
- **Large screens (7"/10" tablets, Chromebooks): minimum 4**; each side 1080-7680 px; 16:9 landscape or 9:16 portrait; avoid extra text that can be cropped on Play home.
- Foldables (own section): 3-8, each side 960-3840 px; at least one 1:1 inner-screen shot; apps also need one 4:3 landscape inner and one 10:16 portrait outer shot (games: 4:3/3:4 inner and 16:10/10:16 outer); up to 5 extras. Use the emulator profiles "Foldable (1:1 inner display)" and "Foldable (4:3 inner display)".
- Wear OS: at least one, **1:1, min 384x384**, interface only, **no device frames, no extra text or backgrounds**, no transparency. Android TV: at least one screenshot plus a required TV banner. Android Automotive: if provided, at least 2 portrait 800x1280 and 2 landscape 1024x768, generic system UI. Android XR: 4-8, 8:5, PNG/JPEG <=8 MB, recommended 3840x2400 (min 1920x1200).
- **To be eligible for recommendation surfaces (treated as a requirement for them):** apps need at least **4 screenshots at 1080 px or larger**, 9:16 portrait (min 1080x1920) or 16:9 landscape (min 1920x1080). Games: at least 3.
- Content guidance: show the real in-app experience, captured footage, **no people interacting with the device (fingers)**; stylised screenshots that split UI across images are allowed but put UI first in the first three; **taglines only if necessary and no more than 20% of the image**; no performance/ranking/awards/testimonial/price/promo wording; no calls to action ("Download now", "Install now", "Try now"); no tiny text; localise taglines; **clean status bar: no service provider, no notifications, full battery, Wi-Fi and cell icons**; no blurry, stretched, skewed or upside-down images; device imagery discouraged ("highly recommended" list, not a requirement; re-checked Dec 2026); no store badges; no trademarks without permission; alt text per screenshot (<=140 characters).
- Display order: preview video first, then screenshots best suited to the user's device.

## Preview video
- Optional (strongly advised for games). **One video**, entered as a **YouTube URL** (video URL, not playlist or channel; **no extra parameters such as timecodes**). Provide a localised video per market.
- Requirements: **ads disabled** (turn off monetisation; copyrighted music can still trigger ads), **public or unlisted** (not private), **not age-restricted**, **embeddable**.
- Orientation: **landscape or portrait both supported**; choose what matches the app; **no black bars on either side of a portrait video**.
- Playback: may autoplay inline, muted, for **up to 30 s** on home and search; otherwise a play button overlays the feature graphic.
- Highly recommended: show the real in-app experience within the **first 10 seconds**; at least **80% representative** of the user experience; limit title screens, logos and pre-rendered promo content; keep it short; no fingers on the device; high polish; captions (for muted autoplay and accessibility); no ranking/award/testimonial/price words and no calls to action; legible text on screen long enough; localise UI, taglines and audio. Google Play "Best of" awards may be shown.

## Short description (80 chars)
No emoji, repeated punctuation or all-caps emphasis; no ranking/awards/testimonial/price words; no CTAs; summarise the core function; avoid duplicating screenshot/graphic messaging.

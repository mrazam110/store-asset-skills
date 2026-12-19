# Apple official specs (verified 2026-11-21 against the live pages)

Re-verify before each release; Apple adds device classes yearly. If a number here disagrees with the live page, the live page wins and this file and `scripts/validate.sh` must be updated.

Sources
- Screenshots: https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/
- App previews: https://developer.apple.com/help/app-store-connect/reference/app-information/app-preview-specifications/
- Preview best practices: https://developer.apple.com/app-store/app-previews/
- Product page guidance: https://developer.apple.com/app-store/product-page/
- App icon (upload path): https://developer.apple.com/help/app-store-connect/manage-app-information/add-an-app-icon/
- App icon design: https://developer.apple.com/design/human-interface-guidelines/app-icons

## Screenshots
- Format and count: .jpeg, .jpg or .png; at least 1 and up to 10 per device size. **No alpha channels or transparency.** Must follow App Review Guidelines.
- **Required:** at least one screenshot for **iPhone with Dynamic Island (medium display)**; and, if the app supports iPadOS, at least one for **iPad 13-inch display**.
- Scaling: if the UI is consistent across sizes and localizations you only need the highest required resolution; App Store Connect scales it down. Upload separate sets only if you want tailored ones.
- The page is ambiguous about whether a large-display (6.9") set alone satisfies the medium-display requirement, so the safe route is to supply BOTH 1206x2622 and 1320x2868 and see which slots Connect asks for.

| Class (examples) | Accepted portrait sizes (landscape = swapped) |
|---|---|
| iPhone with Dynamic Island, **large** (Air, 17/16/15 Pro Max, 16/15 Plus, 14 Pro Max) | 1260x2736, 1290x2796, **1320x2868** |
| iPhone with Dynamic Island, **medium** (17, 17 Pro, 16, 16 Pro, 15, 15 Pro, 14 Pro) **required** | 1179x2556, **1206x2622** |
| iPhone with Face ID, large (14 Plus, 11 Pro Max, XS Max, XR, 11) | 1284x2778, 1242x2688 |
| iPhone with Face ID, medium (17e, 16e, 14, 13, 12, 11 Pro, X) | 1170x2532, 1125x2436, 1080x2340 |
| iPhone Home Button, large (8 Plus) | 1242x2208 |
| iPhone Home Button, medium (SE 2/3, 8) | 750x1334 |
| iPhone Home Button 4" (SE 1, 5s) | 640x1096 (no status bar), 640x1136 |
| iPhone Home Button 3.5" (4s) | 640x920, 640x960 |
| iPhone Duo (new; screenshots required for apps on iOS 27.1 SDK or later starting April 2027) | outer 1398x2034, inner 2007x2853 (and landscape swaps) |
| **iPad 13"** (Pro M5/M4, Air M4/M3/M2) **required if iPad** | **2064x2752**, 2048x2732 |
| iPad 12.9" (Pro 2nd gen) | 2048x2732 |
| iPad 11" (Pro M5/M4, Air, iPad A16/10th, mini) | 1488x2266, 1512x2316, 1668x2420, 1668x2388, 1640x2360 |
| iPad 10.5" | 1668x2224 |
| iPad 9.7" | 1536x2008 (no status bar), 1536x2048 |

Simulator native sizes: iPhone 17 Pro = 1206x2622 (medium DI), iPhone 17 Pro Max = 1320x2868 (large DI), iPad Pro 13-inch (M5) = 2064x2752.

## App previews
- Optional. Up to **3 per device size and language**. Appear **before screenshots** on the product page. If the preview's aspect ratio differs from screenshots it shows in "A Closer Look".
- **Autoplay with muted audio** on the product page and in search results; poster frame (default 5 s) is shown otherwise. So: first seconds must be compelling and captions are essential.
- File: .mov, .m4v, .mp4 (H.264) or .mov (ProRes 422 HQ). Max 500 MB. **15 to 30 seconds.** Portrait or landscape (iOS). Processing up to 24 h.
- Video: H.264 progressive, up to High Profile Level 4.0, target 10-12 Mbps (ProRes ~220 Mbps VBR), **max 30 fps**.
- Audio: stereo AAC 256 kbps, 44.1 or 48 kHz, all tracks enabled (a silent track is fine).
- Accepted resolutions (not the device resolution):

| Class | Portrait | Landscape |
|---|---|---|
| iPhone Dynamic Island large/medium, Face ID large/medium, iPhone Duo | **886x1920** | 1920x886 |
| iPhone Home Button large, 4" | 1080x1920 | 1920x1080 |
| iPhone Home Button medium | 750x1334 | 1334x750 |
| iPhone 3.5" | previews not supported | |
| iPad 13", 11", 10.5" | **1200x1600** | 1600x1200 |
| iPad 12.9" (2nd gen) also accepts | 900x1200 | 1200x900 |

- Content rules (Apple preview guidance): footage must be captured in the app; **do not film people interacting with a device** (no fingers or over-the-shoulder); touch hotspots and captions are allowed; use simple transitions (dissolve, fade) that do not imply features that do not exist; no specific prices; avoid seasonal/dated references; disclose if features need an in-app purchase, subscription or login; only content you have rights to show; all-ages appropriate.

## Product page text limits (for completeness)
App name 30, subtitle 30, promotional text 170 (editable without a new version), keywords 100 (comma separated, no spaces), screenshots up to 10 (first one to three appear in search when there is no preview; include a dark-mode shot if the app supports it).

## App icon
Sources: Xcode "Configuring your app icon" (developer.apple.com/documentation/xcode/configuring-your-app-icon), Icon Composer guide (.../creating-your-app-icon-using-icon-composer), HIG App icons, Apple Developer Forums threads 795411 and 798597 (ITMS-90717).
- iOS/iPadOS: a **single 1024x1024 px image** is enough; Xcode generates every size and variant from it (default for new projects). It goes in the asset catalog's iOS 1,024pt well (or in an Icon Composer `.icon` file). It is not a separate App Store Connect upload; changing it needs a new build and review.
- Appearances: **Any** (default), **Dark**, **Tinted**. Apple: provide the Dark icon **with a transparent background** so the system background shows through; provide Tinted as **grayscale**. Otherwise the system generates them.
- Square, unmasked art. The system applies the rounded mask; do not pre-round corners or add specular highlights, shadows, bevels, blurs or glows. Keep key content centred; avoid thin lines and photographs.
- **Alpha:** Apple's docs state transparency only for the Dark variant. The default (Any) App Store icon must be opaque: a build whose 1024 icon has an alpha channel fails upload with **ITMS-90717 "Invalid large app icon"** (many forum reports, including Icon Composer builds on iOS 26 where a layer larger than the canvas or a blur on an edge-touching group introduced alpha). Check the compiled PNG too, not only your source. `scripts/icon.sh` flattens and verifies the master.
- Icon Composer canvas: 1024x1024 for iPhone/iPad/Mac (1088x1088 for Apple Watch); layers as SVG or PNG; prefer vector layers; background layer full-bleed and opaque.

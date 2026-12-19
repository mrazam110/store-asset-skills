# store-asset-skills

Two agent skills that produce app store listing visuals from a running app.

| Skill | Produces |
| --- | --- |
| [`play-store-assets`](skills/play-store-assets) | Google Play phone, tablet and foldable screenshots, 1024x500 feature graphic, 512x512 icon, promo video |
| [`app-store-assets`](skills/app-store-assets) | Apple App Store screenshots, app preview video, icon guidance |

Each skill captures screens from an emulator, simulator or device, composes captioned screenshots (including connected panorama sets), builds a promo video, validates the output against the stores' published rules, and lists the upload steps. Each folder holds a `SKILL.md` with the workflow, `scripts/`, HTML `templates/`, and `references/` with the spec notes.

## Install

Copy a skill folder into your project's `.claude/skills/` or your user-level `~/.claude/skills/`:

```bash
cp -R skills/play-store-assets ~/.claude/skills/
```

Then ask your agent to make, redo, localise or validate your store screenshots.

## Requirements

The scripts are written for macOS and need:

- `ffmpeg` and `ffprobe`
- `python3`
- `sips` (ships with macOS)
- Google Chrome, used headless to render the HTML templates. Set `CHROME` to override its path.
- Play skill: `adb` and an Android emulator or device
- App Store skill: Xcode command line tools (`xcrun simctl`) and an iOS Simulator

## Notes

- Store rules change. Check `references/official-specs.md` against the current Google Play and App Store Connect documentation before uploading.
- Use only media you have the right to publish in your screenshots.
- This project is not affiliated with or endorsed by Google or Apple. Google Play and App Store are trademarks of their respective owners.

## Licence

MIT. See [LICENSE](LICENSE).

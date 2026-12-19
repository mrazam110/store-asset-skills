# store-asset-skills

Two tool-agnostic agent skills that produce app store listing visuals from a running app.

| Skill | Produces |
| --- | --- |
| [`play-store-assets`](skills/play-store-assets) | Google Play phone, tablet and foldable screenshots, 1024x500 feature graphic, 512x512 icon, promo video |
| [`app-store-assets`](skills/app-store-assets) | Apple App Store screenshots, app preview video, icon guidance |

Each skill captures screens from an emulator, simulator or device, composes captioned screenshots (including connected panorama sets), builds a promo video, validates the output against the stores' published rules, and lists the upload steps. Each folder holds a `SKILL.md` with the workflow, `scripts/`, HTML `templates/`, and `references/` with the spec notes.

## Use with any AI coding agent

The skills are plain Markdown plus bash scripts, so they work with any agent that can read files and run shell commands. `SKILL.md` uses the common `name` and `description` frontmatter, which several tools load as an agent skill. Nothing in the scripts depends on a particular model or vendor.

1. Clone this repo, or copy a folder from `skills/` into your app project.
2. Point your agent at it using whichever applies:
   - **Tools with a skills folder** (for example Claude Code, and other agents that support the same `SKILL.md` format): copy the skill folder into that tool's skills directory, such as `.claude/skills/` or `~/.claude/skills/`. Check your tool's documentation for its exact location.
   - **Tools that read `AGENTS.md`**: keep this repo's `AGENTS.md` next to the skills, or copy its contents into your project's own `AGENTS.md`, `GEMINI.md`, `.cursor/rules`, `.github/copilot-instructions.md` or `CONVENTIONS.md`.
   - **Any chat or agent without file loading**: say "Read `skills/play-store-assets/SKILL.md` and follow it", or paste the file into the conversation.
3. If the skill folder is not at `.claude/skills/<name>`, export `SKILL_DIR` with its path before running the scripts.
4. Ask for what you need: make, redo, localise or validate your store screenshots, feature graphic, icon or promo video.

An agent that cannot view images can still run the scripts and the `validate.sh` checks, but you should review the generated screenshots yourself.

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

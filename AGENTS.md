# Agent instructions

This repository holds two tool-agnostic skills. Each is a folder with a `SKILL.md` (the workflow), `scripts/` (plain bash), `templates/` (HTML and JSON) and `references/` (store rules and design notes).

When a user asks for store listing visuals:

- Google Play screenshots, feature graphic, icon or promo video: read `skills/play-store-assets/SKILL.md` and follow it.
- Apple App Store screenshots, app preview video or icon guidance: read `skills/app-store-assets/SKILL.md` and follow it.

Rules for any agent:

- Set `SKILL_DIR` to the skill's folder if it is not at `.claude/skills/<name>`. The scripts are run from the user's app project, not from this repository.
- Run the scripts with bash on macOS or Linux. They need `ffmpeg`, `ffprobe`, `python3` and a Chrome-family browser (Chrome, Chromium or Edge; auto-detected, `CHROME` overrides the path). Play also needs `adb`. The App Store skill's `capture.sh` needs macOS with `xcrun simctl`; everything else in it runs on Linux too.
- Look at generated images before reporting them done. If you cannot view images, say so and ask the user to check them.
- Re-check `references/official-specs.md` against the current Google and Apple documentation before telling the user a set is ready to upload.
- Use only media the user has the right to publish. Never invent ratings, download counts, awards or prices.

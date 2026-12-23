# Changelog

## [v1.0.0] - 2026-12-23

### Added
- Tooltip annotations telling you whether leftover quest items are safe to throw away (`Junk - safe to throw away`), still needed (`Keep`), or unknown (`Unknown quest item`).
- Dynamic `QuestieDB` integration (optional dependency) checking quest completion, faction eligibility, repeatable quests, quest starters, and readable quest rewards.
- Custom trash can corner icon (`trash.tga`) for Baganator (`Baganator.API.RegisterCornerWidget`), automatically refreshing on quest turn-in and manual overrides.
- Custom trash can AddOns list icon via `## IconTexture`.
- Pre-seeded curated item list including `272124` (*Translated Tale of I'lalai*).
- Slash commands (`/lj` / `/leftoverjunk`): `junk`, `keep`, `clear`, `check`, `list`, `verbose`, `showkeep`, and `status`.

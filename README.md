# Leftover Junk

A lightweight World of Warcraft addon (focused on **WoW: Forever / 16001**, with cross-version tooltip fallback) that helps you tell whether leftover quest items in your bags are **safe to throw away** or still **needed for active/future quests**.

## Features

- **Tooltip annotations** — Tells you right on the item tooltip if an item is:
  - **Junk - safe to throw away** (red) — All faction-eligible related quests are completed, its starter quest is completed, or it is a quest-rewarded non-gear/non-consumable/non-trade-goods lore/readable/quest-class/poor/misc-junk item with no future quest use.
  - **Keep** (green) — Starts an uncompleted quest or is needed for an active, future, or repeatable quest for your faction.
  - **Unknown quest item** (yellow) — Quest-class item not found in `QuestieDB`, so you are warned instead of told to delete it.
- **Baganator trash can overlay** — Automatically registers a custom trash can corner icon (`trash.tga`) on items classified as junk in Baganator (configurable under **Baganator Settings → Icon Corners**). Refreshes automatically on `QUEST_TURNED_IN` and override commands.
- **Custom AddOns list icon** — Uses `trash.tga` via `## IconTexture`.
- **Automatic `QuestieDB` integration** — Optional dependency; works with `QuestieDB` when installed and degrades cleanly to the curated list + manual overrides otherwise.
- **Pre-seeded curated list** — Includes `272124` (*Translated Tale of I'lalai*) out of the box.

## Installation

1. Copy the `Leftover Junk` folder into your `Interface/AddOns/` directory.
2. Optionally install `QuestieDB` (for automatic quest item lookup) and `Baganator` (for the bag corner trash can icon).
3. Run `/reload` or restart WoW.

## Slash Commands (`/lj` or `/leftoverjunk`)

- `/lj junk [id|link]` — Mark item (or hovered item) as safe to throw away
- `/lj keep [id|link]` — Mark item (or hovered item) as keep
- `/lj clear [id|link]` — Remove a manual override
- `/lj check [id|link]` — Check how an item is classified
- `/lj list` — List all saved manual overrides
- `/lj verbose` — Toggle the detail/reason line on tooltips
- `/lj showkeep` — Toggle showing `Keep` lines on tooltips
- `/lj status` — Show `QuestieDB` and `Baganator` integration status

# Changelog

## [v1.3.1] - 2027-01-01

### Added
- Added **60** missing quest-linked items to `ns.QuestLinkedItems` (**Alliance**, **Horde**, and shared) so they are marked **Keep** until their associated quest(s) are completed and **Junk - safe to throw away** afterward:
  - **Alliance (23):** *The Story of Morgan Ladimore* (`2154`), *Translated Letter from The Embalmer* (`3248`), *Library Scrip* (`3898`), *Cleansed Timberling Heart* (`5218`), *Covert Ops Pack* (`5738`), *Case of Elunite* (`6812`), *Furen's Instructions* (`6842`), *Furen's Notes* (`6926`), *Dolanaar Delivery* (`7627`), *Flute of the Ancients* (`11445`), *Package/Bag of Empty Ooze Containers* (`11912`, `11955`), *For the Light!* (`20009`), *Inert Scourgestone* (`20612`), *Dearest Colara* letters (`21920`, `21921`, `21925`), *Scribbled I.O.U.* (`249905`), *Field Marshal's Log* (`267256`), *Arcane Censer* (`275730`), *Zizplink's Grocery List* (`276101`), *Pouch of Tomb Dust* (`278543`), and *Night Watchman's Torch* (`280612`).
  - **Horde (15):** *Bethor's Potion* (`3251`), *Tazan's Satchel* (`7209`), *Ukor's Burden* (`7629`), *Sample of Zanzil's Altered Mixture* (`8087`), *Box of Empty Vials* (`10695`), *Bloodpetal Zapper* (`11320`), *Bundle of Hides* (`16282`), *The Horde's Hellscream* (`20010`), *Dearest Elenia* letters (`21926`, `22264`, `22265`), *Translated Tale of I'lalai* (`270312`), *Tale of I'lalai in Zandali* (`270313`), *Bloody Map* (`271745`), and *Elemental Attractor* (`281371`).
  - **Both factions (22):** *Bath'rah's Parchment* (`6929`), *Tabetha's Instructions* (`7516`), *Bloodstained Journal* (`7668`), *Crystal Pylon User's Manual* (`11482`), *Remains of Trey Lightforge* (`13562`), *Frozen Eggs* (`13761`), *Kravel's Crate* (`14542`), *Bundle of Relics* (`15314`), *The Feast of Winter Veil* (`17735`), *The War of the Shifting Sands* (`20415`), *Narain's Special Kit* (`21042`), *Smokywood Satchel* (`21315`), *Brazier of Invocation: User's Manual* (`22344`), *Call to Arms Announcement* (`22595`), *Prismatic Shell* (`23250`), *Empty Bait Cage* (`211272`), *Spare Part* (`272977`), *Faintly Glowing Staff* (`273845`), *The Walks of Shaman* (`274483`), *Tuft of Fox Fur* (`275957`), *Explosive Runeshard* (`276145`), and *Old Key* (`287992`).

## [v1.3.0] - 2027-01-01

### Added
- Added live tooltip checklist support (`ns.ChecklistItems`) showing missing, `[In Progress]`, and `[Done]` targets and associated quests; items stay marked **Keep** until all listed quests are completed, then switch to **Junk - safe to throw away**.
- Added checklist tracking for *Memories of Valor* (`281149`) covering all 4 Valor Family ghosts: *Lost Knight* (*Grant's Shield* `79362`), *Lost Defender* (*Silvia's Sword* `79363`), *Lost Stalker* (*Ira's Dagger* `96137`), and *Lost Watcher* (*Merrick's Bow* `96138`).

### Fixed
- Removed *Memories of Valor* (`281149`) from `ns.KnownJunk` so its live checklist controls its **Keep** / **Junk** status instead of always flagging it as junk.

## [v1.2.2] - 2027-01-01

### Added
- Added *Memories of Valor* (`281149`) to the curated junk list with a note indicating it contains clues to where the Valor family ghosts wander (no direct quest use).

## [v1.2.1] - 2026-12-27

### Added
- Added *Faded Photograph* (`11108`) to the curated junk list.

## [v1.2.0] - 2026-12-26

### Added
- Expanded `GeneratedQuestItems.lua` from **997** to **2,508 Quest-class items** by including `quest.objectives` item objectives from `QuestieDB_Forever.toc` (fixing leftover objective items such as *Plagueland Termites* `15043` for *A Plague Upon Thee*).
- Automatically flag poor-quality (gray) readable lore notes with no quest links as safe to discard.
- Added *Metzen's Letters and Notes* (`21314`) to the curated junk list.

## [v1.1.0] - 2026-12-26

### Added
- Added `GeneratedQuestItems.lua` containing **997 Quest-class items** (Alliance & Horde) extracted from `QuestieDB_Forever.toc` (`sourceItemId` and `requiredSourceItems`) whose quest links were missing from `item.relatedQuests`.
- Added *Beacon Torch* (`12815`) for *All Along the Watchtowers* (Alliance `5097` / Horde `5098`) to `ns.QuestLinkedItems`.

### Changed
- Merged `ns.GeneratedQuestLinkedItems` into `ClassifyItem` with zero runtime scanning cost and skipped non-Quest-class items to avoid false positives on gear, trade goods, consumables, keys, bags, and recipes.

## [v1.0.1] - 2026-12-26

### Added
- Added *Ruined Tome* (`15696`) to the curated junk list.
- Added `ns.QuestLinkedItems` support for quest items omitted from `QuestieDB`'s `relatedQuests` (starting with *Torch of Retribution* `10515` for quests `3454` and `3463`).

### Fixed
- Quest-class items (`classID == 12`) that can be equipped (such as *Torch of Retribution*) are no longer skipped by the quest-reward junk check.

## [v1.0.0] - 2026-12-23

### Added
- Tooltip annotations telling you whether leftover quest items are safe to throw away (`Junk - safe to throw away`), still needed (`Keep`), or unknown (`Unknown quest item`).
- Dynamic `QuestieDB` integration (optional dependency) checking quest completion, faction eligibility, repeatable quests, quest starters, and readable quest rewards.
- Custom trash can corner icon (`trash.tga`) for Baganator (`Baganator.API.RegisterCornerWidget`), automatically refreshing on quest turn-in and manual overrides.
- Custom trash can AddOns list icon via `## IconTexture`.
- Pre-seeded curated item list including `272124` (*Translated Tale of I'lalai*).
- Slash commands (`/lj` / `/leftoverjunk`): `junk`, `keep`, `clear`, `check`, `list`, `verbose`, `showkeep`, and `status`.

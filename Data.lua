local _, ns = ...

-- Curated items known to be safe to discard/vendor (lore books, completed quest leftovers, etc.)
-- Format: [itemID] = "optional short note"
ns.KnownJunk = {
    [272124] = "Lore book from 'Findings for the Explorer's League'", -- Translated Tale of I'lalai
    [15696]  = "Worthless decoy tome from Musty Tomes (Andorhal)", -- Ruined Tome
    [21314]  = "Readable Winter Veil lore notes (no quest use)", -- Metzen's Letters and Notes
    [11108]  = "Flavor drop with no quest use (Linken easter egg)", -- Faded Photograph
}

-- Curated items that should always be flagged as Keep (even if a database omits a quest link)
-- Format: [itemID] = "optional short note"
ns.KnownKeep = {
}

-- Items linked to quests via sourceItemId / object objectives that QuestieDB
-- omits from item.relatedQuests. Classified as Keep until ALL listed quests
-- for the player's faction are completed, then Junk.
-- Format: [itemID] = { questID1, questID2, ... }
ns.QuestLinkedItems = {
    [10515] = { 3454, 3463 }, -- Torch of Retribution: The Torch of Retribution & Set Them Ablaze!
    [12815] = { 5097, 5098 }, -- Beacon Torch: All Along the Watchtowers (Alliance / Horde)
}

-- Special items that display a live quest/target checklist on their tooltip.
-- Classified as Keep until ALL listed quests are completed, then Junk.
ns.ChecklistItems = {
    [281149] = { -- Memories of Valor (The Valor Family, Duskwood)
        pendingHeader = "Ghosts still to find:",
        doneHeader = "Ghosts completed:",
        allDoneText = "All Valor Family ghosts completed",
        entries = {
            { questID = 79362, name = "Lost Knight",   questName = "Grant's Shield" },
            { questID = 79363, name = "Lost Defender", questName = "Silvia's Sword" },
            { questID = 96137, name = "Lost Stalker",  questName = "Ira's Dagger" },
            { questID = 96138, name = "Lost Watcher",  questName = "Merrick's Bow" },
        },
    },
}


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
    -- Existing curated entries
    [10515]  = { 3454, 3463 },        -- Torch of Retribution: The Torch of Retribution & Set Them Ablaze!
    [12815]  = { 5097, 5098 },        -- Beacon Torch: All Along the Watchtowers (Alliance / Horde)

    -- Alliance
    [2154]   = { 227 },               -- The Story of Morgan Ladimore: Morgan Ladimore
    [3248]   = { 252 },               -- Translated Letter from The Embalmer: Translation to Ello
    [3898]   = { 578 },               -- Library Scrip: The Stone of the Tides
    [5218]   = { 941 },               -- Cleansed Timberling Heart: Planting the Heart
    [5738]   = { 1079, 1080 },        -- Covert Ops Pack: Covert Ops - Alpha / Beta
    [6812]   = { 1692 },              -- Case of Elunite: Smith Mathiel
    [6842]   = { 1701 },              -- Furen's Instructions: Fire Hardened Mail
    [6926]   = { 1700, 1703, 1704 },  -- Furen's Notes: Grimand Elmore / Mathiel / Klockmort Spannerspan
    [7627]   = { 2159 },              -- Dolanaar Delivery: Dolanaar Delivery
    [11445]  = { 4442 },              -- Flute of the Ancients: Purified!
    [11912]  = { 4512 },              -- Package of Empty Ooze Containers: A Little Slime Goes a Long Way
    [11955]  = { 4513 },              -- Bag of Empty Ooze Containers: A Little Slime Goes a Long Way
    [20009]  = { 8149 },              -- For the Light!: Honoring a Hero
    [20612]  = { 8416 },              -- Inert Scourgestone: Inert Scourgestones
    [21920]  = { 8898 },              -- Creased Letter: Dearest Colara,
    [21921]  = { 8897 },              -- Carefully Penned Note: Dearest Colara,
    [21925]  = { 8899 },              -- Immaculate Letter: Dearest Colara,
    [249905] = { 92109 },             -- Scribbled I.O.U.: My First Alchemy Set
    [267256] = { 94887 },             -- Field Marshal's Log: Saving Marshal Ryan
    [275730] = { 96603 },             -- Arcane Censer: Unstable Magic
    [276101] = { 95988 },             -- Zizplink's Grocery List: Goes Down Smooth
    [278543] = { 92872 },             -- Pouch of Tomb Dust: Dutiful Steps
    [280612] = { 99267 },             -- Night Watchman's Torch: An Unfortunate End

    -- Horde
    [3251]   = { 446 },               -- Bethor's Potion: Thule Ravenclaw
    [7209]   = { 1858 },              -- Tazan's Satchel: The Shattered Hand
    [7629]   = { 2161 },              -- Ukor's Burden: A Peon's Burden
    [8087]   = { 2479 },              -- Sample of Zanzil's Altered Mixture: Hinott's Assistance
    [10695]  = { 3568 },              -- Box of Empty Vials: Seeping Corruption
    [11320]  = { 4148 },              -- Bloodpetal Zapper: Bloodpetal Zapper
    [16282]  = { 6361, 6362 },        -- Bundle of Hides: A Bundle of Hides / Ride to Thunder Bluff
    [20010]  = { 8150 },              -- The Horde's Hellscream: Honoring a Hero
    [21926]  = { 8900 },              -- Slightly Creased Note: Dearest Elenia,
    [22264]  = { 8901 },              -- Carefully Written Letter: Dearest Elenia,
    [22265]  = { 8902 },              -- Lovingly Composed Letter: Dearest Elenia,
    [270312] = { 96078 },             -- Translated Tale of I'lalai: A Tale Spun Around the Fire
    [270313] = { 96078 },             -- Tale of I'lalai in Zandali: A Tale Spun Around the Fire
    [271745] = { 95682 },             -- Bloody Map: Open the Maw
    [281371] = { 98477 },             -- Elemental Attractor: Unstable Magic

    -- Both factions (Alliance & Horde)
    [6929]   = { 1712 },              -- Bath'rah's Parchment: Cyclonian
    [7516]   = { 1948 },              -- Tabetha's Instructions: Items of Power
    [7668]   = { 2201, 2339 },        -- Bloodstained Journal: Find the Gems / Find the Gems and Power Source
    [11482]  = { 4321 },              -- Crystal Pylon User's Manual: Making Sense of It
    [13562]  = { 5385 },              -- Remains of Trey Lightforge: The Remains of Trey Lightforge
    [13761]  = { 5522, 5531 },        -- Frozen Eggs: Leonid Barthalomew / Betina Bigglezink
    [14542]  = { 5762 },              -- Kravel's Crate: Hemet Nesingwary
    [15314]  = { 5941 },              -- Bundle of Relics: Return to Chromie
    [17735]  = { 7061, 7063 },        -- The Feast of Winter Veil: The Feast of Winter Veil (Horde / Alliance)
    [20415]  = { 8303 },              -- The War of the Shifting Sands: Anachronos
    [21042]  = { 8606 },              -- Narain's Special Kit: Decoy!
    [21315]  = { 8746, 8762, 79492, 79495 }, -- Smokywood Satchel: Metzen the Reindeer
    [22344]  = { 8996 },              -- Brazier of Invocation: User's Manual: Return to Bodley
    [22595]  = { 9154 },              -- Call to Arms Announcement: Light's Hope Chapel
    [23250]  = { 9364 },              -- Prismatic Shell: Fragmented Magic
    [211272] = { 78830 },             -- Empty Bait Cage: Terror of the Desert Skies
    [272977] = { 96796 },             -- Spare Part: Woods Workshop
    [273845] = { 96321 },             -- Faintly Glowing Staff: The Dying God
    [274483] = { 79358, 79361 },      -- The Walks of Shaman: Storm, Earth, and Fire (Alliance / Horde)
    [275957] = { 96971 },             -- Tuft of Fox Fur: To Outfox a Demon
    [276145] = { 97010 },             -- Explosive Runeshard: Blind Vengeance
    [287992] = { 95599 },             -- Old Key: The Old Key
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


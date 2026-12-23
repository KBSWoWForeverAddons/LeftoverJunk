local _, ns = ...

-- Curated items known to be safe to discard/vendor (lore books, completed quest leftovers, etc.)
-- Format: [itemID] = "optional short note"
ns.KnownJunk = {
    [272124] = "Lore book from 'Findings for the Explorer's League'", -- Translated Tale of I'lalai
}

-- Curated items that should always be flagged as Keep (even if a database omits a quest link)
-- Format: [itemID] = "optional short note"
ns.KnownKeep = {
}

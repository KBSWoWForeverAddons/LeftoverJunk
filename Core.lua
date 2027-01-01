local ADDON_NAME, ns = ...

local PREFIX = "|cff33ff99[Leftover Junk]|r "
local MARKER_JUNK = "Junk - safe to throw away"
local MARKER_KEEP = "Keep"
local MARKER_UNKNOWN = "Unknown quest item"

-- Item classes (consistent across Classic/Forever/Retail)
local ITEM_CLASS_CONSUMABLE = 0
local ITEM_CLASS_CONTAINER  = 1
local ITEM_CLASS_WEAPON     = 2
local ITEM_CLASS_GEM        = 3
local ITEM_CLASS_ARMOR      = 4
local ITEM_CLASS_REAGENT    = 5
local ITEM_CLASS_PROJECTILE = 6
local ITEM_CLASS_TRADEGOODS = 7
local ITEM_CLASS_RECIPE     = 9
local ITEM_CLASS_QUIVER     = 11
local ITEM_CLASS_QUEST      = 12
local ITEM_CLASS_KEY        = 13
local ITEM_CLASS_MISC       = 15

-- Quest specialFlags bit for repeatable quests
local SPECIAL_FLAG_REPEATABLE = 1

-- SavedVariables defaults
local DEFAULT_DB = {
    overrides = {}, -- [itemID] = "junk" | "keep"
    verbose = true, -- Show quest name/reason on a second line
    showKeep = true, -- Also show "Keep" hint for quest items still needed
}

-- Lazy-initialized QuestieDB handle
local qdb = nil
local qdbChecked = false

--------------------------------------------------------------------------------
-- Cross-version API helpers
--------------------------------------------------------------------------------

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. tostring(msg))
end

local function IsQuestCompleted(questID)
    if not questID or questID <= 0 then return false end
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        return C_QuestLog.IsQuestFlaggedCompleted(questID) == true
    elseif IsQuestFlaggedCompleted then
        return IsQuestFlaggedCompleted(questID) == true
    end
    return false
end

local function IsOnQuest(questID)
    if not questID or questID <= 0 then return false end
    if C_QuestLog and C_QuestLog.IsOnQuest then
        return C_QuestLog.IsOnQuest(questID) == true
    end
    return false
end

local function GetItemInfoCompat(itemID)
    if C_Item and C_Item.GetItemInfo then
        return C_Item.GetItemInfo(itemID)
    elseif GetItemInfo then
        return GetItemInfo(itemID)
    end
end

local function GetItemInfoInstantCompat(itemID)
    if C_Item and C_Item.GetItemInfoInstant then
        return C_Item.GetItemInfoInstant(itemID)
    elseif GetItemInfoInstant then
        return GetItemInfoInstant(itemID)
    end
end

local function GetPlayerRaceMask()
    if not UnitRace then return nil end
    local _, _, raceID = UnitRace("player")
    if raceID and raceID > 0 and raceID <= 31 then
        return bit.lshift(1, raceID - 1)
    end
    return nil
end

--------------------------------------------------------------------------------
-- QuestieDB integration
--------------------------------------------------------------------------------

local function GetQuestieDB()
    if qdbChecked then return qdb end
    qdbChecked = true

    if type(GetLibQuestieDB) == "function" then
        local ok, lib = pcall(GetLibQuestieDB, 7, ADDON_NAME)
        if ok and lib and lib.Item and lib.Quest then
            qdb = lib
            return qdb
        end
        -- Fallback to older supported contract if QuestieDB differs slightly
        ok, lib = pcall(GetLibQuestieDB, 5, ADDON_NAME)
        if ok and lib and lib.Item and lib.Quest then
            qdb = lib
            return qdb
        end
    end

    if _G.ItemDB and _G.QuestDB then
        qdb = { Item = _G.ItemDB, Quest = _G.QuestDB }
        return qdb
    end

    return nil
end

local function IsQuestForPlayerFaction(questDB, questID)
    local reqRaces = questDB.Get(questID, "requiredRaces")
    if not reqRaces or reqRaces == 0 then
        return true
    end
    local playerMask = GetPlayerRaceMask()
    if not playerMask then
        return true
    end
    return bit.band(reqRaces, playerMask) ~= 0
end

local function IsQuestRepeatable(questDB, questID)
    local specialFlags = questDB.Get(questID, "specialFlags")
    if specialFlags and bit.band(specialFlags, SPECIAL_FLAG_REPEATABLE) ~= 0 then
        return true
    end
    return false
end

local function GetQuestName(questDB, questID)
    local name = questDB.Get(questID, "name")
    if type(name) == "string" and name ~= "" then
        return name
    end
    return "Quest #" .. tostring(questID)
end

local function TooltipHasReadableLine(tooltip, data)
    -- Modern TooltipDataProcessor gives us data.lines directly
    if data and data.lines then
        for _, line in ipairs(data.lines) do
            if line and line.leftText and type(line.leftText) == "string" then
                if line.leftText:find("Right Click to Read", 1, true)
                    or line.leftText:find("ITEM_READABLE", 1, true) then
                    return true
                end
            end
        end
    end

    -- Fallback: scan rendered tooltip text lines
    local tooltipName = tooltip and tooltip.GetName and tooltip:GetName()
    local numLines = tooltip and tooltip.NumLines and tooltip:NumLines() or 0
    if tooltipName and numLines > 0 then
        for i = 1, numLines do
            local fs = _G[tooltipName .. "TextLeft" .. i]
            local text = fs and fs.GetText and fs:GetText()
            if text and type(text) == "string" then
                if text:find("Right Click to Read", 1, true) then
                    return true
                end
            end
        end
    end

    return false
end

local function TooltipAlreadyAnnotated(tooltip)
    local tooltipName = tooltip and tooltip.GetName and tooltip:GetName()
    local numLines = tooltip and tooltip.NumLines and tooltip:NumLines() or 0
    if tooltipName and numLines > 0 then
        for i = 1, numLines do
            local fs = _G[tooltipName .. "TextLeft" .. i]
            local text = fs and fs.GetText and fs:GetText()
            if text and type(text) == "string" then
                if text:find(MARKER_JUNK, 1, true)
                    or text:find(MARKER_KEEP, 1, true)
                    or text:find(MARKER_UNKNOWN, 1, true) then
                    return true
                end
            end
        end
    end
    return false
end

--------------------------------------------------------------------------------
-- Item classification
-- Returns: status ("junk" | "keep" | "unknown" | nil), detailString (string | nil)
--------------------------------------------------------------------------------

local function ClassifyItem(itemID, tooltip, data)
    if not itemID or itemID <= 0 then return nil, nil end

    local db = LeftoverJunkDB or DEFAULT_DB

    -- 1. User overrides always win
    local override = db.overrides and db.overrides[itemID]
    if override == "junk" then
        return "junk", "Manually marked as junk"
    elseif override == "keep" then
        return "keep", "Manually marked as keep"
    end

    -- 2. Curated built-in lists
    if ns.KnownJunk and ns.KnownJunk[itemID] then
        local note = ns.KnownJunk[itemID]
        return "junk", (type(note) == "string" and note ~= "") and note or "Confirmed leftover item"
    end
    if ns.KnownKeep and ns.KnownKeep[itemID] then
        local note = ns.KnownKeep[itemID]
        return "keep", (type(note) == "string" and note ~= "") and note or "Confirmed quest item"
    end

    -- 2b. Checklist items (e.g., Memories of Valor: Keep until all listed quests are completed, then Junk)
    local checklist = ns.ChecklistItems and ns.ChecklistItems[itemID]
    if checklist and type(checklist.entries) == "table" and #checklist.entries > 0 then
        local remaining = 0
        for _, entry in ipairs(checklist.entries) do
            if not IsQuestCompleted(entry.questID) then
                remaining = remaining + 1
            end
        end
        if remaining > 0 then
            return "keep", remaining .. " left to complete"
        end
        return "junk", checklist.allDoneText or "All checklist quests completed"
    end

    -- Instant item info (safe, never nil for valid items)
    local _, _, _, itemEquipLoc, _, classID, subClassID = GetItemInfoInstantCompat(itemID)
    local _, _, itemQuality = GetItemInfoCompat(itemID)

    local lib = GetQuestieDB()
    if not lib then
        -- Without QuestieDB we can't safely claim random quest items are junk
        return nil, nil
    end

    local itemDB = lib.Item
    local questDB = lib.Quest
    local existsInDB = itemDB.Exists(itemID)

    if not existsInDB then
        if classID == ITEM_CLASS_QUEST then
            return "unknown", "Not found in QuestieDB"
        end
        return nil, nil
    end

    local startQuest    = itemDB.Get(itemID, "startQuest")
    local relatedQuests = itemDB.Get(itemID, "relatedQuests")
    local questRewards  = itemDB.Get(itemID, "questRewards")
    local teachesSpell  = itemDB.Get(itemID, "teachesSpell")
    local dbClass       = itemDB.Get(itemID, "class")
    local isQuestClass  = (classID == ITEM_CLASS_QUEST) or (dbClass == ITEM_CLASS_QUEST)

    -- 3. Check if item starts a quest
    local startQuestCompleted = false
    if startQuest and startQuest > 0 then
        if not IsQuestCompleted(startQuest) then
            local qName = GetQuestName(questDB, startQuest)
            if IsOnQuest(startQuest) then
                return "keep", "Active quest starter: " .. qName
            elseif IsQuestForPlayerFaction(questDB, startQuest) then
                return "keep", "Starts quest: " .. qName
            end
        else
            startQuestCompleted = true
        end
    end

    -- 4. Check all related quests (objectives, requiredSourceItems, sourceItemId, etc.)
    local generatedQuests = ns.GeneratedQuestLinkedItems and ns.GeneratedQuestLinkedItems[itemID]
    local extraQuests = ns.QuestLinkedItems and ns.QuestLinkedItems[itemID]
    local combinedQuests = {}
    local seenQuest = {}
    if type(relatedQuests) == "table" then
        for _, qID in ipairs(relatedQuests) do
            if qID and qID > 0 and not seenQuest[qID] then
                seenQuest[qID] = true
                combinedQuests[#combinedQuests + 1] = qID
            end
        end
    end
    if type(generatedQuests) == "table" then
        for _, qID in ipairs(generatedQuests) do
            if qID and qID > 0 and not seenQuest[qID] then
                seenQuest[qID] = true
                combinedQuests[#combinedQuests + 1] = qID
            end
        end
    end
    if type(extraQuests) == "table" then
        for _, qID in ipairs(extraQuests) do
            if qID and qID > 0 and not seenQuest[qID] then
                seenQuest[qID] = true
                combinedQuests[#combinedQuests + 1] = qID
            end
        end
    end

    local hasRelated = #combinedQuests > 0
    local checkedAnyFactionQuest = false
    local allRelatedCompleted = true
    local activeQuestName = nil
    local futureQuestName = nil
    local repeatableQuestName = nil

    if hasRelated then
        for _, qID in ipairs(combinedQuests) do
            if qID and qID > 0 and questDB.Exists(qID) then
                local forFaction = IsQuestForPlayerFaction(questDB, qID)
                if forFaction then
                    checkedAnyFactionQuest = true
                    local completed = IsQuestCompleted(qID)
                    local repeatable = IsQuestRepeatable(questDB, qID)
                    if IsOnQuest(qID) then
                        allRelatedCompleted = false
                        activeQuestName = activeQuestName or GetQuestName(questDB, qID)
                    elseif repeatable then
                        allRelatedCompleted = false
                        repeatableQuestName = repeatableQuestName or GetQuestName(questDB, qID)
                    elseif not completed then
                        allRelatedCompleted = false
                        futureQuestName = futureQuestName or GetQuestName(questDB, qID)
                    end
                end
            end
        end
    end

    if activeQuestName then
        return "keep", "Needed for active quest: " .. activeQuestName
    end
    if futureQuestName then
        return "keep", "Needed for quest: " .. futureQuestName
    end
    if repeatableQuestName then
        return "keep", "Repeatable quest: " .. repeatableQuestName
    end

    -- If every related quest is completed (and no active/future startQuest), it's leftover junk!
    if hasRelated and checkedAnyFactionQuest and allRelatedCompleted then
        return "junk", "All related quests completed"
    end

    -- If the quest this item starts is already completed and it has no other quests, it's junk!
    if startQuestCompleted then
        local qName = GetQuestName(questDB, startQuest)
        return "junk", "Quest completed: " .. qName
    end

    -- 5. Quest-rewarded item (or poor-quality readable note) with NO startQuest, NO relatedQuests, and NOT a spell/recipe/gear/consumable/bag/tradegood
    local isEquippable = itemEquipLoc and itemEquipLoc ~= "" and itemEquipLoc ~= "INVTYPE_NON_EQUIP"
    local isSafeIgnoreClass = (classID == ITEM_CLASS_WEAPON)
        or (classID == ITEM_CLASS_ARMOR)
        or (classID == ITEM_CLASS_CONTAINER)
        or (classID == ITEM_CLASS_QUIVER)
        or (classID == ITEM_CLASS_CONSUMABLE)
        or (classID == ITEM_CLASS_TRADEGOODS)
        or (classID == ITEM_CLASS_REAGENT)
        or (classID == ITEM_CLASS_RECIPE)
        or (classID == ITEM_CLASS_GEM)
        or (classID == ITEM_CLASS_PROJECTILE)
        or (classID == ITEM_CLASS_KEY)

    if not teachesSpell and not isSafeIgnoreClass then
        local isReadable = TooltipHasReadableLine(tooltip, data)
        local isPoor = (itemQuality == 0)

        -- Any gray (poor quality) readable lore/note item with no quest links is safe to discard
        if isPoor and isReadable and not isEquippable then
            return "junk", "Readable lore note (no quest use)"
        end

        local hasRewards = type(questRewards) == "table" and #questRewards > 0
        if hasRewards and (isQuestClass or not isEquippable) then
            local isMiscJunk = (classID == ITEM_CLASS_MISC and subClassID == 0)
            if isQuestClass or isReadable or isPoor or isMiscJunk then
                local qName = GetQuestName(questDB, questRewards[1])
                if isReadable then
                    return "junk", "Readable lore item (from " .. qName .. ")"
                else
                    return "junk", "Quest reward with no future quest use"
                end
            end
        end
    end

    return nil, nil
end

--------------------------------------------------------------------------------
-- Tooltip annotation
--------------------------------------------------------------------------------

local function AddChecklistLines(tooltip, checklist)
    if not checklist or type(checklist.entries) ~= "table" then return end

    local pending = {}
    local completed = {}
    for _, entry in ipairs(checklist.entries) do
        if IsQuestCompleted(entry.questID) then
            completed[#completed + 1] = entry
        else
            pending[#pending + 1] = entry
        end
    end

    if #pending > 0 then
        tooltip:AddLine("|cffffd100" .. (checklist.pendingHeader or "Still to find:") .. "|r")
        for _, entry in ipairs(pending) do
            local label = "  - " .. entry.name
            if entry.questName then
                label = label .. " (" .. entry.questName .. ")"
            end
            if IsOnQuest(entry.questID) then
                tooltip:AddLine("|cffffff77" .. label .. " [In Progress]|r")
            else
                tooltip:AddLine("|cffff8888" .. label .. "|r")
            end
        end
    end

    if #completed > 0 then
        tooltip:AddLine("|cff44ff88" .. (checklist.doneHeader or "Completed:") .. "|r")
        for _, entry in ipairs(completed) do
            local label = "  [Done] " .. entry.name
            if entry.questName then
                label = label .. " (" .. entry.questName .. ")"
            end
            tooltip:AddLine("|cff88cc88" .. label .. "|r")
        end
    end
end

local function AddAnnotation(tooltip, itemID, data)
    if not tooltip or not itemID then return end
    if TooltipAlreadyAnnotated(tooltip) then return end

    local status, detail = ClassifyItem(itemID, tooltip, data)
    if not status then return end

    local db = LeftoverJunkDB or DEFAULT_DB
    if status == "keep" and not db.showKeep then
        return
    end

    if status == "junk" then
        tooltip:AddLine("|cffff5555" .. MARKER_JUNK .. "|r")
        if db.verbose and detail then
            tooltip:AddLine("|cffcccccc  " .. detail .. "|r", 0.8, 0.8, 0.8, true)
        end
    elseif status == "keep" then
        tooltip:AddLine("|cff44ff88" .. MARKER_KEEP .. "|r")
        if db.verbose and detail then
            tooltip:AddLine("|cffcccccc  " .. detail .. "|r", 0.8, 0.8, 0.8, true)
        end
    elseif status == "unknown" then
        tooltip:AddLine("|cffffd100" .. MARKER_UNKNOWN .. "|r")
        if db.verbose and detail then
            tooltip:AddLine("|cffcccccc  " .. detail .. "|r", 0.8, 0.8, 0.8, true)
        end
    end

    local checklist = ns.ChecklistItems and ns.ChecklistItems[itemID]
    if checklist then
        AddChecklistLines(tooltip, checklist)
    end

    tooltip:Show()
end

local function ExtractItemIDFromTooltip(tooltip)
    if not tooltip or not tooltip.GetItem then return nil end
    local _, link = tooltip:GetItem()
    if not link then return nil end
    return tonumber(link:match("item:(%d+)"))
end

local function InstallTooltipHooks()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
        and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
            if not data then return end
            -- Only annotate real item tooltips (skip shopping/etc. if missing id)
            local itemID = data.id
            if not itemID then
                itemID = ExtractItemIDFromTooltip(tooltip)
            end
            if itemID then
                AddAnnotation(tooltip, itemID, data)
            end
        end)
    else
        local function OnClassicTooltipSetItem(tooltip)
            local itemID = ExtractItemIDFromTooltip(tooltip)
            if itemID then
                AddAnnotation(tooltip, itemID, nil)
            end
        end

        local tooltips = { GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }
        for _, tt in ipairs(tooltips) do
            if tt and tt.HasScript and tt:HasScript("OnTooltipSetItem") then
                tt:HookScript("OnTooltipSetItem", OnClassicTooltipSetItem)
            end
        end
    end
end

local TRASH_ICON = "Interface\\AddOns\\" .. ADDON_NAME .. "\\trash.tga"

local function RefreshBaganator()
    if Baganator and Baganator.API and Baganator.API.RequestItemButtonsRefresh then
        Baganator.API.RequestItemButtonsRefresh({
            Baganator.Constants and Baganator.Constants.RefreshReason and Baganator.Constants.RefreshReason.ItemWidgets or "ItemWidgets",
        })
    end
end

local function RegisterBaganatorWidget()
    if not (Baganator and Baganator.API and Baganator.API.RegisterCornerWidget) then
        return false
    end

    Baganator.API.RegisterCornerWidget(
        "Leftover Junk",
        "leftover_junk",
        function(texture, details)
            if not details or not details.itemID then
                return false
            end
            local tooltipData = details.tooltipInfo
            -- Only fetch tooltip data if needed (lazy check for readable quest rewards happens inside ClassifyItem)
            local status = ClassifyItem(details.itemID, nil, tooltipData)
            if not status and not tooltipData and details.tooltipGetter then
                -- Only inspect tooltip text for items that are actually non-gear quest rewards in QuestieDB
                local lib = GetQuestieDB()
                if lib and lib.Item.Exists(details.itemID) then
                    local questRewards = lib.Item.Get(details.itemID, "questRewards")
                    if type(questRewards) == "table" and #questRewards > 0 then
                        local data = details.tooltipGetter()
                        if data then
                            details.tooltipInfo = data
                            status = ClassifyItem(details.itemID, nil, data)
                        end
                    end
                end
            end
            return status == "junk"
        end,
        function(itemButton)
            local texture = itemButton:CreateTexture(nil, "OVERLAY")
            texture:SetSize(16, 16)
            texture:SetTexture(TRASH_ICON)
            return texture
        end,
        { corner = "top_left", priority = 1 },
        false
    )

    return true
end

--------------------------------------------------------------------------------
-- Slash commands (/lj or /leftoverjunk)
--------------------------------------------------------------------------------

local function ParseItemID(arg)
    if not arg or arg == "" then return nil end
    local fromLink = arg:match("item:(%d+)")
    if fromLink then return tonumber(fromLink) end
    local direct = tonumber(arg:match("^(%d+)$"))
    if direct then return direct end
    return nil
end

local function GetHoveredOrParsedItemID(arg)
    local id = ParseItemID(arg)
    if id then return id end
    -- If no arg was passed, try the item currently under the mouse cursor tooltip
    if (not arg or arg == "") and GameTooltip and GameTooltip:IsShown() then
        return ExtractItemIDFromTooltip(GameTooltip)
    end
    return nil
end

local function FormatItemLabel(itemID)
    local name, link = GetItemInfoCompat(itemID)
    if link then
        return link .. " (" .. itemID .. ")"
    elseif name then
        return name .. " (" .. itemID .. ")"
    end
    return "Item #" .. tostring(itemID)
end

local function HandleSlashCommand(msg)
    msg = (msg or ""):match("^%s*(.-)%s*$")
    local cmd, rest = msg:match("^(%S+)%s*(.*)$")
    cmd = cmd and cmd:lower() or "help"

    local db = LeftoverJunkDB

    if cmd == "junk" then
        local itemID = GetHoveredOrParsedItemID(rest)
        if not itemID then
            Print("Usage: /lj junk <itemID or link>  (or hover an item and type /lj junk)")
            return
        end
        db.overrides[itemID] = "junk"
        Print("Marked as |cffff5555junk|r: " .. FormatItemLabel(itemID))
        RefreshBaganator()

    elseif cmd == "keep" then
        local itemID = GetHoveredOrParsedItemID(rest)
        if not itemID then
            Print("Usage: /lj keep <itemID or link>  (or hover an item and type /lj keep)")
            return
        end
        db.overrides[itemID] = "keep"
        Print("Marked as |cff44ff88keep|r: " .. FormatItemLabel(itemID))
        RefreshBaganator()

    elseif cmd == "clear" or cmd == "reset" then
        local itemID = GetHoveredOrParsedItemID(rest)
        if not itemID then
            Print("Usage: /lj clear <itemID or link>  (or hover an item and type /lj clear)")
            return
        end
        db.overrides[itemID] = nil
        Print("Cleared manual override for " .. FormatItemLabel(itemID))
        RefreshBaganator()

    elseif cmd == "list" then
        local count = 0
        for id, state in pairs(db.overrides) do
            count = count + 1
            local color = (state == "junk") and "|cffff5555" or "|cff44ff88"
            Print("  " .. FormatItemLabel(id) .. " -> " .. color .. state .. "|r")
        end
        if count == 0 then
            Print("No manual overrides saved.")
        end

    elseif cmd == "verbose" then
        db.verbose = not db.verbose
        Print("Detailed reason line: " .. (db.verbose and "|cff44ff88ON|r" or "|cffff5555OFF|r"))

    elseif cmd == "showkeep" then
        db.showKeep = not db.showKeep
        Print("Show 'Keep' lines on tooltips: " .. (db.showKeep and "|cff44ff88ON|r" or "|cffff5555OFF|r"))

    elseif cmd == "check" then
        local itemID = GetHoveredOrParsedItemID(rest)
        if not itemID then
            Print("Usage: /lj check <itemID or link>  (or hover an item and type /lj check)")
            return
        end
        local status, detail = ClassifyItem(itemID, nil, nil)
        if status then
            Print(FormatItemLabel(itemID) .. " -> |cffffd100" .. status .. "|r" .. (detail and (" (" .. detail .. ")") or ""))
        else
            Print(FormatItemLabel(itemID) .. " -> no quest/junk classification")
        end

    elseif cmd == "status" then
        local lib = GetQuestieDB()
        local hasBaganator = (Baganator and Baganator.API and Baganator.API.RegisterCornerWidget) ~= nil
        Print("QuestieDB: " .. (lib and "|cff44ff88Connected|r" or "|cffff5555Not loaded|r")
            .. " | Baganator Trash Icon: " .. (hasBaganator and "|cff44ff88Active|r" or "|cffff5555Not loaded|r"))
        Print("Verbose: " .. (db.verbose and "ON" or "OFF") .. " | Show Keep: " .. (db.showKeep and "ON" or "OFF"))

    else
        Print("Commands:")
        Print("  |cffffd100/lj junk [id|link]|r - Mark item (or hovered) as safe to throw away")
        Print("  |cffffd100/lj keep [id|link]|r - Mark item (or hovered) as keep")
        Print("  |cffffd100/lj clear [id|link]|r - Remove manual override")
        Print("  |cffffd100/lj check [id|link]|r - Check how an item is classified")
        Print("  |cffffd100/lj list|r - List manual overrides")
        Print("  |cffffd100/lj verbose|r - Toggle reason line on tooltips")
        Print("  |cffffd100/lj showkeep|r - Toggle 'Keep' lines on tooltips")
        Print("  |cffffd100/lj status|r - Show QuestieDB connection status")
    end
end

--------------------------------------------------------------------------------
-- Initialization
--------------------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("QUEST_TURNED_IN")
eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        LeftoverJunkDB = LeftoverJunkDB or {}
        for k, v in pairs(DEFAULT_DB) do
            if LeftoverJunkDB[k] == nil then
                if type(v) == "table" then
                    LeftoverJunkDB[k] = {}
                else
                    LeftoverJunkDB[k] = v
                end
            end
        end
    elseif event == "PLAYER_LOGIN" then
        InstallTooltipHooks()
        RegisterBaganatorWidget()
        SLASH_LEFTOVERJUNK1 = "/lj"
        SLASH_LEFTOVERJUNK2 = "/leftoverjunk"
        SlashCmdList["LEFTOVERJUNK"] = HandleSlashCommand
    elseif event == "QUEST_TURNED_IN" then
        -- Give the client a moment to flag the quest complete, then refresh bag icons
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, RefreshBaganator)
        else
            RefreshBaganator()
        end
    end
end)

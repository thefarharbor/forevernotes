local ADDON_NAME, ns = ...
local L = ns.L
local DetectDefaultLanguage = ns.DetectDefaultLanguage
local ResolveLanguageCode = ns.ResolveLanguageCode
local ResolveThemeIndex = ns.ResolveThemeIndex

-- Shared cross-module runtime state
ns.state = {
    editingRowIdx = nil,
    targetSectionIdx = nil,
    draggingIdx = nil,
}

-- Resolve current player's race/gender face icon (supports SetPortraitTexture + classic RaceIcon atlas fallback)
local RACE_ICON_COORDS = {
    HUMAN_MALE       = { 0.00, 0.25, 0.00, 0.25 },
    DWARF_MALE       = { 0.25, 0.50, 0.00, 0.25 },
    GNOME_MALE       = { 0.50, 0.75, 0.00, 0.25 },
    NIGHTELF_MALE    = { 0.75, 1.00, 0.00, 0.25 },
    TAUREN_MALE      = { 0.00, 0.25, 0.25, 0.50 },
    SCOURGE_MALE     = { 0.25, 0.50, 0.25, 0.50 },
    TROLL_MALE       = { 0.50, 0.75, 0.25, 0.50 },
    ORC_MALE         = { 0.75, 1.00, 0.25, 0.50 },
    HUMAN_FEMALE     = { 0.00, 0.25, 0.50, 0.75 },
    DWARF_FEMALE     = { 0.25, 0.50, 0.50, 0.75 },
    GNOME_FEMALE     = { 0.50, 0.75, 0.50, 0.75 },
    NIGHTELF_FEMALE  = { 0.75, 1.00, 0.50, 0.75 },
    TAUREN_FEMALE    = { 0.00, 0.25, 0.75, 1.00 },
    SCOURGE_FEMALE   = { 0.25, 0.50, 0.75, 1.00 },
    TROLL_FEMALE     = { 0.50, 0.75, 0.75, 1.00 },
    ORC_FEMALE       = { 0.75, 1.00, 0.75, 1.00 },
}

local function ApplyPlayerRaceFaceIcon(tex)
    if not tex then return end
    local _, raceFile = UnitRace and UnitRace("player")
    local sex = UnitSex and UnitSex("player") -- 2 = Male, 3 = Female
    local genderKey = (sex == 3) and "FEMALE" or "MALE"
    local raceKey = raceFile and (string.upper(raceFile) .. "_" .. genderKey) or nil
    local coords = raceKey and RACE_ICON_COORDS[raceKey]

    if coords then
        tex:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Races")
        if tex:GetTexture() then
            tex:SetTexCoord(coords[1] + 0.015, coords[2] - 0.015, coords[3] + 0.015, coords[4] - 0.015)
            return
        end
    end

    if SetPortraitTexture then
        tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        SetPortraitTexture(tex, "player")
        if tex:GetTexture() then
            return
        end
    end

    tex:SetTexture("Interface\\Icons\\INV_Misc_Head_Human_01")
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end

local function GetCharacterTabLabel()
    local baseName = UnitName and UnitName("player")
    if not baseName or baseName == "" or baseName == "Unknown" or baseName == "Inconnu" then
        return L("TAB_CHAR_FALLBACK")
    end

    -- 1. Check WoW Forever / server surname APIs (UnitPVPName / GetTitleName)
    if UnitPVPName then
        local pvpName = UnitPVPName("player")
        if pvpName and pvpName ~= "" and pvpName ~= baseName and string.find(pvpName, baseName, 1, true) then
            return pvpName
        end
    end

    -- 2. Check Total RP 3 / MyRolePlay / XRP character surname if installed on WoW Forever
    if TRP3_API and TRP3_API.profile and TRP3_API.profile.getData then
        local ok, info = pcall(TRP3_API.profile.getData, "player/characteristics")
        if ok and type(info) == "table" then
            local fn = info.FN or baseName
            local ln = info.LN
            if ln and ln ~= "" then
                return fn .. " " .. ln
            end
        end
    end
    if mrp and mrp.Saved and mrp.Saved.Profiles then
        local cur = mrp.Saved.SelectedProfile or "Default"
        local prof = mrp.Saved.Profiles[cur]
        if prof and prof.NA and prof.NA ~= "" then
            return prof.NA
        end
    end

    return baseName
end

local function NormalizeNotesStore(store, defaultTitle)
    store.notes = store.notes or {
        {
            title = defaultTitle or "General",
            kind = "note",
            body = L("DEFAULT_BODY"),
            items = {}
        }
    }

    for _, note in ipairs(store.notes) do
        note.body = note.body or ""
        note.items = note.items or {}

        if note.blocks and #note.blocks > 0 and #note.items == 0 then
            for _, b in ipairs(note.blocks) do
                table.insert(note.items, {
                    kind = b.kind or "check",
                    text = b.text or "",
                    checked = b.checked and true or false
                })
            end
            note.blocks = nil
        end

        if not note.kind then
            note.kind = (#note.items > 0) and "checklist" or "note"
        end

        for _, item in ipairs(note.items) do
            item.kind = item.kind or "check"
        end
    end

    store.selected = store.selected or 1
    if not store.notes[store.selected] then
        store.selected = 1
    end
end

local helpStore = {
    selected = 1,
    notes = {}
}

local function RebuildHelpStoreNotes()
    local prevSel = helpStore.selected or 1
    helpStore.notes = {
        { title = L("HELP_NOTE_1_TITLE"), kind = "note", body = L("HELP_NOTE_1_BODY"), items = {}, readOnly = true },
        { title = L("HELP_NOTE_2_TITLE"), kind = "note", body = L("HELP_NOTE_2_BODY"), items = {}, readOnly = true },
        { title = L("HELP_NOTE_3_TITLE"), kind = "note", body = L("HELP_NOTE_3_BODY"), items = {}, readOnly = true },
        { title = L("HELP_NOTE_4_TITLE"), kind = "note", body = L("HELP_NOTE_4_BODY"), items = {}, readOnly = true },
    }
    if prevSel < 1 or prevSel > #helpStore.notes then
        helpStore.selected = 1
    else
        helpStore.selected = prevSel
    end
end

local function GetActiveScope()
    local scope = (ForeverNotesCharDB and ForeverNotesCharDB.activeScope) or (ForeverNotesDB and ForeverNotesDB.activeScope) or "shared"
    if scope == "char" then
        return "char"
    elseif scope == "help" then
        return "help"
    end
    return "shared"
end

local function GetActiveStore()
    local scope = GetActiveScope()
    if scope == "help" then
        RebuildHelpStoreNotes()
        return helpStore
    elseif scope == "char" and ForeverNotesCharDB then
        return ForeverNotesCharDB
    end
    return ForeverNotesDB
end

-- Initialize and migrate SavedVariables safely (Shared + Character-Specific)
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_ENTERING_WORLD")
loader:SetScript("OnEvent", function(_, event, loadedAddon)
    if event == "PLAYER_ENTERING_WORLD" then
        if ns.charScopeBtn and ns.charScopeBtn.icon then
            ApplyPlayerRaceFaceIcon(ns.charScopeBtn.icon)
        end
        local baseName = UnitName and UnitName("player")
        local fullLabel = GetCharacterTabLabel()
        if ForeverNotesCharDB and ForeverNotesCharDB.notes and ForeverNotesCharDB.notes[1] then
            local firstNote = ForeverNotesCharDB.notes[1]
            if firstNote.title == baseName and fullLabel ~= baseName then
                firstNote.title = fullLabel
            end
        end
        if ns.SyncMinimapButtonVisibility then
            ns.SyncMinimapButtonVisibility()
            if C_Timer and C_Timer.After then
                C_Timer.After(0.5, ns.SyncMinimapButtonVisibility)
            end
        end
        if ns.RefreshUI and ns.frame and ns.frame:IsShown() then
            ns.RefreshUI()
        end
        return
    end
    if loadedAddon ~= ADDON_NAME then return end

    ForeverNotesDB = ForeverNotesDB or {}
    ForeverNotesCharDB = ForeverNotesCharDB or {}

    local savedLang = ResolveLanguageCode(ForeverNotesDB.language)
    if not savedLang then
        savedLang = DetectDefaultLanguage()
    end
    ForeverNotesDB.language = savedLang
    ns.SetActiveLanguage(savedLang)

    NormalizeNotesStore(ForeverNotesDB, "General")
    NormalizeNotesStore(ForeverNotesCharDB, GetCharacterTabLabel())

    if ForeverNotesCharDB.activeScope ~= "shared" and ForeverNotesCharDB.activeScope ~= "char" and ForeverNotesCharDB.activeScope ~= "help" then
        ForeverNotesCharDB.activeScope = "shared"
    end

    ForeverNotesDB.theme = ResolveThemeIndex(ForeverNotesDB.theme)
    if ns.ApplyLanguage then
        ns.ApplyLanguage(ForeverNotesDB.language, true)
    end
    if ns.ApplyTheme then
        ns.ApplyTheme(ForeverNotesDB.theme)
    end
    if ns.SyncMinimapButtonVisibility then
        ns.SyncMinimapButtonVisibility()
    end

    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage(L("LOADED_MSG"))
    end
end)


ns.ApplyPlayerRaceFaceIcon = ApplyPlayerRaceFaceIcon
ns.GetCharacterTabLabel = GetCharacterTabLabel
ns.NormalizeNotesStore = NormalizeNotesStore
ns.helpStore = helpStore
ns.RebuildHelpStoreNotes = RebuildHelpStoreNotes
ns.GetActiveScope = GetActiveScope
ns.GetActiveStore = GetActiveStore

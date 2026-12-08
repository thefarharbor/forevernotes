local ADDON_NAME, ns = ...
local L = ns.L
local LANGUAGE_ORDER = ns.LANGUAGE_ORDER
local ResolveLanguageCode = ns.ResolveLanguageCode
local THEMES = ns.THEMES
local THEME_ORDER = ns.THEME_ORDER
local ResolveThemeIndex = ns.ResolveThemeIndex
local GetThemeDisplayName = ns.GetThemeDisplayName

local GetActiveScope = ns.GetActiveScope
local frame = ns.frame
local SwitchNoteScope = ns.SwitchNoteScope
local LANG_META = ns.LANG_META
local ApplyTheme = ns.ApplyTheme
local ApplyLanguage = ns.ApplyLanguage

-- ADDON COMPARTMENT & MINIMAP BUTTON (Embedded LibDataBroker-1.1 + LibDBIcon-1.0)
-- =========================================================================
function ForeverNotes_OnAddonCompartmentClick(_, buttonName)
    if buttonName == "RightButton" then
        local nextScope = (GetActiveScope() == "char") and "shared" or "char"
        SwitchNoteScope(nextScope)
        frame:Show()
        return
    end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end

local ldb = LibStub("LibDataBroker-1.1")
local dbIcon = LibStub("LibDBIcon-1.0")

local foreverNotesLDB = ldb:NewDataObject("ForeverNotes", {
    type = "launcher",
    text = "Forever Notes",
    icon = "Interface\\Icons\\INV_Misc_Note_01",
    OnClick = function(_, button)
        if button == "RightButton" then
            local nextScope = (GetActiveScope() == "char") and "shared" or "char"
            SwitchNoteScope(nextScope)
            frame:Show()
        else
            if frame:IsShown() then
                frame:Hide()
            else
                frame:Show()
            end
        end
    end,
    OnTooltipShow = function(tt)
        if not tt or not tt.AddLine then return end
        tt:AddLine(L("MINIMAP_TT_TITLE"), 1, 0.82, 0)
        tt:AddLine(L("MINIMAP_TT_LEFT"), 1, 1, 1)
        tt:AddLine(L("MINIMAP_TT_RIGHT"), 1, 1, 1)
        tt:AddLine(L("MINIMAP_TT_DRAG"), 0.75, 0.75, 0.75)
    end,
})

local function SyncMinimapButtonVisibility()
    ForeverNotesDB = ForeverNotesDB or {}
    ForeverNotesDB.minimap = ForeverNotesDB.minimap or {
        hide = ForeverNotesDB.hideMinimap and true or false,
        minimapPos = (type(ForeverNotesDB.minimapAngle) == "number") and ForeverNotesDB.minimapAngle or 225,
    }
    -- Keep ForeverNotesDB.hideMinimap and ForeverNotesDB.minimap.hide synchronized
    ForeverNotesDB.minimap.hide = ForeverNotesDB.hideMinimap and true or false

    if not dbIcon:IsRegistered("ForeverNotes") then
        dbIcon:Register("ForeverNotes", foreverNotesLDB, ForeverNotesDB.minimap)
    else
        dbIcon:Refresh("ForeverNotes", ForeverNotesDB.minimap)
    end

    if ForeverNotesDB.minimap.hide then
        dbIcon:Hide("ForeverNotes")
    else
        dbIcon:Show("ForeverNotes")
    end
end

-- =========================================================================
-- SLASH COMMANDS (/notes & /fn)
-- =========================================================================
SLASH_FOREVERNOTES1 = "/notes"
SLASH_FOREVERNOTES2 = "/fn"
SlashCmdList["FOREVERNOTES"] = function(msg)
    local cmd, arg = string.match(msg or "", "^%s*(%S+)%s*(.-)%s*$")
    cmd = cmd and string.lower(cmd) or ""

    if cmd == "help" or cmd == "aide" or cmd == "?" or cmd == "commands" or cmd == "info" then
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_HEADER"))
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_ABOUT"))
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_MODES"))
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_CMD_TOGGLE"))
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_CMD_HELP"))
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_CMD_SCOPE"))
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_CMD_MINIMAP"))
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_CMD_THEME"))
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_HELP_CMD_LANG"))
        return
    end

    if cmd == "shared" or cmd == "general" or cmd == "account" then
        SwitchNoteScope("shared")
        frame:Show()
        return
    end

    if cmd == "char" or cmd == "character" or cmd == "perso" then
        SwitchNoteScope("char")
        frame:Show()
        return
    end

    if cmd == "minimap" or cmd == "mm" then
        ForeverNotesDB.hideMinimap = not ForeverNotesDB.hideMinimap
        SyncMinimapButtonVisibility()
        if ForeverNotesDB.hideMinimap then
            DEFAULT_CHAT_FRAME:AddMessage(L("MINIMAP_HIDDEN"))
        else
            DEFAULT_CHAT_FRAME:AddMessage(L("MINIMAP_SHOWN"))
        end
        return
    end

    if cmd == "theme" or cmd == "style" or cmd == "skin" then
        if arg == "" then
            DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_THEMES_HEADER"))
            for _, idx in ipairs(THEME_ORDER) do
                local t = THEMES[idx]
                local activeMark = (ForeverNotesDB.theme == idx) and L("SLASH_ACTIVE_MARK") or ""
                DEFAULT_CHAT_FRAME:AddMessage("  |cffffd100" .. idx .. "|r : " .. GetThemeDisplayName(idx) .. " (" .. t.key .. ")" .. activeMark)
            end
            DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_THEME_USAGE"))
            return
        end

        local chosen = ResolveThemeIndex(arg)
        ForeverNotesDB.theme = chosen
        ApplyTheme(chosen)
        frame:Show()
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_THEME_APPLIED") .. GetThemeDisplayName(chosen) .. "|r")
        return
    end

    if cmd == "lang" or cmd == "language" or cmd == "langue" then
        local resolved = ResolveLanguageCode(arg)
        if not resolved then
            DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_LANG_HEADER"))
            for _, code in ipairs(LANGUAGE_ORDER) do
                local meta = LANG_META[code]
                local activeMark = (ns.GetActiveLanguage() == code) and L("SLASH_ACTIVE_MARK") or ""
                DEFAULT_CHAT_FRAME:AddMessage("  |cffffd100" .. code .. "|r : " .. L(meta.nameKey) .. activeMark)
            end
            DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_LANG_USAGE"))
            return
        end

        ApplyLanguage(resolved)
        frame:Show()
        return
    end

    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end

ns.SyncMinimapButtonVisibility = SyncMinimapButtonVisibility

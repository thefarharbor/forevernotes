local ADDON_NAME, ns = ...
local LOCALES = ns.LOCALES

-- THEME DEFINITIONS (Classic 0 + Themes 1 to 5)
-- =========================================================================
local THEMES = {
    [0] = {
        key = "classic",
        name = "Classique Blizzard",
        desc = "Interface standard de WoW (par défaut)",
        useBlizzardChrome = true,
        bgColor = { 0.08, 0.08, 0.10, 0.90 },
        sidebarBgColor = { 0.05, 0.05, 0.07, 0.85 },
        borderColor = { 0.45, 0.45, 0.50, 1.0 },
        headerBgColor = { 0.14, 0.14, 0.17, 0.95 },
        titleColor = { 1.0, 0.82, 0.0 },
        accentColor = { 1.0, 0.82, 0.0 },
        textColor = { 1.0, 1.0, 1.0 },
        textHex = "ffffffff",
        checkedHex = "ff777777",
        headerHex = "ffffd100",
        noteBodyColor = { 1.0, 1.0, 1.0 },
        noteFont = ChatFontNormal,
        rowFont = GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 1.0, 1.0, 1.0, 0.08 },
        rowTargetColor = { 1.0, 0.82, 0.0, 0.14 },
        rowDragColor = { 1.0, 0.82, 0.0, 0.20 },
        inputBgColor = { 0.05, 0.05, 0.07, 0.90 },
        inputBorderColor = { 0.35, 0.35, 0.40, 1.0 },
        btnBgColor = { 0.18, 0.18, 0.22, 0.95 },
        btnHoverColor = { 0.28, 0.28, 0.34, 1.0 },
        btnActiveColor = { 0.35, 0.28, 0.10, 1.0 },
        btnBorderColor = { 0.45, 0.45, 0.50, 1.0 },
        btnTextColor = { 1.0, 0.82, 0.0 },
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14,
        bgTexture = nil,
        bgTexCoord = nil,
        bgVertex = { 1, 1, 1, 1 },
    },
    [1] = {
        key = "parchment",
        name = "1. Parchemin & Grimoire",
        desc = "Parchemin ancien de quête avec encre sombre et bordure dorée",
        useBlizzardChrome = false,
        bgColor = { 0.88, 0.80, 0.63, 0.97 },
        sidebarBgColor = { 0.80, 0.71, 0.53, 0.92 },
        borderColor = { 0.58, 0.43, 0.18, 1.0 },
        headerBgColor = { 0.72, 0.61, 0.42, 0.95 },
        titleColor = { 0.22, 0.12, 0.04 },
        accentColor = { 0.52, 0.22, 0.05 },
        textColor = { 0.16, 0.10, 0.04 },
        textHex = "ff28180a",
        checkedHex = "ff7a6852",
        headerHex = "ff7a2e08",
        noteBodyColor = { 0.15, 0.09, 0.03 },
        noteFont = QuestFont or SystemFont_Med1 or ChatFontNormal,
        rowFont = QuestFont or GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 0,
        rowHoverColor = { 0.42, 0.28, 0.10, 0.14 },
        rowTargetColor = { 0.65, 0.32, 0.06, 0.22 },
        rowDragColor = { 0.65, 0.32, 0.06, 0.30 },
        inputBgColor = { 0.94, 0.88, 0.74, 0.95 },
        inputBorderColor = { 0.55, 0.40, 0.18, 1.0 },
        btnBgColor = { 0.74, 0.62, 0.42, 0.95 },
        btnHoverColor = { 0.82, 0.71, 0.50, 1.0 },
        btnActiveColor = { 0.58, 0.45, 0.25, 1.0 },
        btnBorderColor = { 0.48, 0.34, 0.14, 1.0 },
        btnTextColor = { 0.18, 0.10, 0.03 },
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
        edgeSize = 16,
        bgTexture = "Interface\\QuestFrame\\QuestBG",
        bgTexCoord = { 0.02, 0.58, 0.02, 0.65 },
        bgVertex = { 0.98, 0.94, 0.86, 0.96 },
    },
    [2] = {
        key = "elvui",
        name = "2. ElvUI / Minimaliste Sombre",
        desc = "Noir mat épuré avec bordures fines 1px modernes",
        useBlizzardChrome = false,
        bgColor = { 0.06, 0.06, 0.07, 0.94 },
        sidebarBgColor = { 0.04, 0.04, 0.05, 0.96 },
        borderColor = { 0.0, 0.0, 0.0, 1.0 },
        headerBgColor = { 0.09, 0.09, 0.11, 0.98 },
        titleColor = { 0.92, 0.92, 0.95 },
        accentColor = { 0.22, 0.72, 0.98 },
        textColor = { 0.92, 0.92, 0.94 },
        textHex = "ffebebef",
        checkedHex = "ff5c5c66",
        headerHex = "ff38b6fa",
        noteBodyColor = { 0.92, 0.92, 0.94 },
        noteFont = GameFontHighlightSmall or ChatFontNormal,
        rowFont = GameFontHighlightSmall or GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 1.0, 1.0, 1.0, 0.07 },
        rowTargetColor = { 0.22, 0.72, 0.98, 0.18 },
        rowDragColor = { 0.22, 0.72, 0.98, 0.26 },
        inputBgColor = { 0.03, 0.03, 0.04, 0.98 },
        inputBorderColor = { 0.20, 0.20, 0.24, 1.0 },
        btnBgColor = { 0.11, 0.11, 0.13, 0.98 },
        btnHoverColor = { 0.18, 0.18, 0.22, 1.0 },
        btnActiveColor = { 0.14, 0.36, 0.52, 1.0 },
        btnBorderColor = { 0.22, 0.22, 0.26, 1.0 },
        btnTextColor = { 0.92, 0.92, 0.95 },
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        bgTexture = nil,
        bgTexCoord = nil,
        bgVertex = { 1, 1, 1, 1 },
    },
    [3] = {
        key = "blackrock",
        name = "3. Sombrefer / Forge Rochenoire",
        desc = "Métal sombre industriel avec reflets braise et ambre",
        useBlizzardChrome = false,
        bgColor = { 0.11, 0.09, 0.08, 0.96 },
        sidebarBgColor = { 0.08, 0.06, 0.06, 0.96 },
        borderColor = { 0.62, 0.30, 0.10, 1.0 },
        headerBgColor = { 0.17, 0.11, 0.08, 0.98 },
        titleColor = { 1.0, 0.56, 0.14 },
        accentColor = { 1.0, 0.48, 0.10 },
        textColor = { 0.95, 0.90, 0.85 },
        textHex = "fff2e6d9",
        checkedHex = "ff706258",
        headerHex = "ffff7b1a",
        noteBodyColor = { 0.95, 0.90, 0.85 },
        noteFont = ChatFontNormal,
        rowFont = GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 1.0, 0.48, 0.10, 0.11 },
        rowTargetColor = { 1.0, 0.45, 0.08, 0.22 },
        rowDragColor = { 1.0, 0.45, 0.08, 0.30 },
        inputBgColor = { 0.06, 0.05, 0.05, 0.96 },
        inputBorderColor = { 0.52, 0.26, 0.10, 1.0 },
        btnBgColor = { 0.20, 0.13, 0.09, 0.98 },
        btnHoverColor = { 0.30, 0.18, 0.11, 1.0 },
        btnActiveColor = { 0.48, 0.22, 0.07, 1.0 },
        btnBorderColor = { 0.68, 0.34, 0.12, 1.0 },
        btnTextColor = { 1.0, 0.68, 0.28 },
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14,
        bgTexture = nil,
        bgTexCoord = nil,
        bgVertex = { 1, 1, 1, 1 },
    },
    [4] = {
        key = "arcane",
        name = "4. Arcane / Cristal de Dalaran",
        desc = "Bleu nuit et violet mystique avec lueur argentée et cyan",
        useBlizzardChrome = false,
        bgColor = { 0.07, 0.08, 0.19, 0.95 },
        sidebarBgColor = { 0.05, 0.05, 0.14, 0.96 },
        borderColor = { 0.45, 0.62, 0.95, 1.0 },
        headerBgColor = { 0.11, 0.13, 0.28, 0.98 },
        titleColor = { 0.62, 0.88, 1.0 },
        accentColor = { 0.52, 0.82, 1.0 },
        textColor = { 0.90, 0.94, 1.0 },
        textHex = "ffe6f0ff",
        checkedHex = "ff626d8a",
        headerHex = "ff85d1ff",
        noteBodyColor = { 0.90, 0.94, 1.0 },
        noteFont = ChatFontNormal,
        rowFont = GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 0.52, 0.82, 1.0, 0.11 },
        rowTargetColor = { 0.48, 0.72, 1.0, 0.22 },
        rowDragColor = { 0.48, 0.72, 1.0, 0.30 },
        inputBgColor = { 0.04, 0.05, 0.12, 0.96 },
        inputBorderColor = { 0.36, 0.52, 0.82, 1.0 },
        btnBgColor = { 0.13, 0.16, 0.34, 0.98 },
        btnHoverColor = { 0.20, 0.25, 0.48, 1.0 },
        btnActiveColor = { 0.26, 0.36, 0.66, 1.0 },
        btnBorderColor = { 0.50, 0.68, 0.98, 1.0 },
        btnTextColor = { 0.74, 0.92, 1.0 },
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        edgeSize = 16,
        bgTexture = nil,
        bgTexCoord = nil,
        bgVertex = { 1, 1, 1, 1 },
    },
    [5] = {
        key = "tavern",
        name = "5. Panneau de Taverne en Bois",
        desc = "Bois chaleureux d'auberge avec écriture crème et or",
        useBlizzardChrome = false,
        bgColor = { 0.24, 0.15, 0.09, 0.96 },
        sidebarBgColor = { 0.18, 0.11, 0.06, 0.96 },
        borderColor = { 0.48, 0.34, 0.20, 1.0 },
        headerBgColor = { 0.29, 0.18, 0.10, 0.98 },
        titleColor = { 1.0, 0.86, 0.52 },
        accentColor = { 0.98, 0.78, 0.34 },
        textColor = { 0.98, 0.93, 0.82 },
        textHex = "fffaedd1",
        checkedHex = "ff8c7860",
        headerHex = "fffac757",
        noteBodyColor = { 0.98, 0.93, 0.82 },
        noteFont = ChatFontNormal,
        rowFont = GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 0.98, 0.78, 0.34, 0.11 },
        rowTargetColor = { 0.98, 0.74, 0.26, 0.22 },
        rowDragColor = { 0.98, 0.74, 0.26, 0.30 },
        inputBgColor = { 0.14, 0.09, 0.05, 0.96 },
        inputBorderColor = { 0.44, 0.30, 0.17, 1.0 },
        btnBgColor = { 0.31, 0.20, 0.11, 0.98 },
        btnHoverColor = { 0.40, 0.26, 0.15, 1.0 },
        btnActiveColor = { 0.50, 0.34, 0.16, 1.0 },
        btnBorderColor = { 0.54, 0.38, 0.22, 1.0 },
        btnTextColor = { 1.0, 0.88, 0.58 },
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14,
        bgTexture = "Interface\\FrameGeneral\\UI-Background-Rock",
        bgTexCoord = { 0.0, 1.0, 0.0, 1.0 },
        bgVertex = { 0.52, 0.33, 0.18, 0.42 },
    },
    [6] = {
        key = "fel",
        name = "6. Gangrefeu / Citadelle Illidari",
        desc = "Obsidienne abyssale avec reflets vert gangrené lumineux",
        useBlizzardChrome = false,
        bgColor = { 0.06, 0.09, 0.07, 0.96 },
        sidebarBgColor = { 0.04, 0.06, 0.05, 0.97 },
        borderColor = { 0.24, 0.72, 0.22, 1.0 },
        headerBgColor = { 0.08, 0.14, 0.09, 0.98 },
        titleColor = { 0.48, 1.0, 0.36 },
        accentColor = { 0.34, 0.94, 0.24 },
        textColor = { 0.88, 0.97, 0.88 },
        textHex = "ffe0f7e0",
        checkedHex = "ff527355",
        headerHex = "ff66ff4d",
        noteBodyColor = { 0.88, 0.97, 0.88 },
        noteFont = ChatFontNormal,
        rowFont = GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 0.34, 0.94, 0.24, 0.11 },
        rowTargetColor = { 0.30, 0.88, 0.20, 0.22 },
        rowDragColor = { 0.30, 0.88, 0.20, 0.30 },
        inputBgColor = { 0.03, 0.05, 0.04, 0.97 },
        inputBorderColor = { 0.22, 0.62, 0.20, 1.0 },
        btnBgColor = { 0.09, 0.17, 0.10, 0.98 },
        btnHoverColor = { 0.15, 0.28, 0.16, 1.0 },
        btnActiveColor = { 0.18, 0.42, 0.18, 1.0 },
        btnBorderColor = { 0.30, 0.82, 0.26, 1.0 },
        btnTextColor = { 0.56, 1.0, 0.46 },
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14,
        bgTexture = nil,
        bgTexCoord = nil,
        bgVertex = { 1, 1, 1, 1 },
    },
    [7] = {
        key = "emerald",
        name = "7. Rêve d'Émeraude / Darnassus",
        desc = "Canopée sylvestre ancienne avec clair de lune argenté",
        useBlizzardChrome = false,
        bgColor = { 0.07, 0.14, 0.12, 0.96 },
        sidebarBgColor = { 0.05, 0.10, 0.09, 0.96 },
        borderColor = { 0.48, 0.72, 0.62, 1.0 },
        headerBgColor = { 0.09, 0.19, 0.16, 0.98 },
        titleColor = { 0.84, 0.96, 0.90 },
        accentColor = { 0.42, 0.90, 0.72 },
        textColor = { 0.92, 0.97, 0.94 },
        textHex = "ffebf7f0",
        checkedHex = "ff5c7a6e",
        headerHex = "ff78f0c2",
        noteBodyColor = { 0.92, 0.97, 0.94 },
        noteFont = ChatFontNormal,
        rowFont = GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 0.42, 0.90, 0.72, 0.11 },
        rowTargetColor = { 0.38, 0.84, 0.66, 0.22 },
        rowDragColor = { 0.38, 0.84, 0.66, 0.30 },
        inputBgColor = { 0.04, 0.08, 0.07, 0.96 },
        inputBorderColor = { 0.36, 0.60, 0.50, 1.0 },
        btnBgColor = { 0.10, 0.22, 0.18, 0.98 },
        btnHoverColor = { 0.16, 0.32, 0.27, 1.0 },
        btnActiveColor = { 0.20, 0.44, 0.36, 1.0 },
        btnBorderColor = { 0.52, 0.78, 0.68, 1.0 },
        btnTextColor = { 0.82, 0.98, 0.90 },
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        edgeSize = 16,
        bgTexture = "Interface\\FrameGeneral\\UI-Background-Marble",
        bgTexCoord = { 0.0, 1.0, 0.0, 1.0 },
        bgVertex = { 0.18, 0.42, 0.34, 0.28 },
    },
    [8] = {
        key = "icecrown",
        name = "8. Fléau / Citadelle de la Couronne de Glace",
        desc = "Acier saronite glacé avec runes bleu givre",
        useBlizzardChrome = false,
        bgColor = { 0.07, 0.10, 0.14, 0.96 },
        sidebarBgColor = { 0.05, 0.07, 0.10, 0.97 },
        borderColor = { 0.42, 0.72, 0.92, 1.0 },
        headerBgColor = { 0.10, 0.15, 0.21, 0.98 },
        titleColor = { 0.66, 0.90, 1.0 },
        accentColor = { 0.36, 0.82, 1.0 },
        textColor = { 0.90, 0.95, 0.99 },
        textHex = "ffe6f2fc",
        checkedHex = "ff586b7d",
        headerHex = "ff66d9ff",
        noteBodyColor = { 0.90, 0.95, 0.99 },
        noteFont = ChatFontNormal,
        rowFont = GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 0.36, 0.82, 1.0, 0.11 },
        rowTargetColor = { 0.32, 0.76, 0.96, 0.22 },
        rowDragColor = { 0.32, 0.76, 0.96, 0.30 },
        inputBgColor = { 0.04, 0.06, 0.09, 0.97 },
        inputBorderColor = { 0.32, 0.58, 0.76, 1.0 },
        btnBgColor = { 0.11, 0.17, 0.24, 0.98 },
        btnHoverColor = { 0.17, 0.26, 0.36, 1.0 },
        btnActiveColor = { 0.20, 0.38, 0.52, 1.0 },
        btnBorderColor = { 0.46, 0.78, 0.98, 1.0 },
        btnTextColor = { 0.74, 0.94, 1.0 },
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14,
        bgTexture = "Interface\\FrameGeneral\\UI-Background-Rock",
        bgTexCoord = { 0.0, 1.0, 0.0, 1.0 },
        bgVertex = { 0.24, 0.38, 0.52, 0.32 },
    },
    [9] = {
        key = "silvermoon",
        name = "9. Elfe de Sang / Lune-d'Argent",
        desc = "Velours cramoisi royal avec dorures solaires et ivoire",
        useBlizzardChrome = false,
        bgColor = { 0.22, 0.05, 0.07, 0.96 },
        sidebarBgColor = { 0.16, 0.03, 0.05, 0.97 },
        borderColor = { 0.86, 0.68, 0.22, 1.0 },
        headerBgColor = { 0.29, 0.07, 0.09, 0.98 },
        titleColor = { 1.0, 0.86, 0.36 },
        accentColor = { 0.98, 0.78, 0.24 },
        textColor = { 0.99, 0.94, 0.86 },
        textHex = "fffcf0db",
        checkedHex = "ff8a6266",
        headerHex = "ffffd24d",
        noteBodyColor = { 0.99, 0.94, 0.86 },
        noteFont = ChatFontNormal,
        rowFont = GameFontHighlight,
        menuFont = GameFontHighlightSmall,
        menuHeaderFont = GameFontNormal,
        shadowAlpha = 1,
        rowHoverColor = { 0.98, 0.78, 0.24, 0.12 },
        rowTargetColor = { 0.96, 0.72, 0.20, 0.22 },
        rowDragColor = { 0.96, 0.72, 0.20, 0.30 },
        inputBgColor = { 0.13, 0.03, 0.04, 0.97 },
        inputBorderColor = { 0.72, 0.54, 0.18, 1.0 },
        btnBgColor = { 0.32, 0.08, 0.10, 0.98 },
        btnHoverColor = { 0.44, 0.12, 0.14, 1.0 },
        btnActiveColor = { 0.56, 0.22, 0.12, 1.0 },
        btnBorderColor = { 0.90, 0.72, 0.26, 1.0 },
        btnTextColor = { 1.0, 0.88, 0.42 },
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
        edgeSize = 16,
        bgTexture = "Interface\\FrameGeneral\\UI-Background-Marble",
        bgTexCoord = { 0.0, 1.0, 0.0, 1.0 },
        bgVertex = { 0.46, 0.12, 0.14, 0.30 },
    }
}

local THEME_ORDER = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }
local activeTheme = THEMES[0]

-- Safe solid color helper
local function ApplySolidColor(tex, r, g, b, a)
    if not tex then return end
    if tex.SetColorTexture then
        tex:SetColorTexture(r, g, b, a)
    else
        tex:SetTexture("Interface\\Buttons\\WHITE8X8")
        tex:SetVertexColor(r, g, b, a)
    end
end

-- Safe cross-version Backdrop helper (works in Classic/1.12, TBC/WotLK, Retail 9.0+ BackdropTemplate)
local function ApplySafeBackdrop(f, backdropInfo, r, g, b, a)
    if not f then return end
    if not f.SetBackdrop and Mixin and BackdropTemplateMixin then
        Mixin(f, BackdropTemplateMixin)
        if f.OnBackdropLoaded then
            f:OnBackdropLoaded()
        end
    end
    if f.SetBackdrop then
        f:SetBackdrop(backdropInfo)
        if r and f.SetBackdropBorderColor then
            f:SetBackdropBorderColor(r, g, b, a or 1)
        end
    end
end

local function SetSafeBackdropBorderColor(f, r, g, b, a)
    if f and f.SetBackdropBorderColor then
        f:SetBackdropBorderColor(r, g, b, a or 1)
    end
end

-- Safe region collector (handles both Frame and Texture objects cleanly)
local function CollectFrameRegions(obj, outList, skipObj)
    if not obj or not obj.GetRegions then return end
    for _, region in ipairs({ obj:GetRegions() }) do
        if region ~= skipObj then
            table.insert(outList, region)
        end
    end
end

local function ResolveThemeIndex(val)
    if type(val) == "number" and THEMES[val] then
        return val
    end
    if type(val) == "string" then
        local lower = string.lower(val)
        local num = tonumber(lower)
        if num and THEMES[num] then return num end
        for idx, t in pairs(THEMES) do
            local enName = string.lower(LOCALES.en["THEME_" .. idx .. "_NAME"] or "")
            local frName = string.lower(LOCALES.fr["THEME_" .. idx .. "_NAME"] or "")
            local deName = string.lower((LOCALES.de and LOCALES.de["THEME_" .. idx .. "_NAME"]) or "")
            if t.key == lower
                or string.find(string.lower(t.name), lower, 1, true)
                or string.find(enName, lower, 1, true)
                or string.find(frName, lower, 1, true)
                or (deName ~= "" and string.find(deName, lower, 1, true)) then
                return idx
            end
        end
    end
    return 0
end

local function ApplyFontStringTheme(fs, fontObj, shadowAlpha)
    if not fs then return end
    if fontObj then
        if fs.SetFontObject then
            fs:SetFontObject(fontObj)
        end
        if fontObj.GetFont and fs.SetFont then
            local fontFile, fontHeight, fontFlags = fontObj:GetFont()
            if fontFile and fontHeight then
                fs:SetFont(fontFile, fontHeight, fontFlags or "")
            end
        end
    end
    local sa = (shadowAlpha ~= nil) and shadowAlpha or (activeTheme.shadowAlpha ~= nil and activeTheme.shadowAlpha or 1)
    if fs.SetShadowColor then
        fs:SetShadowColor(0, 0, 0, sa)
    end
    if fs.SetShadowOffset then
        if sa > 0 then
            fs:SetShadowOffset(1, -1)
        else
            fs:SetShadowOffset(0, 0)
        end
    end
end


ns.THEMES = THEMES
ns.THEME_ORDER = THEME_ORDER
ns.GetActiveTheme = function() return activeTheme end
ns.SetActiveTheme = function(t) activeTheme = t end
ns.ApplySolidColor = ApplySolidColor
ns.ApplySafeBackdrop = ApplySafeBackdrop
ns.SetSafeBackdropBorderColor = SetSafeBackdropBorderColor
ns.CollectFrameRegions = CollectFrameRegions
ns.ResolveThemeIndex = ResolveThemeIndex
ns.ApplyFontStringTheme = ApplyFontStringTheme

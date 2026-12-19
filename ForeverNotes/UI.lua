local ADDON_NAME, ns = ...
local LOCALES = ns.LOCALES
local LANGUAGE_ORDER = ns.LANGUAGE_ORDER
local ResolveLanguageCode = ns.ResolveLanguageCode
local L = ns.L
local GetThemeDisplayName = ns.GetThemeDisplayName
local GetThemeDisplayDesc = ns.GetThemeDisplayDesc

local THEMES = ns.THEMES
local THEME_ORDER = ns.THEME_ORDER
local ApplySolidColor = ns.ApplySolidColor
local ApplySafeBackdrop = ns.ApplySafeBackdrop
local SetSafeBackdropBorderColor = ns.SetSafeBackdropBorderColor
local CollectFrameRegions = ns.CollectFrameRegions
local ResolveThemeIndex = ns.ResolveThemeIndex
local ApplyFontStringTheme = ns.ApplyFontStringTheme

local ApplyPlayerRaceFaceIcon = ns.ApplyPlayerRaceFaceIcon
local GetCharacterTabLabel = ns.GetCharacterTabLabel
local NormalizeNotesStore = ns.NormalizeNotesStore
local helpStore = ns.helpStore
local RebuildHelpStoreNotes = ns.RebuildHelpStoreNotes
local GetActiveScope = ns.GetActiveScope
local GetActiveStore = ns.GetActiveStore

-- Forward declarations for UI functions referenced by earlier callbacks
local RefreshUI
local ApplyLanguage
local ApplyTheme
local SyncNoteHtmlOverlay

-- MAIN WINDOW & CHROME
-- =========================================================================
local frame = CreateFrame("Frame", "ForeverNotesFrame", UIParent, "BasicFrameTemplateWithInset")
frame:SetSize(560, 430)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()

tinsert(UISpecialFrames, "ForeverNotesFrame")
frame.TitleText:SetText("Forever Notes")

-- Custom skinned backdrop layer (used for Themes 1..5)
local customMainBg = CreateFrame("Frame", nil, frame)
customMainBg:SetAllPoints(frame)
customMainBg:SetFrameLevel(frame:GetFrameLevel())
customMainBg:Hide()

local customMainFill = customMainBg:CreateTexture(nil, "BACKGROUND", nil, -6)
customMainFill:SetPoint("TOPLEFT", customMainBg, "TOPLEFT", 2, -2)
customMainFill:SetPoint("BOTTOMRIGHT", customMainBg, "BOTTOMRIGHT", -2, 2)

local customMainArt = customMainBg:CreateTexture(nil, "BACKGROUND", nil, -5)
customMainArt:SetPoint("TOPLEFT", customMainBg, "TOPLEFT", 3, -3)
customMainArt:SetPoint("BOTTOMRIGHT", customMainBg, "BOTTOMRIGHT", -3, 3)
customMainArt:Hide()

local customHeaderBar = customMainBg:CreateTexture(nil, "ARTWORK", nil, -2)
customHeaderBar:SetPoint("TOPLEFT", customMainBg, "TOPLEFT", 3, -3)
customHeaderBar:SetPoint("TOPRIGHT", customMainBg, "TOPRIGHT", -3, -3)
customHeaderBar:SetHeight(24)

local customHeaderLine = customMainBg:CreateTexture(nil, "ARTWORK", nil, -1)
customHeaderLine:SetPoint("TOPLEFT", customHeaderBar, "BOTTOMLEFT", 0, 0)
customHeaderLine:SetPoint("TOPRIGHT", customHeaderBar, "BOTTOMRIGHT", 0, 0)
customHeaderLine:SetHeight(1)

-- Collect Blizzard default frame regions so we can toggle them cleanly
local blizzardChromeRegions = {}
CollectFrameRegions(frame, blizzardChromeRegions, frame.TitleText)
if frame.InsetBg then
    if frame.InsetBg.GetRegions then
        CollectFrameRegions(frame.InsetBg, blizzardChromeRegions)
    else
        table.insert(blizzardChromeRegions, frame.InsetBg)
    end
end
if frame.Inset then
    CollectFrameRegions(frame.Inset, blizzardChromeRegions)
end

-- =========================================================================
-- EXTERIOR TOP-LEFT BOOKMARK ICON TABS (Shared / General vs Current Character Race)
-- Glued vertically to the exterior left edge near the top-left corner of the window
-- =========================================================================
local headerScopeTabs = {}
local function CreateExteriorScopeIconTab(name, yFromTop)
    -- Parent to UIParent (synced with frame OnShow/OnHide) so frame bounds never clip exterior mouse hitboxes
    local btn = CreateFrame("Button", name, UIParent)
    btn:SetSize(28, 30)
    btn:SetPoint("TOPRIGHT", frame, "TOPLEFT", 1, yFromTop or -18)
    btn:EnableMouse(true)
    btn:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
    btn:SetFrameStrata(frame:GetFrameStrata())
    btn:SetFrameLevel(frame:GetFrameLevel() + 10)
    btn:Hide()

    -- Pure Texture layers only (zero child Frames, so nothing can ever intercept clicks)
    local bg = btn:CreateTexture(nil, "BACKGROUND", nil, -2)
    bg:SetPoint("TOPLEFT", btn, "TOPLEFT", 1, -1)
    bg:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 1)
    ApplySolidColor(bg, 0.10, 0.10, 0.12, 0.95)
    btn.bg = bg

    local art = btn:CreateTexture(nil, "BACKGROUND", nil, -1)
    art:SetPoint("TOPLEFT", btn, "TOPLEFT", 1, -1)
    art:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 1)
    art:Hide()
    btn.art = art

    local borderTop = btn:CreateTexture(nil, "BORDER")
    borderTop:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    borderTop:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
    borderTop:SetHeight(1)
    btn.borderTop = borderTop

    local borderBottom = btn:CreateTexture(nil, "BORDER")
    borderBottom:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
    borderBottom:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)
    borderBottom:SetHeight(1)
    btn.borderBottom = borderBottom

    local borderLeft = btn:CreateTexture(nil, "BORDER")
    borderLeft:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    borderLeft:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
    borderLeft:SetWidth(1)
    btn.borderLeft = borderLeft

    -- Right-edge seam cover so the active tab looks seamlessly attached to the window
    local seam = btn:CreateTexture(nil, "OVERLAY")
    seam:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, -1)
    seam:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 1)
    seam:SetWidth(2)
    seam:Hide()
    btn.seam = seam

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
    btn.icon = icon

    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetPoint("TOPLEFT", btn, "TOPLEFT", 1, -1)
    hl:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -1, 1)
    ApplySolidColor(hl, 1.0, 0.82, 0.0, 0.25)

    table.insert(headerScopeTabs, btn)
    return btn
end

local sharedScopeBtn = CreateExteriorScopeIconTab("ForeverNotesSharedTabBtn", -18)
sharedScopeBtn.icon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
if not sharedScopeBtn.icon:GetTexture() then
    sharedScopeBtn.icon:SetTexture("Interface\\Buttons\\UI-GuildButton-PublicNote-Up")
end
sharedScopeBtn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local charScopeBtn = CreateExteriorScopeIconTab("ForeverNotesCharTabBtn", -52)
ApplyPlayerRaceFaceIcon(charScopeBtn.icon)

local helpScopeBtn = CreateExteriorScopeIconTab("ForeverNotesHelpTabBtn", -86)
helpScopeBtn.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
if not helpScopeBtn.icon:GetTexture() then
    helpScopeBtn.icon:Hide()
    local qText = helpScopeBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    qText:SetPoint("CENTER", helpScopeBtn, "CENTER", 0, 0)
    qText:SetText("|cffffd100?|r")
    helpScopeBtn.qText = qText
else
    helpScopeBtn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end

frame:HookScript("OnShow", function()
    for _, tab in ipairs(headerScopeTabs) do
        tab:Show()
    end
end)
frame:HookScript("OnHide", function()
    for _, tab in ipairs(headerScopeTabs) do
        tab:Hide()
    end
end)
sharedScopeBtn:SetScript("OnUpdate", function()
    if not frame:IsVisible() then
        for _, tab in ipairs(headerScopeTabs) do
            tab:Hide()
        end
    end
end)

local function UpdateHeaderScopeTabsVisual()
    local activeScope = GetActiveScope()
    local baseLevel = frame:GetFrameLevel() + 10
    local isFrameShown = frame:IsVisible()

    for _, tab in ipairs(headerScopeTabs) do
        local isSelected = (tab == sharedScopeBtn and activeScope == "shared")
            or (tab == charScopeBtn and activeScope == "char")
            or (tab == helpScopeBtn and activeScope == "help")

        tab:SetFrameStrata(frame:GetFrameStrata())
        tab:EnableMouse(true)
        if isFrameShown then
            tab:Show()
        else
            tab:Hide()
        end

        if ns.GetActiveTheme().bgTexture then
            tab.art:SetTexture(ns.GetActiveTheme().bgTexture)
            if ns.GetActiveTheme().bgTexCoord then
                tab.art:SetTexCoord(unpack(ns.GetActiveTheme().bgTexCoord))
            else
                tab.art:SetTexCoord(0, 1, 0, 1)
            end
            tab.art:SetVertexColor(unpack(ns.GetActiveTheme().bgVertex))
            tab.art:Show()
        else
            tab.art:Hide()
        end

        if isSelected then
            -- Active exterior tab: slightly wider (+2px outward), bright frame color, raised level, seamless connection
            tab:SetWidth(30)
            tab:SetFrameLevel(baseLevel + 2)
            ApplySolidColor(tab.bg, ns.GetActiveTheme().bgColor[1], ns.GetActiveTheme().bgColor[2], ns.GetActiveTheme().bgColor[3], math.max(0.96, ns.GetActiveTheme().bgColor[4]))
            local ac = ns.GetActiveTheme().accentColor
            ApplySolidColor(tab.borderTop, ac[1], ac[2], ac[3], 1.0)
            ApplySolidColor(tab.borderBottom, ac[1], ac[2], ac[3], 1.0)
            ApplySolidColor(tab.borderLeft, ac[1], ac[2], ac[3], 1.0)
            ApplySolidColor(tab.seam, ns.GetActiveTheme().bgColor[1], ns.GetActiveTheme().bgColor[2], ns.GetActiveTheme().bgColor[3], 1.0)
            tab.seam:Show()
            tab.icon:SetVertexColor(1, 1, 1, 1)
        else
            -- Inactive exterior tab: slightly narrower and one level lower than active tab
            tab:SetWidth(27)
            tab:SetFrameLevel(baseLevel)
            ApplySolidColor(tab.bg, ns.GetActiveTheme().sidebarBgColor[1], ns.GetActiveTheme().sidebarBgColor[2], ns.GetActiveTheme().sidebarBgColor[3], 0.90)
            local bc = ns.GetActiveTheme().borderColor
            ApplySolidColor(tab.borderTop, bc[1], bc[2], bc[3], 0.80)
            ApplySolidColor(tab.borderBottom, bc[1], bc[2], bc[3], 0.80)
            ApplySolidColor(tab.borderLeft, bc[1], bc[2], bc[3], 0.80)
            tab.seam:Hide()
            tab.icon:SetVertexColor(0.65, 0.65, 0.65, 0.85)
        end
    end
end

-- =========================================================================
-- HEADER SETTINGS ICON BUTTON & EXTENSIBLE MENU SYSTEM
-- =========================================================================
local settingsBtn = CreateFrame("Button", "ForeverNotesSettingsBtn", frame)
settingsBtn:SetSize(20, 20)
if frame.CloseButton then
    settingsBtn:SetPoint("RIGHT", frame.CloseButton, "LEFT", -2, 0)
else
    settingsBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -26, -3)
end
settingsBtn:SetFrameLevel(frame:GetFrameLevel() + 5)

-- Built-in Blizzard gear/options icon (with safe fallback texture for older clients)
local settingsIcon = settingsBtn:CreateTexture(nil, "ARTWORK")
settingsIcon:SetSize(16, 16)
settingsIcon:SetPoint("CENTER", settingsBtn, "CENTER", 0, 0)
settingsIcon:SetTexture("Interface\\Buttons\\UI-OptionsButton")
if not settingsIcon:GetTexture() then
    settingsIcon:SetTexture("Interface\\Icons\\Trade_Engineering")
    settingsIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end
settingsBtn.icon = settingsIcon

local settingsHighlight = settingsBtn:CreateTexture(nil, "HIGHLIGHT")
settingsHighlight:SetSize(20, 20)
settingsHighlight:SetPoint("CENTER", settingsBtn, "CENTER", 0, 0)
settingsHighlight:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight")
settingsHighlight:SetBlendMode("ADD")

-- Primary Extensible Options Menu (holds top-level entries: Theme, Language, etc.)
local mainMenu = CreateFrame("Frame", "ForeverNotesMainMenu", frame)
mainMenu:SetSize(175, 62)
mainMenu:SetPoint("TOPRIGHT", settingsBtn, "BOTTOMRIGHT", 0, -4)
mainMenu:SetFrameStrata("DIALOG")
mainMenu:SetFrameLevel(frame:GetFrameLevel() + 20)
mainMenu:EnableMouse(true)
mainMenu:Hide()

local mainMenuBg = mainMenu:CreateTexture(nil, "BACKGROUND", nil, -2)
mainMenuBg:SetPoint("TOPLEFT", mainMenu, "TOPLEFT", 2, -2)
mainMenuBg:SetPoint("BOTTOMRIGHT", mainMenu, "BOTTOMRIGHT", -2, 2)
ApplySolidColor(mainMenuBg, 0.06, 0.06, 0.08, 0.97)

local mainMenuArt = mainMenu:CreateTexture(nil, "BACKGROUND", nil, -1)
mainMenuArt:SetPoint("TOPLEFT", mainMenu, "TOPLEFT", 3, -3)
mainMenuArt:SetPoint("BOTTOMRIGHT", mainMenu, "BOTTOMRIGHT", -3, 3)
mainMenuArt:Hide()

ApplySafeBackdrop(mainMenu, {
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14,
}, 0.85, 0.68, 0.20, 1.0)

local mainMenuTitle = mainMenu:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
mainMenuTitle:SetPoint("TOPLEFT", mainMenu, "TOPLEFT", 11, -9)
mainMenuTitle:SetText(L("OPTIONS_TITLE"))

-- Theme Submenu Panel (opens beside the "Theme" row)
local themeSubMenu = CreateFrame("Frame", "ForeverNotesThemeSubMenu", mainMenu)
themeSubMenu:SetSize(260, 28 + (#THEME_ORDER * 31) + 10)
themeSubMenu:SetPoint("TOPRIGHT", mainMenu, "TOPLEFT", -2, 0)
themeSubMenu:SetFrameStrata("DIALOG")
themeSubMenu:SetFrameLevel(frame:GetFrameLevel() + 25)
themeSubMenu:EnableMouse(true)
themeSubMenu:Hide()

local themeSubBg = themeSubMenu:CreateTexture(nil, "BACKGROUND", nil, -2)
themeSubBg:SetPoint("TOPLEFT", themeSubMenu, "TOPLEFT", 2, -2)
themeSubBg:SetPoint("BOTTOMRIGHT", themeSubMenu, "BOTTOMRIGHT", -2, 2)
ApplySolidColor(themeSubBg, 0.06, 0.06, 0.08, 0.97)

local themeSubArt = themeSubMenu:CreateTexture(nil, "BACKGROUND", nil, -1)
themeSubArt:SetPoint("TOPLEFT", themeSubMenu, "TOPLEFT", 3, -3)
themeSubArt:SetPoint("BOTTOMRIGHT", themeSubMenu, "BOTTOMRIGHT", -3, 3)
themeSubArt:Hide()

ApplySafeBackdrop(themeSubMenu, {
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14,
}, 0.85, 0.68, 0.20, 1.0)

local themeSubTitle = themeSubMenu:CreateFontString(nil, "OVERLAY", "GameFontNormal")
themeSubTitle:SetPoint("TOPLEFT", themeSubMenu, "TOPLEFT", 12, -10)
themeSubTitle:SetText(L("SUBMENU_THEME_TITLE"))

-- Populate Theme Submenu Options
local themeOptionButtons = {}
for idx, themeIdx in ipairs(THEME_ORDER) do
    local tData = THEMES[themeIdx]
    local optBtn = CreateFrame("Button", nil, themeSubMenu)
    optBtn:SetSize(238, 28)
    optBtn:SetPoint("TOPLEFT", themeSubMenu, "TOPLEFT", 11, -28 - (idx - 1) * 31)

    local obg = optBtn:CreateTexture(nil, "BACKGROUND")
    obg:SetAllPoints(optBtn)
    ApplySolidColor(obg, 1, 1, 1, 0.05)
    optBtn.bg = obg

    local swatch = optBtn:CreateTexture(nil, "ARTWORK")
    swatch:SetSize(14, 14)
    swatch:SetPoint("LEFT", optBtn, "LEFT", 6, 0)
    ApplySolidColor(swatch, tData.bgColor[1], tData.bgColor[2], tData.bgColor[3], 1)

    local swatchBorder = optBtn:CreateTexture(nil, "ARTWORK", nil, -1)
    swatchBorder:SetSize(16, 16)
    swatchBorder:SetPoint("CENTER", swatch, "CENTER", 0, 0)
    ApplySolidColor(swatchBorder, tData.accentColor[1], tData.accentColor[2], tData.accentColor[3], 0.9)

    local label = optBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", swatch, "RIGHT", 8, 0)
    label:SetPoint("RIGHT", optBtn, "RIGHT", -6, 0)
    label:SetJustifyH("LEFT")
    label:SetText(GetThemeDisplayName(themeIdx))
    optBtn.label = label
    optBtn.themeIdx = themeIdx

    optBtn:SetScript("OnEnter", function(self)
        ApplySolidColor(self.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], math.max(0.18, ns.GetActiveTheme().rowHoverColor[4] * 1.8))
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetFrameStrata("TOOLTIP")
        GameTooltip:SetText(GetThemeDisplayName(self.themeIdx), 1, 0.82, 0)
        GameTooltip:AddLine(GetThemeDisplayDesc(self.themeIdx), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    optBtn:SetScript("OnLeave", function(self)
        local cur = ForeverNotesDB and ForeverNotesDB.theme or 0
        if cur == self.themeIdx then
            ApplySolidColor(self.bg, ns.GetActiveTheme().rowTargetColor[1], ns.GetActiveTheme().rowTargetColor[2], ns.GetActiveTheme().rowTargetColor[3], math.max(0.22, ns.GetActiveTheme().rowTargetColor[4] * 1.3))
        else
            ApplySolidColor(self.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], ns.GetActiveTheme().rowHoverColor[4] * 0.65)
        end
        GameTooltip:Hide()
    end)
    optBtn:SetScript("OnClick", function(self)
        ForeverNotesDB.theme = self.themeIdx
        ApplyTheme(self.themeIdx)
        themeSubMenu:Hide()
        mainMenu:Hide()
    end)

    themeOptionButtons[idx] = optBtn
end

local function RefreshThemeSubMenuSelection()
    ApplyFontStringTheme(themeSubTitle, ns.GetActiveTheme().menuHeaderFont)
    themeSubTitle:SetText("|c" .. ns.GetActiveTheme().headerHex .. L("SUBMENU_THEME_TITLE"):gsub("^|c%x%x%x%x%x%x%x%x", ""):gsub("|r$", "") .. "|r")
    local cur = ForeverNotesDB and ForeverNotesDB.theme or 0
    for _, ob in ipairs(themeOptionButtons) do
        ApplyFontStringTheme(ob.label, ns.GetActiveTheme().menuFont)
        local tName = GetThemeDisplayName(ob.themeIdx)
        if ob.themeIdx == cur then
            ApplySolidColor(ob.bg, ns.GetActiveTheme().rowTargetColor[1], ns.GetActiveTheme().rowTargetColor[2], ns.GetActiveTheme().rowTargetColor[3], math.max(0.22, ns.GetActiveTheme().rowTargetColor[4] * 1.3))
            local activeHex = (ns.GetActiveTheme().shadowAlpha == 0) and "ff0f6e24" or "ff44ff44"
            ob.label:SetText("|c" .. activeHex .. "> " .. tName .. "|r")
        else
            ApplySolidColor(ob.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], ns.GetActiveTheme().rowHoverColor[4] * 0.65)
            ob.label:SetText("|c" .. ns.GetActiveTheme().textHex .. tName .. "|r")
        end
    end
end

-- Language Submenu Panel (opens beside the "Language" row)
local langSubMenu = CreateFrame("Frame", "ForeverNotesLangSubMenu", mainMenu)
langSubMenu:SetSize(195, 28 + (#LANGUAGE_ORDER * 31) + 10)
langSubMenu:SetPoint("TOPRIGHT", mainMenu, "TOPLEFT", -2, 0)
langSubMenu:SetFrameStrata("DIALOG")
langSubMenu:SetFrameLevel(frame:GetFrameLevel() + 25)
langSubMenu:EnableMouse(true)
langSubMenu:Hide()

local langSubBg = langSubMenu:CreateTexture(nil, "BACKGROUND", nil, -2)
langSubBg:SetPoint("TOPLEFT", langSubMenu, "TOPLEFT", 2, -2)
langSubBg:SetPoint("BOTTOMRIGHT", langSubMenu, "BOTTOMRIGHT", -2, 2)
ApplySolidColor(langSubBg, 0.06, 0.06, 0.08, 0.97)

local langSubArt = langSubMenu:CreateTexture(nil, "BACKGROUND", nil, -1)
langSubArt:SetPoint("TOPLEFT", langSubMenu, "TOPLEFT", 3, -3)
langSubArt:SetPoint("BOTTOMRIGHT", langSubMenu, "BOTTOMRIGHT", -3, 3)
langSubArt:Hide()

ApplySafeBackdrop(langSubMenu, {
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14,
}, 0.85, 0.68, 0.20, 1.0)

local langSubTitle = langSubMenu:CreateFontString(nil, "OVERLAY", "GameFontNormal")
langSubTitle:SetPoint("TOPLEFT", langSubMenu, "TOPLEFT", 12, -10)
langSubTitle:SetText(L("SUBMENU_LANG_TITLE"))

local LANG_META = {
    en = { nameKey = "LANG_EN", descKey = "LANG_EN_DESC", badge = "EN", badgeColor = { 0.20, 0.45, 0.85 } },
    fr = { nameKey = "LANG_FR", descKey = "LANG_FR_DESC", badge = "FR", badgeColor = { 0.16, 0.55, 0.88 } },
    de = { nameKey = "LANG_DE", descKey = "LANG_DE_DESC", badge = "DE", badgeColor = { 0.78, 0.56, 0.12 } },
}

local langOptionButtons = {}
for idx, langCode in ipairs(LANGUAGE_ORDER) do
    local meta = LANG_META[langCode]
    local optBtn = CreateFrame("Button", nil, langSubMenu)
    optBtn:SetSize(173, 28)
    optBtn:SetPoint("TOPLEFT", langSubMenu, "TOPLEFT", 11, -28 - (idx - 1) * 31)

    local obg = optBtn:CreateTexture(nil, "BACKGROUND")
    obg:SetAllPoints(optBtn)
    ApplySolidColor(obg, 1, 1, 1, 0.05)
    optBtn.bg = obg

    local badgeBg = optBtn:CreateTexture(nil, "ARTWORK")
    badgeBg:SetSize(22, 16)
    badgeBg:SetPoint("LEFT", optBtn, "LEFT", 6, 0)
    ApplySolidColor(badgeBg, meta.badgeColor[1], meta.badgeColor[2], meta.badgeColor[3], 0.85)

    local badgeFs = optBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    badgeFs:SetPoint("CENTER", badgeBg, "CENTER", 0, 0)
    badgeFs:SetText("|cffffffff" .. meta.badge .. "|r")

    local label = optBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", badgeBg, "RIGHT", 8, 0)
    label:SetPoint("RIGHT", optBtn, "RIGHT", -6, 0)
    label:SetJustifyH("LEFT")
    label:SetText(L(meta.nameKey))
    optBtn.label = label
    optBtn.langCode = langCode

    optBtn:SetScript("OnEnter", function(self)
        ApplySolidColor(self.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], math.max(0.18, ns.GetActiveTheme().rowHoverColor[4] * 1.8))
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L(meta.nameKey), 1, 0.82, 0)
        GameTooltip:AddLine(L(meta.descKey), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    optBtn:SetScript("OnLeave", function(self)
        if ns.GetActiveLanguage() == self.langCode then
            ApplySolidColor(self.bg, ns.GetActiveTheme().rowTargetColor[1], ns.GetActiveTheme().rowTargetColor[2], ns.GetActiveTheme().rowTargetColor[3], math.max(0.22, ns.GetActiveTheme().rowTargetColor[4] * 1.3))
        else
            ApplySolidColor(self.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], ns.GetActiveTheme().rowHoverColor[4] * 0.65)
        end
        GameTooltip:Hide()
    end)
    optBtn:SetScript("OnClick", function(self)
        ApplyLanguage(self.langCode)
        langSubMenu:Hide()
        mainMenu:Hide()
    end)

    langOptionButtons[idx] = optBtn
end

local function RefreshLangSubMenuSelection()
    ApplyFontStringTheme(langSubTitle, ns.GetActiveTheme().menuHeaderFont)
    langSubTitle:SetText("|c" .. ns.GetActiveTheme().headerHex .. L("SUBMENU_LANG_TITLE"):gsub("^|c%x%x%x%x%x%x%x%x", ""):gsub("|r$", "") .. "|r")
    for _, ob in ipairs(langOptionButtons) do
        ApplyFontStringTheme(ob.label, ns.GetActiveTheme().menuFont)
        local meta = LANG_META[ob.langCode]
        local langName = L(meta.nameKey)
        if ns.GetActiveLanguage() == ob.langCode then
            ApplySolidColor(ob.bg, ns.GetActiveTheme().rowTargetColor[1], ns.GetActiveTheme().rowTargetColor[2], ns.GetActiveTheme().rowTargetColor[3], math.max(0.22, ns.GetActiveTheme().rowTargetColor[4] * 1.3))
            local activeHex = (ns.GetActiveTheme().shadowAlpha == 0) and "ff0f6e24" or "ff44ff44"
            ob.label:SetText("|c" .. activeHex .. "> " .. langName .. "|r")
        else
            ApplySolidColor(ob.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], ns.GetActiveTheme().rowHoverColor[4] * 0.65)
            ob.label:SetText("|c" .. ns.GetActiveTheme().textHex .. langName .. "|r")
        end
    end
end

-- Extensible Menu Items Registry (Theme + Language; easy to add more entries)
local menuItems = {
    {
        id = "theme",
        labelKey = "MENU_THEME",
        icon = "Interface\\Icons\\INV_Misc_Gem_Variety_02",
        fallbackIcons = {
            "Interface\\Icons\\INV_Inscription_Pigment_Bug01",
            "Interface\\Icons\\INV_Misc_Orb_05",
            "Interface\\Icons\\INV_Misc_Note_06",
            "Interface\\Buttons\\UI-OptionsButton",
        },
        subMenu = themeSubMenu,
        onOpen = RefreshThemeSubMenuSelection,
    },
    {
        id = "language",
        labelKey = "MENU_LANGUAGE",
        icon = "Interface\\Icons\\INV_Misc_Book_09",
        subMenu = langSubMenu,
        onOpen = RefreshLangSubMenuSelection,
    },
}

local mainMenuButtons = {}
local function RebuildMainMenu()
    ApplyFontStringTheme(mainMenuTitle, GameFontNormalSmall)
    mainMenuTitle:SetText("|c" .. ns.GetActiveTheme().headerHex .. L("OPTIONS_TITLE"):gsub("^|c%x%x%x%x%x%x%x%x", ""):gsub("|r$", "") .. "|r")
    local rowHeight = 26
    local startY = -26
    for idx, item in ipairs(menuItems) do
        local rowBtn = mainMenuButtons[idx]
        if not rowBtn then
            rowBtn = CreateFrame("Button", nil, mainMenu)
            rowBtn:SetSize(155, 24)

            local rbg = rowBtn:CreateTexture(nil, "BACKGROUND")
            rbg:SetAllPoints(rowBtn)
            ApplySolidColor(rbg, 1, 1, 1, 0.06)
            rowBtn.bg = rbg

            local rico = rowBtn:CreateTexture(nil, "ARTWORK")
            rico:SetSize(14, 14)
            rico:SetPoint("LEFT", rowBtn, "LEFT", 6, 0)
            rico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            rowBtn.ico = rico

            local rlbl = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            rlbl:SetPoint("LEFT", rico, "RIGHT", 6, 0)
            rlbl:SetJustifyH("LEFT")
            rowBtn.lbl = rlbl

            local rarrow = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            rarrow:SetPoint("RIGHT", rowBtn, "RIGHT", -6, 0)
            rowBtn.arrow = rarrow

            mainMenuButtons[idx] = rowBtn
        end

        rowBtn:ClearAllPoints()
        rowBtn:SetPoint("TOPLEFT", mainMenu, "TOPLEFT", 10, startY - (idx - 1) * rowHeight)
        rowBtn.ico:SetTexture(item.icon or "Interface\\Buttons\\UI-OptionsButton")
        if not rowBtn.ico:GetTexture() and item.fallbackIcons then
            for _, fb in ipairs(item.fallbackIcons) do
                rowBtn.ico:SetTexture(fb)
                if rowBtn.ico:GetTexture() then
                    break
                end
            end
        end
        ApplyFontStringTheme(rowBtn.lbl, ns.GetActiveTheme().menuFont)
        ApplyFontStringTheme(rowBtn.arrow, GameFontNormalSmall)
        local rawLabel = item.labelKey and L(item.labelKey) or (item.label or "")
        rowBtn.lbl:SetText("|c" .. ns.GetActiveTheme().textHex .. rawLabel .. "|r")
        rowBtn.arrow:SetText(item.subMenu and ("|c" .. ns.GetActiveTheme().headerHex .. ">|r") or "")
        ApplySolidColor(rowBtn.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], ns.GetActiveTheme().rowHoverColor[4] * 0.75)

        rowBtn:SetScript("OnEnter", function(self)
            ApplySolidColor(self.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], math.max(0.18, ns.GetActiveTheme().rowHoverColor[4] * 1.8))
            for _, other in ipairs(menuItems) do
                if other.subMenu and other.subMenu ~= item.subMenu then
                    other.subMenu:Hide()
                end
            end
            if item.subMenu then
                if item.onOpen then item.onOpen() end
                item.subMenu:ClearAllPoints()
                item.subMenu:SetPoint("TOPRIGHT", self, "TOPLEFT", -6, 6)
                item.subMenu:Show()
            end
        end)
        rowBtn:SetScript("OnLeave", function(self)
            ApplySolidColor(self.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], ns.GetActiveTheme().rowHoverColor[4] * 0.75)
        end)
        rowBtn:SetScript("OnClick", function()
            if item.subMenu then
                if item.subMenu:IsShown() then
                    item.subMenu:Hide()
                else
                    if item.onOpen then item.onOpen() end
                    item.subMenu:Show()
                end
            elseif item.onClick then
                item.onClick()
                mainMenu:Hide()
            end
        end)
        rowBtn:Show()
    end

    mainMenu:SetHeight(math.abs(startY) + (#menuItems * rowHeight) + 10)
end
RebuildMainMenu()

local function CloseAllMenus()
    themeSubMenu:Hide()
    langSubMenu:Hide()
    mainMenu:Hide()
end

settingsBtn:SetScript("OnClick", function()
    if mainMenu:IsShown() then
        CloseAllMenus()
    else
        themeSubMenu:Hide()
        langSubMenu:Hide()
        RebuildMainMenu()
        mainMenu:Show()
    end
end)

settingsBtn:SetScript("OnEnter", function(self)
    settingsIcon:SetVertexColor(1, 1, 1, 1)
    local curThemeIdx = (ForeverNotesDB and ForeverNotesDB.theme) or 0
    local curMeta = LANG_META[ns.GetActiveLanguage()] or LANG_META.en
    local langLabel = L(curMeta.nameKey)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L("SETTINGS_TT_TITLE"), 1, 0.82, 0)
    GameTooltip:AddLine(L("SETTINGS_TT_THEME") .. GetThemeDisplayName(curThemeIdx), 1, 1, 1, true)
    GameTooltip:AddLine(L("SETTINGS_TT_LANG") .. langLabel, 0.85, 0.92, 1, true)
    GameTooltip:Show()
end)
settingsBtn:SetScript("OnLeave", function(self)
    settingsIcon:SetVertexColor(0.9, 0.9, 0.9, 0.95)
    GameTooltip:Hide()
end)

-- =========================================================================
-- SIDEBAR & CONTROLS (Scope Switcher Tabs: "Shared" + Character Name)
-- =========================================================================
local sidebar = CreateFrame("Frame", nil, frame, "InsetFrameTemplate3")
sidebar:SetPoint("TOPLEFT", frame.InsetBg, "TOPLEFT", 6, -6)
sidebar:SetPoint("BOTTOMLEFT", frame.InsetBg, "BOTTOMLEFT", 6, 36)
sidebar:SetWidth(155)

local sidebarCustomBg = sidebar:CreateTexture(nil, "BACKGROUND", nil, -2)
sidebarCustomBg:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 2, -2)
sidebarCustomBg:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -2, 2)
sidebarCustomBg:Hide()

local sidebarRegions = {}
for _, region in ipairs({ sidebar:GetRegions() }) do
    if region ~= sidebarCustomBg then
        table.insert(sidebarRegions, region)
    end
end

-- Helper to skin standard UIPanelButtonTemplate buttons cleanly
local themedButtons = {}
local function RegisterThemedButton(btn)
    local regions = {}
    for _, r in ipairs({ btn:GetRegions() }) do
        if r:GetObjectType() == "Texture" then
            table.insert(regions, r)
        end
    end
    btn.blizzTextures = regions

    local cBg = btn:CreateTexture(nil, "BACKGROUND", nil, -1)
    cBg:SetPoint("TOPLEFT", btn, "TOPLEFT", 1, -1)
    cBg:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -1, 1)
    cBg:Hide()
    btn.customBg = cBg

    local cBorder = CreateFrame("Frame", nil, btn)
    cBorder:SetAllPoints(btn)
    ApplySafeBackdrop(cBorder, {
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    cBorder:Hide()
    btn.customBorder = cBorder

    btn:HookScript("OnEnter", function(self)
        if not ns.GetActiveTheme().useBlizzardChrome and self:IsEnabled() then
            ApplySolidColor(self.customBg, ns.GetActiveTheme().btnHoverColor[1], ns.GetActiveTheme().btnHoverColor[2], ns.GetActiveTheme().btnHoverColor[3], ns.GetActiveTheme().btnHoverColor[4])
        end
    end)
    btn:HookScript("OnLeave", function(self)
        if not ns.GetActiveTheme().useBlizzardChrome then
            local c = self:IsEnabled() and ns.GetActiveTheme().btnBgColor or ns.GetActiveTheme().btnActiveColor
            ApplySolidColor(self.customBg, c[1], c[2], c[3], c[4])
        end
    end)

    table.insert(themedButtons, btn)
    return btn
end

local function SwitchNoteScope(newScope)
    ForeverNotesCharDB = ForeverNotesCharDB or {}
    if newScope == "char" then
        ForeverNotesCharDB.activeScope = "char"
    elseif newScope == "help" then
        ForeverNotesCharDB.activeScope = "help"
    else
        ForeverNotesCharDB.activeScope = "shared"
    end
    ns.state.editingRowIdx = nil
    ns.state.targetSectionIdx = nil
    ns.state.draggingIdx = nil
    if addItemBox then addItemBox:SetText("") end
    if titleBox then titleBox:ClearFocus() end
    if noteEditBox then noteEditBox:ClearFocus() end
    if noteScroll then noteScroll:SetVerticalScroll(0) end
    if ns.SyncNoteHtmlOverlay then
        ns.SyncNoteHtmlOverlay()
    end
    if RefreshUI then
        RefreshUI()
    end
end

sharedScopeBtn:SetScript("OnClick", function()
    SwitchNoteScope("shared")
end)
sharedScopeBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L("TAB_SHARED_TT_TITLE"), 1, 0.82, 0)
    GameTooltip:AddLine(L("TAB_SHARED_TT_DESC"), 1, 1, 1, true)
    GameTooltip:Show()
end)
sharedScopeBtn:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

charScopeBtn:SetScript("OnClick", function()
    SwitchNoteScope("char")
end)
charScopeBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(GetCharacterTabLabel() .. " (" .. L("TAB_CHAR_TT_TITLE") .. ")", 1, 0.82, 0)
    GameTooltip:AddLine(L("TAB_CHAR_TT_DESC"), 1, 1, 1, true)
    GameTooltip:Show()
end)
charScopeBtn:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

helpScopeBtn:SetScript("OnClick", function()
    SwitchNoteScope("help")
end)
helpScopeBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L("TAB_HELP_TT_TITLE"), 1, 0.82, 0)
    GameTooltip:AddLine(L("TAB_HELP_TT_DESC"), 1, 1, 1, true)
    GameTooltip:Show()
end)
helpScopeBtn:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

-- Helper to skin InputBoxTemplate EditBoxes cleanly
local themedEditBoxes = {}
local function RegisterThemedEditBox(eb)
    local regions = {}
    for _, r in ipairs({ eb:GetRegions() }) do
        if r:GetObjectType() == "Texture" then
            table.insert(regions, r)
        end
    end
    eb.blizzTextures = regions

    local cBg = eb:CreateTexture(nil, "BACKGROUND", nil, -1)
    cBg:SetPoint("TOPLEFT", eb, "TOPLEFT", -3, -1)
    cBg:SetPoint("BOTTOMRIGHT", eb, "BOTTOMRIGHT", 1, 1)
    cBg:Hide()
    eb.customBg = cBg

    local cBorder = CreateFrame("Frame", nil, eb)
    cBorder:SetPoint("TOPLEFT", eb, "TOPLEFT", -4, 0)
    cBorder:SetPoint("BOTTOMRIGHT", eb, "BOTTOMRIGHT", 2, 0)
    ApplySafeBackdrop(cBorder, {
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    cBorder:Hide()
    eb.customBorder = cBorder

    table.insert(themedEditBoxes, eb)
    return eb
end

-- Two Creation Buttons at bottom of sidebar: "+ Note" & "+ Checklist"
local newNoteBtn = RegisterThemedButton(CreateFrame("Button", nil, frame, "UIPanelButtonTemplate"))
newNoteBtn:SetSize(74, 24)
newNoteBtn:SetPoint("BOTTOMLEFT", frame.InsetBg, "BOTTOMLEFT", 6, 6)
newNoteBtn:SetText(L("BTN_NEW_NOTE"))

local newCheckBtn = RegisterThemedButton(CreateFrame("Button", nil, frame, "UIPanelButtonTemplate"))
newCheckBtn:SetSize(77, 24)
newCheckBtn:SetPoint("LEFT", newNoteBtn, "RIGHT", 4, 0)
newCheckBtn:SetText(L("BTN_NEW_CHECKLIST"))

-- Top Bar inside Right Pane: Title Box + Progress Badge + Delete Tab
local MAX_TITLE_CHARS = 18

local function ClampTitleChars(str, maxChars)
    str = str or ""
    if str == "" then return "" end
    local count = 0
    local idx = 1
    local len = #str
    while idx <= len do
        local b = string.byte(str, idx)
        local charLen = 1
        if b >= 240 then
            charLen = 4
        elseif b >= 224 then
            charLen = 3
        elseif b >= 192 then
            charLen = 2
        end
        if count + 1 > maxChars then
            return string.sub(str, 1, idx - 1)
        end
        count = count + 1
        idx = idx + charLen
    end
    return str
end

local titleBox = RegisterThemedEditBox(CreateFrame("EditBox", nil, frame, "InputBoxTemplate"))
titleBox:SetSize(268, 24)
titleBox:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 14, -4)
titleBox:SetAutoFocus(false)
if titleBox.SetMaxLetters then
    titleBox:SetMaxLetters(MAX_TITLE_CHARS)
end

local progressText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
progressText:SetPoint("LEFT", titleBox, "RIGHT", 6, 0)
progressText:SetWidth(42)
progressText:SetJustifyH("CENTER")
progressText:SetText("")

local delTabBtn = RegisterThemedButton(CreateFrame("Button", nil, frame, "UIPanelButtonTemplate"))
delTabBtn:SetSize(46, 22)
delTabBtn:SetPoint("LEFT", progressText, "RIGHT", 4, 0)
delTabBtn:SetText(L("BTN_DELETE"))

-- Right Content Container
local contentArea = CreateFrame("Frame", nil, frame)
contentArea:SetPoint("TOPLEFT", titleBox, "BOTTOMLEFT", -6, -8)
contentArea:SetPoint("BOTTOMRIGHT", frame.InsetBg, "BOTTOMRIGHT", -6, 6)

local contentCustomBg = contentArea:CreateTexture(nil, "BACKGROUND", nil, -2)
contentCustomBg:SetAllPoints(contentArea)
contentCustomBg:Hide()

-- =========================================================================
-- VIEW 1: SIMPLE FREEFORM NOTE (with Hyperlink Hover & Click Preview)
-- =========================================================================
local noteView = CreateFrame("Frame", nil, contentArea)
noteView:SetAllPoints(contentArea)

local noteScroll = CreateFrame("ScrollFrame", "ForeverNotesFreeformScroll", noteView, "UIPanelScrollFrameTemplate")
noteScroll:SetPoint("TOPLEFT", noteView, "TOPLEFT", 4, -2)
noteScroll:SetPoint("BOTTOMRIGHT", noteView, "BOTTOMRIGHT", -24, 4)

-- Dedicated ScrollChild container ensures both noteEditBox and noteHtmlView are clipped and scrolled by noteScroll
local noteScrollChild = CreateFrame("Frame", nil, noteScroll)
noteScrollChild:SetWidth(345)
noteScrollChild:SetHeight(320)
noteScroll:SetScrollChild(noteScrollChild)

local noteEditBox = CreateFrame("EditBox", nil, noteScrollChild)
noteEditBox:SetPoint("TOPLEFT", noteScrollChild, "TOPLEFT", 0, 0)
noteEditBox:SetMultiLine(true)
noteEditBox:SetFontObject(ChatFontNormal)
noteEditBox:SetWidth(345)
noteEditBox:SetAutoFocus(false)
noteEditBox:EnableMouse(true)

-- Interactive SimpleHTML overlay shown when note contains hyperlinks and EditBox is not actively focused,
-- enabling full WoW tooltip hover and click support on items, spells, quests, and enchants inside notes!
local noteHtmlView = CreateFrame("SimpleHTML", nil, noteScrollChild)
noteHtmlView:SetPoint("TOPLEFT", noteScrollChild, "TOPLEFT", 0, 0)
noteHtmlView:SetWidth(345)
noteHtmlView:SetHeight(320)
noteHtmlView:SetFrameLevel(noteEditBox:GetFrameLevel() + 2)
noteHtmlView:SetHyperlinksEnabled(true)
noteHtmlView:EnableMouse(true)
noteHtmlView:Hide()

local noteLinkClicked = false

local function GetNoteViewportSize()
    local scrollW = noteScroll:GetWidth()
    local scrollH = noteScroll:GetHeight()
    local w = (scrollW and scrollW > 20) and math.floor(scrollW - 2) or 345
    local h = (scrollH and scrollH > 20) and math.floor(scrollH) or 320
    return w, h
end

local function UpdateNoteScrollChildSize()
    local scrollW, scrollH = GetNoteViewportSize()
    noteScrollChild:SetWidth(scrollW)
    noteEditBox:SetWidth(scrollW)

    local editH = noteEditBox:GetHeight() or 0
    local targetH = math.max(scrollH, editH + 20)

    if noteHtmlView:IsShown() then
        noteHtmlView:SetWidth(scrollW)
        local contentH = (noteHtmlView.GetContentHeight and noteHtmlView:GetContentHeight()) or 0
        local htmlTargetH = math.max(targetH, contentH + 20)
        if math.abs((noteHtmlView:GetHeight() or 0) - htmlTargetH) > 1 then
            noteHtmlView:SetHeight(htmlTargetH)
        end
        targetH = htmlTargetH
    end

    if math.abs((noteScrollChild:GetHeight() or 0) - targetH) > 1 then
        noteScrollChild:SetHeight(targetH)
    end
    if noteScroll.UpdateScrollChildRect then
        noteScroll:UpdateScrollChildRect()
    end
    if noteScroll.GetVerticalScroll and noteScroll.GetVerticalScrollRange then
        local curScroll = noteScroll:GetVerticalScroll() or 0
        local maxScroll = noteScroll:GetVerticalScrollRange() or 0
        if curScroll > maxScroll then
            noteScroll:SetVerticalScroll(math.max(0, maxScroll))
        end
    end
end

local function EscapeSimpleHtmlText(raw)
    local s = raw or ""
    s = string.gsub(s, "&", "&amp;")
    s = string.gsub(s, "<", "&lt;")
    s = string.gsub(s, ">", "&gt;")
    s = string.gsub(s, "\r\n", "\n")
    s = string.gsub(s, "\r", "\n")
    s = string.gsub(s, "\n", "<br/>")
    return s
end

SyncNoteHtmlOverlay = function()
    if not noteHtmlView or not noteEditBox then return end
    local text = noteEditBox:GetText() or ""
    local hasLinks = (string.find(text, "|H", 1, true) ~= nil)
    if hasLinks and not noteEditBox:HasFocus() and noteView:IsShown() then
        local fontObj = ns.GetActiveTheme().noteFont or ChatFontNormal
        if noteHtmlView.SetFontObject then
            noteHtmlView:SetFontObject("P", fontObj)
        end
        if fontObj and fontObj.GetFont and noteHtmlView.SetFont then
            local fontFile, fontHeight, fontFlags = fontObj:GetFont()
            if fontFile and fontHeight then
                noteHtmlView:SetFont("P", fontFile, fontHeight, fontFlags or "")
            end
        end
        if noteHtmlView.SetJustifyH then
            noteHtmlView:SetJustifyH("P", "LEFT")
        end
        if noteHtmlView.SetJustifyV then
            noteHtmlView:SetJustifyV("P", "TOP")
        end
        local sa = (ns.GetActiveTheme().shadowAlpha ~= nil) and ns.GetActiveTheme().shadowAlpha or 1
        if noteHtmlView.SetShadowColor then
            noteHtmlView:SetShadowColor("P", 0, 0, 0, sa)
        end
        if noteHtmlView.SetShadowOffset then
            if sa > 0 then
                noteHtmlView:SetShadowOffset("P", 1, -1)
            else
                noteHtmlView:SetShadowOffset("P", 0, 0)
            end
        end
        noteHtmlView:SetTextColor("P", ns.GetActiveTheme().noteBodyColor[1], ns.GetActiveTheme().noteBodyColor[2], ns.GetActiveTheme().noteBodyColor[3], 1.0)

        local scrollW, scrollH = GetNoteViewportSize()
        noteScrollChild:SetWidth(scrollW)
        noteEditBox:SetWidth(scrollW)
        noteHtmlView:SetWidth(scrollW)

        local html = "<html><body><p>" .. EscapeSimpleHtmlText(text) .. "</p></body></html>"
        local initialH = math.max(scrollH, (noteEditBox:GetHeight() or 0) + 20)
        noteHtmlView:SetHeight(initialH)
        noteHtmlView:SetText(html)
        noteEditBox:SetAlpha(0)
        noteHtmlView:Show()

        if noteHtmlView.GetContentHeight then
            local contentH = noteHtmlView:GetContentHeight() or 0
            if contentH + 20 > initialH then
                noteHtmlView:SetHeight(contentH + 20)
                noteHtmlView:SetText(html)
            end
        end
        UpdateNoteScrollChildSize()
    else
        noteHtmlView:Hide()
        noteEditBox:SetAlpha(1)
        UpdateNoteScrollChildSize()
    end
end
ns.SyncNoteHtmlOverlay = SyncNoteHtmlOverlay

noteHtmlView:SetScript("OnHyperlinkEnter", function(self, link, text)
    if not link or link == "" then return end
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    pcall(function()
        GameTooltip:SetHyperlink(link)
    end)
    GameTooltip:Show()
end)

noteHtmlView:SetScript("OnHyperlinkLeave", function()
    GameTooltip:Hide()
end)

noteHtmlView:SetScript("OnHyperlinkClick", function(self, link, text, button)
    noteLinkClicked = true
    if link and SetItemRef then
        SetItemRef(link, text, button)
    end
end)

noteHtmlView:SetScript("OnMouseUp", function(self, button)
    if noteLinkClicked then
        noteLinkClicked = false
        return
    end
    GameTooltip:Hide()
    noteHtmlView:Hide()
    noteEditBox:SetAlpha(1)
    noteEditBox:SetFocus()
end)

noteEditBox:SetScript("OnEditFocusGained", function()
    GameTooltip:Hide()
    noteHtmlView:Hide()
    noteEditBox:SetAlpha(1)
    UpdateNoteScrollChildSize()
end)

noteEditBox:SetScript("OnEditFocusLost", function()
    SyncNoteHtmlOverlay()
end)

noteEditBox:SetScript("OnSizeChanged", function()
    UpdateNoteScrollChildSize()
end)

noteEditBox:SetScript("OnCursorChanged", function(self, x, y, w, h)
    if not self:HasFocus() then return end
    UpdateNoteScrollChildSize()
    local scrollH = noteScroll:GetHeight() or 0
    if scrollH <= 0 then return end
    local curScroll = noteScroll:GetVerticalScroll() or 0
    local cursorTop = math.max(0, -(y or 0))
    local cursorBottom = cursorTop + (h or 14)
    if cursorTop < curScroll then
        noteScroll:SetVerticalScroll(cursorTop)
    elseif cursorBottom > (curScroll + scrollH) then
        local maxScroll = (noteScroll.GetVerticalScrollRange and noteScroll:GetVerticalScrollRange()) or 0
        noteScroll:SetVerticalScroll(math.min(maxScroll, cursorBottom - scrollH))
    end
end)

noteScroll:SetScript("OnSizeChanged", function()
    UpdateNoteScrollChildSize()
end)

noteScroll:EnableMouse(true)
noteScroll:SetScript("OnMouseDown", function()
    noteHtmlView:Hide()
    noteEditBox:SetAlpha(1)
    noteEditBox:SetFocus()
end)

noteEditBox:SetScript("OnTextChanged", function(self, userInput)
    if not userInput then
        SyncNoteHtmlOverlay()
        return
    end
    if GetActiveScope() == "help" then
        local store = GetActiveStore()
        local current = store.notes[store.selected]
        if current then
            self:SetText(current.body or "")
        end
        SyncNoteHtmlOverlay()
        return
    end
    local store = GetActiveStore()
    local current = store.notes[store.selected]
    if current then
        current.body = self:GetText()
    end
    UpdateNoteScrollChildSize()
end)

noteEditBox:SetScript("OnEscapePressed", function(self)
    self:ClearFocus()
    SyncNoteHtmlOverlay()
end)

-- =========================================================================
-- VIEW 2: MODERN UNIFIED CHECKLIST & HEADERS
-- =========================================================================
local checklistView = CreateFrame("Frame", nil, contentArea)
checklistView:SetAllPoints(contentArea)
checklistView:Hide()

local addItemBox = RegisterThemedEditBox(CreateFrame("EditBox", nil, checklistView, "InputBoxTemplate"))
addItemBox:SetSize(236, 22)
addItemBox:SetPoint("BOTTOMLEFT", checklistView, "BOTTOMLEFT", 8, 4)
addItemBox:SetAutoFocus(false)

local addEntryBtn = RegisterThemedButton(CreateFrame("Button", nil, checklistView, "UIPanelButtonTemplate"))
addEntryBtn:SetSize(64, 22)
addEntryBtn:SetPoint("LEFT", addItemBox, "RIGHT", 4, 0)
addEntryBtn:SetText(L("BTN_ADD"))

local clearCheckedBtn = RegisterThemedButton(CreateFrame("Button", nil, checklistView, "UIPanelButtonTemplate"))
clearCheckedBtn:SetSize(52, 22)
clearCheckedBtn:SetPoint("LEFT", addEntryBtn, "RIGHT", 3, 0)
clearCheckedBtn:SetText(L("BTN_CLEAN"))

local checkScroll = CreateFrame("ScrollFrame", "ForeverNotesCheckScroll", checklistView, "UIPanelScrollFrameTemplate")
checkScroll:SetPoint("TOPLEFT", checklistView, "TOPLEFT", 2, -2)
checkScroll:SetPoint("BOTTOMRIGHT", checklistView, "BOTTOMRIGHT", -24, 32)

local checkChild = CreateFrame("Frame", nil, checkScroll)
checkChild:SetWidth(350)
checkChild:SetHeight(1)
checkScroll:SetScrollChild(checkChild)

-- Helper: Extract first hyperlink from text for direct hover tooltip
local function ExtractFirstHyperlink(text)
    if not text or text == "" then return nil, nil end
    local s = string.find(text, "|c", 1, true) or string.find(text, "|H", 1, true)
    if not s then return nil, nil end
    local e = string.find(text, "|r", s, true)
    if not e then
        local hEnd = string.find(text, "|h", s, true)
        if hEnd then
            e = string.find(text, "|h", hEnd + 2, true)
            if e then e = e + 1 end
        end
    else
        e = e + 1
    end
    if not e then return nil, nil end
    local fullLink = string.sub(text, s, e)
    local hStart = string.find(fullLink, "|H", 1, true)
    local hMid = hStart and string.find(fullLink, "|h", hStart + 2, true)
    local hyper = (hStart and hMid) and string.sub(fullLink, hStart + 2, hMid - 1) or nil
    return hyper, fullLink
end

local function FormatDisplayWithIcon(text)
    if not text or text == "" then return "" end
    local hyper = ExtractFirstHyperlink(text)
    if hyper and GetItemIcon then
        local icon = GetItemIcon(hyper)
        if icon and not string.find(text, "|T", 1, true) then
            return "|T" .. icon .. ":15:15:0:0|t " .. text
        end
    end
    return text
end

-- Smart parser
local function ParseSmartInput(raw)
    local trimmed = string.gsub(raw or "", "^%s*(.-)%s*$", "%1")
    if trimmed == "" then return nil, nil end

    local headerText = string.match(trimmed, "^#+%s*(.+)$")
        or string.match(trimmed, "^:%s*(.+)$")
    if headerText then
        return "text", headerText
    end

    local strippedCheck = string.match(trimmed, "^%-%s+(.+)$")
        or string.match(trimmed, "^%*%s+(.+)$")
        or string.match(trimmed, "^%[%s*%]%s*(.+)$")
    if strippedCheck then
        return "check", strippedCheck
    end

    return "check", trimmed
end

-- Compute insertion index at the end of a targeted category header (just before the next header)
local function GetSectionEndInsertIndex(items, headerIdx)
    if not headerIdx or not items[headerIdx] or items[headerIdx].kind ~= "text" then
        return #items + 1
    end
    for i = headerIdx + 1, #items do
        if items[i].kind == "text" then
            return i
        end
    end
    return #items + 1
end

-- Modern Unified Row Pool (with dynamic multi-line row height & per-section '+' button)
local checkRows = {}
local rowLayoutBounds = {}

-- Drag-and-drop live reorder tracker (supports variable-height multi-line rows)
local dragWatcher = CreateFrame("Frame", nil, checkScroll)
dragWatcher:Hide()
dragWatcher:SetScript("OnUpdate", function()
    if not ns.state.draggingIdx then
        dragWatcher:Hide()
        return
    end
    if not IsMouseButtonDown("LeftButton") then
        ns.state.draggingIdx = nil
        dragWatcher:Hide()
        RefreshUI()
        return
    end

    local store = GetActiveStore()
    local current = store.notes[store.selected]
    if not current or not current.items then return end

    local _, cursorY = GetCursorPosition()
    local scale = checkChild:GetEffectiveScale()
    cursorY = cursorY / scale

    local topY = checkChild:GetTop()
    if not topY then return end

    local relY = topY - cursorY
    local targetIdx = #current.items
    for i = 1, #current.items do
        local b = rowLayoutBounds[i]
        if b then
            local midY = (b.top + b.bottom) * 0.5
            if relY <= midY then
                targetIdx = i
                break
            end
        end
    end
    if targetIdx < 1 then targetIdx = 1 end
    if targetIdx > #current.items then targetIdx = #current.items end

    if targetIdx ~= ns.state.draggingIdx then
        ns.state.editingRowIdx = nil
        if ns.state.targetSectionIdx == ns.state.draggingIdx then
            ns.state.targetSectionIdx = targetIdx
        elseif ns.state.targetSectionIdx then
            if ns.state.draggingIdx < ns.state.targetSectionIdx and targetIdx >= ns.state.targetSectionIdx then
                ns.state.targetSectionIdx = ns.state.targetSectionIdx - 1
            elseif ns.state.draggingIdx > ns.state.targetSectionIdx and targetIdx <= ns.state.targetSectionIdx then
                ns.state.targetSectionIdx = ns.state.targetSectionIdx + 1
            end
        end
        local moved = table.remove(current.items, ns.state.draggingIdx)
        table.insert(current.items, targetIdx, moved)
        ns.state.draggingIdx = targetIdx
        RefreshUI()
    end
end)

local function RenderUnifiedList(items)
    for _, row in ipairs(checkRows) do
        row:Hide()
    end
    for k in pairs(rowLayoutBounds) do
        rowLayoutBounds[k] = nil
    end

    if ns.state.targetSectionIdx and (not items[ns.state.targetSectionIdx] or items[ns.state.targetSectionIdx].kind ~= "text") then
        ns.state.targetSectionIdx = nil
    end

    local totalChecks, doneChecks = 0, 0
    for _, entry in ipairs(items) do
        if entry.kind ~= "text" then
            totalChecks = totalChecks + 1
            if entry.checked then
                doneChecks = doneChecks + 1
            end
        end
    end

    if totalChecks > 0 then
        local color = (doneChecks == totalChecks) and "|cff44ff44" or ("|c" .. ns.GetActiveTheme().headerHex)
        progressText:SetText(color .. doneChecks .. "/" .. totalChecks .. "|r")
    else
        progressText:SetText("")
    end

    local yOffset = -4
    for idx, entry in ipairs(items) do
        local row = checkRows[idx]
        if not row then
            row = CreateFrame("Frame", nil, checkChild)
            row:SetSize(346, 26)
            row:EnableMouse(true)

            local bg = row:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints(row)
            ApplySolidColor(bg, 1, 1, 1, 0.08)
            bg:Hide()
            row.bg = bg

            local line = row:CreateTexture(nil, "ARTWORK")
            line:SetHeight(1)
            line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 6, 1)
            line:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -6, 1)
            ApplySolidColor(line, 1, 0.82, 0, 0.35)
            line:Hide()
            row.divider = line

            local cb = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
            cb:SetSize(22, 22)
            cb:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -2)
            row.cb = cb

            local labelBtn = CreateFrame("Button", nil, row)
            labelBtn:SetHeight(24)
            local fs = labelBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            fs:SetPoint("TOPLEFT", labelBtn, "TOPLEFT", 0, -4)
            fs:SetJustifyH("LEFT")
            if fs.SetJustifyV then fs:SetJustifyV("TOP") end
            if fs.SetWordWrap then fs:SetWordWrap(true) end
            if fs.SetNonSpaceWrap then fs:SetNonSpaceWrap(true) end
            labelBtn.fs = fs
            row.labelBtn = labelBtn

            -- Delete button ('×')
            local delRowBtn = CreateFrame("Button", nil, row)
            delRowBtn:SetSize(22, 22)
            delRowBtn:SetPoint("TOPRIGHT", row, "TOPRIGHT", -2, -2)
            local delFs = delRowBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            delFs:SetPoint("CENTER", delRowBtn, "CENTER", 0, 0)
            delFs:SetText("|cff777777×|r")
            delRowBtn.fs = delFs
            row.delRowBtn = delRowBtn

            -- Section quick-add button ('+') shown on category headers
            local addSecBtn = CreateFrame("Button", nil, row)
            addSecBtn:SetSize(22, 22)
            addSecBtn:SetPoint("RIGHT", delRowBtn, "LEFT", 0, 0)
            local addSecFs = addSecBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            addSecFs:SetPoint("CENTER", addSecBtn, "CENTER", 0, 0)
            addSecFs:SetText("|cffffd100+|r")
            addSecBtn.fs = addSecFs
            addSecBtn:Hide()
            row.addSecBtn = addSecBtn

            local function UpdateRowHoverVisuals(hovered)
                if ns.state.draggingIdx == row.itemIdx or ns.state.targetSectionIdx == row.itemIdx then
                    row.bg:Show()
                elseif hovered or row:IsMouseOver() then
                    row.bg:Show()
                else
                    row.bg:Hide()
                end

                if delRowBtn:IsMouseOver() then
                    delRowBtn.fs:SetText("|cffff4444×|r")
                elseif hovered or row:IsMouseOver() then
                    delRowBtn.fs:SetText("|c" .. ns.GetActiveTheme().textHex .. "×|r")
                else
                    delRowBtn.fs:SetText("|c" .. ns.GetActiveTheme().checkedHex .. "×|r")
                end

                if addSecBtn:IsShown() then
                    if ns.state.targetSectionIdx == row.itemIdx then
                        addSecBtn.fs:SetText("|cff22cc44+|r")
                    elseif addSecBtn:IsMouseOver() then
                        addSecBtn.fs:SetText("|c" .. ns.GetActiveTheme().textHex .. "+|r")
                    else
                        addSecBtn.fs:SetText("|c" .. ns.GetActiveTheme().headerHex .. "+|r")
                    end
                end
            end
            row.UpdateHover = UpdateRowHoverVisuals

            row:SetScript("OnEnter", function() UpdateRowHoverVisuals(true) end)
            row:SetScript("OnLeave", function() UpdateRowHoverVisuals(false) end)

            cb:SetScript("OnEnter", function() UpdateRowHoverVisuals(true) end)
            cb:SetScript("OnLeave", function() UpdateRowHoverVisuals(false) end)

            delRowBtn:SetScript("OnEnter", function() UpdateRowHoverVisuals(true) end)
            delRowBtn:SetScript("OnLeave", function() UpdateRowHoverVisuals(false) end)

            addSecBtn:SetScript("OnEnter", function(self)
                UpdateRowHoverVisuals(true)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(L("CAT_ADD_TT_TITLE"), 1, 0.82, 0)
                GameTooltip:AddLine(L("CAT_ADD_TT_DESC"), 1, 1, 1, true)
                GameTooltip:Show()
            end)
            addSecBtn:SetScript("OnLeave", function()
                UpdateRowHoverVisuals(false)
                GameTooltip:Hide()
            end)

            checkRows[idx] = row
        end

        row.itemIdx = idx
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", checkChild, "TOPLEFT", 2, yOffset)

        -- Sync row font, base vertex color, shadow, and divider color with active theme
        ApplyFontStringTheme(row.labelBtn.fs, ns.GetActiveTheme().rowFont)
        row.labelBtn.fs:SetTextColor(1.0, 1.0, 1.0, 1.0)
        ApplySolidColor(row.divider, ns.GetActiveTheme().accentColor[1], ns.GetActiveTheme().accentColor[2], ns.GetActiveTheme().accentColor[3], 0.45)

        local isTextLine = (entry.kind == "text")
        local isTargetedSection = (isTextLine and ns.state.targetSectionIdx == idx)
        row.labelBtn:ClearAllPoints()

        if ns.state.draggingIdx == idx then
            ApplySolidColor(row.bg, ns.GetActiveTheme().rowDragColor[1], ns.GetActiveTheme().rowDragColor[2], ns.GetActiveTheme().rowDragColor[3], ns.GetActiveTheme().rowDragColor[4])
        elseif isTargetedSection then
            ApplySolidColor(row.bg, ns.GetActiveTheme().rowTargetColor[1], ns.GetActiveTheme().rowTargetColor[2], ns.GetActiveTheme().rowTargetColor[3], ns.GetActiveTheme().rowTargetColor[4])
        else
            ApplySolidColor(row.bg, ns.GetActiveTheme().rowHoverColor[1], ns.GetActiveTheme().rowHoverColor[2], ns.GetActiveTheme().rowHoverColor[3], ns.GetActiveTheme().rowHoverColor[4])
        end

        local availTextWidth
        if isTextLine then
            row.cb:Hide()
            row.divider:Show()
            row.addSecBtn:Show()
            row.labelBtn:SetPoint("TOPLEFT", row, "TOPLEFT", 6, 0)
            row.labelBtn:SetPoint("TOPRIGHT", row.addSecBtn, "TOPLEFT", -2, 0)
            -- Row width 346: left 6 + addSecBtn 22 + delRowBtn 22 + right 2 + gap 2 = 54
            availTextWidth = 292

            row.addSecBtn:SetScript("OnClick", function()
                ns.state.editingRowIdx = nil
                if ns.state.targetSectionIdx == idx then
                    ns.state.targetSectionIdx = nil
                else
                    ns.state.targetSectionIdx = idx
                    addItemBox:SetFocus()
                end
                RefreshUI()
            end)
        else
            row.cb:Show()
            row.divider:Hide()
            row.addSecBtn:Hide()
            row.cb:SetChecked(entry.checked and true or false)
            row.cb:SetScript("OnClick", function(self)
                entry.checked = self:GetChecked() and true or false
                RefreshUI()
            end)
            row.labelBtn:SetPoint("TOPLEFT", row.cb, "TOPRIGHT", 4, 2)
            row.labelBtn:SetPoint("TOPRIGHT", row.delRowBtn, "TOPLEFT", -2, 0)
            -- Row width 346: left 4 + cb 22 + gap 4 + delRowBtn 22 + right 2 + gap 2 = 56
            availTextWidth = 290
        end

        row.UpdateHover(false)

        local displayText = FormatDisplayWithIcon(entry.text or "")
        row.labelBtn.fs:SetWidth(availTextWidth)
        if row.labelBtn.fs.SetHeight then
            row.labelBtn.fs:SetHeight(0)
        end
        if row.labelBtn.fs.SetWordWrap then
            row.labelBtn.fs:SetWordWrap(true)
        end
        if row.labelBtn.fs.SetNonSpaceWrap then
            row.labelBtn.fs:SetNonSpaceWrap(true)
        end

        if ns.state.editingRowIdx == idx then
            row.labelBtn.fs:SetText("|cff22bb44> " .. displayText .. "|r")
        elseif isTargetedSection then
            row.labelBtn.fs:SetText("|cff22bb44+ " .. displayText .. "|r")
        elseif isTextLine then
            row.labelBtn.fs:SetText("|c" .. ns.GetActiveTheme().headerHex .. displayText .. "|r")
        elseif entry.checked then
            row.labelBtn.fs:SetText("|c" .. ns.GetActiveTheme().checkedHex .. displayText .. "|r")
        else
            row.labelBtn.fs:SetText("|c" .. ns.GetActiveTheme().textHex .. displayText .. "|r")
        end

        -- Measure wrapped multi-line height and expand row + labelBtn so long text never clips or overlaps
        local measuredTextH = (row.labelBtn.fs.GetStringHeight and row.labelBtn.fs:GetStringHeight()) or 14
        if not measuredTextH or measuredTextH < 14 then
            measuredTextH = 14
        end
        local rowHeight = math.max(26, math.ceil(measuredTextH) + 10)
        row:SetHeight(rowHeight)
        row.labelBtn:SetHeight(rowHeight - 2)

        local rowTop = math.abs(yOffset)
        local rowBottom = rowTop + rowHeight
        rowLayoutBounds[idx] = { top = rowTop, bottom = rowBottom }
        yOffset = yOffset - (rowHeight + 2)

        local hyper, fullLink = ExtractFirstHyperlink(entry.text or "")

        row.labelBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row.labelBtn:RegisterForDrag("LeftButton")

        row.labelBtn:SetScript("OnDragStart", function()
            ns.state.draggingIdx = idx
            GameTooltip:Hide()
            dragWatcher:Show()
        end)

        row.labelBtn:SetScript("OnEnter", function(self)
            row.UpdateHover(true)
            if hyper and not ns.state.draggingIdx then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                pcall(function()
                    GameTooltip:SetHyperlink(hyper)
                end)
                GameTooltip:Show()
            end
        end)

        row.labelBtn:SetScript("OnLeave", function()
            row.UpdateHover(false)
            GameTooltip:Hide()
        end)

        row.labelBtn:SetScript("OnClick", function(_, button)
            if button == "RightButton" then
                entry.kind = (entry.kind == "text") and "check" or "text"
                if entry.kind == "check" then
                    entry.checked = (entry.checked == nil) and false or entry.checked
                    if ns.state.targetSectionIdx == idx then
                        ns.state.targetSectionIdx = nil
                    end
                end
                RefreshUI()
            elseif hyper and (IsShiftKeyDown() or IsControlKeyDown() or IsAltKeyDown()) then
                SetItemRef(hyper, fullLink, button)
            else
                local textToEdit = entry.text or ""
                ns.state.editingRowIdx = idx
                RefreshUI()
                addItemBox:SetText(textToEdit)
                if addItemBox.SetCursorPosition then
                    addItemBox:SetCursorPosition(#textToEdit)
                end
                addItemBox:SetFocus()
                addItemBox:HighlightText()
            end
        end)

        row.delRowBtn:SetScript("OnClick", function()
            ns.state.editingRowIdx = nil
            ns.state.draggingIdx = nil
            if ns.state.targetSectionIdx == idx then
                ns.state.targetSectionIdx = nil
            elseif ns.state.targetSectionIdx and idx < ns.state.targetSectionIdx then
                ns.state.targetSectionIdx = ns.state.targetSectionIdx - 1
            end
            table.remove(items, idx)
            GameTooltip:Hide()
            RefreshUI()
        end)

        row:Show()
    end

    if addEntryBtn then
        if ns.state.editingRowIdx and items[ns.state.editingRowIdx] then
            addEntryBtn:SetText("OK")
        else
            addEntryBtn:SetText(L("BTN_ADD"))
        end
    end

    checkChild:SetHeight(math.max(20, math.abs(yOffset) + 6))
end

-- Save or add entry from the single smart input bar
local function CommitSmartInput(rawText)
    local kind, cleanText = ParseSmartInput(rawText)
    if not cleanText then
        ns.state.editingRowIdx = nil
        RefreshUI()
        return
    end

    local store = GetActiveStore()
    local current = store.notes[store.selected]
    if not current then return end
    current.items = current.items or {}

    if ns.state.editingRowIdx and current.items[ns.state.editingRowIdx] then
        local existing = current.items[ns.state.editingRowIdx]
        local explicitHeader = string.match(rawText or "", "^%s*[#:]")
        local explicitCheck = string.match(rawText or "", "^%s*[%-%*]") or string.match(rawText or "", "^%s*%[")
        if explicitHeader or explicitCheck then
            existing.kind = kind
        end
        existing.text = cleanText
        ns.state.editingRowIdx = nil
    else
        local newEntry = {
            kind = kind,
            text = cleanText,
            checked = (kind == "check") and false or nil
        }

        if kind == "text" then
            table.insert(current.items, newEntry)
            ns.state.targetSectionIdx = #current.items
        elseif ns.state.targetSectionIdx and current.items[ns.state.targetSectionIdx] then
            local insertPos = GetSectionEndInsertIndex(current.items, ns.state.targetSectionIdx)
            table.insert(current.items, insertPos, newEntry)
        else
            table.insert(current.items, newEntry)
        end
    end

    addItemBox:SetText("")
    RefreshUI()
end

addEntryBtn:SetScript("OnClick", function()
    CommitSmartInput(addItemBox:GetText())
end)

addItemBox:SetScript("OnEnterPressed", function(self)
    CommitSmartInput(self:GetText())
end)

addItemBox:SetScript("OnEscapePressed", function(self)
    ns.state.editingRowIdx = nil
    ns.state.targetSectionIdx = nil
    self:SetText("")
    self:ClearFocus()
    RefreshUI()
end)

-- Clean: removes all checked checkboxes
clearCheckedBtn:SetScript("OnClick", function()
    local store = GetActiveStore()
    local current = store.notes[store.selected]
    if not current or not current.items then return end
    for i = #current.items, 1, -1 do
        if current.items[i].kind ~= "text" and current.items[i].checked then
            if ns.state.targetSectionIdx and i < ns.state.targetSectionIdx then
                ns.state.targetSectionIdx = ns.state.targetSectionIdx - 1
            end
            table.remove(current.items, i)
        end
    end
    ns.state.editingRowIdx = nil
    RefreshUI()
end)

-- Shift-Click Item Insertion (using secure post-hooks to prevent Blizzard ChatFrameEditBox taint)
local lastInsertedLink = nil
local lastInsertedTime = 0

local function IsChatInputActive()
    if ChatFrameUtil and type(ChatFrameUtil.GetActiveWindow) == "function" and ChatFrameUtil.GetActiveWindow() then
        return true
    end
    if ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() then
        return true
    end
    if ChatFrameEditBox and ChatFrameEditBox:IsShown() then
        return true
    end
    if GetCurrentKeyBoardFocus then
        local focused = GetCurrentKeyBoardFocus()
        if focused and focused ~= addItemBox and focused ~= noteEditBox and focused ~= titleBox then
            return true
        end
    end
    return false
end

local function InsertLinkIntoNote(link)
    if not link or link == "" then return false end
    if issecretvalue and issecretvalue(link) then return false end
    if GetActiveScope() == "help" then return false end
    if not frame:IsShown() or IsChatInputActive() then return false end

    -- Deduplicate when multiple Blizzard link hooks fire for the same Shift-click
    local now = (GetTime and GetTime()) or 0
    if lastInsertedLink == link and (now - lastInsertedTime) < 0.08 then
        return true
    end

    local store = GetActiveStore()
    local current = store.notes[store.selected]
    if not current then return false end

    lastInsertedLink = link
    lastInsertedTime = now

    if current.kind == "checklist" then
        if addItemBox:HasFocus() then
            addItemBox:Insert(link)
        else
            current.items = current.items or {}
            local newEntry = { kind = "check", text = link, checked = false }
            if ns.state.targetSectionIdx and current.items[ns.state.targetSectionIdx] then
                local insertPos = GetSectionEndInsertIndex(current.items, ns.state.targetSectionIdx)
                table.insert(current.items, insertPos, newEntry)
            else
                table.insert(current.items, newEntry)
            end
            RefreshUI()
        end
        return true
    else
        local wasFocused = noteEditBox:HasFocus()
        if noteHtmlView then
            noteHtmlView:Hide()
            noteEditBox:SetAlpha(1)
        end
        noteEditBox:SetFocus()
        noteEditBox:Insert(link)
        current.body = noteEditBox:GetText()
        if not wasFocused then
            noteEditBox:ClearFocus()
            if SyncNoteHtmlOverlay then
                SyncNoteHtmlOverlay()
            end
        end
        return true
    end
end

local function BuildSafeQuestLink(questID)
    if not questID or type(questID) ~= "number" or questID <= 0 then return nil end
    if type(GetQuestLink) == "function" then
        local qLink = GetQuestLink(questID)
        if qLink and qLink ~= "" then
            return qLink
        end
    end
    if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
        local title = C_QuestLog.GetTitleForQuestID(questID)
        if title and title ~= "" then
            return "|cffffff00|Hquest:" .. questID .. ":-1|h[" .. title .. "]|h|r"
        end
    end
    return nil
end

if type(hooksecurefunc) == "function" then
    -- Modern WoW (11.0 / 12.0+): ChatFrameUtil.InsertLink handles items, spells, recipes, achievements, and quests
    if ChatFrameUtil and type(ChatFrameUtil.InsertLink) == "function" then
        hooksecurefunc(ChatFrameUtil, "InsertLink", function(link)
            InsertLinkIntoNote(link)
        end)
    end
    if type(ChatEdit_InsertLink) == "function" then
        hooksecurefunc("ChatEdit_InsertLink", function(link)
            InsertLinkIntoNote(link)
        end)
    end
    if type(ChatFrameEditBox_InsertLink) == "function" then
        hooksecurefunc("ChatFrameEditBox_InsertLink", function(link)
            InsertLinkIntoNote(link)
        end)
    end
    if type(HandleModifiedItemClick) == "function" then
        hooksecurefunc("HandleModifiedItemClick", function(link)
            if IsShiftKeyDown() then
                InsertLinkIntoNote(link)
            end
        end)
    end
    if type(ContainerFrameItemButton_OnModifiedClick) == "function" then
        hooksecurefunc("ContainerFrameItemButton_OnModifiedClick", function(self)
            if IsShiftKeyDown() and frame:IsShown() and not IsChatInputActive() then
                local bag = self:GetParent() and self:GetParent():GetID()
                local slot = self:GetID()
                local link = (C_Container and C_Container.GetContainerItemLink and bag and slot)
                    and C_Container.GetContainerItemLink(bag, slot)
                    or (GetContainerItemLink and bag and slot and GetContainerItemLink(bag, slot))
                if link then
                    InsertLinkIntoNote(link)
                end
            end
        end)
    end
    -- Quest Log Shift-Click fallback (Retail QuestMapLogTitleButton_OnClick & Classic QuestLogTitleButton_OnClick)
    if type(QuestMapLogTitleButton_OnClick) == "function" then
        hooksecurefunc("QuestMapLogTitleButton_OnClick", function(self)
            if IsShiftKeyDown() and frame:IsShown() and not IsChatInputActive() then
                local qID = self and (self.questID or (self.info and self.info.questID))
                local qLink = BuildSafeQuestLink(qID)
                if qLink then
                    InsertLinkIntoNote(qLink)
                end
            end
        end)
    end
    if type(QuestLogTitleButton_OnClick) == "function" then
        hooksecurefunc("QuestLogTitleButton_OnClick", function(self)
            if IsShiftKeyDown() and frame:IsShown() and not IsChatInputActive() then
                local idx = self and self:GetID()
                if idx and GetQuestLogSelection and GetQuestLink then
                    local qLink = GetQuestLink(idx)
                    if qLink then
                        InsertLinkIntoNote(qLink)
                    end
                end
            end
        end)
    end
end

-- =========================================================================
-- THEME APPLICATION ENGINE
-- =========================================================================
local tabButtons = {}

local function ApplyButtonTheme(btn, isSelected)
    local fs = btn:GetFontString()
    if ns.GetActiveTheme().useBlizzardChrome then
        for _, r in ipairs(btn.blizzTextures) do r:Show() end
        btn.customBg:Hide()
        btn.customBorder:Hide()
        btn:SetNormalFontObject(GameFontNormal)
        btn:SetDisabledFontObject(GameFontDisable)
        if fs then
            ApplyFontStringTheme(fs, isSelected and GameFontDisable or GameFontNormal, 1)
            if isSelected then
                fs:SetTextColor(0.55, 0.55, 0.55, 1.0)
            else
                fs:SetTextColor(1.0, 0.82, 0.0, 1.0)
            end
        end
    else
        for _, r in ipairs(btn.blizzTextures) do r:Hide() end
        btn.customBg:Show()
        btn.customBorder:Show()
        SetSafeBackdropBorderColor(
            btn.customBorder,
            ns.GetActiveTheme().btnBorderColor[1],
            ns.GetActiveTheme().btnBorderColor[2],
            ns.GetActiveTheme().btnBorderColor[3],
            ns.GetActiveTheme().btnBorderColor[4]
        )
        local c = isSelected and ns.GetActiveTheme().btnActiveColor or ns.GetActiveTheme().btnBgColor
        ApplySolidColor(btn.customBg, c[1], c[2], c[3], c[4])
        if fs then
            ApplyFontStringTheme(fs, GameFontNormal)
            if isSelected then
                fs:SetTextColor(ns.GetActiveTheme().accentColor[1], ns.GetActiveTheme().accentColor[2], ns.GetActiveTheme().accentColor[3], 1)
            else
                fs:SetTextColor(ns.GetActiveTheme().btnTextColor[1], ns.GetActiveTheme().btnTextColor[2], ns.GetActiveTheme().btnTextColor[3], 1)
            end
        end
    end
end

ApplyLanguage = function(langCode, silent)
    local resolved = ResolveLanguageCode(langCode) or DetectDefaultLanguage()
    ns.SetActiveLanguage(resolved)
    if ForeverNotesDB then
        ForeverNotesDB.language = resolved
    end

    newNoteBtn:SetText(L("BTN_NEW_NOTE"))
    newCheckBtn:SetText(L("BTN_NEW_CHECKLIST"))
    delTabBtn:SetText(L("BTN_DELETE"))
    addEntryBtn:SetText(L("BTN_ADD"))
    clearCheckedBtn:SetText(L("BTN_CLEAN"))

    RebuildMainMenu()
    RefreshThemeSubMenuSelection()
    RefreshLangSubMenuSelection()

    if RefreshUI then
        RefreshUI()
    end

    if not silent and DEFAULT_CHAT_FRAME then
        local resMeta = LANG_META[resolved] or LANG_META.en
        local langName = L(resMeta.nameKey)
        DEFAULT_CHAT_FRAME:AddMessage(L("SLASH_LANG_APPLIED") .. langName .. "|r")
    end
end

ApplyTheme = function(themeIdx)
    local resolved = ResolveThemeIndex(themeIdx)
    ns.SetActiveTheme(THEMES[resolved] or THEMES[0])

    if ns.GetActiveTheme().useBlizzardChrome then
        for _, r in ipairs(blizzardChromeRegions) do r:Show() end
        for _, r in ipairs(sidebarRegions) do r:Show() end
        customMainBg:Hide()
        sidebarCustomBg:Hide()
        contentCustomBg:Hide()
        frame.TitleText:SetTextColor(1.0, 0.82, 0.0, 1.0)
    else
        for _, r in ipairs(blizzardChromeRegions) do r:Hide() end
        for _, r in ipairs(sidebarRegions) do r:Hide() end

        customMainBg:Show()
        ApplySolidColor(customMainFill, ns.GetActiveTheme().bgColor[1], ns.GetActiveTheme().bgColor[2], ns.GetActiveTheme().bgColor[3], ns.GetActiveTheme().bgColor[4])

        if ns.GetActiveTheme().bgTexture then
            customMainArt:SetTexture(ns.GetActiveTheme().bgTexture)
            if ns.GetActiveTheme().bgTexCoord then
                customMainArt:SetTexCoord(unpack(ns.GetActiveTheme().bgTexCoord))
            else
                customMainArt:SetTexCoord(0, 1, 0, 1)
            end
            customMainArt:SetVertexColor(unpack(ns.GetActiveTheme().bgVertex))
            customMainArt:Show()
        else
            customMainArt:Hide()
        end

        ApplySafeBackdrop(
            customMainBg,
            {
                edgeFile = ns.GetActiveTheme().edgeFile,
                edgeSize = ns.GetActiveTheme().edgeSize,
            },
            ns.GetActiveTheme().borderColor[1],
            ns.GetActiveTheme().borderColor[2],
            ns.GetActiveTheme().borderColor[3],
            ns.GetActiveTheme().borderColor[4]
        )

        ApplySolidColor(customHeaderBar, ns.GetActiveTheme().headerBgColor[1], ns.GetActiveTheme().headerBgColor[2], ns.GetActiveTheme().headerBgColor[3], ns.GetActiveTheme().headerBgColor[4])
        ApplySolidColor(customHeaderLine, ns.GetActiveTheme().borderColor[1], ns.GetActiveTheme().borderColor[2], ns.GetActiveTheme().borderColor[3], 0.85)

        sidebarCustomBg:Show()
        ApplySolidColor(sidebarCustomBg, ns.GetActiveTheme().sidebarBgColor[1], ns.GetActiveTheme().sidebarBgColor[2], ns.GetActiveTheme().sidebarBgColor[3], ns.GetActiveTheme().sidebarBgColor[4])

        contentCustomBg:Show()
        ApplySolidColor(contentCustomBg, ns.GetActiveTheme().sidebarBgColor[1], ns.GetActiveTheme().sidebarBgColor[2], ns.GetActiveTheme().sidebarBgColor[3], 0.45)

        frame.TitleText:SetTextColor(ns.GetActiveTheme().titleColor[1], ns.GetActiveTheme().titleColor[2], ns.GetActiveTheme().titleColor[3], 1.0)
    end

    -- Header Settings gear icon tint & top-left scope icon tabs
    settingsIcon:SetVertexColor(0.92, 0.92, 0.92, 0.95)
    UpdateHeaderScopeTabsVisual()

    -- Action buttons
    for _, btn in ipairs(themedButtons) do
        ApplyButtonTheme(btn, false)
    end

    -- EditBoxes
    for _, eb in ipairs(themedEditBoxes) do
        if ns.GetActiveTheme().useBlizzardChrome then
            for _, r in ipairs(eb.blizzTextures) do r:Show() end
            eb.customBg:Hide()
            eb.customBorder:Hide()
            eb:SetTextColor(1, 1, 1, 1)
        else
            for _, r in ipairs(eb.blizzTextures) do r:Hide() end
            eb.customBg:Show()
            eb.customBorder:Show()
            ApplySolidColor(eb.customBg, ns.GetActiveTheme().inputBgColor[1], ns.GetActiveTheme().inputBgColor[2], ns.GetActiveTheme().inputBgColor[3], ns.GetActiveTheme().inputBgColor[4])
            SetSafeBackdropBorderColor(
                eb.customBorder,
                ns.GetActiveTheme().inputBorderColor[1],
                ns.GetActiveTheme().inputBorderColor[2],
                ns.GetActiveTheme().inputBorderColor[3],
                ns.GetActiveTheme().inputBorderColor[4]
            )
            eb:SetTextColor(ns.GetActiveTheme().textColor[1], ns.GetActiveTheme().textColor[2], ns.GetActiveTheme().textColor[3], 1.0)
        end
    end

    -- Note editor & title font, shadow, and text color
    ApplyFontStringTheme(frame.TitleText, GameFontNormal)
    if ns.GetActiveTheme().useBlizzardChrome then
        frame.TitleText:SetTextColor(1.0, 0.82, 0.0, 1.0)
    else
        frame.TitleText:SetTextColor(ns.GetActiveTheme().titleColor[1], ns.GetActiveTheme().titleColor[2], ns.GetActiveTheme().titleColor[3], 1.0)
    end

    ApplyFontStringTheme(noteEditBox, ns.GetActiveTheme().noteFont)
    noteEditBox:SetTextColor(ns.GetActiveTheme().noteBodyColor[1], ns.GetActiveTheme().noteBodyColor[2], ns.GetActiveTheme().noteBodyColor[3], 1.0)
    -- Force EditBox glyph & color cache refresh on theme switch
    local curNoteBody = noteEditBox:GetText()
    if curNoteBody and curNoteBody ~= "" then
        noteEditBox:SetText("")
        noteEditBox:SetText(curNoteBody)
    end
    for _, eb in ipairs(themedEditBoxes) do
        ApplyFontStringTheme(eb, ChatFontNormal)
        if ns.GetActiveTheme().useBlizzardChrome then
            eb:SetTextColor(1.0, 1.0, 1.0, 1.0)
        else
            eb:SetTextColor(ns.GetActiveTheme().textColor[1], ns.GetActiveTheme().textColor[2], ns.GetActiveTheme().textColor[3], 1.0)
        end
        local curEbText = eb:GetText()
        if curEbText and curEbText ~= "" then
            eb:SetText("")
            eb:SetText(curEbText)
        end
    end

    -- Skin popup menus (mainMenu, themeSubMenu, langSubMenu) to match activeTheme
    local popupSpecs = {
        { frame = mainMenu, bg = mainMenuBg, art = mainMenuArt },
        { frame = themeSubMenu, bg = themeSubBg, art = themeSubArt },
        { frame = langSubMenu, bg = langSubBg, art = langSubArt },
    }
    for _, spec in ipairs(popupSpecs) do
        ApplySolidColor(spec.bg, ns.GetActiveTheme().bgColor[1], ns.GetActiveTheme().bgColor[2], ns.GetActiveTheme().bgColor[3], math.max(0.95, ns.GetActiveTheme().bgColor[4]))
        if ns.GetActiveTheme().bgTexture then
            spec.art:SetTexture(ns.GetActiveTheme().bgTexture)
            if ns.GetActiveTheme().bgTexCoord then
                spec.art:SetTexCoord(unpack(ns.GetActiveTheme().bgTexCoord))
            else
                spec.art:SetTexCoord(0, 1, 0, 1)
            end
            spec.art:SetVertexColor(unpack(ns.GetActiveTheme().bgVertex))
            spec.art:Show()
        else
            spec.art:Hide()
        end
        ApplySafeBackdrop(
            spec.frame,
            {
                edgeFile = ns.GetActiveTheme().edgeFile,
                edgeSize = ns.GetActiveTheme().edgeSize,
            },
            ns.GetActiveTheme().borderColor[1],
            ns.GetActiveTheme().borderColor[2],
            ns.GetActiveTheme().borderColor[3],
            ns.GetActiveTheme().borderColor[4]
        )
    end
    RebuildMainMenu()
    RefreshThemeSubMenuSelection()
    RefreshLangSubMenuSelection()

    if RefreshUI then
        RefreshUI()
    end
end

-- =========================================================================
-- SIDEBAR & FULL UI REFRESH
-- =========================================================================
RefreshUI = function()
    local store = GetActiveStore()
    local notes = store.notes
    local sel = store.selected

    ApplyPlayerRaceFaceIcon(charScopeBtn.icon)
    UpdateHeaderScopeTabsVisual()

    for _, btn in ipairs(tabButtons) do
        btn:Hide()
    end

    for i, note in ipairs(notes) do
        local btn = tabButtons[i]
        if not btn then
            btn = RegisterThemedButton(CreateFrame("Button", nil, sidebar, "UIPanelButtonTemplate"))
            btn:SetSize(141, 24)
            btn:SetPoint("TOP", sidebar, "TOP", 0, -6 - (i - 1) * 26)
            local fs = btn:GetFontString()
            if fs then
                fs:SetWidth(127)
                if fs.SetWordWrap then fs:SetWordWrap(false) end
                if fs.SetNonSpaceWrap then fs:SetNonSpaceWrap(false) end
            end
            tabButtons[i] = btn
        end

        local rawTitle = (note.title ~= "" and note.title) or L("UNTITLED")
        btn:SetText(ClampTitleChars(rawTitle, MAX_TITLE_CHARS))
        if i == sel then
            btn:Disable()
            ApplyButtonTheme(btn, true)
        else
            btn:Enable()
            ApplyButtonTheme(btn, false)
        end

        btn:SetScript("OnClick", function()
            ns.state.editingRowIdx = nil
            ns.state.targetSectionIdx = nil
            ns.state.draggingIdx = nil
            addItemBox:SetText("")
            store.selected = i
            noteScroll:SetVerticalScroll(0)
            RefreshUI()
        end)
        btn:Show()
    end

    local isHelpScope = (GetActiveScope() == "help")
    if isHelpScope then
        delTabBtn:Hide()
        newNoteBtn:Disable()
        newCheckBtn:Disable()
        ApplyButtonTheme(newNoteBtn, true)
        ApplyButtonTheme(newCheckBtn, true)
        titleBox:EnableMouse(false)
        titleBox:ClearFocus()
    else
        delTabBtn:Show()
        newNoteBtn:Enable()
        newCheckBtn:Enable()
        ApplyButtonTheme(newNoteBtn, false)
        ApplyButtonTheme(newCheckBtn, false)
        titleBox:EnableMouse(true)
    end

    local current = notes[sel]
    if current then
        current.kind = current.kind or "note"
        current.body = current.body or ""
        current.items = current.items or {}

        titleBox:SetText(current.title or "")

        if current.kind == "checklist" then
            noteView:Hide()
            checklistView:Show()
            RenderUnifiedList(current.items)
        else
            progressText:SetText("")
            checklistView:Hide()
            noteView:Show()
            ApplyFontStringTheme(noteEditBox, ns.GetActiveTheme().noteFont)
            noteEditBox:SetTextColor(ns.GetActiveTheme().noteBodyColor[1], ns.GetActiveTheme().noteBodyColor[2], ns.GetActiveTheme().noteBodyColor[3], 1.0)
            noteEditBox:SetText(current.body)
            if SyncNoteHtmlOverlay then
                SyncNoteHtmlOverlay()
            end
        end
    end
end

-- Auto-save title edits
titleBox:SetScript("OnTextChanged", function(self, userInput)
    if not userInput then return end
    if GetActiveScope() == "help" then
        local store = GetActiveStore()
        local current = store.notes[store.selected]
        if current then
            self:SetText(current.title or "")
        end
        return
    end
    local store = GetActiveStore()
    local current = store.notes[store.selected]
    if current then
        local raw = self:GetText() or ""
        local clamped = ClampTitleChars(raw, MAX_TITLE_CHARS)
        if clamped ~= raw then
            self:SetText(clamped)
            if self.SetCursorPosition then
                self:SetCursorPosition(#clamped)
            end
        end
        current.title = clamped
        local btn = tabButtons[store.selected]
        if btn then
            btn:SetText(current.title ~= "" and current.title or L("UNTITLED"))
        end
    end
end)

titleBox:SetScript("OnEnterPressed", function(self)
    self:ClearFocus()
    local store = GetActiveStore()
    local current = store.notes[store.selected]
    if current and current.kind == "checklist" then
        addItemBox:SetFocus()
    else
        noteEditBox:SetFocus()
    end
end)

-- Create "+ Note" or "+ Checklist" inside active scope (Shared or Character)
newNoteBtn:SetScript("OnClick", function()
    local store = GetActiveStore()
    local count = #store.notes + 1
    table.insert(store.notes, {
        title = L("DEFAULT_NOTE_PREFIX") .. count,
        kind = "note",
        body = "",
        items = {}
    })
    ns.state.editingRowIdx = nil
    ns.state.targetSectionIdx = nil
    ns.state.draggingIdx = nil
    addItemBox:SetText("")
    store.selected = count
    noteScroll:SetVerticalScroll(0)
    RefreshUI()
    titleBox:SetFocus()
    titleBox:HighlightText()
end)

newCheckBtn:SetScript("OnClick", function()
    local store = GetActiveStore()
    local count = #store.notes + 1
    table.insert(store.notes, {
        title = L("DEFAULT_CHECKLIST_PREFIX") .. count,
        kind = "checklist",
        body = "",
        items = {}
    })
    ns.state.editingRowIdx = nil
    ns.state.targetSectionIdx = nil
    ns.state.draggingIdx = nil
    addItemBox:SetText("")
    store.selected = count
    RefreshUI()
    titleBox:SetFocus()
    titleBox:HighlightText()
end)

delTabBtn:SetScript("OnClick", function()
    if GetActiveScope() == "help" then return end
    local store = GetActiveStore()
    ns.state.editingRowIdx = nil
    ns.state.targetSectionIdx = nil
    ns.state.draggingIdx = nil
    addItemBox:SetText("")
    if #store.notes <= 1 then
        local fallbackTitle = (GetActiveScope() == "char") and GetCharacterTabLabel() or "General"
        store.notes[1] = { title = fallbackTitle, kind = "note", body = "", items = {} }
    else
        table.remove(store.notes, store.selected)
        if store.selected > #store.notes then
            store.selected = #store.notes
        end
    end
    noteScroll:SetVerticalScroll(0)
    RefreshUI()
end)

frame:SetScript("OnShow", function()
    ns.state.editingRowIdx = nil
    ns.state.targetSectionIdx = nil
    ns.state.draggingIdx = nil
    addItemBox:SetText("")
    CloseAllMenus()
    RefreshUI()
end)
frame:SetScript("OnHide", function()
    ns.state.editingRowIdx = nil
    ns.state.targetSectionIdx = nil
    ns.state.draggingIdx = nil
    dragWatcher:Hide()
    CloseAllMenus()
    GameTooltip:Hide()
    for _, tab in ipairs(headerScopeTabs) do
        tab:Hide()
    end
end)


ns.frame = frame
ns.charScopeBtn = charScopeBtn
ns.SwitchNoteScope = SwitchNoteScope
ns.LANG_META = LANG_META
ns.ApplyLanguage = ApplyLanguage
ns.ApplyTheme = ApplyTheme
ns.RefreshUI = RefreshUI

local ADDON_NAME, ns = ...

-- =========================================================================
-- LOCALIZATION (English, French & German with automatic fallback)
-- =========================================================================
local LOCALES = {
    en = {
        DEFAULT_BODY = "Welcome to Forever Notes!\n\n"
            .. "• Scope Tabs (top-left exterior icons): Switch between Account-Wide Shared notes and your Character-Specific notes.\n\n"
            .. "• Note vs. Checklist (bottom-left buttons):\n"
            .. "   - '+ Note' creates a freeform text page like this one (Shift + Click any item, spell, or quest in your bags/chat to insert its clickable link).\n"
            .. "   - '+ Checklist' creates an interactive task & loot tracker with progress counter (e.g. 2/4) and a 'Clean' button to clear completed tasks.\n\n"
            .. "• Checklist Controls & Right-Click Tricks:\n"
            .. "   - Prefix an entry with '# ' or ': ' (e.g. '# Dungeons') to create a section header with a '+' button that targets where new items are inserted.\n"
            .. "   - Right-Click any row in a checklist to toggle it between a checkable task and a section header.\n"
            .. "   - Left-Click any row (including item links) to edit its text in the bottom bar (Shift/Ctrl + Click to link or preview an item), and drag rows up or down to reorder them.\n\n"
            .. "Type /fn help in chat anytime for all slash commands.",
        LOADED_MSG = "|cff00ff00[ForeverNotes]|r Loaded! Type |cffffd100/fn|r to open or |cffffd100/fn help|r for commands.",
        OPTIONS_TITLE = "|cffffd100ForeverNotes Options|r",
        MENU_THEME = "Theme",
        MENU_LANGUAGE = "Language",
        SUBMENU_THEME_TITLE = "|cffffd100Visual Theme|r",
        SUBMENU_LANG_TITLE = "|cffffd100Interface Language|r",
        LANG_EN = "English",
        LANG_EN_DESC = "Switch the addon interface to English.",
        LANG_FR = "Français",
        LANG_FR_DESC = "Basculer l'interface de l'addon en français.",
        SETTINGS_TT_TITLE = "ForeverNotes Settings",
        SETTINGS_TT_THEME = "Current theme: ",
        SETTINGS_TT_LANG = "Language: ",
        BTN_NEW_NOTE = "+ Note",
        BTN_NEW_CHECKLIST = "+ Checklist",
        BTN_DELETE = "Delete",
        BTN_ADD = "+ Add",
        BTN_CLEAN = "Clean",
        TAB_SHARED = "Shared",
        TAB_SHARED_TT_TITLE = "Shared (Account-Wide)",
        TAB_SHARED_TT_DESC = "Notes and checklists stored here are shared across all characters on your account.",
        TAB_CHAR_FALLBACK = "Character",
        TAB_CHAR_TT_TITLE = "Character-Specific",
        TAB_CHAR_TT_DESC = "Notes and checklists stored here belong exclusively to this character.",
        TAB_HELP_TT_TITLE = "Help & Guide",
        TAB_HELP_TT_DESC = "Built-in reference pages explaining how to use Forever Notes, Checklists, and Commands.",
        HELP_NOTE_1_TITLE = "1. Quick Start",
        HELP_NOTE_1_BODY = "Forever Notes organizes your pages across three tabs on the top-left edge:\n\n"
            .. "• Note Icon (Shared): Account-wide notes and checklists shared across all characters.\n"
            .. "• Character Portrait (Personal): Private notes and checklists saved only for this character.\n"
            .. "• Question Mark (?): This built-in guide (read-only).\n\n"
            .. "Sidebar buttons:\n"
            .. "• '+ Note' creates a freeform text page.\n"
            .. "• '+ Checklist' creates an interactive task and loot tracker.\n"
            .. "• 'Delete' removes the selected note (or clears it if it is the last one).",
        HELP_NOTE_2_TITLE = "2. Notes & Links",
        HELP_NOTE_2_BODY = "Using Freeform Notes:\n\n"
            .. "• Click anywhere in the page to type. All changes save automatically.\n"
            .. "• Edit the title box at the top of the page at any time.\n"
            .. "• Insert Links: Hold Shift and Left-Click any item, spell, recipe, or quest in your bags, character sheet, or chat to paste its clickable link.",
        HELP_NOTE_3_TITLE = "3. Checklists",
        HELP_NOTE_3_BODY = "Using Checklists:\n\n"
            .. "• Add Tasks: Type in the bottom bar and press Enter (or '+ Add'), or Shift + Click an item to insert it.\n"
            .. "• Section Headers: Start a line with '# ' or ': ' (example: '# Dungeons') to create a category divider.\n"
            .. "• Target a Section: Click '+' on the right of a section header so new entries go directly inside that section.\n"
            .. "• Right-Click a Row: Toggle any row between a checkable task and a section header.\n"
            .. "• Left-Click a Row: Load its text into the bottom bar to edit it (Shift/Ctrl + Click links or previews an item).\n"
            .. "• Drag & Drop: Hold Left-Click on a row and drag up or down to reorder.\n"
            .. "• 'Clean' Button: Removes all checked tasks at once.",
        HELP_NOTE_4_TITLE = "4. Themes & Cmds",
        HELP_NOTE_4_BODY = "Customization & Chat Commands:\n\n"
            .. "• Gear Icon (top-right): Choose from 10 visual themes and switch language (English / Français / Deutsch).\n\n"
            .. "Slash Commands:\n"
            .. "• /fn or /notes — Open or close the window\n"
            .. "• /fn shared — Open Account-Wide Shared notes\n"
            .. "• /fn char — Open Character-Specific notes\n"
            .. "• /fn theme [0..9] — Apply a visual theme directly\n"
            .. "• /fn lang [en|fr|de] — Switch interface language\n"
            .. "• /fn help — Print command list in chat",
        UNTITLED = "(Untitled)",
        DEFAULT_NOTE_PREFIX = "Note ",
        DEFAULT_CHECKLIST_PREFIX = "Checklist ",
        CAT_ADD_TT_TITLE = "Add to this category",
        CAT_ADD_TT_DESC = "Click to insert upcoming items at the end of this section.",
        SLASH_THEMES_HEADER = "|cffffd100[ForeverNotes] Available themes:|r",
        SLASH_ACTIVE_MARK = " |cff44ff44(active)|r",
        SLASH_THEME_USAGE = "Usage: |cffffd100/fn theme 1|r (or 0..9, or via the gear menu in the top-right)",
        SLASH_THEME_APPLIED = "|cff00ff00[ForeverNotes]|r Theme applied: |cffffd100",
        SLASH_LANG_HEADER = "|cffffd100[ForeverNotes] Available languages:|r",
        SLASH_LANG_USAGE = "Usage: |cffffd100/fn lang en|r, |cffffd100/fn lang fr|r or |cffffd100/fn lang de|r",
        SLASH_LANG_APPLIED = "|cff00ff00[ForeverNotes]|r Language applied: |cffffd100",
        SLASH_HELP_HEADER = "|cffffd100=== ForeverNotes — Guide & Commands ===|r",
        SLASH_HELP_ABOUT = "  Unified account-wide (Shared) & character-specific notes and interactive checklists.",
        SLASH_HELP_MODES = "  |cffffd100Note vs Checklist:|r '+ Note' = freeform text & item links (Shift+Click). '+ Checklist' = checkable items, '# ' section headers, Right-Click row to toggle header/task, drag to reorder.",
        SLASH_HELP_CMD_TOGGLE = "  |cffffd100/fn|r or |cffffd100/notes|r — Toggle the Forever Notes window",
        SLASH_HELP_CMD_HELP = "  |cffffd100/fn help|r — Show this help guide",
        SLASH_HELP_CMD_THEME = "  |cffffd100/fn theme [0..9]|r — List or switch visual themes (or use the top-right gear icon)",
        SLASH_HELP_CMD_LANG = "  |cffffd100/fn lang [en|fr|de]|r — List or switch interface language",
        SLASH_HELP_CMD_SCOPE = "  |cffffd100/fn shared|r / |cffffd100/fn char|r — Open directly on Shared or Character-Specific notes",
        SLASH_HELP_CMD_MINIMAP = "  |cffffd100/fn minimap|r — Show or hide the minimap button",
        MINIMAP_TT_TITLE = "Forever Notes",
        MINIMAP_TT_LEFT = "|cffffd100Left-Click:|r Toggle Forever Notes",
        MINIMAP_TT_RIGHT = "|cffffd100Right-Click:|r Switch Shared / Character notes",
        MINIMAP_TT_DRAG = "|cffaaaaaaDrag:|r Move button around minimap",
        MINIMAP_SHOWN = "|cff00ff00[ForeverNotes]|r Minimap button shown.",
        MINIMAP_HIDDEN = "|cff00ff00[ForeverNotes]|r Minimap button hidden.",
        THEME_0_NAME = "Blizzard Classic",
        THEME_0_DESC = "Standard default WoW interface",
        THEME_1_NAME = "1. Parchment & Tome",
        THEME_1_DESC = "Aged quest parchment with dark ink and gold border",
        THEME_2_NAME = "2. ElvUI / Dark Minimalist",
        THEME_2_DESC = "Sleek matte black with crisp 1px modern borders",
        THEME_3_NAME = "3. Dark Iron / Blackrock Forge",
        THEME_3_DESC = "Heavy dark metal with glowing ember and amber accents",
        THEME_4_NAME = "4. Arcane / Dalaran Crystal",
        THEME_4_DESC = "Midnight blue and mystic violet with silver and cyan glow",
        THEME_5_NAME = "5. Wooden Tavern Board",
        THEME_5_DESC = "Warm inn wood panel with cream and gold lettering",
        THEME_6_NAME = "6. Fel / Illidari Citadel",
        THEME_6_DESC = "Abyssal obsidian with glowing Fel emerald green accents",
        THEME_7_NAME = "7. Emerald Dream / Darnassus",
        THEME_7_DESC = "Deep ancient forest canopy with silver moonlight and moss",
        THEME_8_NAME = "8. Scourge / Icecrown Citadel",
        THEME_8_DESC = "Frozen saronite steel with glacial frost-blue runes",
        THEME_9_NAME = "9. Blood Elf / Silvermoon",
        THEME_9_DESC = "Royal crimson velvet with sunlit gold trim and warm ivory",
    },
    fr = {
        DEFAULT_BODY = "Bienvenue dans Forever Notes !\n\n"
            .. "• Onglets de portée (icônes extérieures en haut à gauche) : Bascule entre tes notes Partagées (compte) et les notes propres à ce personnage.\n\n"
            .. "• Note vs Checklist (boutons en bas à gauche) :\n"
            .. "   - '+ Note' crée une page de texte libre comme celle-ci (Maj + Clic sur un objet, sort ou quête pour insérer son lien cliquable).\n"
            .. "   - '+ Checklist' crée une liste de tâches interactive avec compteur (ex: 2/4) et bouton 'Clean' pour effacer les éléments cochés.\n\n"
            .. "• Astuces & Clic Droit en mode Checklist :\n"
            .. "   - Commence une ligne par '# ' ou ': ' (ex: '# Donjons') pour créer un titre de section doté d'un bouton '+' ciblant l'insertion des prochains objets.\n"
            .. "   - Clic Droit sur n'importe quelle ligne pour la convertir entre tâche à cocher et titre de section.\n"
            .. "   - Clic Gauche sur n'importe quelle ligne (même avec un lien d'objet) pour modifier son texte dans la barre du bas (Maj/Ctrl + Clic pour lier ou prévisualiser l'objet), et glisse-dépose les lignes pour les réorganiser.\n\n"
            .. "Tape /fn help dans le chat à tout moment pour voir toutes les commandes.",
        LOADED_MSG = "|cff00ff00[ForeverNotes]|r Chargé ! Tape |cffffd100/fn|r pour ouvrir ou |cffffd100/fn help|r pour l'aide.",
        OPTIONS_TITLE = "|cffffd100Options ForeverNotes|r",
        MENU_THEME = "Thème",
        MENU_LANGUAGE = "Langue",
        SUBMENU_THEME_TITLE = "|cffffd100Apparence graphique|r",
        SUBMENU_LANG_TITLE = "|cffffd100Langue de l'interface|r",
        LANG_EN = "English",
        LANG_EN_DESC = "Switch the addon interface to English.",
        LANG_FR = "Français",
        LANG_FR_DESC = "Basculer l'interface de l'addon en français.",
        SETTINGS_TT_TITLE = "Paramètres ForeverNotes",
        SETTINGS_TT_THEME = "Thème actuel : ",
        SETTINGS_TT_LANG = "Langue : ",
        BTN_NEW_NOTE = "+ Note",
        BTN_NEW_CHECKLIST = "+ Checklist",
        BTN_DELETE = "Suppr",
        BTN_ADD = "+ Ajouter",
        BTN_CLEAN = "Clean",
        TAB_SHARED = "Shared",
        TAB_SHARED_TT_TITLE = "Shared (Partagé sur le compte)",
        TAB_SHARED_TT_DESC = "Les notes et checklists créées ici sont partagées entre tous vos personnages.",
        TAB_CHAR_FALLBACK = "Personnage",
        TAB_CHAR_TT_TITLE = "Spécifique au personnage",
        TAB_CHAR_TT_DESC = "Les notes et checklists créées ici sont propres uniquement à ce personnage.",
        TAB_HELP_TT_TITLE = "Aide & Guide",
        TAB_HELP_TT_DESC = "Pages de référence intégrées expliquant l'utilisation des Notes, Checklists et Commandes.",
        HELP_NOTE_1_TITLE = "1. Démarrage",
        HELP_NOTE_1_BODY = "Forever Notes classe tes pages selon trois onglets en haut à gauche :\n\n"
            .. "• Icône Note (Shared) : Notes et checklists partagées entre tous les personnages du compte.\n"
            .. "• Portrait du personnage (Perso) : Notes et checklists privées enregistrées uniquement pour ce personnage.\n"
            .. "• Point d'interrogation (?) : Ce guide intégré (lecture seule).\n\n"
            .. "Boutons latéraux :\n"
            .. "• '+ Note' crée une page de texte libre.\n"
            .. "• '+ Checklist' crée un suivi interactif de tâches et d'objets.\n"
            .. "• 'Suppr' supprime la page sélectionnée (ou la vide s'il n'en reste qu'une).",
        HELP_NOTE_2_TITLE = "2. Notes & Liens",
        HELP_NOTE_2_BODY = "Utiliser les Notes libres :\n\n"
            .. "• Clique n'importe où dans la page pour écrire. Tout est sauvegardé automatiquement.\n"
            .. "• Modifie le titre en haut de la page à tout moment.\n"
            .. "• Insérer des liens : Maintiens Maj et fais Clic Gauche sur un objet, sort, métier ou quête pour coller son lien cliquable.",
        HELP_NOTE_3_TITLE = "3. Checklists",
        HELP_NOTE_3_BODY = "Utiliser les Checklists :\n\n"
            .. "• Ajouter une tâche : Écris dans la barre du bas puis appuie sur Entrée (ou '+ Ajouter'), ou Maj + Clic sur un objet.\n"
            .. "• Titres de section : Commence une ligne par '# ' ou ': ' (ex : '# Donjons') pour créer un séparateur de catégorie.\n"
            .. "• Cibler une section : Clique sur '+' à droite d'un titre de section pour insérer les prochains éléments dedans.\n"
            .. "• Clic Droit sur une ligne : Bascule la ligne entre tâche à cocher et titre de section.\n"
            .. "• Clic Gauche sur une ligne : Charge son texte dans la barre du bas pour le modifier (Maj/Ctrl + Clic lie ou prévisualise l'objet).\n"
            .. "• Glisser-Déposer : Maintiens Clic Gauche sur une ligne et glisse vers le haut ou le bas pour réorganiser.\n"
            .. "• Bouton 'Clean' : Efface d'un coup toutes les tâches cochées.",
        HELP_NOTE_4_TITLE = "4. Thèmes & Cmds",
        HELP_NOTE_4_BODY = "Personnalisation & Commandes Chat :\n\n"
            .. "• Engrenage (en haut à droite) : Choisis parmi 10 thèmes visuels et change la langue (Français / English / Deutsch).\n\n"
            .. "Commandes Chat :\n"
            .. "• /fn ou /notes — Ouvrir ou fermer la fenêtre\n"
            .. "• /fn shared — Ouvrir les notes partagées du compte\n"
            .. "• /fn char — Ouvrir les notes du personnage\n"
            .. "• /fn theme [0..9] — Appliquer un thème visuel\n"
            .. "• /fn lang [en|fr|de] — Changer la langue de l'interface\n"
            .. "• /fn help — Afficher les commandes dans le chat",
        UNTITLED = "(Sans titre)",
        DEFAULT_NOTE_PREFIX = "Note ",
        DEFAULT_CHECKLIST_PREFIX = "Checklist ",
        CAT_ADD_TT_TITLE = "Ajouter dans cette catégorie",
        CAT_ADD_TT_DESC = "Clique pour insérer les prochains éléments à la fin de cette section.",
        SLASH_THEMES_HEADER = "|cffffd100[ForeverNotes] Thèmes disponibles :|r",
        SLASH_ACTIVE_MARK = " |cff44ff44(actif)|r",
        SLASH_THEME_USAGE = "Utilisation : |cffffd100/fn theme 1|r (ou 0..9, ou via l'icône d'engrenage en haut à droite)",
        SLASH_THEME_APPLIED = "|cff00ff00[ForeverNotes]|r Thème appliqué : |cffffd100",
        SLASH_LANG_HEADER = "|cffffd100[ForeverNotes] Langues disponibles :|r",
        SLASH_LANG_USAGE = "Utilisation : |cffffd100/fn lang en|r, |cffffd100/fn lang fr|r ou |cffffd100/fn lang de|r",
        SLASH_LANG_APPLIED = "|cff00ff00[ForeverNotes]|r Langue appliquée : |cffffd100",
        SLASH_HELP_HEADER = "|cffffd100=== ForeverNotes — Guide & Commandes ===|r",
        SLASH_HELP_ABOUT = "  Gestionnaire de notes et checklists partagées (compte) et spécifiques au personnage.",
        SLASH_HELP_MODES = "  |cffffd100Note vs Checklist :|r '+ Note' = texte libre & liens d'objets (Maj+Clic). '+ Checklist' = tâches à cocher, titres '# ', Clic Droit sur une ligne pour basculer titre/tâche, glisser-déposer pour trier.",
        SLASH_HELP_CMD_TOGGLE = "  |cffffd100/fn|r ou |cffffd100/notes|r — Ouvrir / fermer la fenêtre Forever Notes",
        SLASH_HELP_CMD_HELP = "  |cffffd100/fn help|r — Afficher ce guide d'aide",
        SLASH_HELP_CMD_THEME = "  |cffffd100/fn theme [0..9]|r — Lister ou changer le thème visuel (ou via l'engrenage en haut à droite)",
        SLASH_HELP_CMD_LANG = "  |cffffd100/fn lang [en|fr|de]|r — Lister ou changer la langue de l'interface",
        SLASH_HELP_CMD_SCOPE = "  |cffffd100/fn shared|r / |cffffd100/fn char|r — Ouvrir directement les notes Partagées ou du Personnage",
        SLASH_HELP_CMD_MINIMAP = "  |cffffd100/fn minimap|r — Afficher ou masquer le bouton de la minicarte",
        MINIMAP_TT_TITLE = "Forever Notes",
        MINIMAP_TT_LEFT = "|cffffd100Clic Gauche :|r Ouvrir / fermer Forever Notes",
        MINIMAP_TT_RIGHT = "|cffffd100Clic Droit :|r Basculer notes Partagées / Personnage",
        MINIMAP_TT_DRAG = "|cffaaaaaaGlisser :|r Déplacer autour de la minicarte",
        MINIMAP_SHOWN = "|cff00ff00[ForeverNotes]|r Bouton de minicarte affiché.",
        MINIMAP_HIDDEN = "|cff00ff00[ForeverNotes]|r Bouton de minicarte masqué.",
        THEME_0_NAME = "Classique Blizzard",
        THEME_0_DESC = "Interface standard de WoW (par défaut)",
        THEME_1_NAME = "1. Parchemin & Grimoire",
        THEME_1_DESC = "Parchemin ancien de quête avec encre sombre et bordure dorée",
        THEME_2_NAME = "2. ElvUI / Minimaliste Sombre",
        THEME_2_DESC = "Noir mat épuré avec bordures fines 1px modernes",
        THEME_3_NAME = "3. Sombrefer / Forge Rochenoire",
        THEME_3_DESC = "Métal sombre industriel avec reflets braise et ambre",
        THEME_4_NAME = "4. Arcane / Cristal de Dalaran",
        THEME_4_DESC = "Bleu nuit et violet mystique avec lueur argentée et cyan",
        THEME_5_NAME = "5. Panneau de Taverne en Bois",
        THEME_5_DESC = "Bois chaleureux d'auberge avec écriture crème et or",
        THEME_6_NAME = "6. Gangrefeu / Citadelle Illidari",
        THEME_6_DESC = "Obsidienne abyssale avec reflets vert gangrené lumineux",
        THEME_7_NAME = "7. Rêve d'Émeraude / Darnassus",
        THEME_7_DESC = "Canopée sylvestre ancienne avec clair de lune argenté",
        THEME_8_NAME = "8. Fléau / Citadelle de la Couronne de Glace",
        THEME_8_DESC = "Acier saronite glacé avec runes bleu givre",
        THEME_9_NAME = "9. Elfe de Sang / Lune-d'Argent",
        THEME_9_DESC = "Velours cramoisi royal avec dorures solaires et ivoire",
    },
    de = {
        DEFAULT_BODY = "Willkommen bei Forever Notes!\n\n"
            .. "• Bereichs-Reiter (äußere Symbole oben links): Wechsle zwischen accountweit geteilten Notizen und charakterspezifischen Notizen.\n\n"
            .. "• Notiz vs. Checkliste (Schaltflächen unten links):\n"
            .. "   - '+ Notiz' erstellt eine freie Textseite wie diese (Umschalt + Klick auf einen Gegenstand, Zauber oder eine Quest, um den klickbaren Link einzufügen).\n"
            .. "   - '+ Checkliste' erstellt eine interaktive Aufgaben- und Beuteliste mit Fortschrittszähler (z. B. 2/4) und 'Clean'-Schaltfläche zum Entfernen erledigter Einträge.\n\n"
            .. "• Checklisten-Steuerung & Rechtsklick-Tricks:\n"
            .. "   - Beginne einen Eintrag mit '# ' oder ': ' (z. B. '# Dungeons'), um eine Abschnittsüberschrift mit '+'-Schaltfläche zu erstellen, über die neue Einträge gezielt dort eingefügt werden.\n"
            .. "   - Rechtsklick auf eine beliebige Zeile wechselt zwischen abhakbarer Aufgabe und Abschnittsüberschrift.\n"
            .. "   - Linksklick auf eine beliebige Zeile (auch mit Gegenstandslinks) lädt den Text zur Bearbeitung in die untere Leiste (Umschalt/Strg + Klick verlinkt oder zeigt die Vorschau), und Ziehen sortiert Zeilen neu.\n\n"
            .. "Gib jederzeit /fn help im Chat ein, um alle Befehle anzuzeigen.",
        LOADED_MSG = "|cff00ff00[ForeverNotes]|r Geladen! Gib |cffffd100/fn|r zum Öffnen oder |cffffd100/fn help|r für Befehle ein.",
        OPTIONS_TITLE = "|cffffd100ForeverNotes Optionen|r",
        MENU_THEME = "Design",
        MENU_LANGUAGE = "Sprache",
        SUBMENU_THEME_TITLE = "|cffffd100Visuelles Design|r",
        SUBMENU_LANG_TITLE = "|cffffd100Oberflächensprache|r",
        LANG_EN = "English",
        LANG_EN_DESC = "Switch the addon interface to English.",
        LANG_FR = "Français",
        LANG_FR_DESC = "Basculer l'interface de l'addon en français.",
        LANG_DE = "Deutsch",
        LANG_DE_DESC = "Addon-Oberfläche auf Deutsch umschalten.",
        SETTINGS_TT_TITLE = "ForeverNotes-Einstellungen",
        SETTINGS_TT_THEME = "Aktuelles Design: ",
        SETTINGS_TT_LANG = "Sprache: ",
        BTN_NEW_NOTE = "+ Notiz",
        BTN_NEW_CHECKLIST = "+ Checkliste",
        BTN_DELETE = "Löschen",
        BTN_ADD = "+ Hinzufügen",
        BTN_CLEAN = "Clean",
        TAB_SHARED = "Shared",
        TAB_SHARED_TT_TITLE = "Shared (Accountweit)",
        TAB_SHARED_TT_DESC = "Hier gespeicherte Notizen und Checklisten werden zwischen allen Charakteren deines Accounts geteilt.",
        TAB_CHAR_FALLBACK = "Charakter",
        TAB_CHAR_TT_TITLE = "Charakterspezifisch",
        TAB_CHAR_TT_DESC = "Hier gespeicherte Notizen und Checklisten gehören ausschließlich zu diesem Charakter.",
        TAB_HELP_TT_TITLE = "Hilfe & Anleitung",
        TAB_HELP_TT_DESC = "Integrierte Hilfeseiten zur Verwendung von Forever Notes, Checklisten und Chat-Befehlen.",
        HELP_NOTE_1_TITLE = "1. Schnellstart",
        HELP_NOTE_1_BODY = "Forever Notes organisiert deine Seiten über drei Reiter am oberen linken Rand:\n\n"
            .. "• Notiz-Symbol (Shared): Accountweite Notizen und Checklisten für alle Charaktere.\n"
            .. "• Charakterporträt (Persönlich): Private Notizen und Checklisten nur für diesen Charakter.\n"
            .. "• Fragezeichen (?): Diese integrierte Anleitung (schreibgeschützt).\n\n"
            .. "Seitenleisten-Schaltflächen:\n"
            .. "• '+ Notiz' erstellt eine freie Textseite.\n"
            .. "• '+ Checkliste' erstellt eine interaktive Aufgaben- und Beuteliste.\n"
            .. "• 'Löschen' entfernt die ausgewählte Seite (oder leert sie, falls es die letzte ist).",
        HELP_NOTE_2_TITLE = "2. Notizen & Links",
        HELP_NOTE_2_BODY = "Freie Notizen verwenden:\n\n"
            .. "• Klicke irgendwo in die Seite, um zu schreiben. Alle Änderungen werden automatisch gespeichert.\n"
            .. "• Bearbeite den Titel oben auf der Seite jederzeit.\n"
            .. "• Links einfügen: Halte Umschalt gedrückt und klicke mit der linken Maustaste auf einen Gegenstand, Zauber, ein Rezept oder eine Quest, um den klickbaren Link einzufügen.",
        HELP_NOTE_3_TITLE = "3. Checklisten",
        HELP_NOTE_3_BODY = "Checklisten verwenden:\n\n"
            .. "• Aufgaben hinzufügen: Unten eintippen und Enter drücken (oder '+ Hinzufügen'), oder Umschalt + Klick auf einen Gegenstand.\n"
            .. "• Abschnittsüberschriften: Beginne eine Zeile mit '# ' oder ': ' (Beispiel: '# Dungeons'), um eine Kategorie-Trennlinie zu erstellen.\n"
            .. "• Abschnitt ansteuern: Klicke auf '+' rechts neben einer Überschrift, damit neue Einträge direkt darunter eingefügt werden.\n"
            .. "• Rechtsklick auf eine Zeile: Wechselt zwischen abhakbarer Aufgabe und Abschnittsüberschrift.\n"
            .. "• Linksklick auf eine Zeile: Lädt den Text zum Bearbeiten in die untere Leiste (Umschalt/Strg + Klick verlinkt oder zeigt die Vorschau).\n"
            .. "• Ziehen & Ablegen: Linke Maustaste auf einer Zeile halten und nach oben oder unten ziehen, um sie neu anzuordnen.\n"
            .. "• 'Clean'-Schaltfläche: Entfernt alle abgehakten Aufgaben auf einmal.",
        HELP_NOTE_4_TITLE = "4. Designs & Befehle",
        HELP_NOTE_4_BODY = "Anpassung & Chat-Befehle:\n\n"
            .. "• Zahnrad-Symbol (oben rechts): Wähle aus 10 visuellen Designs und wechsle die Sprache (English / Français / Deutsch).\n\n"
            .. "Chat-Befehle:\n"
            .. "• /fn oder /notes — Fenster öffnen oder schließen\n"
            .. "• /fn shared — Accountweite geteilte Notizen öffnen\n"
            .. "• /fn char — Charakterspezifische Notizen öffnen\n"
            .. "• /fn theme [0..9] — Visuelles Design direkt anwenden\n"
            .. "• /fn lang [en|fr|de] — Oberflächensprache wechseln\n"
            .. "• /fn help — Befehlsliste im Chat anzeigen",
        UNTITLED = "(Unbenannt)",
        DEFAULT_NOTE_PREFIX = "Notiz ",
        DEFAULT_CHECKLIST_PREFIX = "Checkliste ",
        CAT_ADD_TT_TITLE = "Zu dieser Kategorie hinzufügen",
        CAT_ADD_TT_DESC = "Klicken, um kommende Einträge am Ende dieses Abschnitts einzufügen.",
        SLASH_THEMES_HEADER = "|cffffd100[ForeverNotes] Verfügbare Designs:|r",
        SLASH_ACTIVE_MARK = " |cff44ff44(aktiv)|r",
        SLASH_THEME_USAGE = "Verwendung: |cffffd100/fn theme 1|r (oder 0..9, oder über das Zahnrad-Menü oben rechts)",
        SLASH_THEME_APPLIED = "|cff00ff00[ForeverNotes]|r Design angewendet: |cffffd100",
        SLASH_LANG_HEADER = "|cffffd100[ForeverNotes] Verfügbare Sprachen:|r",
        SLASH_LANG_USAGE = "Verwendung: |cffffd100/fn lang en|r, |cffffd100/fn lang fr|r oder |cffffd100/fn lang de|r",
        SLASH_LANG_APPLIED = "|cff00ff00[ForeverNotes]|r Sprache angewendet: |cffffd100",
        SLASH_HELP_HEADER = "|cffffd100=== ForeverNotes — Anleitung & Befehle ===|r",
        SLASH_HELP_ABOUT = "  Einheitliche accountweite (Shared) & charakterspezifische Notizen und interaktive Checklisten.",
        SLASH_HELP_MODES = "  |cffffd100Notiz vs. Checkliste:|r '+ Notiz' = freier Text & Gegenstandslinks (Umschalt+Klick). '+ Checkliste' = abhakbare Einträge, '# ' Abschnittsüberschriften, Rechtsklick auf Zeile zum Umschalten, Ziehen zum Sortieren.",
        SLASH_HELP_CMD_TOGGLE = "  |cffffd100/fn|r oder |cffffd100/notes|r — Forever Notes-Fenster umschalten",
        SLASH_HELP_CMD_HELP = "  |cffffd100/fn help|r — Diese Hilfeanzeige ausgeben",
        SLASH_HELP_CMD_THEME = "  |cffffd100/fn theme [0..9]|r — Visuelle Designs auflisten oder wechseln (oder über das Zahnrad oben rechts)",
        SLASH_HELP_CMD_LANG = "  |cffffd100/fn lang [en|fr|de]|r — Oberflächensprache auflisten oder wechseln",
        SLASH_HELP_CMD_SCOPE = "  |cffffd100/fn shared|r / |cffffd100/fn char|r — Direkt zu geteilten oder charakterspezifischen Notizen wechseln",
        SLASH_HELP_CMD_MINIMAP = "  |cffffd100/fn minimap|r — Minikarten-Schaltfläche ein- oder ausblenden",
        MINIMAP_TT_TITLE = "Forever Notes",
        MINIMAP_TT_LEFT = "|cffffd100Linksklick:|r Forever Notes öffnen / schließen",
        MINIMAP_TT_RIGHT = "|cffffd100Rechtsklick:|r Zwischen Geteilt / Charakter wechseln",
        MINIMAP_TT_DRAG = "|cffaaaaaaZiehen:|r Schaltfläche um die Minikarte bewegen",
        MINIMAP_SHOWN = "|cff00ff00[ForeverNotes]|r Minikarten-Schaltfläche eingeblendet.",
        MINIMAP_HIDDEN = "|cff00ff00[ForeverNotes]|r Minikarten-Schaltfläche ausgeblendet.",
        THEME_0_NAME = "Blizzard Klassisch",
        THEME_0_DESC = "Standardmäßige WoW-Benutzeroberfläche",
        THEME_1_NAME = "1. Pergament & Foliant",
        THEME_1_DESC = "Gealtertes Questpergament mit dunkler Tinte und Goldrand",
        THEME_2_NAME = "2. ElvUI / Dunkel Minimalistisch",
        THEME_2_DESC = "Schlichtes Mattschwarz mit klaren modernen 1px-Rändern",
        THEME_3_NAME = "3. Dunkeleisen / Schwarzfelsschmiede",
        THEME_3_DESC = "Schweres dunkles Metall mit glühenden Glut- und Bernsteinakzenten",
        THEME_4_NAME = "4. Arkan / Dalaran-Kristall",
        THEME_4_DESC = "Mitternachtsblau und mystisches Violett mit Silber- und Cyan-Schimmer",
        THEME_5_NAME = "5. Gasthaus-Holztafel",
        THEME_5_DESC = "Warme Gasthaus-Holztafel mit cremefarbener und goldener Schrift",
        THEME_6_NAME = "6. Teufelsfeuer / Zitadelle der Illidari",
        THEME_6_DESC = "Abgrundtiefes Obsidian mit leuchtenden Teufelsgrün-Akzenten",
        THEME_7_NAME = "7. Smaragdgrüner Traum / Darnassus",
        THEME_7_DESC = "Tiefe uralte Baumkronen mit silbernem Mondlicht und Moos",
        THEME_8_NAME = "8. Geißel / Eiskronenzitadelle",
        THEME_8_DESC = "Gefrorener Saronitstahl mit eisblauen Runen",
        THEME_9_NAME = "9. Blutelf / Silbermond",
        THEME_9_DESC = "Königlicher Purpursamt mit sonnigem Goldbesatz und warmem Elfenbein",
    }
}

local LANGUAGE_ORDER = { "en", "fr", "de" }

local function DetectDefaultLanguage()
    local clientLoc = (GetLocale and GetLocale()) or "enUS"
    local prefix = string.sub(clientLoc, 1, 2)
    if prefix == "fr" then
        return "fr"
    elseif prefix == "de" then
        return "de"
    end
    return "en"
end

local function ResolveLanguageCode(val)
    if type(val) == "string" then
        local lower = string.lower(string.gsub(val, "^%s*(.-)%s*$", "%1"))
        if lower == "fr" or lower == "frfr" or lower == "french" or lower == "français" or lower == "francais" or lower == "französisch" or lower == "franzosisch" then
            return "fr"
        elseif lower == "de" or lower == "dede" or lower == "german" or lower == "deutsch" or lower == "allemand" then
            return "de"
        elseif lower == "en" or lower == "enus" or lower == "engb" or lower == "english" or lower == "anglais" or lower == "englisch" then
            return "en"
        end
    end
    return nil
end

local activeLang = DetectDefaultLanguage()

local function L(key)
    local tbl = LOCALES[activeLang] or LOCALES.en
    return tbl[key] or LOCALES.en[key] or key
end

local function GetThemeDisplayName(themeIdx)
    return L("THEME_" .. tostring(themeIdx) .. "_NAME")
end

local function GetThemeDisplayDesc(themeIdx)
    return L("THEME_" .. tostring(themeIdx) .. "_DESC")
end


ns.LOCALES = LOCALES
ns.LANGUAGE_ORDER = LANGUAGE_ORDER
ns.DetectDefaultLanguage = DetectDefaultLanguage
ns.ResolveLanguageCode = ResolveLanguageCode
ns.L = L
ns.GetThemeDisplayName = GetThemeDisplayName
ns.GetThemeDisplayDesc = GetThemeDisplayDesc
ns.GetActiveLanguage = function() return activeLang end
ns.SetActiveLanguage = function(lang) activeLang = lang end

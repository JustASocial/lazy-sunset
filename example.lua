--[[
    Lazy Sunset UI Library — Complete Showcase (example.lua)
    Demonstrates:
      - KeySystem, OpenButton (drag-vs-tap), FloatingHUD, RadialWheel, CommandPalette (Ctrl+K)
      - Dual Render Engine (Standard <-> Glass) & all 5 MD3 Themes + Seed Generator
      - Smart Tab Virtualization + O(1) FlagRegistry + Debounced ConfigManager
      - All 16 Base Elements + All 20 New Elements & Mechanics
--]]

local LazySunset = loadstring(game:HttpGet("https://raw.githubusercontent.com/JustASocial/lazy-sunset/main/main.lua"))()

-- Optional localization ("en" or "ru")
LazySunset:SetLocale("en")

-- Create Window with MD3 styling, KeySystem, and Debounced ConfigManager
local Window = LazySunset:CreateWindow({
    Title = "Lazy Sunset Hub",
    Subtitle = "Modern Material Design 3 • v1.0",
    Icon = "sparkles",
    Theme = "Lazy Sunset", -- "Lazy Sunset" | "Obsidian Cobalt" | "Emerald Mist" | "Amethyst Night" | "Porcelain Light"
    Mode = "Glass", -- "Standard" | "Glass"
    GlassTransparency = 0.34,
    Size = UDim2.fromOffset(740, 500),
    ToggleUIKeybind = Enum.KeyCode.LeftControl,
    SecureMode = true,
    Virtualize = true,
    Favorites = true,
    Folder = "LazySunsetShowcase",
    OpenButton = {
        Title = "Lazy Sunset",
        Icon = "sun",
    },
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "LazySunsetShowcase",
        FileName = "profile_default",
        AutoSave = true,
        AutoLoad = false,
    },
    KeySystem = true,
    KeySettings = {
        Title = "Lazy Sunset Access",
        Subtitle = "Key Verification",
        Note = "Enter demo key: lazy-sunset",
        FileName = "demo_key",
        SaveKey = true,
        Key = { "lazy-sunset", "demo" },
        GetKeyLink = "https://github.com/JustASocial/lazy-sunset",
    },
})

-- Floating HUD / Watermark (stays visible even when Window is minimized)
local HUD = Window:FloatingHUD({
    Title = "Lazy Sunset",
    ShowFPS = true,
    ShowPing = true,
    ShowTime = true,
    Interval = 0.5,
    Tags = { Mode = "Glass" },
})

-- Radial Wheel (Hold V + move pointer + release to trigger slot)
Window:RadialWheel({
    Key = Enum.KeyCode.V,
    Slots = {
        { Title = "Toggle UI", Icon = "eye", Callback = function() Window:Toggle() end },
        { Title = "Search", Icon = "search", Callback = function() Window:OpenCommandPalette() end },
        { Title = "Glass", Icon = "sparkles", Callback = function() Window:SetMode("Glass") end },
        { Title = "Standard", Icon = "layers", Callback = function() Window:SetMode("Standard") end },
        { Title = "Sunset", Icon = "sun", Callback = function() Window:SetTheme("Lazy Sunset") end },
        { Title = "Cobalt", Icon = "compass", Callback = function() Window:SetTheme("Obsidian Cobalt") end },
    },
})

--==============================================================================
-- TAB 1: COMBAT & AUTOMATION (with Segmented SubTabs + Group + Core Elements)
--==============================================================================
local CombatTab = Window:CreateTab({
    Title = "Combat",
    Icon = "sword",
})

local FarmSub = CombatTab:CreateSubTab({ Title = "Auto Farm", Icon = "zap" })
local TargetSub = CombatTab:CreateSubTab({ Title = "Targeting", Icon = "compass" })
local VisualSub = CombatTab:CreateSubTab({ Title = "Visuals", Icon = "eye" })

-- Callout Banner
FarmSub:CreateCallout({
    Title = "Smart Tab Virtualization Active",
    Desc = "Inactive tabs stay unmounted until opened while Flags, Configs, and CommandPalette remain O(1) accessible.",
    Type = "Info",
    ActionText = "Command Palette",
    ActionCallback = function()
        Window:OpenCommandPalette()
    end,
})

-- Side-by-side Group of Stat cards
local StatsGroup = FarmSub:CreateGroup({ Direction = "Row", Columns = 3, Gap = 8 })
local KillsStat = StatsGroup:CreateStat({
    Title = "Targets Cleared",
    Value = "1,284",
    Delta = "+14%",
    Icon = "sword",
    Style = { Living = { Mode = "Theme", Target = "Border", Speed = 1.0 } },
})
StatsGroup:CreateStat({ Title = "Session Uptime", Value = "42m", Delta = "0 Drops", Icon = "activity" })
StatsGroup:CreateStat({
    Title = "Active Mode",
    Value = "MD3",
    Delta = "60 FPS",
    Icon = "sparkles",
    Style = { Living = { Mode = "Rainbow", Target = "Both", Speed = 1.1 } },
})

FarmSub:CreateSection({ Title = "Core Controls", Icon = "sliders" })

local AutoFarmToggle = FarmSub:CreateToggle({
    Title = "Enable Auto Farm",
    Desc = "Automatically engages nearby targets using selected combat mode.",
    Icon = "zap",
    Value = true,
    Style = "Switch",
    Flag = "AutoFarmEnabled",
    Callback = function(state)
        HUD:SetTag("Farm", state and "ON" or "OFF")
    end,
})

FarmSub:CreateToggle({
    Title = "Accept Quests Automatically",
    Desc = "Per-element custom Glass + Emerald + BackgroundImage style.",
    Icon = "star",
    Style = "Checkbox",
    Value = false,
    Flag = "AutoQuest",
    Callback = function(state)
        print("AutoQuest:", state)
    end,
}):Customize({
    Mode = "Glass",
    GlassTransparency = 0.25,
    AccentColor = "#3DD68C",
    BackgroundColor = "#112820",
    BackgroundImage = "rbxassetid://4483362458",
    BackgroundImageTransparency = 0.78,
})

local FarmModeDropdown = FarmSub:CreateDropdown({
    Title = "Farming Method",
    Desc = "Searchable single-select dropdown with option icons.",
    Options = {
        { Title = "Level Grind", Icon = "sword" },
        { Title = "Boss Rush", Icon = "shield" },
        { Title = "Material Farm", Icon = "layers" },
        { Title = "Chest Route", Icon = "compass" },
    },
    Value = "Level Grind",
    Flag = "FarmMethod",
    Callback = function(selected)
        print("Selected method:", selected)
    end,
})

FarmSub:CreateDropdown({
    Title = "Target Priorities",
    Desc = "Multi-select dropdown with AllowNone enabled.",
    Options = { "Minions", "Elites", "Raid Boss", "World Events" },
    Value = { "Elites", "Raid Boss" },
    Multi = true,
    AllowNone = true,
    Flag = "TargetPriorities",
})

FarmSub:CreateSlider({
    Title = "Attack Distance",
    Desc = "Smooth slider with editable numeric input on the right.",
    Min = 5,
    Max = 120,
    Step = 0.5,
    Value = 28.5,
    Suffix = "m",
    Flag = "AttackDistance",
})

FarmSub:CreateRangeSlider({
    Title = "Target Level Range",
    Desc = "Dual-handle Min–Max range slider on a single MD3 track.",
    Min = 1,
    Max = 2500,
    Step = 10,
    Value = { 450, 1800 },
    Suffix = " Lv",
    Flag = "LevelRange",
})

local ActionGroup = FarmSub:CreateGroup({ Direction = "Row", Columns = 2, Gap = 8 })
ActionGroup:CreateButton({
    Title = "Increment Kills",
    Desc = "Filled MD3 primary action.",
    Variant = "Filled",
    ButtonText = "Add +1",
    ButtonIcon = "plus",
    Callback = function()
        KillsStat:SetValue("1,285", "+15%")
        Window:Notify({ Title = "Updated", Content = "Kill counter incremented!", Type = "Success", Duration = 2.5 })
    end,
})
ActionGroup:CreateButton({
    Title = "Refresh Methods",
    Desc = "Outlined secondary button.",
    Variant = "Outlined",
    ButtonText = "Refresh",
    ButtonIcon = "refresh-cw",
    Callback = function()
        FarmModeDropdown:Refresh({ "Level Grind", "Boss Rush", "Event Arena" }, false)
    end,
})

-- SubTab 2: Targeting
TargetSub:CreateChipGroup({
    Title = "Hitbox Mode",
    Desc = "Single-choice MD3 ChipGroup with icons.",
    Options = {
        { Title = "Head", Icon = "user" },
        { Title = "UpperTorso", Icon = "shield" },
        { Title = "HumanoidRootPart", Icon = "compass" },
        { Title = "Closest", Icon = "zap" },
    },
    Value = "HumanoidRootPart",
    Flag = "HitboxMode",
})

TargetSub:CreateChipGroup({
    Title = "Whitelist Filters",
    Desc = "Multi-select filter chips with auto-wrap.",
    Options = { "Friends", "Crew Members", "Low HP", "Safezone Bypass", "Auto Dodge" },
    Value = { "Friends", "Crew Members" },
    Multi = true,
    Flag = "TargetFilters",
})

TargetSub:CreateStepper({
    Title = "Max Concurrent Targets",
    Desc = "Hold - or + for smooth acceleration.",
    Min = 1,
    Max = 25,
    Step = 1,
    Value = 4,
    Suffix = " mobs",
    Flag = "MaxTargets",
})

TargetSub:CreateKeybind({
    Title = "Quick Attack Bind",
    Desc = "Supports Toggle, Hold, and Always modes with conflict protection.",
    Value = Enum.KeyCode.G,
    Mode = "Toggle",
    Flag = "QuickAttackBind",
    OnToggle = function(active)
        print("Quick Attack active:", active)
    end,
})

-- SubTab 3: Visuals
VisualSub:CreateColorpicker({
    Title = "ESP Accent Color",
    Desc = "Full HSV palette, Alpha slider, Hex & RGB input.",
    Value = Color3.fromRGB(255, 123, 84),
    Alpha = 0.9,
    Flag = "ESPColor",
})

VisualSub:CreateInput({
    Title = "Custom Webhook URL",
    Desc = "Single-line input with leading icon and clear button.",
    Placeholder = "https://discord.com/api/webhooks/...",
    InputIcon = "globe",
    Flag = "WebhookURL",
})

--==============================================================================
-- TAB 2: PLAYERS & MEDIA (Virtualizes until clicked!)
--==============================================================================
local MediaTab = Window:CreateTab({
    Title = "Players & Media",
    Icon = "image",
})

MediaTab:CreatePlayerPicker({
    Title = "Server Players",
    Desc = "Compact dropdown with avatars, search, and live distance.",
    Icon = "users",
    Multi = false,
    ShowDistance = true,
    Flag = "SelectedPlayer",
    Callback = function(plrName)
        Window:Notify({ Title = "Player Selected", Content = tostring(plrName), Type = "Info", Duration = 2 })
    end,
})

MediaTab:CreateImageCard({
    Title = "Featured Asset Preview",
    Desc = "Supports custom Size/Height, Fit/Crop, rbxassetid://, rbxthumb://, and fullscreen Lightbox!",
    Image = "rbxassetid://4483362458",
    Height = 140,
    ScaleType = "Fit",
    Buttons = {
        { Title = "Copy Asset ID", Callback = function() Window:Notify({ Title = "Asset", Content = "rbxassetid://4483362458", Duration = 2 }) end },
    },
})

MediaTab:CreateImageCarousel({
    Title = "Thumbnail Gallery",
    Desc = "Full-view Fit gallery with custom height, dot indicators, and Lightbox zoom.",
    Height = 165,
    ScaleType = "Fit",
    Images = {
        { Image = LazySunset:GameThumbnail(1818), Title = "Classic Crossroads" },
        { Image = LazySunset:PlayerThumbnail(1), Title = "Roblox Avatar Thumbnail" },
        { Image = "rbxassetid://7733960981", Title = "Icon Showcase" },
    },
})

MediaTab:CreateMusicPlayer({
    Title = "Music Player",
    SourceLabel = "Lazy Mix",
    AutoPlay = false,
    Volume = 0.75,
    Tracks = {
        {
            Title = "Night Vision",
            Artist = "Vex • Electronic Synth",
            Duration = 166,
            Cover = LazySunset:GameIcon(286090429),
            SoundId = "rbxassetid://1837849285",
        },
        {
            Title = "Night Drive Phonk",
            Artist = "Vex • Drift Phonk",
            Duration = 107,
            Cover = LazySunset:GameIcon(13772394625),
            SoundId = "rbxassetid://75764445212230",
        },
        {
            Title = "Festival Phonk",
            Artist = "Vex • Bass Phonk",
            Duration = 155,
            Cover = LazySunset:GameIcon(606849621),
            SoundId = "rbxassetid://80059228606274",
        },
        {
            Title = "Cinematic Phonk Horizon",
            Artist = "Vex • Atmospheric Phonk",
            Duration = 130,
            Cover = LazySunset:GameIcon(2753915549),
            SoundId = "rbxassetid://118241465317467",
        },
        {
            Title = "Full Throttle",
            Artist = "Vex • High Energy",
            Duration = 133,
            Cover = LazySunset:GameIcon(4924922222),
            SoundId = "rbxassetid://137189594264459",
        },
        {
            Title = "Lo-fi Chill A",
            Artist = "Chill Beats • Lo-Fi Study",
            Duration = 136,
            Cover = LazySunset:GameIcon(1537690962),
            SoundId = "rbxassetid://9043887091",
        },
    },
})

MediaTab:CreateParagraph({
    Title = "Material Design 3 Architecture",
    Content = "Right-click (PC) or long-press (Mobile) any card to pin it to Favorites, assign a quick keybind, reset to default, or copy its Flag/Value.",
    Buttons = {
        { Title = "Show Dialog", Callback = function()
            Window:Dialog({
                Title = "Confirm Action",
                Content = "This is a native Material Design 3 modal dialog with backdrop scrim.",
                Icon = "info",
            })
        end },
    },
})

local AdvAccordion = MediaTab:CreateAccordion({
    Title = "Advanced Media Options",
    Desc = "Collapsible container with lazy child mounting.",
    Expanded = false,
})
AdvAccordion:CreateToggle({
    Title = "High-Res Thumbnails",
    Value = true,
    Flag = "HiResThumbs",
})
AdvAccordion:CreateInput({
    Title = "Notes (Textarea)",
    MultiLine = true,
    Placeholder = "Write multi-line hub notes here...",
    Flag = "HubNotes",
})

MediaTab:CreateSection({ Title = "Extended UI Components", Icon = "layers" })

MediaTab:CreateDatepicker({
    Title = "Schedule Date",
    Desc = "Calendar portal with month switcher and Today shortcut.",
    Flag = "ScheduleDate",
})

MediaTab:CreateLink({
    Title = "GitHub Repository",
    Url = "https://github.com/JustASocial/lazy-sunset",
})

MediaTab:CreateRating({
    Title = "Rate Lazy Sunset UI",
    Desc = "Interactive star rating with hover preview.",
    Max = 5,
    Value = 5,
    Flag = "UIRating",
})

MediaTab:CreateQuote({
    Title = "Quote",
    Quote = "Simplicity is about subtracting the obvious and adding the meaningful.",
    Author = "John Maeda",
})

MediaTab:CreateToast({
    Title = "Trigger Toast Notification",
    Desc = "Click the bell icon to test toast notifications.",
    Content = "Toast notification triggered successfully!",
    ToastType = "Success",
})

MediaTab:CreateVideoPlayer({
    Title = "MP4 Video Player",
    Desc = "Full-featured video player with playlist, seekbar, speed, volume and fullscreen.",
    Height = 175,
    Videos = {
        { Title = "Showcase Clip #1", Video = "rbxassetid://5608339667" },
        { Title = "Showcase Clip #2", Video = "rbxassetid://5608327482" },
        { Title = "Showcase Clip #3", Video = "rbxassetid://5608410985" },
        { Title = "Showcase Clip #4", Video = "rbxassetid://5608400507" },
    },
})

MediaTab:CreateTreeView({
    Title = "Explorer TreeView",
    Desc = "Searchable hierarchy with Expand/Collapse All and Copy Path.",
    RootInstance = game:GetService("ReplicatedStorage"),
    Height = 165,
})

MediaTab:CreateTable({
    Title = "Spreadsheet Table",
    Desc = "Google Sheets style table: click headers to sort, click cells to edit.",
    Columns = { "Feature", "Status", "FPS" },
    Rows = {
        { "ChipGroup", "Smooth", "60" },
        { "LiveGraph", "Line", "60" },
        { "Lightbox", "Zoom+Pen", "60" },
    },
    Height = 130,
})

MediaTab:CreateSpinner({
    Title = "Background Sync Spinner",
    Desc = "Smooth gradient loading ring.",
    Active = true,
})

--==============================================================================
-- TAB 3: TELEMETRY & LOGS
--==============================================================================
local TelemetryTab = Window:CreateTab({
    Title = "Telemetry",
    Icon = "activity",
})

local FpsGraph = TelemetryTab:CreateLiveGraph({
    Title = "Real-Time Physics FPS",
    Suffix = " FPS",
    Min = 0,
    Max = 70,
    Interval = 0.5,
    Feed = function()
        local ok, fps = pcall(function() return math.round(workspace:GetRealPhysicsFPS()) end)
        return ok and fps or 60
    end,
})
FpsGraph:Push(60)

local LoadProgress = TelemetryTab:CreateProgressBar({
    Title = "Module Warmup Progress",
    Value = 82,
    Max = 100,
    Suffix = "%",
})

TelemetryTab:CreateKeyValueTable({
    Title = "Environment Diagnostics (Click Row to Copy)",
    Rows = {
        { Key = "Library", Value = "Lazy Sunset v" .. LazySunset.Version },
        { Key = "Render Mode", Value = Window.Mode },
        { Key = "PlaceId", Value = tostring(game.PlaceId) },
        { Key = "Virtualization", Value = "Enabled (Zero Idle Loops)" },
    },
})

local LogConsole = TelemetryTab:CreateConsole({
    Title = "Runtime Console",
    MaxLines = 100,
    Height = 130,
})
LogConsole:Info("Lazy Sunset initialized in non-blocking mode.")
LogConsole:Success("O(1) FlagRegistry and CommandIndex ready.")
LogConsole:Warn("Hold [V] to open the Radial Quick Wheel.")

TelemetryTab:CreateCode({
    Title = "Quick Loadstring Snippet",
    Language = "LUAU",
    Code = 'local LazySunset = loadstring(game:HttpGet("https://raw.githubusercontent.com/JustASocial/lazy-sunset/main/main.lua"))()\nlocal Window = LazySunset:CreateWindow({ Title = "My Hub", Mode = "Glass" })',
})

TelemetryTab:CreateDivider("End of Telemetry")
TelemetryTab:CreateSpace(8)

--==============================================================================
-- TAB 4: THEMES, DUAL MODE & CONFIG MANAGER
--==============================================================================
local SettingsTab = Window:CreateTab({
    Title = "Themes & Config",
    Icon = "palette",
})

SettingsTab:CreateSection({ Title = "Dual Render Engine & MD3 Themes", Icon = "sparkles" })

SettingsTab:CreateDropdown({
    Title = "Render Mode",
    Desc = "Switch seamlessly between opaque MD3 Standard and Liquid Glass.",
    Options = { "Standard", "Glass" },
    Value = Window.Mode,
    Flag = "RenderMode",
    Callback = function(mode)
        Window:SetMode(mode)
        HUD:SetTag("Mode", mode)
    end,
})

SettingsTab:CreateSlider({
    Title = "Glass Transparency",
    Min = 0.10,
    Max = 0.75,
    Step = 0.02,
    Value = 0.34,
    Flag = "GlassAlpha",
    Callback = function(v)
        Window:SetGlassTransparency(v)
    end,
})

SettingsTab:CreateDropdown({
    Title = "Built-in MD3 Theme",
    Options = { "Lazy Sunset", "Obsidian Cobalt", "Emerald Mist", "Amethyst Night", "Porcelain Light" },
    Value = "Lazy Sunset",
    Flag = "SelectedTheme",
    Callback = function(tName)
        Window:SetTheme(tName)
    end,
})

local seedDark = true
SettingsTab:CreateToggle({
    Title = "Seed Generator Dark Mode",
    Value = true,
    Callback = function(v)
        seedDark = v
    end,
})

SettingsTab:CreateColorpicker({
    Title = "MD3 Seed Color Generator",
    Desc = "Generates a full 16-token MD3 palette dynamically from any seed color.",
    Value = Color3.fromRGB(255, 123, 84),
    Callback = function(seedCol)
        local gen = LazySunset:GenerateThemeFromSeed(seedCol, seedDark)
        Window:SetTheme(gen)
    end,
})

SettingsTab:CreateSlider({
    Title = "UI Scale",
    Min = 0.75,
    Max = 1.35,
    Step = 0.05,
    Value = 1.0,
    Suffix = "x",
    Flag = "UIScale",
    Callback = function(s)
        Window:SetScale(s)
    end,
})

LazySunset:AddLocale("ru", {
    ["Combat"] = "Бой",
    ["Players & Media"] = "Игроки и Медиа",
    ["Telemetry"] = "Телеметрия",
    ["Themes & Config"] = "Темы и Настройки",
    ["Dual Render Engine & MD3 Themes"] = "Двойной рендер и MD3 Темы",
    ["Render Mode"] = "Режим рендера",
    ["Switch seamlessly between opaque MD3 Standard and Liquid Glass."] = "Плавное переключение между плотным MD3 Standard и Liquid Glass.",
    ["Glass Transparency"] = "Прозрачность стекла",
    ["Built-in MD3 Theme"] = "Встроенная MD3 Тема",
    ["Seed Generator Dark Mode"] = "Тёмный режим Seed-генератора",
    ["MD3 Seed Color Generator"] = "Генератор палитры по цвету",
    ["Generates a full 16-token MD3 palette dynamically from any seed color."] = "Динамически создаёт полную 16-токенную MD3 палитру из любого цвета.",
    ["UI Scale"] = "Масштаб интерфейса",
    ["Interface Language"] = "Язык интерфейса",
    ["Theme Background Image"] = "Фоновое изображение темы",
    ["Applies a custom image background across the window."] = "Накладывает кастомную картинку на фон всего окна.",
    ["Unlock Cursor When Open"] = "Разблокировать курсор при открытии",
    ["Automatically unlocks mouse in FPS / First-Person games while UI is visible."] = "Автоматически освобождает мышь в FPS-играх, пока открыто меню.",
    ["GUI ZIndex (DisplayOrder)"] = "ZIndex окна (DisplayOrder)",
    ["Adjust layer priority above or below other Roblox ScreenGuis."] = "Настройка приоритета слоя поверх или под другими ScreenGui.",
    ["Configuration Profiles"] = "Профили конфигурации",
    ["Profile Name"] = "Имя профиля",
    ["Save Profile"] = "Сохранить профиль",
    ["Load Profile"] = "Загрузить профиль",
    ["Export Clipboard"] = "Экспорт в буфер",
    ["Music Player"] = "Музыкальный плеер",
    ["Thumbnail Gallery"] = "Галерея обложек",
})

SettingsTab:CreateDropdown({
    Title = "Interface Language",
    Options = { "en", "ru" },
    Value = "en",
    Callback = function(lang)
        LazySunset:SetLocale(lang)
        Window:Notify({
            Title = lang == "ru" and "Локализация" or "Locale",
            Content = (lang == "ru" and "Язык изменён на: " or "Language set to: ") .. lang,
            Type = "Info",
            Duration = 2,
        })
    end,
})

SettingsTab:CreateToggle({
    Title = "Theme Background Image",
    Desc = "Applies a custom image background across the window.",
    Icon = "image",
    Value = false,
    Callback = function(v)
        if v then
            Window:SetBackgroundImage(LazySunset:GameThumbnail(1818), 0.78)
        else
            Window:ClearBackgroundImage()
        end
    end,
})

SettingsTab:CreateToggle({
    Title = "Unlock Cursor When Open",
    Desc = "Automatically unlocks mouse in FPS / First-Person games while UI is visible.",
    Icon = "compass",
    Value = true,
    Flag = "UnlockMouse",
    Callback = function(v)
        Window:SetUnlockMouse(v)
    end,
})

SettingsTab:CreateSlider({
    Title = "GUI ZIndex (DisplayOrder)",
    Desc = "Adjust layer priority above or below other Roblox ScreenGuis.",
    Min = 1,
    Max = 5000,
    Step = 100,
    Value = 1000,
    Flag = "DisplayOrder",
    Callback = function(v)
        Window:SetDisplayOrder(v)
    end,
})

SettingsTab:CreateToggle({
    Title = "Show Floating HUD",
    Value = true,
    Callback = function(v)
        HUD:SetVisible(v)
    end,
})

SettingsTab:CreateSection({ Title = "Configuration Profiles", Icon = "folder" })

local profileNameInput = SettingsTab:CreateInput({
    Title = "Profile Name",
    Desc = "Create or select a named configuration profile.",
    Value = "profile_default",
    Placeholder = "Enter profile name...",
})

local profilesList = Window.ConfigManager:List()
if #profilesList == 0 then profilesList = { "profile_default" } end

local ProfileDropdown = SettingsTab:CreateDropdown({
    Title = "Saved Profiles",
    Options = profilesList,
    Value = profilesList[1],
    Callback = function(sel)
        if sel then
            profileNameInput:Set(sel)
        end
    end,
})

local CfgGroup = SettingsTab:CreateGroup({ Direction = "Row", Columns = 2, Gap = 8 })
CfgGroup:CreateButton({
    Title = "Save Profile",
    Variant = "Filled",
    ButtonText = "Save",
    ButtonIcon = "check",
    Callback = function()
        local name = profileNameInput.Value
        Window.ConfigManager:Save(name)
        ProfileDropdown:Refresh(Window.ConfigManager:List(), true)
        Window:Notify({ Title = "Config Saved", Content = name, Type = "Success", Duration = 2.5 })
    end,
})
CfgGroup:CreateButton({
    Title = "Load Profile",
    Variant = "Tonal",
    ButtonText = "Load",
    ButtonIcon = "refresh-cw",
    Callback = function()
        local name = profileNameInput.Value
        local ok = Window.ConfigManager:Load(name)
        Window:Notify({
            Title = ok and "Config Loaded" or "Not Found",
            Content = name,
            Type = ok and "Success" or "Warning",
            Duration = 2.5,
        })
    end,
})

local CfgGroup2 = SettingsTab:CreateGroup({ Direction = "Row", Columns = 2, Gap = 8 })
CfgGroup2:CreateButton({
    Title = "Export JSON",
    Variant = "Outlined",
    ButtonText = "Export",
    ButtonIcon = "copy",
    Callback = function()
        Window.ConfigManager:Export()
        Window:Notify({ Title = "Exported", Content = "Config JSON copied to clipboard.", Type = "Success", Duration = 2.5 })
    end,
})
CfgGroup2:CreateButton({
    Title = "Reset All Flags",
    Variant = "Outlined",
    ButtonText = "Reset",
    ButtonIcon = "trash-2",
    Callback = function()
        Window.ConfigManager:ResetAll()
        Window:Notify({ Title = "Reset Complete", Content = "All flags restored to defaults.", Type = "Warning", Duration = 2.5 })
    end,
})

-- Synchronous O(1) Flag access works even for elements on unopened tabs:
task.defer(function()
    if Window.Flags["MaxTargets"] then
        Window.Flags["MaxTargets"]:Set(6, true)
    end
    LoadProgress:Set(100)
end)

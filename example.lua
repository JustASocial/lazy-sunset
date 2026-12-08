--[[
    Lazy Sunset UI Library — Complete Showcase (example.lua)
    Demonstrates:
      - KeySystem, OpenButton (drag-vs-tap), FloatingHUD, RadialWheel, CommandPalette (Ctrl+K)
      - Dual Render Engine (Standard <-> Glass) & all 5 MD3 Themes + Seed Generator
      - Smart Tab Virtualization + O(1) FlagRegistry + Debounced ConfigManager
      - All 16 Base Elements + All 20 New Elements & Mechanics
--]]

local LazySunset = (function()

local Instance_new = Instance.new
local Color3_fromRGB = Color3.fromRGB
local Color3_fromHSV = Color3.fromHSV
local Color3_new = Color3.new
local UDim2_fromOffset = UDim2.fromOffset
local UDim2_fromScale = UDim2.fromScale
local UDim2_new = UDim2.new
local UDim_new = UDim.new
local Vector2_new = Vector2.new
local TweenInfo_new = TweenInfo.new
local NumberSequence_new = NumberSequence.new
local NumberSequenceKeypoint_new = NumberSequenceKeypoint.new
local ColorSequence_new = ColorSequence.new
local ColorSequenceKeypoint_new = ColorSequenceKeypoint.new
local Rect_new = Rect.new

local math_clamp = math.clamp
local math_floor = math.floor
local math_round = math.round
local math_ceil = math.ceil
local math_max = math.max
local math_min = math.min
local math_abs = math.abs
local math_sin = math.sin
local math_cos = math.cos
local math_pi = math.pi
local math_atan2 = math.atan2
local math_sqrt = math.sqrt
local math_random = math.random
local math_log10 = math.log10

local table_insert = table.insert
local table_remove = table.remove
local table_sort = table.sort
local table_concat = table.concat
local table_clear = table.clear

local string_lower = string.lower
local string_upper = string.upper
local string_find = string.find
local string_format = string.format
local string_gsub = string.gsub
local string_sub = string.sub
local string_match = string.match
local string_len = string.len

local task_spawn = task.spawn
local task_defer = task.defer
local task_wait = task.wait
local task_delay = task.delay
local task_cancel = task.cancel
local os_clock = os.clock
local os_date = os.date

local pcall = pcall
local pairs = pairs
local ipairs = ipairs
local next = next
local type = type
local typeof = typeof
local tostring = tostring
local tonumber = tonumber
local setmetatable = setmetatable
local unpack = unpack or table.unpack

local cloneref = cloneref or clonereference or function(inst)
    return inst
end

local function GetService(name)
    local ok, svc = pcall(game.GetService, game, name)
    if ok and svc then
        return cloneref(svc)
    end
    return nil
end

local Players = GetService("Players")
local UserInputService = GetService("UserInputService")
local TweenService = GetService("TweenService")
local HttpService = GetService("HttpService")
local RunService = GetService("RunService")
local GuiService = GetService("GuiService")
local TextService = GetService("TextService")
local CoreGui = GetService("CoreGui")

local LocalPlayer = Players and Players.LocalPlayer
if not LocalPlayer and Players then
    LocalPlayer = Players:GetPropertyChangedSignal("LocalPlayer") and Players.LocalPlayer
end

local LazySunset = {
    Version = "1.0.0",
    Name = "Lazy Sunset",
    _windows = {},
    _themes = {},
    _locales = {},
    _activeLocale = "en",
}

local Env = {}

function Env.IsMobile()
    if not UserInputService then
        return false
    end
    local ok, result = pcall(function()
        return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    end)
    return ok and result or false
end

function Env.RandomName(prefix)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local len = #chars
    local out = {}
    for i = 1, 14 do
        local idx = math_random(1, len)
        out[i] = string_sub(chars, idx, idx)
    end
    if prefix then
        return prefix .. "_" .. table_concat(out)
    end
    return table_concat(out)
end

function Env.GetGuiParent(secureMode)
    if secureMode ~= false then
        if type(gethui) == "function" then
            local ok, hui = pcall(gethui)
            if ok and typeof(hui) == "Instance" then
                return hui, true
            end
        end
    end
    if CoreGui then
        local ok = pcall(function()
            local _ = CoreGui.Name
        end)
        if ok then
            return CoreGui, false
        end
    end
    if LocalPlayer then
        local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pgui then
            return pgui, false
        end
    end
    return CoreGui, false
end

function Env.ProtectGui(gui)
    if type(syn) == "table" and type(syn.protect_gui) == "function" then
        pcall(syn.protect_gui, gui)
    elseif type(protectgui) == "function" then
        pcall(protectgui, gui)
    end
end

function Env.CleanupOldInstances(parent, tagName)
    if not parent then
        return
    end
    local ok, children = pcall(parent.GetChildren, parent)
    if not ok or type(children) ~= "table" then
        return
    end
    for _, child in ipairs(children) do
        local okAttr, val = pcall(child.GetAttribute, child, tagName)
        if okAttr and val == true then
            pcall(child.Destroy, child)
        end
    end
end

function Env.HttpGet(url)
    local reqFn = request or http_request or (syn and syn.request) or (http and http.request)
    if type(reqFn) == "function" then
        local ok, res = pcall(reqFn, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and (res.StatusCode == nil or (res.StatusCode >= 200 and res.StatusCode < 300)) and type(res.Body) == "string" then
            return true, res.Body
        end
    end
    local okGet, body = pcall(function()
        return game:HttpGet(url)
    end)
    if okGet and type(body) == "string" and #body > 0 then
        return true, body
    end
    if HttpService then
        local okHttp, resHttp = pcall(HttpService.GetAsync, HttpService, url)
        if okHttp and type(resHttp) == "string" then
            return true, resHttp
        end
    end
    return false, nil
end

function Env.SetClipboard(text)
    local str = tostring(text or "")
    local clipFn = setclipboard or toclipboard or (syn and syn.write_clipboard) or set_clipboard
    if type(clipFn) == "function" then
        local ok = pcall(clipFn, str)
        if ok then
            return true
        end
    end
    return false
end

Env.HasFS = (type(writefile) == "function" and type(readfile) == "function")

function Env.IsFolder(path)
    if type(isfolder) ~= "function" then
        return false
    end
    local ok, res = pcall(isfolder, path)
    return ok and res == true
end

function Env.MakeFolder(path)
    if type(makefolder) ~= "function" then
        return false
    end
    local ok = pcall(makefolder, path)
    return ok
end

function Env.IsFile(path)
    if type(isfile) ~= "function" then
        return false
    end
    local ok, res = pcall(isfile, path)
    return ok and res == true
end

function Env.ReadFile(path)
    if type(readfile) ~= "function" then
        return nil
    end
    local ok, res = pcall(readfile, path)
    if ok and type(res) == "string" then
        return res
    end
    return nil
end

function Env.WriteFile(path, content)
    if type(writefile) ~= "function" then
        return false
    end
    local ok = pcall(writefile, path, content)
    return ok
end

function Env.DelFile(path)
    if type(delfile) ~= "function" then
        return false
    end
    local ok = pcall(delfile, path)
    return ok
end

function Env.ListFiles(folder)
    if type(listfiles) ~= "function" then
        return {}
    end
    local ok, res = pcall(listfiles, folder)
    if ok and type(res) == "table" then
        return res
    end
    return {}
end

function Env.GetCustomAsset(pathOrUrl)
    if type(getcustomasset) ~= "function" then
        return nil
    end
    if type(pathOrUrl) ~= "string" then
        return nil
    end
    if string_find(pathOrUrl, "^https?://") then
        local ok, body = Env.HttpGet(pathOrUrl)
        if ok and body and Env.HasFS then
            local cacheDir = "LazySunset_AssetCache"
            if not Env.IsFolder(cacheDir) then
                Env.MakeFolder(cacheDir)
            end
            local hash = 0
            for i = 1, #pathOrUrl do
                hash = (hash * 31 + string.byte(pathOrUrl, i)) % 2147483647
            end
            local ext = string_match(pathOrUrl, "%.([a-zA-Z0-9]+)%??") or "png"
            local filePath = cacheDir .. "/img_" .. tostring(hash) .. "." .. ext
            if Env.WriteFile(filePath, body) then
                local okAsset, assetId = pcall(getcustomasset, filePath)
                if okAsset and type(assetId) == "string" then
                    return assetId
                end
            end
        end
        return nil
    end
    local okAsset, assetId = pcall(getcustomasset, pathOrUrl)
    return okAsset and assetId or nil
end

function Env.JsonEncode(tbl)
    if not HttpService then
        return nil
    end
    local ok, res = pcall(HttpService.JSONEncode, HttpService, tbl)
    return ok and res or nil
end

function Env.JsonDecode(str)
    if not HttpService or type(str) ~= "string" then
        return nil
    end
    local ok, res = pcall(HttpService.JSONDecode, HttpService, str)
    return ok and res or nil
end

local Janitor = {}
Janitor.__index = Janitor

function Janitor.new()
    return setmetatable({
        _items = {},
        _keyed = {},
        _cleaned = false,
    }, Janitor)
end

function Janitor:Add(item, methodName, key)
    if self._cleaned or item == nil then
        return item
    end
    if key ~= nil then
        self:Remove(key)
        self._keyed[key] = { item = item, method = methodName }
    else
        table_insert(self._items, { item = item, method = methodName })
    end
    return item
end

function Janitor:Connect(signal, fn, key)
    if self._cleaned or not signal then
        return nil
    end
    local conn = signal:Connect(fn)
    self:Add(conn, "Disconnect", key)
    return conn
end

function Janitor:Spawn(fn, ...)
    if self._cleaned then
        return nil
    end
    local thread = task_spawn(fn, ...)
    self:Add(thread, "Cancel")
    return thread
end

function Janitor:Delay(seconds, fn, key)
    if self._cleaned then
        return nil
    end
    local thread = task_delay(seconds, fn)
    self:Add(thread, "Cancel", key)
    return thread
end

local function DestroyEntry(entry)
    local item = entry.item
    local method = entry.method
    if item == nil then
        return
    end
    local t = type(item)
    if method == "Cancel" or t == "thread" then
        pcall(task_cancel, item)
    elseif t == "function" then
        pcall(item)
    elseif typeof(item) == "RBXScriptConnection" then
        if item.Connected then
            pcall(item.Disconnect, item)
        end
    elseif typeof(item) == "Instance" then
        pcall(item.Destroy, item)
    elseif t == "table" then
        local m = method and item[method] or item.Destroy or item.Disconnect or item.Clean
        if type(m) == "function" then
            pcall(m, item)
        end
    end
end

function Janitor:Remove(key)
    local entry = self._keyed[key]
    if entry then
        self._keyed[key] = nil
        DestroyEntry(entry)
    end
end

function Janitor:Clean()
    if self._cleaned then
        return
    end
    self._cleaned = true
    for key, entry in pairs(self._keyed) do
        self._keyed[key] = nil
        DestroyEntry(entry)
    end
    for i = #self._items, 1, -1 do
        local entry = self._items[i]
        self._items[i] = nil
        DestroyEntry(entry)
    end
end

local TweenManager = {}
local ActiveTweens = setmetatable({}, { __mode = "k" })

local Tweens = {
    Instant = TweenInfo_new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Fast = TweenInfo_new(0.16, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
    Standard = TweenInfo_new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    Expressive = TweenInfo_new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    Morph = TweenInfo_new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

function TweenManager.Play(inst, info, props, groupKey)
    if not inst or not TweenService then
        return nil
    end
    local slot = groupKey or "default"
    local instTweens = ActiveTweens[inst]
    if instTweens then
        local prev = instTweens[slot]
        if prev then
            pcall(prev.Cancel, prev)
            instTweens[slot] = nil
        end
    else
        instTweens = {}
        ActiveTweens[inst] = instTweens
    end
    local ok, tween = pcall(TweenService.Create, TweenService, inst, info or Tweens.Fast, props)
    if not ok or not tween then
        for prop, val in pairs(props) do
            pcall(function()
                inst[prop] = val
            end)
        end
        return nil
    end
    instTweens[slot] = tween
    local conn
    conn = tween.Completed:Connect(function()
        if conn then
            conn:Disconnect()
        end
        local map = ActiveTweens[inst]
        if map and map[slot] == tween then
            map[slot] = nil
        end
    end)
    tween:Play()
    return tween
end

function TweenManager.CancelAll(inst)
    local instTweens = ActiveTweens[inst]
    if not instTweens then
        return
    end
    for slot, tween in pairs(instTweens) do
        pcall(tween.Cancel, tween)
        instTweens[slot] = nil
    end
end

local UI = {}

local function ResolveKeyCode(nameOrEnum, fallback)
    if typeof(nameOrEnum) == "EnumItem" then
        return nameOrEnum
    end
    if type(nameOrEnum) == "string" and #nameOrEnum > 0 then
        local ok, kc = pcall(function()
            return Enum.KeyCode[nameOrEnum]
        end)
        if ok and typeof(kc) == "EnumItem" then
            return kc
        end
    end
    return fallback
end

function UI.Create(className, props, children)
    local inst = Instance_new(className)
    if inst:IsA("GuiBase2d") then
        inst.AutoLocalize = false
    end
    if props then
        local parent = props.Parent
        for k, v in pairs(props) do
            if k ~= "Parent" then
                inst[k] = v
            end
        end
        if children then
            for _, child in ipairs(children) do
                if child then
                    child.Parent = inst
                end
            end
        end
        if parent then
            inst.Parent = parent
        end
    elseif children then
        for _, child in ipairs(children) do
            if child then
                child.Parent = inst
            end
        end
    end
    return inst
end

function UI.Corner(parent, radius)
    return UI.Create("UICorner", {
        CornerRadius = typeof(radius) == "UDim" and radius or UDim_new(0, radius or 10),
        Parent = parent,
    })
end

function UI.Stroke(parent, color, thickness, transparency)
    return UI.Create("UIStroke", {
        Color = color or Color3_fromRGB(60, 60, 75),
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

function UI.Padding(parent, top, right, bottom, left)
    local t = top or 0
    local r = right or t
    local b = bottom or t
    local l = left or r
    return UI.Create("UIPadding", {
        PaddingTop = UDim_new(0, t),
        PaddingRight = UDim_new(0, r),
        PaddingBottom = UDim_new(0, b),
        PaddingLeft = UDim_new(0, l),
        Parent = parent,
    })
end

function UI.List(parent, direction, padding, hAlign, vAlign, sortOrder)
    return UI.Create("UIListLayout", {
        FillDirection = direction or Enum.FillDirection.Vertical,
        Padding = UDim_new(0, padding or 8),
        HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
        VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
        SortOrder = sortOrder or Enum.SortOrder.LayoutOrder,
        Parent = parent,
    })
end

function UI.GetPointerPos(input)
    local pos = input and input.Position
    if pos then
        return pos.X, pos.Y
    end
    if UserInputService then
        local ok, loc = pcall(UserInputService.GetMouseLocation, UserInputService)
        if ok and loc then
            return loc.X, loc.Y
        end
    end
    return 0, 0
end

LazySunset._locales["en"] = {
    SearchPlaceholder = "Search commands, tabs, themes... (Ctrl+K)",
    SidebarSearch = "Search...",
    Favorites = "Favorites",
    NoFavorites = "No favorite elements yet.\nRight-click or long-press any element to pin it here.",
    CommandPaletteTitle = "Command Palette",
    CommandPaletteHint = "Type to jump to any tab, element, or theme...",
    NoResults = "No matching items found.",
    ResetDefault = "Reset to Default",
    PinFavorite = "Pin to Favorites",
    UnpinFavorite = "Remove from Favorites",
    BindKey = "Set Keybind",
    ClearBind = "Clear Keybind",
    CopyFlag = "Copy Flag",
    CopyValue = "Copy Value",
    Copied = "Copied!",
    KeySystemTitle = "Key Verification",
    KeySystemPlaceholder = "Enter access key...",
    Submit = "Verify Key",
    GetKey = "Get Key",
    InvalidKey = "Invalid key. Please verify and try again.",
    KeySuccess = "Key verified! Welcome.",
    WaitingKey = "Press any key...",
    Cancel = "Cancel",
    Confirm = "Confirm",
    Close = "Close",
    Clear = "Clear",
    All = "All",
    Selected = "selected",
    None = "None",
    SearchOptions = "Filter options...",
    SearchPlayers = "Search players...",
    PressKey = "Press a key",
    Hold = "Hold",
    Toggle = "Toggle",
    Always = "Always",
    RadialHint = "Move pointer & release to trigger",
    ModeStandard = "Standard",
    ModeGlass = "Glass",
}

LazySunset._locales["ru"] = {
    SearchPlaceholder = "Поиск команд, вкладок, тем... (Ctrl+K)",
    SidebarSearch = "Поиск...",
    Favorites = "Избранное",
    NoFavorites = "Пока нет закрепленных элементов.\nНажмите ПКМ или удерживайте элемент, чтобы добавить.",
    CommandPaletteTitle = "Палитра команд",
    CommandPaletteHint = "Введите название вкладки, элемента или темы...",
    NoResults = "Ничего не найдено.",
    ResetDefault = "Сбросить по умолчанию",
    PinFavorite = "В Избранное",
    UnpinFavorite = "Убрать из Избранного",
    BindKey = "Назначить бинд",
    ClearBind = "Очистить бинд",
    CopyFlag = "Копировать Flag",
    CopyValue = "Копировать Value",
    Copied = "Скопировано!",
    KeySystemTitle = "Проверка ключа",
    KeySystemPlaceholder = "Введите ключ доступа...",
    Submit = "Проверить",
    GetKey = "Получить ключ",
    InvalidKey = "Неверный ключ. Попробуйте снова.",
    KeySuccess = "Ключ подтвержден!",
    WaitingKey = "Нажмите клавишу...",
    Cancel = "Отмена",
    Confirm = "Подтвердить",
    Close = "Закрыть",
    Clear = "Очистить",
    All = "Все",
    Selected = "выбрано",
    None = "Не выбрано",
    SearchOptions = "Поиск вариантов...",
    SearchPlayers = "Поиск игроков...",
    PressKey = "Нажмите клавишу",
    Hold = "Удержание",
    Toggle = "Перекл.",
    Always = "Всегда",
    RadialHint = "Наведите курсор и отпустите клавишу",
    ModeStandard = "Standard",
    ModeGlass = "Glass",
}

function LazySunset:SetLocale(lang)
    if type(lang) == "string" and self._locales[lang] then
        self._activeLocale = lang
        for _, win in ipairs(self._windows) do
            if win and not win._destroyed and win._applyLocale then
                win:_applyLocale()
            end
        end
    end
end

function LazySunset:AddLocale(lang, dict)
    if type(lang) ~= "string" or type(dict) ~= "table" then
        return
    end
    self._locales[lang] = self._locales[lang] or {}
    for k, v in pairs(dict) do
        self._locales[lang][k] = v
    end
end

local function BindLocale(win, fn)
    if not win or type(fn) ~= "function" then
        return
    end
    win._localeBindings = win._localeBindings or {}
    table_insert(win._localeBindings, fn)
end

local function T(key, fallback)
    local active = LazySunset._locales[LazySunset._activeLocale]
    if active and active[key] ~= nil then
        return active[key]
    end
    local en = LazySunset._locales["en"]
    if en and en[key] ~= nil then
        return en[key]
    end
    return fallback or key
end

local MD3_TOKENS = {
    "Primary",
    "OnPrimary",
    "PrimaryContainer",
    "OnPrimaryContainer",
    "Secondary",
    "Surface",
    "SurfaceContainerLow",
    "SurfaceContainer",
    "SurfaceContainerHigh",
    "Outline",
    "OutlineVariant",
    "OnSurface",
    "OnSurfaceVariant",
    "Error",
    "Success",
    "Warning",
}

local function HexToColor3(hex)
    hex = string_gsub(tostring(hex), "#", "")
    if #hex == 6 then
        local r = tonumber(string_sub(hex, 1, 2), 16) or 255
        local g = tonumber(string_sub(hex, 3, 4), 16) or 255
        local b = tonumber(string_sub(hex, 5, 6), 16) or 255
        return Color3_fromRGB(r, g, b)
    end
    return Color3_fromRGB(255, 255, 255)
end

local function Color3ToHex(c)
    local r = math_clamp(math_round(c.R * 255), 0, 255)
    local g = math_clamp(math_round(c.G * 255), 0, 255)
    local b = math_clamp(math_round(c.B * 255), 0, 255)
    return string_format("#%02X%02X%02X", r, g, b)
end

local function RelativeLuminance(c)
    local function ch(v)
        return (v <= 0.03928) and (v / 12.92) or ((v + 0.055) / 1.055) ^ 2.4
    end
    return 0.2126 * ch(c.R) + 0.7152 * ch(c.G) + 0.0722 * ch(c.B)
end

local function RGBToHSL(c)
    local r, g, b = c.R, c.G, c.B
    local maxC = math_max(r, g, b)
    local minC = math_min(r, g, b)
    local l = (maxC + minC) * 0.5
    if maxC == minC then
        return 0, 0, l
    end
    local d = maxC - minC
    local s = l > 0.5 and d / (2 - maxC - minC) or d / (maxC + minC)
    local h
    if maxC == r then
        h = (g - b) / d + (g < b and 6 or 0)
    elseif maxC == g then
        h = (b - r) / d + 2
    else
        h = (r - g) / d + 4
    end
    h = h / 6
    return h, s, l
end

local function HSLToRGB(h, s, l)
    h = h % 1
    s = math_clamp(s, 0, 1)
    l = math_clamp(l, 0, 1)
    if s == 0 then
        return Color3_new(l, l, l)
    end
    local function hue2rgb(p, q, t)
        if t < 0 then t = t + 1 end
        if t > 1 then t = t - 1 end
        if t < 1 / 6 then return p + (q - p) * 6 * t end
        if t < 1 / 2 then return q end
        if t < 2 / 3 then return p + (q - p) * (2 / 3 - t) * 6 end
        return p
    end
    local q = l < 0.5 and l * (1 + s) or l + s - l * s
    local p = 2 * l - q
    return Color3_new(hue2rgb(p, q, h + 1 / 3), hue2rgb(p, q, h), hue2rgb(p, q, h - 1 / 3))
end

LazySunset._themes["Lazy Sunset"] = {
    IsDark = true,
    Primary = HexToColor3("#F4F4F5"),
    OnPrimary = HexToColor3("#09090B"),
    PrimaryContainer = HexToColor3("#27272A"),
    OnPrimaryContainer = HexToColor3("#FAFAFA"),
    Secondary = HexToColor3("#D4D4D8"),
    Surface = HexToColor3("#09090B"),
    SurfaceContainerLow = HexToColor3("#0E0E12"),
    SurfaceContainer = HexToColor3("#141418"),
    SurfaceContainerHigh = HexToColor3("#1C1C22"),
    Outline = HexToColor3("#32323B"),
    OutlineVariant = HexToColor3("#222229"),
    OnSurface = HexToColor3("#F4F4F5"),
    OnSurfaceVariant = HexToColor3("#A1A1AA"),
    Error = HexToColor3("#EF4444"),
    Success = HexToColor3("#22C55E"),
    Warning = HexToColor3("#EAB308"),
}

LazySunset._themes["Obsidian Cobalt"] = {
    IsDark = true,
    Primary = HexToColor3("#4C8DF6"),
    OnPrimary = HexToColor3("#051937"),
    PrimaryContainer = HexToColor3("#142C54"),
    OnPrimaryContainer = HexToColor3("#D7E6FF"),
    Secondary = HexToColor3("#7CB3FF"),
    Surface = HexToColor3("#090C12"),
    SurfaceContainerLow = HexToColor3("#0E131C"),
    SurfaceContainer = HexToColor3("#141A26"),
    SurfaceContainerHigh = HexToColor3("#1B2333"),
    Outline = HexToColor3("#303B50"),
    OutlineVariant = HexToColor3("#202838"),
    OnSurface = HexToColor3("#EDF2FA"),
    OnSurfaceVariant = HexToColor3("#8E9CB3"),
    Error = HexToColor3("#F87171"),
    Success = HexToColor3("#34D399"),
    Warning = HexToColor3("#FBBF24"),
}

LazySunset._themes["Emerald Mist"] = {
    IsDark = true,
    Primary = HexToColor3("#3DD68C"),
    OnPrimary = HexToColor3("#032817"),
    PrimaryContainer = HexToColor3("#0F3B26"),
    OnPrimaryContainer = HexToColor3("#C8FFE3"),
    Secondary = HexToColor3("#6EE7B7"),
    Surface = HexToColor3("#090F0D"),
    SurfaceContainerLow = HexToColor3("#0E1714"),
    SurfaceContainer = HexToColor3("#14201C"),
    SurfaceContainerHigh = HexToColor3("#1B2B26"),
    Outline = HexToColor3("#2C403A"),
    OutlineVariant = HexToColor3("#1D2C27"),
    OnSurface = HexToColor3("#EAF4F0"),
    OnSurfaceVariant = HexToColor3("#8BA49B"),
    Error = HexToColor3("#F87171"),
    Success = HexToColor3("#3DD68C"),
    Warning = HexToColor3("#FBBF24"),
}

LazySunset._themes["Amethyst Night"] = {
    IsDark = true,
    Primary = HexToColor3("#B69DF8"),
    OnPrimary = HexToColor3("#220D4E"),
    PrimaryContainer = HexToColor3("#331F61"),
    OnPrimaryContainer = HexToColor3("#EAE1FF"),
    Secondary = HexToColor3("#D0BCFF"),
    Surface = HexToColor3("#0C0A11"),
    SurfaceContainerLow = HexToColor3("#120F1A"),
    SurfaceContainer = HexToColor3("#181423"),
    SurfaceContainerHigh = HexToColor3("#211C2F"),
    Outline = HexToColor3("#3A334D"),
    OutlineVariant = HexToColor3("#272236"),
    OnSurface = HexToColor3("#F2EEFA"),
    OnSurfaceVariant = HexToColor3("#A79CBD"),
    Error = HexToColor3("#F2798F"),
    Success = HexToColor3("#4ADE80"),
    Warning = HexToColor3("#FCD34D"),
}

LazySunset._themes["Porcelain Light"] = {
    IsDark = false,
    Primary = HexToColor3("#4F46E5"),
    OnPrimary = HexToColor3("#FFFFFF"),
    PrimaryContainer = HexToColor3("#E0E7FF"),
    OnPrimaryContainer = HexToColor3("#1E1B4B"),
    Secondary = HexToColor3("#6366F1"),
    Surface = HexToColor3("#F5F6FA"),
    SurfaceContainerLow = HexToColor3("#FFFFFF"),
    SurfaceContainer = HexToColor3("#ECEDF4"),
    SurfaceContainerHigh = HexToColor3("#E2E4EE"),
    Outline = HexToColor3("#B9BED1"),
    OutlineVariant = HexToColor3("#D4D7E5"),
    OnSurface = HexToColor3("#181A24"),
    OnSurfaceVariant = HexToColor3("#565C73"),
    Error = HexToColor3("#DC2626"),
    Success = HexToColor3("#16A34A"),
    Warning = HexToColor3("#D97706"),
}

function LazySunset:GenerateThemeFromSeed(seedColor, isDark)
    if type(seedColor) == "string" then
        seedColor = HexToColor3(seedColor)
    end
    if typeof(seedColor) ~= "Color3" then
        seedColor = HexToColor3("#FF7B54")
    end
    local dark = isDark ~= false
    local h, s, _ = RGBToHSL(seedColor)
    local ns = math_clamp(s * 0.25, 0.05, 0.20)

    if dark then
        local primary = HSLToRGB(h, math_clamp(s, 0.58, 0.92), 0.68)
        local onPrimary = RelativeLuminance(primary) > 0.42 and HSLToRGB(h, 0.55, 0.12) or Color3_fromRGB(255, 255, 255)
        local primaryContainer = HSLToRGB(h, math_clamp(s * 0.65, 0.35, 0.72), 0.24)
        local onPrimaryContainer = HSLToRGB(h, math_clamp(s * 0.8, 0.4, 0.9), 0.90)
        return {
            IsDark = true,
            Primary = primary,
            OnPrimary = onPrimary,
            PrimaryContainer = primaryContainer,
            OnPrimaryContainer = onPrimaryContainer,
            Secondary = HSLToRGB((h + 0.06) % 1, math_clamp(s * 0.85, 0.45, 0.88), 0.72),
            Surface = HSLToRGB(h, ns, 0.052),
            SurfaceContainerLow = HSLToRGB(h, ns, 0.078),
            SurfaceContainer = HSLToRGB(h, ns, 0.105),
            SurfaceContainerHigh = HSLToRGB(h, ns, 0.145),
            Outline = HSLToRGB(h, ns * 1.15, 0.30),
            OutlineVariant = HSLToRGB(h, ns * 1.1, 0.21),
            OnSurface = HSLToRGB(h, 0.12, 0.94),
            OnSurfaceVariant = HSLToRGB(h, 0.14, 0.70),
            Error = HexToColor3("#F26B6B"),
            Success = HexToColor3("#4ADE80"),
            Warning = HexToColor3("#FBBF24"),
        }
    else
        local primary = HSLToRGB(h, math_clamp(s, 0.55, 0.88), 0.48)
        local onPrimary = RelativeLuminance(primary) > 0.48 and Color3_fromRGB(18, 18, 24) or Color3_fromRGB(255, 255, 255)
        local primaryContainer = HSLToRGB(h, math_clamp(s * 0.75, 0.45, 0.88), 0.90)
        local onPrimaryContainer = HSLToRGB(h, math_clamp(s * 0.75, 0.45, 0.85), 0.18)
        return {
            IsDark = false,
            Primary = primary,
            OnPrimary = onPrimary,
            PrimaryContainer = primaryContainer,
            OnPrimaryContainer = onPrimaryContainer,
            Secondary = HSLToRGB((h + 0.06) % 1, math_clamp(s * 0.78, 0.45, 0.85), 0.56),
            Surface = HSLToRGB(h, ns * 0.7, 0.96),
            SurfaceContainerLow = Color3_fromRGB(255, 255, 255),
            SurfaceContainer = HSLToRGB(h, ns * 0.8, 0.925),
            SurfaceContainerHigh = HSLToRGB(h, ns * 0.9, 0.885),
            Outline = HSLToRGB(h, ns * 0.9, 0.74),
            OutlineVariant = HSLToRGB(h, ns * 0.85, 0.84),
            OnSurface = HSLToRGB(h, 0.18, 0.12),
            OnSurfaceVariant = HSLToRGB(h, 0.14, 0.38),
            Error = HexToColor3("#DC2626"),
            Success = HexToColor3("#16A34A"),
            Warning = HexToColor3("#D97706"),
        }
    end
end

local function NormalizeThemeTable(themeTbl)
    local base = LazySunset._themes["Lazy Sunset"]
    local out = {
        IsDark = themeTbl.IsDark ~= nil and themeTbl.IsDark or true,
    }
    for _, token in ipairs(MD3_TOKENS) do
        local v = themeTbl[token]
        if typeof(v) == "Color3" then
            out[token] = v
        elseif type(v) == "string" then
            out[token] = HexToColor3(v)
        elseif type(v) == "table" and v[1] and v[2] and v[3] then
            out[token] = Color3_fromRGB(v[1], v[2], v[3])
        else
            out[token] = base[token]
        end
    end
    out.BackgroundImage = themeTbl.BackgroundImage
    out.BackgroundImageTransparency = themeTbl.BackgroundImageTransparency
    out.BackgroundScaleType = themeTbl.BackgroundScaleType
    return out
end

function LazySunset:AddTheme(name, themeTable)
    if type(name) ~= "string" or type(themeTable) ~= "table" then
        return nil
    end
    local normalized = NormalizeThemeTable(themeTable)
    self._themes[name] = normalized
    for _, win in ipairs(self._windows) do
        if win._rebuildThemeCommands then
            win:_rebuildThemeCommands()
        end
    end
    return normalized
end

function LazySunset:GetTheme(nameOrTable)
    if type(nameOrTable) == "table" then
        return NormalizeThemeTable(nameOrTable)
    end
    return self._themes[nameOrTable] or self._themes["Lazy Sunset"]
end

function LazySunset:GetThemes()
    local list = {}
    for name in pairs(self._themes) do
        table_insert(list, name)
    end
    table_sort(list)
    return list
end

function LazySunset:ExportThemeJSON(themeOrName)
    local theme = self:GetTheme(themeOrName)
    local payload = { IsDark = theme.IsDark }
    for _, token in ipairs(MD3_TOKENS) do
        payload[token] = Color3ToHex(theme[token])
    end
    return Env.JsonEncode(payload)
end

function LazySunset:ImportThemeJSON(jsonStr, registerName)
    local decoded = Env.JsonDecode(jsonStr)
    if type(decoded) ~= "table" then
        return nil
    end
    local normalized = NormalizeThemeTable(decoded)
    if type(registerName) == "string" and #registerName > 0 then
        self._themes[registerName] = normalized
    end
    return normalized
end

local function BindTheme(win, inst, propMap)
    if not win or not inst then
        return
    end
    local theme = win.Theme
    for prop, token in pairs(propMap) do
        if type(token) == "function" then
            inst[prop] = token(theme, win)
        else
            inst[prop] = theme[token]
        end
    end
    table_insert(win._themeBindings, {
        inst = inst,
        props = propMap,
    })
end

local function BindMode(win, fn)
    if not win or type(fn) ~= "function" then
        return
    end
    fn(win.Mode, win.Theme, win, false)
    table_insert(win._modeBindings, fn)
end

local function ApplyThemeToWindow(win, animated)
    local theme = win.Theme
    local bindings = win._themeBindings
    local aliveCount = 0
    for i = 1, #bindings do
        local entry = bindings[i]
        local inst = entry.inst
        if inst and inst.Parent ~= nil then
            aliveCount = aliveCount + 1
            bindings[aliveCount] = entry
            if animated then
                local tweenProps = {}
                for prop, token in pairs(entry.props) do
                    tweenProps[prop] = type(token) == "function" and token(theme, win) or theme[token]
                end
                TweenManager.Play(inst, Tweens.Morph, tweenProps, "theme")
            else
                for prop, token in pairs(entry.props) do
                    inst[prop] = type(token) == "function" and token(theme, win) or theme[token]
                end
            end
        end
    end
    for i = aliveCount + 1, #bindings do
        bindings[i] = nil
    end

    local modeBindings = win._modeBindings
    for i = 1, #modeBindings do
        pcall(modeBindings[i], win.Mode, theme, win, animated)
    end

    if win._applyThemeBackground then
        win:_applyThemeBackground(theme, animated)
    end
end

local function AttachSurfaceStyle(win, frame, stroke, role, baseTransparency)
    role = role or "SurfaceContainer"
    local glassGradient = nil
    if stroke then
        glassGradient = UI.Create("UIGradient", {
            Rotation = 35,
            Enabled = win.Mode == "Glass",
            Parent = stroke,
        })
    end

    BindTheme(win, frame, {
        BackgroundColor3 = role,
    })

    if stroke then
        BindTheme(win, stroke, {
            Color = function(t, w)
                if w.Mode == "Glass" then
                    return t.IsDark and Color3_fromRGB(255, 255, 255) or t.Outline
                end
                return (role == "Surface" or role == "SurfaceContainerHigh") and t.Outline or t.OutlineVariant
            end,
        })
    end

    BindMode(win, function(mode, theme, w, animated)
        local targetBgAlpha
        if mode == "Glass" then
            local g = w.GlassTransparency or 0.34
            if role == "Surface" then
                targetBgAlpha = math_clamp(g * 0.36, 0.06, 0.45)
            elseif role == "SurfaceContainerLow" then
                targetBgAlpha = math_clamp(g * 0.48, 0.10, 0.55)
            elseif role == "SurfaceContainerHigh" then
                targetBgAlpha = math_clamp(g * 0.42, 0.08, 0.50)
            else
                targetBgAlpha = math_clamp(g * 0.56, 0.12, 0.60)
            end
        else
            targetBgAlpha = baseTransparency or 0
        end

        if animated then
            TweenManager.Play(frame, Tweens.Morph, { BackgroundTransparency = targetBgAlpha }, "mode_bg")
        else
            frame.BackgroundTransparency = targetBgAlpha
        end

        if stroke then
            local isInnerCard = (role == "SurfaceContainer" or role == "SurfaceContainerLow")
            local strokeAlpha = mode == "Glass" and (isInnerCard and 0.72 or 0.48) or (isInnerCard and 0.45 or 0.32)
            if animated then
                TweenManager.Play(stroke, Tweens.Morph, { Transparency = strokeAlpha }, "mode_stroke")
            else
                stroke.Transparency = strokeAlpha
            end
            if glassGradient then
                glassGradient.Enabled = (mode == "Glass")
                if mode == "Glass" then
                    if isInnerCard then
                        glassGradient.Color = ColorSequence_new({
                            ColorSequenceKeypoint_new(0, theme.IsDark and Color3_fromRGB(220, 225, 240) or theme.Outline),
                            ColorSequenceKeypoint_new(0.55, theme.OutlineVariant),
                            ColorSequenceKeypoint_new(1, theme.Outline),
                        })
                        glassGradient.Transparency = NumberSequence_new({
                            NumberSequenceKeypoint_new(0, 0.45),
                            NumberSequenceKeypoint_new(0.5, 0.86),
                            NumberSequenceKeypoint_new(1, 0.62),
                        })
                    else
                        glassGradient.Color = ColorSequence_new({
                            ColorSequenceKeypoint_new(0, theme.IsDark and Color3_fromRGB(255, 255, 255) or theme.Primary),
                            ColorSequenceKeypoint_new(0.5, theme.Outline),
                            ColorSequenceKeypoint_new(1, theme.Primary),
                        })
                        glassGradient.Transparency = NumberSequence_new({
                            NumberSequenceKeypoint_new(0, 0.25),
                            NumberSequenceKeypoint_new(0.5, 0.72),
                            NumberSequenceKeypoint_new(1, 0.40),
                        })
                    end
                end
            end
        end
    end)

    return glassGradient
end

local Icons = {
    DefaultPack = "lucide",
    Packs = {},
    LoadingPacks = {},
    FailedPacks = {},
    PendingLabels = {},
    BaseUrl = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/%s/dist/Icons.lua",
}

local VALID_PACKS = {
    lucide = true,
    craft = true,
    geist = true,
    solar = true,
    sfsymbols = true,
    gravity = true,
}

local FALLBACK_ASSETS = {
    home = "rbxassetid://7733960981",
    house = "rbxassetid://7733960981",
    settings = "rbxassetid://7734053495",
    search = "rbxassetid://7734052925",
    user = "rbxassetid://7743875962",
    users = "rbxassetid://7743875962",
    shield = "rbxassetid://7734056608",
    lock = "rbxassetid://7733992528",
    unlock = "rbxassetid://7743875263",
    star = "rbxassetid://7734068321",
    heart = "rbxassetid://7733956134",
    check = "rbxassetid://7733715400",
    x = "rbxassetid://7743878857",
    close = "rbxassetid://7743878857",
    plus = "rbxassetid://7734042071",
    minus = "rbxassetid://7734000129",
    bell = "rbxassetid://7733911828",
    copy = "rbxassetid://7733764083",
    terminal = "rbxassetid://7743873633",
    code = "rbxassetid://7733749837",
    folder = "rbxassetid://7733799185",
    file = "rbxassetid://7733793319",
    eye = "rbxassetid://7733774602",
    zap = "rbxassetid://7743879850",
    sliders = "rbxassetid://7734058803",
    palette = "rbxassetid://7734022041",
    image = "rbxassetid://7733964126",
    info = "rbxassetid://7733964719",
    ["alert-triangle"] = "rbxassetid://7733658504",
    ["chevron-down"] = "rbxassetid://7733717447",
    ["chevron-right"] = "rbxassetid://7733717755",
    ["chevron-up"] = "rbxassetid://7733717958",
    ["chevron-left"] = "rbxassetid://7733717651",
    ["arrow-right"] = "rbxassetid://7733674079",
    ["trash-2"] = "rbxassetid://7743873871",
    refresh = "rbxassetid://7734051052",
    ["refresh-cw"] = "rbxassetid://7734051052",
    key = "rbxassetid://7733965118",
    sparkles = "rbxassetid://7734068321",
    sword = "rbxassetid://7743879850",
    compass = "rbxassetid://7733752575",
    layers = "rbxassetid://7733978098",
    activity = "rbxassetid://7733655755",
    ["bar-chart-2"] = "rbxassetid://7733674820",
    table = "rbxassetid://7733978098",
    gamepad = "rbxassetid://7733954058",
    ["gamepad-2"] = "rbxassetid://7733954058",
    sun = "rbxassetid://7734074920",
    moon = "rbxassetid://7734003382",
    globe = "rbxassetid://7733954760",
    bookmark = "rbxassetid://7733917120",
    pin = "rbxassetid://7734024212",
    maximize = "rbxassetid://7733992901",
    minimize = "rbxassetid://7734000129",
    command = "rbxassetid://7733752291",
}

function Icons.Parse(iconSpec)
    if type(iconSpec) == "number" then
        return "asset", "rbxassetid://" .. tostring(iconSpec)
    end
    if type(iconSpec) ~= "string" or #iconSpec == 0 then
        return nil, nil
    end
    if string_find(iconSpec, "^rbxassetid://") or string_find(iconSpec, "^rbxthumb://") or string_find(iconSpec, "^rbxasset://") then
        return "asset", iconSpec
    end
    if string_match(iconSpec, "^%d+$") then
        return "asset", "rbxassetid://" .. iconSpec
    end
    if string_find(iconSpec, "^https?://") then
        return "url", iconSpec
    end
    local colonIdx = string_find(iconSpec, ":")
    if colonIdx then
        local pack = string_lower(string_sub(iconSpec, 1, colonIdx - 1))
        local name = string_sub(iconSpec, colonIdx + 1)
        if VALID_PACKS[pack] then
            return pack, name
        end
    end
    return Icons.DefaultPack, iconSpec
end

local function ApplyResolvedToLabel(label, iconData, packData)
    if not label or label.Parent == nil then
        return
    end
    local img = iconData.Image
    if packData and packData.Spritesheets and packData.Spritesheets[tostring(img)] then
        img = packData.Spritesheets[tostring(img)]
    elseif type(img) == "number" then
        img = "rbxassetid://" .. tostring(img)
    end
    label.Image = tostring(img or "")
    if iconData.ImageRectSize then
        label.ImageRectSize = iconData.ImageRectSize
    else
        label.ImageRectSize = Vector2_new(0, 0)
    end
    if iconData.ImageRectPosition then
        label.ImageRectOffset = iconData.ImageRectPosition
    else
        label.ImageRectOffset = Vector2_new(0, 0)
    end
end

function Icons.LoadPackAsync(packName)
    if Icons.Packs[packName] or Icons.LoadingPacks[packName] or Icons.FailedPacks[packName] or not VALID_PACKS[packName] then
        return
    end
    Icons.LoadingPacks[packName] = true
    task_spawn(function()
        local url = string_format(Icons.BaseUrl, packName)
        local ok, body = Env.HttpGet(url)
        local loadedPack = nil
        if ok and type(body) == "string" and type(loadstring) == "function" then
            local fnOk, chunk = pcall(loadstring, body)
            if fnOk and type(chunk) == "function" then
                local runOk, result = pcall(chunk)
                if runOk and type(result) == "table" then
                    loadedPack = result
                end
            end
        end
        Icons.LoadingPacks[packName] = nil
        if loadedPack and (loadedPack.Icons or next(loadedPack) ~= nil) then
            Icons.Packs[packName] = loadedPack
            local pending = Icons.PendingLabels[packName]
            if pending then
                Icons.PendingLabels[packName] = nil
                for i = 1, #pending do
                    local entry = pending[i]
                    if entry.label and entry.label.Parent ~= nil then
                        local iconEntry = loadedPack.Icons and loadedPack.Icons[entry.name]
                        if iconEntry then
                            ApplyResolvedToLabel(entry.label, iconEntry, loadedPack)
                        elseif type(loadedPack[entry.name]) == "string" then
                            entry.label.Image = loadedPack[entry.name]
                            entry.label.ImageRectSize = Vector2_new(0, 0)
                            entry.label.ImageRectOffset = Vector2_new(0, 0)
                        end
                    end
                end
            end
        else
            Icons.FailedPacks[packName] = true
            Icons.PendingLabels[packName] = nil
        end
    end)
end

function Icons.Apply(label, iconSpec)
    if not label then
        return false
    end
    local kind, value = Icons.Parse(iconSpec)
    if not kind then
        label.Image = ""
        return false
    end
    if kind == "asset" then
        label.Image = value
        label.ImageRectSize = Vector2_new(0, 0)
        label.ImageRectOffset = Vector2_new(0, 0)
        return true
    end
    if kind == "url" then
        label.Image = FALLBACK_ASSETS.image
        task_spawn(function()
            local custom = Env.GetCustomAsset(value)
            if custom and label.Parent ~= nil then
                label.Image = custom
                label.ImageRectSize = Vector2_new(0, 0)
                label.ImageRectOffset = Vector2_new(0, 0)
            end
        end)
        return true
    end

    local pack = Icons.Packs[kind]
    if pack then
        local entry = pack.Icons and pack.Icons[value]
        if entry then
            ApplyResolvedToLabel(label, entry, pack)
            return true
        elseif type(pack[value]) == "string" then
            label.Image = pack[value]
            label.ImageRectSize = Vector2_new(0, 0)
            label.ImageRectOffset = Vector2_new(0, 0)
            return true
        end
    end

    local fb = FALLBACK_ASSETS[string_lower(value)] or FALLBACK_ASSETS.sparkles
    label.Image = fb
    label.ImageRectSize = Vector2_new(0, 0)
    label.ImageRectOffset = Vector2_new(0, 0)

    if not Icons.FailedPacks[kind] then
        Icons.PendingLabels[kind] = Icons.PendingLabels[kind] or {}
        table_insert(Icons.PendingLabels[kind], { label = label, name = value })
        Icons.LoadPackAsync(kind)
    end
    return true
end

function LazySunset:PlayerThumbnail(userId, thumbType, size)
    local uid = tonumber(userId) or (LocalPlayer and LocalPlayer.UserId) or 1
    local tType = thumbType or "AvatarHeadShot"
    local sz = size or "420x420"
    local w, h = string_match(sz, "(%d+)x(%d+)")
    return string_format("rbxthumb://type=%s&id=%d&w=%s&h=%s", tType, uid, w or "420", h or "420")
end

function LazySunset:GameThumbnail(placeId, size)
    local pid = tonumber(placeId) or game.PlaceId or 1818
    local sz = size or "768x432"
    local w, h = string_match(sz, "(%d+)x(%d+)")
    return string_format("rbxthumb://type=GameThumbnail&id=%d&w=%s&h=%s", pid, w or "768", h or "432")
end

function LazySunset:GameIcon(placeId, size)
    local pid = tonumber(placeId) or game.PlaceId or 1818
    local sz = size or "512x512"
    local w, h = string_match(sz, "(%d+)x(%d+)")
    return string_format("rbxthumb://type=GameIcon&id=%d&w=%s&h=%s", pid, w or "512", h or "512")
end

local function AttachPressEffect(btn, overlayTarget, hoverAlpha, pressAlpha)
    local hAlpha = hoverAlpha or 0.92
    local pAlpha = pressAlpha or 0.84
    if not overlayTarget then
        return
    end
    btn.MouseEnter:Connect(function()
        TweenManager.Play(overlayTarget, Tweens.Instant, { BackgroundTransparency = hAlpha }, "state")
    end)
    btn.MouseLeave:Connect(function()
        TweenManager.Play(overlayTarget, Tweens.Instant, { BackgroundTransparency = 1 }, "state")
    end)
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            TweenManager.Play(overlayTarget, Tweens.Instant, { BackgroundTransparency = pAlpha }, "state")
        end
    end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            TweenManager.Play(overlayTarget, Tweens.Instant, { BackgroundTransparency = 1 }, "state")
        end
    end)
end

local function MakeDraggable(win, handle, target, onTapOrEnd, threshold)
    local moveConn = nil
    local endConn = nil
    local dragging = false
    local movedDist = 0
    local startMouseX, startMouseY = 0, 0
    local startPos = nil
    local dragThreshold = threshold or 6

    local function stopDrag(input)
        if moveConn then
            moveConn:Disconnect()
            moveConn = nil
        end
        if endConn then
            endConn:Disconnect()
            endConn = nil
        end
        local wasDragging = dragging
        local dist = movedDist
        dragging = false
        if onTapOrEnd then
            onTapOrEnd(wasDragging, dist, input)
        end
    end

    win._janitor:Connect(handle.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if dragging then
            return
        end
        dragging = true
        movedDist = 0
        startMouseX, startMouseY = UI.GetPointerPos(input)
        startPos = target.Position

        if moveConn then moveConn:Disconnect() end
        if endConn then endConn:Disconnect() end

        moveConn = UserInputService.InputChanged:Connect(function(changed)
            if not dragging then return end
            if changed.UserInputType == Enum.UserInputType.MouseMovement or changed.UserInputType == Enum.UserInputType.Touch then
                local mx, my = UI.GetPointerPos(changed)
                local dx = mx - startMouseX
                local dy = my - startMouseY
                movedDist = math_max(movedDist, math_abs(dx) + math_abs(dy))
                if movedDist >= dragThreshold then
                    local scale = win.Scale or 1
                    target.Position = UDim2_new(
                        startPos.X.Scale,
                        startPos.X.Offset + dx / scale,
                        startPos.Y.Scale,
                        startPos.Y.Offset + dy / scale
                    )
                end
            end
        end)

        endConn = UserInputService.InputEnded:Connect(function(ended)
            if ended.UserInputType == Enum.UserInputType.MouseButton1 or ended.UserInputType == Enum.UserInputType.Touch then
                stopDrag(ended)
            end
        end)
    end)
end

local function InitNotifications(win)
    local holder = UI.Create("Frame", {
        Name = "ToastContainer",
        AnchorPoint = Vector2_new(1, 1),
        Position = UDim2_new(1, -18, 1, -18),
        Size = UDim2_fromOffset(330, 500),
        BackgroundTransparency = 1,
        ZIndex = 90,
        Parent = win.ScreenGui,
    })
    UI.List(holder, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
    win._toastHolder = holder
end

function LazySunset:Notify(opts)
    local targetWin = self._windows[#self._windows]
    if targetWin then
        return targetWin:Notify(opts)
    end
    return nil
end

local function CreateToastOnWindow(win, opts)
    opts = type(opts) == "table" and opts or { Title = tostring(opts) }
    local title = opts.Title or "Notification"
    local content = opts.Content or opts.Desc or ""
    local duration = opts.Duration or 4.5
    local nType = opts.Type or "Info"
    local icon = opts.Icon or opts.Image
    if not icon then
        if nType == "Success" then icon = "check"
        elseif nType == "Warning" then icon = "alert-triangle"
        elseif nType == "Error" then icon = "x"
        else icon = "bell" end
    end

    local accentToken = "Primary"
    if nType == "Success" then accentToken = "Success"
    elseif nType == "Warning" then accentToken = "Warning"
    elseif nType == "Error" then accentToken = "Error" end

    local card = UI.Create("Frame", {
        Size = UDim2_fromOffset(316, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true,
        ZIndex = 91,
        Parent = win._toastHolder,
    })
    UI.Corner(card, 14)
    local stroke = UI.Stroke(card, nil, 1, 0.25)
    AttachSurfaceStyle(win, card, stroke, "SurfaceContainerHigh", 0.04)

    local targetToastAlpha = card.BackgroundTransparency
    card.BackgroundTransparency = 1
    TweenManager.Play(card, Tweens.Standard, { BackgroundTransparency = targetToastAlpha }, "toast_in")

    local row = UI.Create("Frame", {
        Size = UDim2_fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 92,
        Parent = card,
    })
    UI.Padding(row, 12, 14, 16, 14)
    UI.List(row, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)

    local iconBadge = UI.Create("Frame", {
        Size = UDim2_fromOffset(32, 32),
        ZIndex = 92,
        Parent = row,
    })
    UI.Corner(iconBadge, 10)
    BindTheme(win, iconBadge, { BackgroundColor3 = accentToken })
    iconBadge.BackgroundTransparency = 0.84

    local iconImg = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_fromOffset(18, 18),
        BackgroundTransparency = 1,
        ZIndex = 93,
        Parent = iconBadge,
    })
    BindTheme(win, iconImg, { ImageColor3 = accentToken })
    Icons.Apply(iconImg, icon)

    local textCol = UI.Create("Frame", {
        Size = UDim2_new(1, -44, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 92,
        Parent = row,
    })
    UI.List(textCol, Enum.FillDirection.Vertical, 3)

    local titleLbl = UI.Create("TextLabel", {
        Size = UDim2_fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = title,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 92,
        Parent = textCol,
    })
    BindTheme(win, titleLbl, { TextColor3 = "OnSurface" })

    if content ~= "" then
        local descLbl = UI.Create("TextLabel", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = content,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 92,
            Parent = textCol,
        })
        BindTheme(win, descLbl, { TextColor3 = "OnSurfaceVariant" })
    end

    local progBg = UI.Create("Frame", {
        AnchorPoint = Vector2_new(0, 1),
        Position = UDim2_new(0, 0, 1, 0),
        Size = UDim2_new(1, 0, 0, 3),
        BorderSizePixel = 0,
        ZIndex = 93,
        Parent = card,
    })
    BindTheme(win, progBg, { BackgroundColor3 = "OutlineVariant" })

    local progFill = UI.Create("Frame", {
        Size = UDim2_fromScale(1, 1),
        BorderSizePixel = 0,
        ZIndex = 94,
        Parent = progBg,
    })
    BindTheme(win, progFill, { BackgroundColor3 = accentToken })

    local dismissed = false
    local function dismiss()
        if dismissed then return end
        dismissed = true
        TweenManager.Play(card, Tweens.Fast, { BackgroundTransparency = 1 }, "toast_out")
        if stroke then
            TweenManager.Play(stroke, Tweens.Fast, { Transparency = 1 }, "toast_stroke_out")
        end
        task_delay(0.18, function()
            if card and card.Parent then
                card:Destroy()
            end
        end)
    end

    local clickBtn = UI.Create("TextButton", {
        Size = UDim2_fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 95,
        Parent = card,
    })
    clickBtn.MouseButton1Click:Connect(dismiss)

    if duration > 0 then
        TweenManager.Play(progFill, TweenInfo_new(duration, Enum.EasingStyle.Linear), { Size = UDim2_fromScale(0, 1) }, "toast_timer")
        win._janitor:Delay(duration, dismiss)
    end
    return { Dismiss = dismiss }
end

local function InitDialogAndLightbox(win)
    local scrim = UI.Create("TextButton", {
        Name = "ModalScrim",
        Size = UDim2_fromScale(1, 1),
        BackgroundColor3 = Color3_fromRGB(0, 0, 0),
        BackgroundTransparency = 1,
        Visible = false,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 120,
        Parent = win.ScreenGui,
    })
    win._modalScrim = scrim
end

local function ShowDialogOnWindow(win, opts)
    opts = opts or {}
    local scrim = win._modalScrim
    scrim.Visible = true
    TweenManager.Play(scrim, Tweens.Fast, { BackgroundTransparency = win.Mode == "Glass" and 0.45 or 0.55 }, "scrim")

    local modal = UI.Create("Frame", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.52),
        Size = UDim2_fromOffset(390, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 122,
        Parent = scrim,
    })
    UI.Corner(modal, 18)
    local stroke = UI.Stroke(modal, nil, 1, 0.2)
    AttachSurfaceStyle(win, modal, stroke, "SurfaceContainerHigh", 0)
    UI.Padding(modal, 20, 20, 18, 20)
    UI.List(modal, Enum.FillDirection.Vertical, 12)

    local headerRow = UI.Create("Frame", {
        Size = UDim2_fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 123,
        Parent = modal,
    })
    UI.List(headerRow, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

    if opts.Icon then
        local ic = UI.Create("ImageLabel", {
            Size = UDim2_fromOffset(22, 22),
            BackgroundTransparency = 1,
            ZIndex = 123,
            Parent = headerRow,
        })
        BindTheme(win, ic, { ImageColor3 = "Primary" })
        Icons.Apply(ic, opts.Icon)
    end

    local titleLbl = UI.Create("TextLabel", {
        Size = UDim2_new(1, opts.Icon and -32 or 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = opts.Title or "Dialog",
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 123,
        Parent = headerRow,
    })
    BindTheme(win, titleLbl, { TextColor3 = "OnSurface" })

    if opts.Content or opts.Desc then
        local descLbl = UI.Create("TextLabel", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = opts.Content or opts.Desc,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 123,
            Parent = modal,
        })
        BindTheme(win, descLbl, { TextColor3 = "OnSurfaceVariant" })
    end

    local btnRow = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 36),
        BackgroundTransparency = 1,
        ZIndex = 123,
        Parent = modal,
    })
    UI.List(btnRow, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

    local function close()
        TweenManager.Play(scrim, Tweens.Fast, { BackgroundTransparency = 1 }, "scrim")
        task_delay(0.16, function()
            if modal and modal.Parent then modal:Destroy() end
            if #scrim:GetChildren() == 0 then
                scrim.Visible = false
            end
        end)
    end

    local buttons = opts.Buttons or {
        { Title = T("Confirm"), Variant = "Filled", Callback = function() end },
        { Title = T("Cancel"), Variant = "Outlined", Callback = function() end },
    }

    for _, b in ipairs(buttons) do
        local variant = b.Variant or "Tonal"
        local btn = UI.Create("TextButton", {
            Size = UDim2_fromOffset(0, 34),
            AutomaticSize = Enum.AutomaticSize.X,
            AutoButtonColor = false,
            Font = Enum.Font.GothamSemibold,
            Text = b.Title or "OK",
            TextSize = 13,
            ZIndex = 124,
            Parent = btnRow,
        })
        UI.Corner(btn, 10)
        UI.Padding(btn, 0, 16, 0, 16)
        if variant == "Filled" then
            BindTheme(win, btn, { BackgroundColor3 = "Primary", TextColor3 = "OnPrimary" })
        elseif variant == "Danger" then
            BindTheme(win, btn, { BackgroundColor3 = "Error", TextColor3 = "OnPrimary" })
        elseif variant == "Outlined" then
            btn.BackgroundTransparency = 1
            local bs = UI.Stroke(btn, nil, 1, 0.2)
            BindTheme(win, bs, { Color = "Outline" })
            BindTheme(win, btn, { TextColor3 = "OnSurface" })
        else
            BindTheme(win, btn, { BackgroundColor3 = "PrimaryContainer", TextColor3 = "OnPrimaryContainer" })
        end
        btn.MouseButton1Click:Connect(function()
            close()
            if type(b.Callback) == "function" then
                task_spawn(b.Callback)
            end
        end)
    end

    TweenManager.Play(modal, Tweens.Standard, { Position = UDim2_fromScale(0.5, 0.5) }, "dialog_in")
    return { Close = close }
end

local function ShowLightbox(win, imageOrList, arg2, arg3, arg4)
    local scrim = win._modalScrim
    scrim.Visible = true
    TweenManager.Play(scrim, Tweens.Fast, { BackgroundTransparency = 0.28 }, "scrim")

    local list, curIdx, fallbackTitle, onIdx
    if type(imageOrList) == "table" and #imageOrList > 0 then
        list = imageOrList
        curIdx = math_clamp(tonumber(arg2) or 1, 1, #list)
        fallbackTitle = arg3
        onIdx = arg4
    else
        list = { { Image = imageOrList, Title = arg2, Desc = arg3 } }
        curIdx = 1
    end

    local container = UI.Create("Frame", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_fromScale(0.62, 0.66),
        ClipsDescendants = true,
        ZIndex = 130,
        Parent = scrim,
    })
    UI.Corner(container, 16)
    local stroke = UI.Stroke(container, nil, 1, 0.25)
    AttachSurfaceStyle(win, container, stroke, "SurfaceContainer", 0.04)
    local cScale = UI.Create("UIScale", { Scale = 0.94, Parent = container })
    TweenManager.Play(cScale, Tweens.Expressive, { Scale = 1 }, "lb_open")

    local topBar = UI.Create("Frame", {
        Position = UDim2_fromOffset(14, 10),
        Size = UDim2_new(1, -28, 0, 32),
        BackgroundTransparency = 1,
        ZIndex = 134,
        Parent = container,
    })

    local titleLbl = UI.Create("TextLabel", {
        Size = UDim2_new(1, -132, 0, 20),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = fallbackTitle or "",
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 134,
        Parent = topBar,
    })
    BindTheme(win, titleLbl, { TextColor3 = "OnSurface" })

    local subLbl = UI.Create("TextLabel", {
        Position = UDim2_fromOffset(0, 19),
        Size = UDim2_new(1, -132, 0, 14),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "",
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 134,
        Parent = topBar,
    })
    BindTheme(win, subLbl, { TextColor3 = "OnSurfaceVariant" })

    local toolsRow = UI.Create("Frame", {
        AnchorPoint = Vector2_new(1, 0.5),
        Position = UDim2_new(1, 0, 0.5, 0),
        Size = UDim2_fromOffset(124, 30),
        BackgroundTransparency = 1,
        ZIndex = 134,
        Parent = topBar,
    })
    UI.List(toolsRow, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

    local function makeToolBtn(iconSpec, fallbackTxt)
        local b = UI.Create("TextButton", {
            Size = UDim2_fromOffset(30, 30),
            AutoButtonColor = false,
            Font = Enum.Font.GothamBold,
            Text = iconSpec and "" or (fallbackTxt or ""),
            TextSize = 14,
            ZIndex = 135,
            Parent = toolsRow,
        })
        UI.Corner(b, 8)
        local st = UI.Stroke(b, nil, 1, 0.55)
        BindTheme(win, b, { BackgroundColor3 = "SurfaceContainerHigh", TextColor3 = "OnSurface" })
        BindTheme(win, st, { Color = "OutlineVariant" })
        local ic
        if iconSpec then
            ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(15, 15),
                BackgroundTransparency = 1,
                ZIndex = 136,
                Parent = b,
            })
            BindTheme(win, ic, { ImageColor3 = "OnSurface" })
            Icons.Apply(ic, iconSpec)
        end
        return b, ic, st
    end

    local zoomBtn, zoomIc, zoomSt = makeToolBtn("search", nil)
    local drawBtn, _, drawSt = makeToolBtn(nil, "✎")
    local closeBtn = makeToolBtn("x", nil)

    local stage = UI.Create("Frame", {
        Position = UDim2_fromOffset(14, 48),
        Size = UDim2_new(1, -28, 1, -62),
        ClipsDescendants = true,
        ZIndex = 131,
        Parent = container,
    })
    UI.Corner(stage, 12)
    BindTheme(win, stage, { BackgroundColor3 = "SurfaceContainerLow" })

    local img = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_fromScale(1, 1),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 131,
        Parent = stage,
    })
    local imgScale = UI.Create("UIScale", { Scale = 1, Parent = img })

    local sketchLayer = UI.Create("Frame", {
        Size = UDim2_fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 132,
        Parent = stage,
    })

    local interactHit = UI.Create("TextButton", {
        Size = UDim2_fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 133,
        Parent = stage,
    })

    local zoomLevels = { 1, 1.75, 2.5 }
    local zoomIdx = 1
    local drawMode = false
    local lbAlive = true

    local function syncToolVisuals()
        local zoomed = zoomIdx > 1
        zoomBtn.BackgroundColor3 = zoomed and win.Theme.PrimaryContainer or win.Theme.SurfaceContainerHigh
        if zoomIc then zoomIc.ImageColor3 = zoomed and win.Theme.Primary or win.Theme.OnSurface end
        zoomSt.Color = zoomed and win.Theme.Primary or win.Theme.OutlineVariant

        drawBtn.BackgroundColor3 = drawMode and win.Theme.PrimaryContainer or win.Theme.SurfaceContainerHigh
        drawBtn.TextColor3 = drawMode and win.Theme.Primary or win.Theme.OnSurface
        drawSt.Color = drawMode and win.Theme.Primary or win.Theme.OutlineVariant
    end

    local function showIndex(idx)
        curIdx = ((idx - 1) % #list) + 1
        local item = list[curIdx]
        local src = type(item) == "table" and (item.Image or item[1]) or item
        local t = type(item) == "table" and (item.Title or fallbackTitle) or (fallbackTitle or "Preview")
        local d = type(item) == "table" and item.Desc or ""
        Icons.Apply(img, src)
        titleLbl.Text = (t or "Preview") .. (#list > 1 and ("  (" .. curIdx .. "/" .. #list .. ")") or "")
        subLbl.Text = drawMode and "Pencil active — sketches fade automatically" or (zoomIdx > 1 and ("Zoom " .. zoomLevels[zoomIdx] .. "x — drag to pan") or d)
        subLbl.Visible = subLbl.Text ~= ""
        if onIdx then task_spawn(onIdx, curIdx) end
    end

    zoomBtn.MouseButton1Click:Connect(function()
        zoomIdx = (zoomIdx % #zoomLevels) + 1
        if zoomIdx > 1 then drawMode = false end
        TweenManager.Play(imgScale, Tweens.Expressive, { Scale = zoomLevels[zoomIdx] }, "lb_zoom")
        if zoomIdx == 1 then
            TweenManager.Play(img, Tweens.Fast, { Position = UDim2_fromScale(0.5, 0.5) }, "lb_pan")
        end
        syncToolVisuals()
        showIndex(curIdx)
    end)

    drawBtn.MouseButton1Click:Connect(function()
        drawMode = not drawMode
        syncToolVisuals()
        showIndex(curIdx)
    end)

    if #list > 1 then
        local function makeNavArrow(isRight, iconName, delta)
            local nb = UI.Create("TextButton", {
                AnchorPoint = Vector2_new(isRight and 1 or 0, 0.5),
                Position = UDim2_new(isRight and 1 or 0, isRight and -10 or 10, 0.5, 0),
                Size = UDim2_fromOffset(34, 34),
                AutoButtonColor = false,
                BackgroundTransparency = 0.18,
                Text = "",
                ZIndex = 135,
                Parent = stage,
            })
            UI.Corner(nb, 99)
            local nst = UI.Stroke(nb, nil, 1, 0.35)
            BindTheme(win, nb, { BackgroundColor3 = "SurfaceContainerHigh" })
            BindTheme(win, nst, { Color = "OutlineVariant" })
            local nic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(18, 18),
                BackgroundTransparency = 1,
                ZIndex = 136,
                Parent = nb,
            })
            BindTheme(win, nic, { ImageColor3 = "OnSurface" })
            Icons.Apply(nic, iconName)
            nb.MouseButton1Click:Connect(function()
                showIndex(curIdx + delta)
            end)
        end
        makeNavArrow(false, "chevron-left", -1)
        makeNavArrow(true, "chevron-right", 1)
    end

    local isDown, lastX, lastY, panStartPos = false, 0, 0, nil
    local function spawnStrokeSegment(x1, y1, x2, y2)
        local dx, dy = x2 - x1, y2 - y1
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist < 1.5 then return end
        local seg = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5),
            Size = UDim2_fromOffset(dist + 2, 3),
            Rotation = math.deg(math.atan2(dy, dx)),
            BackgroundColor3 = win.Theme.Primary,
            BorderSizePixel = 0,
            ZIndex = 132,
            Parent = sketchLayer,
        })
        UI.Corner(seg, 2)
        task_delay(1.8, function()
            if not lbAlive or not seg.Parent then return end
            TweenManager.Play(seg, Tweens.Smooth, { BackgroundTransparency = 1 }, "lb_fade")
            task_delay(0.45, function()
                if seg and seg.Parent then seg:Destroy() end
            end)
        end)
    end

    interactHit.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            isDown = true
            local px, py = UI.GetPointerPos(inp)
            lastX = px - stage.AbsolutePosition.X
            lastY = py - stage.AbsolutePosition.Y
            panStartPos = img.Position
        end
    end)

    local moveConn = UserInputService.InputChanged:Connect(function(inp)
        if not isDown or not lbAlive then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            local px, py = UI.GetPointerPos(inp)
            local lx = px - stage.AbsolutePosition.X
            local ly = py - stage.AbsolutePosition.Y
            if drawMode then
                spawnStrokeSegment(lastX, lastY, lx, ly)
                lastX, lastY = lx, ly
            elseif zoomIdx > 1 and panStartPos then
                local sw = math_max(1, stage.AbsoluteSize.X)
                local sh = math_max(1, stage.AbsoluteSize.Y)
                local dx = (lx - lastX) / sw
                local dy = (ly - lastY) / sh
                local lim = (zoomLevels[zoomIdx] - 1) * 0.45
                img.Position = UDim2_fromScale(
                    math_clamp(panStartPos.X.Scale + dx, 0.5 - lim, 0.5 + lim),
                    math_clamp(panStartPos.Y.Scale + dy, 0.5 - lim, 0.5 + lim)
                )
            end
        end
    end)

    local endConn = UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            isDown = false
        end
    end)

    showIndex(curIdx)

    local function close()
        if not lbAlive then return end
        lbAlive = false
        if moveConn then moveConn:Disconnect() end
        if endConn then endConn:Disconnect() end
        TweenManager.Play(scrim, Tweens.Fast, { BackgroundTransparency = 1 }, "scrim")
        TweenManager.Play(cScale, Tweens.Fast, { Scale = 0.92 }, "lb_open")
        task_delay(0.16, function()
            if container and container.Parent then container:Destroy() end
            if #scrim:GetChildren() == 0 then
                scrim.Visible = false
            end
        end)
    end
    closeBtn.MouseButton1Click:Connect(close)
    local scrimClickConn
    scrimClickConn = scrim.MouseButton1Click:Connect(function()
        if scrimClickConn then scrimClickConn:Disconnect() end
        close()
    end)
end

local function InitContextMenu(win)
    local overlay = UI.Create("TextButton", {
        Name = "ContextMenuOverlay",
        Size = UDim2_fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Visible = false,
        ZIndex = 140,
        Parent = win.ScreenGui,
    })

    local menu = UI.Create("Frame", {
        Size = UDim2_fromOffset(205, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 141,
        Parent = overlay,
    })
    UI.Corner(menu, 12)
    local stroke = UI.Stroke(menu, nil, 1, 0.2)
    AttachSurfaceStyle(win, menu, stroke, "SurfaceContainerHigh", 0)
    UI.Padding(menu, 6, 6, 6, 6)
    UI.List(menu, Enum.FillDirection.Vertical, 2)

    local function hide()
        overlay.Visible = false
        for _, child in ipairs(menu:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end
    end

    overlay.MouseButton1Click:Connect(hide)
    overlay.MouseButton2Click:Connect(hide)

    win._contextConfig = {
        Enabled = true,
        ShowFavorites = true,
        ShowCopyText = true,
        ShowCopyFlag = false,
        ShowCopyValue = false,
        ShowReset = false,
        ShowBind = false,
        ShowCustomize = false,
        ShowLock = false,
        CustomItems = {},
    }

    function win:SetContextMenuConfig(cfg)
        if type(cfg) == "table" then
            for k, v in pairs(cfg) do
                self._contextConfig[k] = v
            end
        end
        return self
    end

    function win:AddContextMenuItem(item)
        if type(item) == "table" and item.Label then
            self._contextConfig.CustomItems = self._contextConfig.CustomItems or {}
            table_insert(self._contextConfig.CustomItems, item)
        end
        return self
    end

    win._showContextMenu = function(element, x, y)
        local cfg = win._contextConfig
        if cfg.Enabled == false or element._contextEnabled == false then
            return
        end
        hide()
        local actions = {}

        if cfg.ShowFavorites ~= false then
            table_insert(actions, {
                Label = element.Favorited and T("UnpinFavorite") or T("PinFavorite"),
                Icon = "star",
                Fn = function()
                    win:_toggleFavorite(element)
                end,
            })
        end

        if cfg.ShowCopyText ~= false then
            table_insert(actions, {
                Label = "Copy Text",
                Icon = "copy",
                Fn = function()
                    local txt = element.Title or ""
                    if element.Desc and element.Desc ~= "" then
                        txt = txt .. " - " .. element.Desc
                    end
                    Env.SetClipboard(txt)
                    win:Notify({ Title = T("Copied"), Content = txt, Type = "Success", Duration = 2 })
                end,
            })
        end

        if cfg.ShowCopyFlag and element.Flag then
            table_insert(actions, {
                Label = T("CopyFlag"),
                Icon = "copy",
                Fn = function()
                    Env.SetClipboard(element.Flag)
                    win:Notify({ Title = T("Copied"), Content = element.Flag, Type = "Success", Duration = 2 })
                end,
            })
        end

        if cfg.ShowCopyValue and element.Value ~= nil then
            table_insert(actions, {
                Label = T("CopyValue"),
                Icon = "copy",
                Fn = function()
                    local v = type(element.Value) == "table" and (Env.JsonEncode(element.Value) or tostring(element.Value)) or tostring(element.Value)
                    Env.SetClipboard(v)
                    win:Notify({ Title = T("Copied"), Content = v, Type = "Success", Duration = 2 })
                end,
            })
        end

        if cfg.ShowBind and (element.SetBind or element.Type == "Toggle" or element.Type == "Button") then
            table_insert(actions, {
                Label = element._quickBindKey and (T("ClearBind") .. " [" .. element._quickBindKey.Name .. "]") or T("BindKey"),
                Icon = "key",
                Fn = function()
                    if element._quickBindKey then
                        win:_setElementQuickBind(element, nil)
                    else
                        win:Notify({ Title = element.Title or "Element", Content = T("WaitingKey"), Duration = 2.5 })
                        local conn
                        conn = UserInputService.InputBegan:Connect(function(inp, gp)
                            if gp then return end
                            if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode ~= Enum.KeyCode.Unknown then
                                conn:Disconnect()
                                if inp.KeyCode == Enum.KeyCode.Escape or inp.KeyCode == Enum.KeyCode.Backspace then
                                    return
                                end
                                win:_setElementQuickBind(element, inp.KeyCode)
                            end
                        end)
                    end
                end,
            })
        end

        if cfg.ShowReset and element.Reset then
            table_insert(actions, {
                Label = T("ResetDefault"),
                Icon = "refresh-cw",
                Fn = function()
                    element:Reset()
                end,
            })
        end

        if cfg.ShowCustomize and element.Customize then
            table_insert(actions, {
                Label = (element._customStyle and element._customStyle.Living) and "Living: Off" or "Living: Rainbow Flow",
                Icon = "zap",
                Fn = function()
                    local isLiv = element._customStyle and element._customStyle.Living
                    element:Customize({ Living = not isLiv and { Mode = "Rainbow", Target = "Both" } or false })
                end,
            })
            table_insert(actions, {
                Label = (element._customStyle and element._customStyle.Mode == "Glass") and "Card: Standard" or "Card: Glass",
                Icon = "sparkles",
                Fn = function()
                    local nextM = (element._customStyle and element._customStyle.Mode == "Glass") and "Standard" or "Glass"
                    element:Customize({ Mode = nextM })
                end,
            })
            if element._customStyle and next(element._customStyle) ~= nil then
                table_insert(actions, {
                    Label = "Reset Card Style",
                    Icon = "palette",
                    Fn = function()
                        element:ResetStyle()
                    end,
                })
            end
        end

        if cfg.ShowLock and element.Lock and element.Unlock then
            table_insert(actions, {
                Label = element.Locked and "Unlock Element" or "Lock Element",
                Icon = element.Locked and "unlock" or "lock",
                Fn = function()
                    if element.Locked then element:Unlock() else element:Lock() end
                end,
            })
        end

        if type(cfg.CustomItems) == "table" then
            for _, item in ipairs(cfg.CustomItems) do
                if type(item) == "table" and item.Label then
                    table_insert(actions, {
                        Label = item.Label,
                        Icon = item.Icon or "sparkles",
                        Fn = function()
                            if type(item.Callback) == "function" then task_spawn(item.Callback, element) end
                        end,
                    })
                end
            end
        end
        if type(element._customContextItems) == "table" then
            for _, item in ipairs(element._customContextItems) do
                if type(item) == "table" and item.Label then
                    table_insert(actions, {
                        Label = item.Label,
                        Icon = item.Icon or "sparkles",
                        Fn = function()
                            if type(item.Callback) == "function" then task_spawn(item.Callback, element) end
                        end,
                    })
                end
            end
        end

        if #actions == 0 then
            return
        end

        local curTheme = win.Theme
        for i, act in ipairs(actions) do
            local btn = UI.Create("TextButton", {
                Size = UDim2_new(1, 0, 0, 32),
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                ZIndex = 142,
                Parent = menu,
            })
            UI.Corner(btn, 8)
            local stateLayer = UI.Create("Frame", {
                Size = UDim2_fromScale(1, 1),
                BackgroundColor3 = curTheme.Primary,
                BackgroundTransparency = 1,
                ZIndex = 142,
                Parent = btn,
            })
            UI.Corner(stateLayer, 8)
            AttachPressEffect(btn, stateLayer, 0.90, 0.82)

            local ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0, 0.5),
                Position = UDim2_new(0, 10, 0.5, 0),
                Size = UDim2_fromOffset(15, 15),
                BackgroundTransparency = 1,
                ImageColor3 = curTheme.OnSurfaceVariant,
                ZIndex = 143,
                Parent = btn,
            })
            Icons.Apply(ic, act.Icon)

            local lbl = UI.Create("TextLabel", {
                Position = UDim2_new(0, 32, 0, 0),
                Size = UDim2_new(1, -38, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = act.Label,
                TextColor3 = curTheme.OnSurface,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 143,
                Parent = btn,
            })

            btn.MouseButton1Click:Connect(function()
                hide()
                act.Fn()
            end)
        end

        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2_new(1280, 720)
        local estH = #actions * 34 + 14
        local px = math_clamp(x, 8, math_max(8, vp.X - 215))
        local py = math_clamp(y, 8, math_max(8, vp.Y - estH - 8))
        menu.Position = UDim2_fromOffset(px, py)
        overlay.Visible = true
    end
end

local function InitDropdownPortal(win)
    local portal = UI.Create("TextButton", {
        Name = "DropdownPortal",
        Size = UDim2_fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Visible = false,
        ZIndex = 110,
        Parent = win.ScreenGui,
    })
    win._dropdownPortal = portal
    win._activeDropdownClose = nil

    portal.MouseButton1Click:Connect(function()
        if win._activeDropdownClose then
            win._activeDropdownClose()
        end
    end)
end

local function InitColorpickerPortal(win)
    local portal = UI.Create("TextButton", {
        Name = "ColorpickerPortal",
        Size = UDim2_fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Visible = false,
        ZIndex = 115,
        Parent = win.ScreenGui,
    })
    win._colorPortal = portal
    win._activeColorClose = nil
    portal.MouseButton1Click:Connect(function()
        if win._activeColorClose then
            win._activeColorClose()
        end
    end)
end

local function InitCommandPalette(win)
    local overlay = UI.Create("TextButton", {
        Name = "CommandPaletteOverlay",
        Size = UDim2_fromScale(1, 1),
        BackgroundColor3 = Color3_fromRGB(0, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        Visible = false,
        AutoButtonColor = false,
        ZIndex = 135,
        Parent = win.ScreenGui,
    })

    local box = UI.Create("Frame", {
        AnchorPoint = Vector2_new(0.5, 0),
        Position = UDim2_new(0.5, 0, 0.14, 0),
        Size = UDim2_fromOffset(520, 380),
        ClipsDescendants = true,
        ZIndex = 136,
        Parent = overlay,
    })
    UI.Corner(box, 16)
    local stroke = UI.Stroke(box, nil, 1, 0.2)
    AttachSurfaceStyle(win, box, stroke, "SurfaceContainerHigh", 0)

    local searchRow = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        ZIndex = 137,
        Parent = box,
    })
    local searchIcon = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0, 0.5),
        Position = UDim2_new(0, 16, 0.5, 0),
        Size = UDim2_fromOffset(18, 18),
        BackgroundTransparency = 1,
        ZIndex = 137,
        Parent = searchRow,
    })
    BindTheme(win, searchIcon, { ImageColor3 = "Primary" })
    Icons.Apply(searchIcon, "search")

    local input = UI.Create("TextBox", {
        Position = UDim2_new(0, 44, 0, 0),
        Size = UDim2_new(1, -86, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        PlaceholderText = T("CommandPaletteHint"),
        Text = "",
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 137,
        Parent = searchRow,
    })
    BindTheme(win, input, { TextColor3 = "OnSurface", PlaceholderColor3 = "OnSurfaceVariant" })

    local escBadge = UI.Create("TextLabel", {
        AnchorPoint = Vector2_new(1, 0.5),
        Position = UDim2_new(1, -14, 0.5, 0),
        Size = UDim2_fromOffset(36, 22),
        Font = Enum.Font.GothamBold,
        Text = "ESC",
        TextSize = 10,
        ZIndex = 137,
        Parent = searchRow,
    })
    UI.Corner(escBadge, 6)
    BindTheme(win, escBadge, { BackgroundColor3 = "SurfaceContainer", TextColor3 = "OnSurfaceVariant" })

    local divider = UI.Create("Frame", {
        Position = UDim2_new(0, 0, 0, 48),
        Size = UDim2_new(1, 0, 0, 1),
        BorderSizePixel = 0,
        ZIndex = 137,
        Parent = box,
    })
    BindTheme(win, divider, { BackgroundColor3 = "OutlineVariant" })

    local resultsScroll = UI.Create("ScrollingFrame", {
        Position = UDim2_new(0, 0, 0, 50),
        Size = UDim2_new(1, 0, 1, -50),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2_fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 137,
        Parent = box,
    })
    BindTheme(win, resultsScroll, { ScrollBarImageColor3 = "Primary" })
    UI.Padding(resultsScroll, 8, 10, 10, 10)
    UI.List(resultsScroll, Enum.FillDirection.Vertical, 4)

    local currentMatches = {}
    local selectedIdx = 1
    local resultRows = {}

    local function renderMatches(query)
        for _, r in ipairs(resultRows) do
            r:Destroy()
        end
        table_clear(resultRows)
        table_clear(currentMatches)
        selectedIdx = 1

        local q = string_lower(query or "")
        local count = 0
        for _, entry in ipairs(win._commandIndex) do
            if q == "" or string_find(entry.searchText, q, 1, true) then
                count = count + 1
                table_insert(currentMatches, entry)
                if count >= 40 then
                    break
                end
            end
        end

        if #currentMatches == 0 then
            local emptyLbl = UI.Create("TextLabel", {
                Size = UDim2_new(1, 0, 0, 42),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = T("NoResults"),
                TextSize = 13,
                ZIndex = 138,
                Parent = resultsScroll,
            })
            BindTheme(win, emptyLbl, { TextColor3 = "OnSurfaceVariant" })
            table_insert(resultRows, emptyLbl)
            return
        end

        for i, entry in ipairs(currentMatches) do
            local row = UI.Create("TextButton", {
                Size = UDim2_new(1, 0, 0, 40),
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                ZIndex = 138,
                Parent = resultsScroll,
            })
            UI.Corner(row, 10)
            row.BackgroundTransparency = (i == 1) and 0.85 or 1
            BindTheme(win, row, { BackgroundColor3 = "Primary" })

            local ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0, 0.5),
                Position = UDim2_new(0, 12, 0.5, 0),
                Size = UDim2_fromOffset(16, 16),
                BackgroundTransparency = 1,
                ZIndex = 139,
                Parent = row,
            })
            BindTheme(win, ic, { ImageColor3 = "Primary" })
            Icons.Apply(ic, entry.icon or "sparkles")

            local titleLbl = UI.Create("TextLabel", {
                Position = UDim2_new(0, 36, 0, 4),
                Size = UDim2_new(1, -130, 0, 18),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamSemibold,
                Text = entry.title,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 139,
                Parent = row,
            })
            BindTheme(win, titleLbl, { TextColor3 = "OnSurface" })

            local subLbl = UI.Create("TextLabel", {
                Position = UDim2_new(0, 36, 0, 21),
                Size = UDim2_new(1, -130, 0, 15),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = entry.subtitle or entry.kind,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 139,
                Parent = row,
            })
            BindTheme(win, subLbl, { TextColor3 = "OnSurfaceVariant" })

            local badge = UI.Create("TextLabel", {
                AnchorPoint = Vector2_new(1, 0.5),
                Position = UDim2_new(1, -10, 0.5, 0),
                Size = UDim2_fromOffset(78, 22),
                Font = Enum.Font.GothamMedium,
                Text = entry.kind,
                TextSize = 10,
                ZIndex = 139,
                Parent = row,
            })
            UI.Corner(badge, 6)
            BindTheme(win, badge, { BackgroundColor3 = "SurfaceContainer", TextColor3 = "OnSurfaceVariant" })

            row.MouseEnter:Connect(function()
                for idx, r in ipairs(resultRows) do
                    if r:IsA("TextButton") then
                        r.BackgroundTransparency = (idx == i) and 0.85 or 1
                    end
                end
                selectedIdx = i
            end)

            row.MouseButton1Click:Connect(function()
                win:CloseCommandPalette()
                if entry.activate then
                    entry.activate()
                end
            end)

            table_insert(resultRows, row)
        end
    end

    local function updateHighlight()
        for idx, r in ipairs(resultRows) do
            if r:IsA("TextButton") then
                r.BackgroundTransparency = (idx == selectedIdx) and 0.85 or 1
            end
        end
    end

    win._janitor:Connect(input:GetPropertyChangedSignal("Text"), function()
        if overlay.Visible then
            renderMatches(input.Text)
        end
    end)

    win._janitor:Connect(UserInputService.InputBegan, function(inp, gp)
        if not overlay.Visible then
            if not gp and inp.KeyCode == Enum.KeyCode.K and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                win:OpenCommandPalette()
            end
            return
        end
        if inp.KeyCode == Enum.KeyCode.Escape then
            win:CloseCommandPalette()
        elseif inp.KeyCode == Enum.KeyCode.Down then
            if #currentMatches > 0 then
                selectedIdx = (selectedIdx % #currentMatches) + 1
                updateHighlight()
            end
        elseif inp.KeyCode == Enum.KeyCode.Up then
            if #currentMatches > 0 then
                selectedIdx = ((selectedIdx - 2) % #currentMatches) + 1
                updateHighlight()
            end
        elseif inp.KeyCode == Enum.KeyCode.Return then
            local target = currentMatches[selectedIdx]
            if target and target.activate then
                win:CloseCommandPalette()
                target.activate()
            end
        end
    end)

    overlay.MouseButton1Click:Connect(function()
        win:CloseCommandPalette()
    end)

    function win:OpenCommandPalette(initialQuery)
        overlay.Visible = true
        TweenManager.Play(overlay, Tweens.Fast, { BackgroundTransparency = 0.48 }, "cp_scrim")
        input.Text = initialQuery or ""
        renderMatches(input.Text)
        task_defer(function()
            pcall(input.CaptureFocus, input)
        end)
    end

    function win:CloseCommandPalette()
        TweenManager.Play(overlay, Tweens.Fast, { BackgroundTransparency = 1 }, "cp_scrim")
        pcall(input.ReleaseFocus, input)
        task_delay(0.15, function()
            overlay.Visible = false
        end)
    end
end

local function RunKeySystem(win, keyOpts, onUnlocked)
    local keys = keyOpts.Key or keyOpts.Keys or {}
    if type(keys) == "string" then
        keys = { keys }
    end
    local folder = keyOpts.FolderName or win.Folder or "LazySunsetKeys"
    local fileName = (keyOpts.FileName or "key") .. ".txt"
    local filePath = folder .. "/" .. fileName
    local saveKey = keyOpts.SaveKey ~= false

    local function matchesKey(candidate)
        if type(candidate) ~= "string" or #candidate == 0 then
            return false
        end
        for _, k in ipairs(keys) do
            if tostring(k) == candidate then
                return true
            end
        end
        return false
    end

    if saveKey and Env.HasFS and Env.IsFile(filePath) then
        local saved = Env.ReadFile(filePath)
        if saved and matchesKey(saved) then
            onUnlocked()
            return
        end
    end

    if keyOpts.GrabKeyFromSite and type(keyOpts.KeyUrl or (keys[1])) == "string" then
        local url = keyOpts.KeyUrl or keys[1]
        if string_find(url, "^https?://") then
            win._janitor:Spawn(function()
                local ok, body = Env.HttpGet(url)
                if ok and type(body) == "string" then
                    for line in string.gmatch(body, "[^\r\n]+") do
                        local trimmed = string_gsub(line, "^%s*(.-)%s*$", "%1")
                        if #trimmed > 0 then
                            table_insert(keys, trimmed)
                        end
                    end
                end
            end)
        end
    end

    win.MainFrame.Visible = false
    win.Visible = false
    if win._openButton then
        win._openButton.Visible = false
    end
    local card = UI.Create("Frame", {
        Name = "KeySystemModal",
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.54),
        Size = UDim2_fromOffset(420, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true,
        ZIndex = 100,
        Parent = win.ScreenGui,
    })
    UI.Corner(card, 20)
    local stroke = UI.Stroke(card, nil, 1.2, 0.18)
    AttachSurfaceStyle(win, card, stroke, "Surface", 0)

    local ksModalBtn = UI.Create("TextButton", {
        Size = UDim2_fromOffset(0, 0),
        BackgroundTransparency = 1,
        Text = "",
        Modal = win.UnlockMouse == true,
        ZIndex = 99,
        Parent = card,
    })

    local accentBanner = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 4),
        BorderSizePixel = 0,
        ZIndex = 102,
        Parent = card,
    })
    BindTheme(win, accentBanner, { BackgroundColor3 = "Primary" })

    local ksBody = UI.Create("Frame", {
        Position = UDim2_fromOffset(0, 4),
        Size = UDim2_new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 101,
        Parent = card,
    })
    UI.Padding(ksBody, 20, 22, 20, 22)
    UI.List(ksBody, Enum.FillDirection.Vertical, 12)
    TweenManager.Play(card, Tweens.Standard, { Position = UDim2_fromScale(0.5, 0.5) }, "ks_in")

    local head = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 38),
        BackgroundTransparency = 1,
        ZIndex = 101,
        Parent = ksBody,
    })
    local badge = UI.Create("Frame", {
        Size = UDim2_fromOffset(36, 36),
        ZIndex = 101,
        Parent = head,
    })
    UI.Corner(badge, 11)
    BindTheme(win, badge, { BackgroundColor3 = "PrimaryContainer" })
    local keyIc = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_fromOffset(18, 18),
        BackgroundTransparency = 1,
        ZIndex = 102,
        Parent = badge,
    })
    BindTheme(win, keyIc, { ImageColor3 = "OnPrimaryContainer" })
    Icons.Apply(keyIc, "shield")

    local titleLbl = UI.Create("TextLabel", {
        Position = UDim2_fromOffset(46, 0),
        Size = UDim2_new(1, -50, 0, 20),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = keyOpts.Title or T("KeySystemTitle"),
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 101,
        Parent = head,
    })
    BindTheme(win, titleLbl, { TextColor3 = "OnSurface" })

    local subLbl = UI.Create("TextLabel", {
        Position = UDim2_fromOffset(46, 20),
        Size = UDim2_new(1, -50, 0, 14),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = keyOpts.Subtitle or win.Title,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 101,
        Parent = head,
    })
    BindTheme(win, subLbl, { TextColor3 = "OnSurfaceVariant" })

    if keyOpts.Note or keyOpts.KeyNote then
        local noteBox = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 101,
            Parent = ksBody,
        })
        UI.Corner(noteBox, 10)
        UI.Padding(noteBox, 8, 10, 8, 10)
        BindTheme(win, noteBox, { BackgroundColor3 = "SurfaceContainerLow" })
        local noteLbl = UI.Create("TextLabel", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = keyOpts.Note or keyOpts.KeyNote,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 102,
            Parent = noteBox,
        })
        BindTheme(win, noteLbl, { TextColor3 = "OnSurfaceVariant" })
    end

    local inputWrap = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 42),
        ZIndex = 101,
        Parent = ksBody,
    })
    UI.Corner(inputWrap, 12)
    local inStroke = UI.Stroke(inputWrap, nil, 1, 0.25)
    AttachSurfaceStyle(win, inputWrap, inStroke, "SurfaceContainer", 0)

    local inIc = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0, 0.5),
        Position = UDim2_new(0, 12, 0.5, 0),
        Size = UDim2_fromOffset(15, 15),
        BackgroundTransparency = 1,
        ZIndex = 102,
        Parent = inputWrap,
    })
    BindTheme(win, inIc, { ImageColor3 = "Primary" })
    Icons.Apply(inIc, "key")

    local keyBox = UI.Create("TextBox", {
        Position = UDim2_fromOffset(34, 0),
        Size = UDim2_new(1, -46, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        PlaceholderText = T("KeySystemPlaceholder"),
        Text = "",
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 102,
        Parent = inputWrap,
    })
    BindTheme(win, keyBox, { TextColor3 = "OnSurface", PlaceholderColor3 = "OnSurfaceVariant" })

    local statusLbl = UI.Create("TextLabel", {
        Size = UDim2_new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = "",
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Visible = false,
        ZIndex = 101,
        Parent = ksBody,
    })

    local btnRow = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 36),
        BackgroundTransparency = 1,
        ZIndex = 101,
        Parent = ksBody,
    })
    UI.List(btnRow, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

    local link = keyOpts.GetKeyLink or keyOpts.URL
    if link then
        local getBtn = UI.Create("TextButton", {
            Size = UDim2_fromOffset(110, 36),
            AutoButtonColor = false,
            Font = Enum.Font.GothamSemibold,
            Text = T("GetKey"),
            TextSize = 13,
            Parent = btnRow,
        })
        UI.Corner(getBtn, 10)
        BindTheme(win, getBtn, { BackgroundColor3 = "PrimaryContainer", TextColor3 = "OnPrimaryContainer" })
        getBtn.MouseButton1Click:Connect(function()
            Env.SetClipboard(link)
            win:Notify({ Title = T("Copied"), Content = link, Type = "Info", Duration = 3 })
        end)
    end

    local submitBtn = UI.Create("TextButton", {
        Size = UDim2_fromOffset(124, 36),
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = T("Submit"),
        TextSize = 13,
        Parent = btnRow,
    })
    UI.Corner(submitBtn, 10)
    BindTheme(win, submitBtn, { BackgroundColor3 = "Primary", TextColor3 = "OnPrimary" })

    local function tryVerify()
        local entered = string_gsub(keyBox.Text or "", "^%s*(.-)%s*$", "%1")
        local ok = matchesKey(entered)
        if not ok and type(keyOpts.VerifyCallback) == "function" then
            local cbOk, res = pcall(keyOpts.VerifyCallback, entered)
            if cbOk and res == true then
                ok = true
            end
        end
        if ok then
            if saveKey and Env.HasFS then
                if not Env.IsFolder(folder) then
                    Env.MakeFolder(folder)
                end
                Env.WriteFile(filePath, entered)
            end
            statusLbl.Visible = true
            statusLbl.Text = T("KeySuccess")
            BindTheme(win, statusLbl, { TextColor3 = "Success" })
            task_delay(0.25, function()
                if card and card.Parent then
                    card:Destroy()
                end
                onUnlocked()
            end)
        else
            statusLbl.Visible = true
            statusLbl.Text = T("InvalidKey")
            BindTheme(win, statusLbl, { TextColor3 = "Error" })

            task_spawn(function()
                for _, dx in ipairs({ 9, -9, 6, -6, 3, 0 }) do
                    if not card or not card.Parent then break end
                    TweenManager.Play(card, TweenInfo_new(0.045, Enum.EasingStyle.Quad), {
                        Position = UDim2_new(0.5, dx, 0.5, 0),
                    }, "ks_shake")
                    task_wait(0.045)
                end
            end)
        end
    end

    submitBtn.MouseButton1Click:Connect(tryVerify)
    keyBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            tryVerify()
        end
    end)
end

local function InitOpenButton(win, cfg)
    cfg = type(cfg) == "table" and cfg or {}
    local isMobile = Env.IsMobile()
    local btnH = isMobile and 42 or 38
    local btn = UI.Create("TextButton", {
        Name = "OpenButton",
        AnchorPoint = cfg.AnchorPoint or Vector2_new(0.5, 0),
        Position = cfg.Position or UDim2_new(0.5, 0, 0, 12),
        Size = UDim2_fromOffset(0, btnH),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        Visible = not win.Visible,
        ZIndex = 80,
        Parent = win.ScreenGui,
    })
    UI.Corner(btn, btnH / 2)
    local stroke = UI.Stroke(btn, nil, 1, 0.2)
    AttachSurfaceStyle(win, btn, stroke, "SurfaceContainerHigh", 0.04)
    UI.Padding(btn, 0, 14, 0, 12)
    UI.List(btn, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

    local ic = UI.Create("ImageLabel", {
        Size = UDim2_fromOffset(18, 18),
        BackgroundTransparency = 1,
        ZIndex = 81,
        Parent = btn,
    })
    BindTheme(win, ic, { ImageColor3 = "Primary" })
    Icons.Apply(ic, cfg.Icon or win.Icon or "sparkles")

    local lbl = UI.Create("TextLabel", {
        Size = UDim2_fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = cfg.Title or win.Title or "Lazy Sunset",
        TextSize = 13,
        ZIndex = 81,
        Parent = btn,
    })
    BindTheme(win, lbl, { TextColor3 = "OnSurface" })

    MakeDraggable(win, btn, btn, function(_, dist)
        if dist < (isMobile and 12 or 8) then
            win:SetVisible(not win.Visible)
        end
    end, isMobile and 12 or 8)

    win._openButton = btn
    return {
        Instance = btn,
        SetVisible = function(_, v)
            btn.Visible = v
        end,
        SetTitle = function(_, t)
            lbl.Text = tostring(t)
        end,
    }
end

function LazySunset._createFloatingHUD(win, opts)
    opts = opts or {}
    local frame = UI.Create("Frame", {
        Name = "FloatingHUD",
        Position = opts.Position or UDim2_fromOffset(18, 68),
        Size = UDim2_fromOffset(0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        Visible = opts.Visible ~= false,
        ZIndex = 75,
        Parent = win.ScreenGui,
    })
    UI.Corner(frame, 12)
    local stroke = UI.Stroke(frame, nil, 1, 0.25)
    AttachSurfaceStyle(win, frame, stroke, "SurfaceContainerHigh", 0.05)
    UI.Padding(frame, 0, 12, 0, 12)
    UI.List(frame, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

    local accentDot = UI.Create("Frame", {
        Size = UDim2_fromOffset(8, 8),
        ZIndex = 76,
        Parent = frame,
    })
    UI.Corner(accentDot, 4)
    BindTheme(win, accentDot, { BackgroundColor3 = "Primary" })

    local titleLbl = UI.Create("TextLabel", {
        Size = UDim2_fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = opts.Title or win.Title or "Lazy Sunset",
        TextSize = 12,
        ZIndex = 76,
        Parent = frame,
    })
    BindTheme(win, titleLbl, { TextColor3 = "OnSurface" })

    local statsLbl = UI.Create("TextLabel", {
        Size = UDim2_fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = "FPS -- | Ping --",
        TextSize = 11,
        ZIndex = 76,
        Parent = frame,
    })
    BindTheme(win, statsLbl, { TextColor3 = "OnSurfaceVariant" })

    MakeDraggable(win, frame, frame, nil, 4)

    local customTags = opts.Tags or {}
    local showFPS = opts.ShowFPS ~= false
    local showPing = opts.ShowPing ~= false
    local showTime = opts.ShowTime == true
    local interval = math_clamp(opts.Interval or 0.5, 0.25, 2.0)

    local hud = {
        Instance = frame,
        Visible = frame.Visible,
    }

    local function computeStatsOnce()
        local parts = {}
        if showFPS then
            local okFps, fpsVal = pcall(function()
                return math_round(workspace:GetRealPhysicsFPS())
            end)
            parts[#parts + 1] = "FPS " .. tostring(okFps and fpsVal or 60)
        end
        if showPing then
            local pingMs = 0
            pcall(function()
                local statsSvc = game:GetService("Stats")
                pingMs = math_round(statsSvc.Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            parts[#parts + 1] = tostring(pingMs) .. "ms"
        end
        if showTime then
            parts[#parts + 1] = os_date("%H:%M:%S")
        end
        for k, v in pairs(customTags) do
            parts[#parts + 1] = tostring(k) .. ": " .. tostring(v)
        end
        statsLbl.Text = table_concat(parts, "  |  ")
    end

    local loopThread = nil
    local function startLoop()
        if loopThread then return end
        loopThread = win._janitor:Spawn(function()
            while hud.Visible and not win._destroyed do
                computeStatsOnce()
                task_wait(interval)
            end
            loopThread = nil
        end)
    end

    function hud:SetVisible(v)
        hud.Visible = v == true
        frame.Visible = hud.Visible
        if hud.Visible then
            startLoop()
        end
    end

    function hud:SetTitle(t)
        titleLbl.Text = tostring(t)
    end

    function hud:SetTag(key, val)
        customTags[key] = val
        computeStatsOnce()
    end

    function hud:Destroy()
        hud.Visible = false
        if frame and frame.Parent then
            frame:Destroy()
        end
    end

    if hud.Visible then
        startLoop()
    end
    return hud
end

function LazySunset._createRadialWheel(win, opts)
    opts = opts or {}
    local triggerKey = ResolveKeyCode(opts.Key, Enum.KeyCode.V)
    local slots = opts.Slots or opts.Items or {}
    local radius = opts.Radius or 118

    local overlay = UI.Create("Frame", {
        Name = "RadialWheel",
        Size = UDim2_fromScale(1, 1),
        BackgroundColor3 = Color3_fromRGB(0, 0, 0),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 125,
        Parent = win.ScreenGui,
    })

    local wheel = UI.Create("Frame", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_fromOffset(radius * 2 + 96, radius * 2 + 96),
        BackgroundTransparency = 1,
        ZIndex = 126,
        Parent = overlay,
    })

    local centerRing = UI.Create("Frame", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_fromOffset(104, 104),
        ZIndex = 127,
        Parent = wheel,
    })
    UI.Corner(centerRing, 52)
    local cStroke = UI.Stroke(centerRing, nil, 1.5, 0.15)
    AttachSurfaceStyle(win, centerRing, cStroke, "SurfaceContainerHigh", 0.04)

    local centerLbl = UI.Create("TextLabel", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_new(1, -16, 1, -16),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = T("RadialHint"),
        TextSize = 11,
        TextWrapped = true,
        ZIndex = 128,
        Parent = centerRing,
    })
    BindTheme(win, centerLbl, { TextColor3 = "OnSurface" })

    local slotNodes = {}
    local activeSlotIdx = nil

    local function rebuildSlots()
        for _, n in ipairs(slotNodes) do
            if n.frame and n.frame.Parent then
                n.frame:Destroy()
            end
        end
        table_clear(slotNodes)
        local count = math_min(#slots, 8)
        if count == 0 then return end
        for i = 1, count do
            local item = slots[i]
            local angle = ((i - 1) / count) * (math_pi * 2) - (math_pi / 2)
            local cx = math_cos(angle) * radius
            local cy = math_sin(angle) * radius

            local node = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_new(0.5, cx, 0.5, cy),
                Size = UDim2_fromOffset(78, 64),
                ZIndex = 127,
                Parent = wheel,
            })
            UI.Corner(node, 14)
            local nStroke = UI.Stroke(node, nil, 1, 0.2)
            AttachSurfaceStyle(win, node, nStroke, "SurfaceContainer", 0.04)

            if item.Icon then
                local ic = UI.Create("ImageLabel", {
                    AnchorPoint = Vector2_new(0.5, 0),
                    Position = UDim2_new(0.5, 0, 0, 10),
                    Size = UDim2_fromOffset(20, 20),
                    BackgroundTransparency = 1,
                    ZIndex = 128,
                    Parent = node,
                })
                BindTheme(win, ic, { ImageColor3 = "Primary" })
                Icons.Apply(ic, item.Icon)
            end

            local lbl = UI.Create("TextLabel", {
                AnchorPoint = Vector2_new(0.5, 1),
                Position = UDim2_new(0.5, 0, 1, -8),
                Size = UDim2_new(1, -10, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamSemibold,
                Text = item.Title or ("Slot " .. i),
                TextSize = 11,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 128,
                Parent = node,
            })
            BindTheme(win, lbl, { TextColor3 = "OnSurface" })

            slotNodes[i] = { frame = node, stroke = nStroke, item = item, angle = angle }
        end
    end
    rebuildSlots()

    local function highlightNearest(px, py)
        local count = #slotNodes
        if count == 0 then return end
        local absCenter = wheel.AbsolutePosition + wheel.AbsoluteSize * 0.5
        local dx = px - absCenter.X
        local dy = py - absCenter.Y
        local dist = math_sqrt(dx * dx + dy * dy)
        if dist < 34 then
            activeSlotIdx = nil
            centerLbl.Text = T("RadialHint")
            for _, n in ipairs(slotNodes) do
                TweenManager.Play(n.frame, Tweens.Instant, { Size = UDim2_fromOffset(78, 64) }, "radial_sz")
                BindTheme(win, n.stroke, { Color = "OutlineVariant" })
            end
            return
        end
        local pointerAngle = math_atan2(dy, dx)
        local bestIdx = 1
        local bestDiff = 999
        for i, n in ipairs(slotNodes) do
            local diff = math_abs(((pointerAngle - n.angle + math_pi) % (math_pi * 2)) - math_pi)
            if diff < bestDiff then
                bestDiff = diff
                bestIdx = i
            end
        end
        if activeSlotIdx ~= bestIdx then
            activeSlotIdx = bestIdx
            centerLbl.Text = slotNodes[bestIdx].item.Title or ("Slot " .. bestIdx)
            for i, n in ipairs(slotNodes) do
                local isSel = (i == bestIdx)
                TweenManager.Play(n.frame, Tweens.Instant, {
                    Size = isSel and UDim2_fromOffset(88, 72) or UDim2_fromOffset(78, 64),
                }, "radial_sz")
                n.stroke.Color = isSel and win.Theme.Primary or win.Theme.OutlineVariant
                n.stroke.Thickness = isSel and 2 or 1
            end
        end
    end

    local moveConn = nil
    local isOpen = false

    win._janitor:Connect(UserInputService.InputBegan, function(inp, gp)
        if gp or isOpen or win._destroyed then return end
        if inp.KeyCode == triggerKey then
            isOpen = true
            activeSlotIdx = nil
            overlay.Visible = true
            TweenManager.Play(overlay, Tweens.Fast, { BackgroundTransparency = 0.55 }, "radial_bg")
            moveConn = UserInputService.InputChanged:Connect(function(ch)
                if ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch then
                    local mx, my = UI.GetPointerPos(ch)
                    highlightNearest(mx, my)
                end
            end)
        end
    end)

    win._janitor:Connect(UserInputService.InputEnded, function(inp)
        if not isOpen then return end
        if inp.KeyCode == triggerKey then
            isOpen = false
            if moveConn then
                moveConn:Disconnect()
                moveConn = nil
            end
            local chosen = activeSlotIdx and slotNodes[activeSlotIdx]
            TweenManager.Play(overlay, Tweens.Fast, { BackgroundTransparency = 1 }, "radial_bg")
            task_delay(0.14, function()
                overlay.Visible = false
            end)
            if chosen and type(chosen.item.Callback) == "function" then
                task_spawn(chosen.item.Callback)
            end
        end
    end)

    return {
        SetSlots = function(_, newSlots)
            slots = newSlots or {}
            rebuildSlots()
        end,
        SetKey = function(_, keyCode)
            triggerKey = ResolveKeyCode(keyCode, triggerKey)
        end,
    }
end

local function InitConfigManager(win, cfgOpts)
    cfgOpts = type(cfgOpts) == "table" and cfgOpts or {}
    local folder = cfgOpts.FolderName or win.Folder or "LazySunsetConfigs"
    local defaultProfile = cfgOpts.FileName or "default"
    local autoSave = cfgOpts.AutoSave ~= false
    local autoLoad = cfgOpts.AutoLoad == true
    local saveVersion = 0

    local cm = {
        Folder = folder,
        CurrentProfile = defaultProfile,
        AutoSave = autoSave,
    }

    local function ensureFolder()
        if Env.HasFS and not Env.IsFolder(folder) then
            Env.MakeFolder(folder)
        end
    end

    local function profilePath(name)
        return folder .. "/" .. tostring(name or cm.CurrentProfile) .. ".json"
    end

    local function serializeColor(c)
        return { __type = "Color3", r = c.R, g = c.G, b = c.B }
    end

    local function deserializeValue(v)
        if type(v) == "table" and v.__type == "Color3" then
            return Color3_new(v.r or 1, v.g or 1, v.b or 1)
        end
        return v
    end

    function cm:Serialize()
        local data = {
            _meta = {
                Theme = win.ThemeName,
                Mode = win.Mode,
                Scale = win.Scale,
            },
            Flags = {},
            Binds = {},
            Favorites = {},
        }
        for flag, elem in pairs(win.Flags) do
            local val = elem.Value
            if typeof(val) == "Color3" then
                data.Flags[flag] = serializeColor(val)
            elseif typeof(val) == "EnumItem" then
                data.Flags[flag] = val.Name
            elseif type(val) == "boolean" or type(val) == "number" or type(val) == "string" or type(val) == "table" then
                data.Flags[flag] = val
            end
            if elem._quickBindKey then
                data.Binds[flag] = elem._quickBindKey.Name
            end
            if elem.Favorited then
                data.Favorites[flag] = true
            end
        end
        return Env.JsonEncode(data)
    end

    function cm:ApplyJSON(jsonStr)
        local decoded = Env.JsonDecode(jsonStr)
        if type(decoded) ~= "table" then
            return false
        end
        if type(decoded._meta) == "table" then
            if decoded._meta.Theme and LazySunset._themes[decoded._meta.Theme] then
                win:SetTheme(decoded._meta.Theme)
            end
            if decoded._meta.Mode then
                win:SetMode(decoded._meta.Mode)
            end
            if type(decoded._meta.Scale) == "number" then
                win:SetScale(decoded._meta.Scale)
            end
        end
        local flagsData = decoded.Flags or decoded
        for flag, rawVal in pairs(flagsData) do
            local elem = win.Flags[flag]
            if elem and elem.Set then
                elem:Set(deserializeValue(rawVal), true)
            end
        end
        if type(decoded.Binds) == "table" then
            for flag, keyName in pairs(decoded.Binds) do
                local elem = win.Flags[flag]
                local kc = ResolveKeyCode(keyName, nil)
                if elem and kc then
                    win:_setElementQuickBind(elem, kc)
                end
            end
        end
        if type(decoded.Favorites) == "table" then
            for flag, isFav in pairs(decoded.Favorites) do
                local elem = win.Flags[flag]
                if elem and isFav and not elem.Favorited then
                    win:_toggleFavorite(elem)
                end
            end
        end
        return true
    end

    function cm:Save(name)
        local target = name or cm.CurrentProfile
        cm.CurrentProfile = target
        if not Env.HasFS then
            return false
        end
        ensureFolder()
        local json = cm:Serialize()
        if json then
            return Env.WriteFile(profilePath(target), json)
        end
        return false
    end

    function cm:Load(name)
        local target = name or cm.CurrentProfile
        cm.CurrentProfile = target
        if not Env.HasFS then
            return false
        end
        local path = profilePath(target)
        if not Env.IsFile(path) then
            return false
        end
        local raw = Env.ReadFile(path)
        if raw then
            return cm:ApplyJSON(raw)
        end
        return false
    end

    function cm:Delete(name)
        if not Env.HasFS or not name then return false end
        return Env.DelFile(profilePath(name))
    end

    function cm:List()
        if not Env.HasFS or not Env.IsFolder(folder) then
            return {}
        end
        local files = Env.ListFiles(folder)
        local profiles = {}
        for _, f in ipairs(files) do
            local base = string_match(f, "([^/\\]+)%.json$")
            if base and base ~= "__autoload" then
                table_insert(profiles, base)
            end
        end
        table_sort(profiles)
        return profiles
    end

    function cm:SetAutoLoad(name)
        if not Env.HasFS then return false end
        ensureFolder()
        return Env.WriteFile(folder .. "/__autoload.txt", tostring(name or cm.CurrentProfile))
    end

    function cm:GetAutoLoad()
        if not Env.HasFS then return nil end
        local p = folder .. "/__autoload.txt"
        if Env.IsFile(p) then
            return Env.ReadFile(p)
        end
        return nil
    end

    function cm:ResetAll()
        for _, elem in pairs(win.Flags) do
            if elem.Reset then
                elem:Reset()
            end
        end
    end

    function cm:Export()
        local json = cm:Serialize()
        if json then
            Env.SetClipboard(json)
        end
        return json
    end

    function cm:Import(jsonStr)
        return cm:ApplyJSON(jsonStr)
    end

    function cm:_scheduleAutoSave()
        if not cm.AutoSave or not Env.HasFS or win._destroyed then
            return
        end
        saveVersion = saveVersion + 1
        local expected = saveVersion
        win._janitor:Delay(0.5, function()
            if expected == saveVersion and not win._destroyed then
                cm:Save(cm.CurrentProfile)
            end
        end, "autosave_debounce")
    end

    if autoLoad then
        win._janitor:Spawn(function()
            local autoName = cm:GetAutoLoad() or defaultProfile
            cm:Load(autoName)
        end)
    end

    win.ConfigManager = cm
    return cm
end

local ContainerMixin = {}

local function RegisterElementHandle(container, opts, elemType, defaultVal)
    local win = container._win
    local title = opts.Title or opts.Name or elemType
    local desc = opts.Desc or opts.Description or opts.Subtitle or ""
    local flag = opts.Flag

    local initStyle = type(opts.Style) == "table" and opts.Style or nil
    if opts.BackgroundColor or opts.AccentColor or opts.TextColor or opts.StrokeColor or opts.Transparency or opts.BackgroundImage or opts.Living or opts.CornerRadius then
        initStyle = initStyle or {}
        if opts.BackgroundColor and not initStyle.BackgroundColor then initStyle.BackgroundColor = opts.BackgroundColor end
        if opts.AccentColor and not initStyle.AccentColor then initStyle.AccentColor = opts.AccentColor end
        if opts.TextColor and not initStyle.TextColor then initStyle.TextColor = opts.TextColor end
        if opts.StrokeColor and not initStyle.StrokeColor then initStyle.StrokeColor = opts.StrokeColor end
        if opts.Transparency and not initStyle.Transparency then initStyle.Transparency = opts.Transparency end
        if opts.BackgroundImage and not initStyle.BackgroundImage then initStyle.BackgroundImage = opts.BackgroundImage end
        if opts.BackgroundImageTransparency and not initStyle.BackgroundImageTransparency then initStyle.BackgroundImageTransparency = opts.BackgroundImageTransparency end
        if opts.CornerRadius and not initStyle.CornerRadius then initStyle.CornerRadius = opts.CornerRadius end
        if opts.Living and initStyle.Living == nil then initStyle.Living = opts.Living end
    end

    local handle = {
        Type = elemType,
        Title = title,
        Desc = desc,
        Icon = opts.Icon,
        Flag = flag,
        Default = defaultVal,
        Value = defaultVal,
        Locked = opts.Locked == true,
        Visible = opts.Visible ~= false,
        Favorited = false,
        Callback = opts.Callback,
        _callbacks = {},
        _win = win,
        _tab = container._tab,
        _subTab = container._subTab,
        _container = container,
        _mounted = false,
        _root = nil,
        _syncUI = nil,
        _syncMeta = nil,
        _customStyle = initStyle,
        _applyCustomStyle = nil,
        _customContextItems = type(opts.ContextMenu) == "table" and opts.ContextMenu or nil,
        _contextEnabled = opts.ContextMenu ~= false,
        _quickBindKey = nil,
        _quickBindMode = "Toggle",
        _quickBindActive = false,
    }

    function handle:SetContextMenu(itemsOrBool)
        if type(itemsOrBool) == "boolean" then
            self._contextEnabled = itemsOrBool
        elseif type(itemsOrBool) == "table" then
            self._contextEnabled = true
            self._customContextItems = itemsOrBool
        end
        return self
    end

    function handle:Customize(styleTbl)
        if type(styleTbl) == "table" then
            self._customStyle = self._customStyle or {}
            for k, v in pairs(styleTbl) do
                self._customStyle[k] = v
            end
            if self._mounted and self._applyCustomStyle then
                self._applyCustomStyle()
            end
            if self._mounted and self._syncMeta then
                self._syncMeta()
            end
            if self._mounted and self._syncUI and self.Value ~= nil then
                self._syncUI(self.Value)
            end
        end
        return self
    end

    function handle:SetImage(assetId, transparency, scaleType)
        return self:Customize({
            BackgroundImage = assetId,
            BackgroundImageTransparency = transparency or 0.72,
            BackgroundScaleType = scaleType or "Crop",
        })
    end

    function handle:ClearImage()
        if self._customStyle then
            self._customStyle.BackgroundImage = nil
            if self._mounted and self._applyCustomStyle then
                self._applyCustomStyle()
            end
        end
        return self
    end

    function handle:SetTransparency(alpha)
        local a = math_clamp(tonumber(alpha) or 0, 0, 1)
        return self:Customize({
            Mode = "Standard",
            Transparency = a,
        })
    end

    function handle:SetColor(bgColor, accentColor, textColor)
        local patch = {}
        if bgColor ~= nil then patch.BackgroundColor = bgColor end
        if accentColor ~= nil then patch.AccentColor = accentColor end
        if textColor ~= nil then patch.TextColor = textColor end
        return self:Customize(patch)
    end

    function handle:SetBind(keyCode)
        local kc = ResolveKeyCode(keyCode, nil)
        if self.Type == "Keybind" and type(self.Set) == "function" then
            self:Set(kc)
        else
            win:_setElementQuickBind(self, kc)
        end
        return self
    end

    function handle:ClearBind()
        if self.Type == "Keybind" and type(self.Clear) == "function" then
            self:Clear()
        else
            win:_setElementQuickBind(self, nil)
        end
        return self
    end

    function handle:ResetStyle()
        self._customStyle = nil
        if self._mounted and self._applyCustomStyle then
            self._applyCustomStyle()
        end
        if self._mounted and self._syncMeta then
            self._syncMeta()
        end
        if self._mounted and self._syncUI and self.Value ~= nil then
            self._syncUI(self.Value)
        end
        return self
    end

    function handle:OnChanged(fn)
        if type(fn) == "function" then
            table_insert(self._callbacks, fn)
        end
        return self
    end

    function handle:_fire(val, silent)
        if not silent then
            if type(self.Callback) == "function" then
                task_spawn(self.Callback, val)
            end
            for i = 1, #self._callbacks do
                task_spawn(self._callbacks[i], val)
            end
        end
        if win.ConfigManager and self.Flag then
            win.ConfigManager:_scheduleAutoSave()
        end
        if self.Favorited and win._refreshFavorites then
            win._refreshFavorites()
        end
    end

    function handle:Get()
        return self.Value
    end

    function handle:Set(val, silent)
        self.Value = val
        if self._mounted and self._syncUI then
            self._syncUI(val)
        end
        self:_fire(val, silent)
        return self
    end

    function handle:Reset()
        if self.Default ~= nil then
            local val = self.Default
            if type(val) == "table" then
                local copy = {}
                for k, v in pairs(val) do copy[k] = v end
                val = copy
            end
            self:Set(val, false)
        end
        return self
    end

    function handle:Lock(reason)
        self.Locked = true
        self._lockReason = reason
        if self._mounted and self._syncMeta then
            self._syncMeta()
        end
        return self
    end

    function handle:Unlock()
        self.Locked = false
        self._lockReason = nil
        if self._mounted and self._syncMeta then
            self._syncMeta()
        end
        return self
    end

    function handle:SetTitle(newTitle)
        self.Title = tostring(newTitle or "")
        if self._mounted and self._syncMeta then
            self._syncMeta()
        end
        return self
    end

    function handle:SetDesc(newDesc)
        self.Desc = tostring(newDesc or "")
        if self._mounted and self._syncMeta then
            self._syncMeta()
        end
        return self
    end

    function handle:SetVisible(v)
        self.Visible = v ~= false
        if self._root then
            self._root.Visible = self.Visible
        end
        return self
    end

    function handle:Highlight()
        if not self._mounted and container.MountPending then
            container:MountPending()
        end
        if self._root and self._highlightStroke then
            local s = self._highlightStroke
            s.Enabled = true
            s.Color = win.Theme.Primary
            s.Thickness = 2
            s.Transparency = 0
            TweenManager.Play(s, TweenInfo_new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }, "hl")
        end
    end

    function handle:Destroy()
        if self._stopLiving then
            self._stopLiving()
        end
        if self.Flag and win.Flags[self.Flag] == self then
            win.Flags[self.Flag] = nil
        end
        if self._quickBindKey then
            win:_setElementQuickBind(self, nil)
        end
        if self._root and self._root.Parent then
            self._root:Destroy()
        end
        self._root = nil
        self._mounted = false
    end

    if flag and type(flag) == "string" and #flag > 0 then
        win.Flags[flag] = handle
    end

    local tabTitle = container._tab and container._tab.Title or ""
    local subTitle = container._subTab and container._subTab.Title or ""
    local pathLabel = subTitle ~= "" and (tabTitle .. " > " .. subTitle) or tabTitle
    table_insert(win._commandIndex, {
        kind = elemType,
        title = title,
        subtitle = pathLabel ~= "" and pathLabel or desc,
        icon = opts.Icon or "sliders",
        searchText = string_lower(title .. " " .. desc .. " " .. pathLabel .. " " .. (flag or "") .. " " .. elemType),
        activate = function()
            if container._tab and win._selectTab then
                win:_selectTab(container._tab)
            end
            if container._subTab and container._tab and container._tab._selectSubTab then
                container._tab:_selectSubTab(container._subTab)
            end
            if container._expandIfAccordion then
                container:_expandIfAccordion()
            end
            if container.MountPending then
                container:MountPending()
            end
            task_defer(function()
                if handle._root and container._scrollFrame then
                    local sf = container._scrollFrame
                    local yOff = handle._root.AbsolutePosition.Y - sf.AbsolutePosition.Y + sf.CanvasPosition.Y - 12
                    TweenManager.Play(sf, Tweens.Standard, { CanvasPosition = Vector2_new(0, math_max(0, yOff)) }, "scroll_jump")
                end
                handle:Highlight()
            end)
        end,
    })

    return handle
end

local function EnqueueMount(container, handle, mountFn)
    container._orderCounter = (container._orderCounter or 0) + 1
    local order = container._orderCounter
    handle._container = container

    local function executeMount()
        if handle._mounted or container._win._destroyed then
            return
        end
        handle._mounted = true
        mountFn(container._contentParent, order)
        if handle._root then
            handle._root.Visible = handle.Visible
        end
        if handle._syncMeta then
            handle._syncMeta()
        end
        if handle._syncUI and handle.Value ~= nil then
            handle._syncUI(handle.Value)
        end
    end

    if container._mounted then
        executeMount()
    else
        table_insert(container._mountQueue, executeMount)
    end
end

local function BuildElementCard(container, handle, height, hasCustomPadding)
    local win = container._win
    local card = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, height or 0),
        AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
        ClipsDescendants = false,
        ZIndex = 10,
        Parent = container._contentParent,
    })
    local cardCorner = UI.Corner(card, (handle._customStyle and handle._customStyle.CornerRadius) or win.CornerRadius or 12)
    local stroke = UI.Stroke(card, nil, 1, 0.35)
    local glassGrad = AttachSurfaceStyle(win, card, stroke, "SurfaceContainer", 0)

    local cardBgImg = nil
    local livingFillGrad = nil
    local livingBorderGrad = nil
    local livingTweens = {}

    local function stopLiving()
        for _, tw in ipairs(livingTweens) do
            pcall(tw.Cancel, tw)
        end
        table_clear(livingTweens)
        if livingFillGrad then livingFillGrad.Enabled = false end
        if livingBorderGrad then livingBorderGrad.Enabled = false end
    end

    local function buildLivingSequence(cfg)
        if type(cfg) == "table" and type(cfg.Colors) == "table" and #cfg.Colors >= 2 then
            local kps = {}
            local cnt = #cfg.Colors
            for idx, col in ipairs(cfg.Colors) do
                local c3 = type(col) == "string" and HexToColor3(col) or col
                table_insert(kps, ColorSequenceKeypoint_new((idx - 1) / (cnt - 1), c3))
            end
            return ColorSequence_new(kps)
        elseif type(cfg) == "table" and cfg.Mode == "Theme" then
            return ColorSequence_new({
                ColorSequenceKeypoint_new(0, win.Theme.Primary),
                ColorSequenceKeypoint_new(0.5, win.Theme.Secondary),
                ColorSequenceKeypoint_new(1, win.Theme.Primary),
            })
        else
            return ColorSequence_new({
                ColorSequenceKeypoint_new(0.00, Color3_fromRGB(255, 95, 109)),
                ColorSequenceKeypoint_new(0.25, Color3_fromRGB(255, 195, 113)),
                ColorSequenceKeypoint_new(0.50, Color3_fromRGB(61, 214, 140)),
                ColorSequenceKeypoint_new(0.75, Color3_fromRGB(76, 141, 246)),
                ColorSequenceKeypoint_new(1.00, Color3_fromRGB(255, 95, 109)),
            })
        end
    end

    local function restoreCardBaseAppearance()
        local effMode = (handle._customStyle and handle._customStyle.Mode) or win.Mode
        local t = win.Theme
        cardCorner.CornerRadius = UDim_new(0, (handle._customStyle and handle._customStyle.CornerRadius) or win.CornerRadius or 12)
        card.BackgroundColor3 = t.SurfaceContainer
        if effMode == "Glass" then
            local g = (handle._customStyle and handle._customStyle.GlassTransparency) or win.GlassTransparency or 0.34
            card.BackgroundTransparency = math_clamp(g * 0.56, 0.12, 0.60)
            stroke.Color = t.IsDark and Color3_fromRGB(255, 255, 255) or t.Outline
            stroke.Transparency = 0.72
            stroke.Thickness = 1
            if glassGrad then glassGrad.Enabled = true end
        else
            card.BackgroundTransparency = (handle._customStyle and handle._customStyle.Transparency) or 0
            stroke.Color = t.OutlineVariant
            stroke.Transparency = 0.45
            stroke.Thickness = 1
            if glassGrad then glassGrad.Enabled = false end
        end
    end

    local function applyCardStyle()
        stopLiving()
        restoreCardBaseAppearance()
        local st = handle._customStyle
        if not st then
            if cardBgImg then cardBgImg.Visible = false end
            return
        end
        if st.BackgroundColor then
            local c = type(st.BackgroundColor) == "string" and HexToColor3(st.BackgroundColor) or st.BackgroundColor
            card.BackgroundColor3 = c
        end
        if st.Mode == "Glass" then
            local ga = st.GlassTransparency or 0.28
            card.BackgroundTransparency = math_clamp(ga, 0.08, 0.78)
            if glassGrad then glassGrad.Enabled = true end
        elseif st.Mode == "Standard" then
            card.BackgroundTransparency = st.Transparency or 0
            if glassGrad then glassGrad.Enabled = false end
        elseif st.Transparency then
            card.BackgroundTransparency = st.Transparency
        end
        if st.StrokeColor then
            local sc = type(st.StrokeColor) == "string" and HexToColor3(st.StrokeColor) or st.StrokeColor
            stroke.Color = sc
        elseif st.AccentColor then
            local ac = type(st.AccentColor) == "string" and HexToColor3(st.AccentColor) or st.AccentColor
            stroke.Color = ac
        end
        if st.BackgroundImage and st.BackgroundImage ~= "" then
            if not cardBgImg then
                cardBgImg = UI.Create("ImageLabel", {
                    Size = UDim2_fromScale(1, 1),
                    BackgroundTransparency = 1,
                    ScaleType = (st.BackgroundScaleType == "Fit") and Enum.ScaleType.Fit or Enum.ScaleType.Crop,
                    ZIndex = 10,
                    Parent = card,
                })
                UI.Corner(cardBgImg, st.CornerRadius or win.CornerRadius or 12)
            end
            cardBgImg.Visible = true
            cardBgImg.ImageTransparency = st.BackgroundImageTransparency or 0.70
            Icons.Apply(cardBgImg, st.BackgroundImage)
        elseif cardBgImg then
            cardBgImg.Visible = false
        end

        if st.Living then
            local cfg = type(st.Living) == "table" and st.Living or {}
            local target = cfg.Target or "Both"
            local speed = math_clamp(tonumber(cfg.Speed) or 1, 0.2, 5)
            local seq = buildLivingSequence(cfg)
            local loopInfo = TweenInfo_new(3.2 / speed, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)

            if target == "Fill" or target == "Both" then
                local isGlassCard = (st.Mode == "Glass") or (st.Mode == nil and win.Mode == "Glass")
                card.BackgroundColor3 = Color3_fromRGB(255, 255, 255)
                card.BackgroundTransparency = cfg.BackgroundTransparency or (isGlassCard and 0.26 or 0.10)
                if not livingFillGrad then
                    livingFillGrad = UI.Create("UIGradient", { Parent = card })
                end
                livingFillGrad.Color = seq
                livingFillGrad.Transparency = NumberSequence_new(cfg.FillTransparency or (isGlassCard and 0.42 or 0.18))
                livingFillGrad.Rotation = 0
                livingFillGrad.Enabled = true
                if TweenService then
                    local tw = TweenService:Create(livingFillGrad, loopInfo, { Rotation = 360 })
                    tw:Play()
                    table_insert(livingTweens, tw)
                end
            end

            if target == "Border" or target == "Both" then
                stroke.Color = Color3_fromRGB(255, 255, 255)
                stroke.Transparency = cfg.BorderTransparency or 0.08
                stroke.Thickness = cfg.BorderThickness or 1.6
                if glassGrad then glassGrad.Enabled = false end
                livingBorderGrad = livingBorderGrad or UI.Create("UIGradient", { Parent = stroke })
                livingBorderGrad.Color = seq
                livingBorderGrad.Rotation = 0
                livingBorderGrad.Enabled = true
                if TweenService then
                    local tw = TweenService:Create(livingBorderGrad, loopInfo, { Rotation = 360 })
                    tw:Play()
                    table_insert(livingTweens, tw)
                end
            end
        end
    end
    handle._stopLiving = stopLiving
    handle._applyCustomStyle = applyCardStyle
    BindMode(win, function()
        if handle._customStyle then
            task_defer(applyCardStyle)
        end
    end)
    if handle._customStyle then
        task_defer(applyCardStyle)
    end

    card.MouseEnter:Connect(function()
        if handle.Locked then return end
        if not (handle._customStyle and handle._customStyle.Living) then
            TweenManager.Play(stroke, Tweens.Instant, { Transparency = 0.22 }, "card_hover")
        end
    end)
    card.MouseLeave:Connect(function()
        if not (handle._customStyle and handle._customStyle.Living) then
            local baseA = (win.Mode == "Glass" or (handle._customStyle and handle._customStyle.Mode == "Glass")) and 0.72 or 0.45
            TweenManager.Play(stroke, Tweens.Instant, { Transparency = baseA }, "card_hover")
        end
    end)

    local highlightStroke = UI.Create("UIStroke", {
        Color = win.Theme.Primary,
        Thickness = 2,
        Transparency = 1,
        Enabled = false,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = card,
    })

    if not hasCustomPadding then
        UI.Padding(card, 10, 14, 10, 14)
    end

    local lockOverlay = UI.Create("TextButton", {
        Size = UDim2_fromScale(1, 1),
        BackgroundColor3 = Color3_fromRGB(0, 0, 0),
        BackgroundTransparency = 0.45,
        AutoButtonColor = false,
        Text = "",
        Visible = handle.Locked,
        ZIndex = 25,
        Parent = card,
    })
    UI.Corner(lockOverlay, win.CornerRadius or 12)
    local lockIcon = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_fromOffset(18, 18),
        BackgroundTransparency = 1,
        ZIndex = 26,
        Parent = lockOverlay,
    })
    BindTheme(win, lockIcon, { ImageColor3 = "OnSurface" })
    Icons.Apply(lockIcon, "lock")

    local longPressThread = nil
    local pressStartX, pressStartY = 0, 0

    card.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton2 then
            local mx, my = UI.GetPointerPos(inp)
            if win._showContextMenu then
                win._showContextMenu(handle, mx, my)
            end
        elseif inp.UserInputType == Enum.UserInputType.Touch then
            pressStartX, pressStartY = UI.GetPointerPos(inp)
            if longPressThread then
                pcall(task_cancel, longPressThread)
            end
            longPressThread = task_delay(0.45, function()
                longPressThread = nil
                if win._showContextMenu and card.Parent then
                    win._showContextMenu(handle, pressStartX, pressStartY)
                end
            end)
        end
    end)

    card.InputChanged:Connect(function(inp)
        if longPressThread and inp.UserInputType == Enum.UserInputType.Touch then
            local mx, my = UI.GetPointerPos(inp)
            if math_abs(mx - pressStartX) + math_abs(my - pressStartY) > 10 then
                pcall(task_cancel, longPressThread)
                longPressThread = nil
            end
        end
    end)

    card.InputEnded:Connect(function(inp)
        if longPressThread and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) then
            pcall(task_cancel, longPressThread)
            longPressThread = nil
        end
    end)

    handle._root = card
    handle._stroke = stroke
    handle._highlightStroke = highlightStroke
    handle._lockOverlay = lockOverlay
    return card
end

local function CreateTitleDescBlock(win, parent, handle, rightReserve)
    local hasIcon = handle.Icon ~= nil and handle.Icon ~= ""
    local textHolder = UI.Create("Frame", {
        Size = UDim2_new(1, -(rightReserve or 0), 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 11,
        Parent = parent,
    })

    local iconImg = nil
    if hasIcon then
        iconImg = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 0, 0.5, 0),
            Size = UDim2_fromOffset(18, 18),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = textHolder,
        })
        BindTheme(win, iconImg, { ImageColor3 = "Primary" })
        Icons.Apply(iconImg, handle.Icon)
    end

    local textStack = UI.Create("Frame", {
        Position = UDim2_fromOffset(hasIcon and 28 or 0, 0),
        Size = UDim2_new(1, hasIcon and -28 or 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 12,
        Parent = textHolder,
    })
    UI.List(textStack, Enum.FillDirection.Vertical, 2)

    local titleRow = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 12,
        Parent = textStack,
    })
    UI.List(titleRow, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

    local titleLbl = UI.Create("TextLabel", {
        Size = UDim2_fromOffset(0, 18),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = win.FontSemibold or Enum.Font.GothamSemibold,
        Text = handle.Title,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 12,
        Parent = titleRow,
    })
    local titleMaxConstraint = UI.Create("UISizeConstraint", {
        MaxSize = Vector2_new(9999, 18),
        Parent = titleLbl,
    })
    BindTheme(win, titleLbl, { TextColor3 = "OnSurface" })

    local bindBadge = UI.Create("TextLabel", {
        Size = UDim2_fromOffset(0, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        Font = Enum.Font.GothamBold,
        Text = "",
        TextSize = 9,
        Visible = false,
        ZIndex = 12,
        Parent = titleRow,
    })
    UI.Corner(bindBadge, 5)
    UI.Padding(bindBadge, 0, 6, 0, 6)
    BindTheme(win, bindBadge, { BackgroundColor3 = "PrimaryContainer", TextColor3 = "OnPrimaryContainer" })

    local favStar = UI.Create("TextLabel", {
        Size = UDim2_fromOffset(14, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "★",
        TextSize = 11,
        Visible = false,
        ZIndex = 12,
        Parent = titleRow,
    })
    BindTheme(win, favStar, { TextColor3 = "Warning" })

    local function updateTitleMaxWidth()
        local rowW = titleRow.AbsoluteSize.X
        if rowW <= 0 then return end
        local extra = 0
        if bindBadge.Visible then extra = extra + math_max(28, bindBadge.AbsoluteSize.X) + 6 end
        if favStar.Visible then extra = extra + 20 end
        titleMaxConstraint.MaxSize = Vector2_new(math_max(40, rowW - extra), 18)
    end
    titleRow:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTitleMaxWidth)
    task_defer(updateTitleMaxWidth)

    local descLbl = UI.Create("TextLabel", {
        Size = UDim2_fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Font = win.FontRegular or Enum.Font.Gotham,
        Text = handle.Desc or "",
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Visible = (handle.Desc ~= nil and handle.Desc ~= ""),
        ZIndex = 12,
        Parent = textStack,
    })
    BindTheme(win, descLbl, { TextColor3 = "OnSurfaceVariant" })

    handle._origTitle = handle._origTitle or handle.Title
    handle._origDesc = handle._origDesc or handle.Desc
    handle._syncMeta = function()
        titleLbl.Text = T(handle._origTitle, handle.Title)
        local dText = (handle._origDesc and handle._origDesc ~= "") and T(handle._origDesc, handle._origDesc) or (handle.Desc or "")
        descLbl.Text = dText
        descLbl.Visible = (dText ~= nil and dText ~= "")
        local st = handle._customStyle
        if st and st.TextColor then
            local tc = type(st.TextColor) == "string" and HexToColor3(st.TextColor) or st.TextColor
            titleLbl.TextColor3 = tc
            descLbl.TextColor3 = tc
        else
            titleLbl.TextColor3 = win.Theme.OnSurface
            descLbl.TextColor3 = win.Theme.OnSurfaceVariant
        end
        if iconImg then
            if st and st.AccentColor then
                iconImg.ImageColor3 = type(st.AccentColor) == "string" and HexToColor3(st.AccentColor) or st.AccentColor
            else
                iconImg.ImageColor3 = win.Theme.Primary
            end
        end
        if handle._lockOverlay then
            handle._lockOverlay.Visible = handle.Locked
        end
        favStar.Visible = handle.Favorited == true
        if handle._quickBindKey then
            bindBadge.Visible = true
            bindBadge.Text = handle._quickBindKey.Name
        else
            bindBadge.Visible = false
        end
        task_defer(updateTitleMaxWidth)
    end
    BindLocale(win, function()
        if titleLbl.Parent and handle._syncMeta then
            handle._syncMeta()
        end
    end)

    return textHolder, titleLbl, descLbl
end

local function AttachContainerMethods(container)
    for k, v in pairs(ContainerMixin) do
        container[k] = v
    end
    function container:MountPending()
        if self._mounted then
            return
        end
        self._mounted = true
        local q = self._mountQueue
        if q then
            for i = 1, #q do
                q[i]()
            end
            table_clear(q)
        end
    end
end

function LazySunset:CreateWindow(opts)
    opts = opts or {}
    local secureMode = opts.SecureMode ~= false
    local guiParent = Env.GetGuiParent(secureMode)
    local tagAttr = "LazySunsetWindowInstance"

    Env.CleanupOldInstances(guiParent, tagAttr)

    local janitor = Janitor.new()
    local themeName = opts.Theme or "Lazy Sunset"
    local theme = self:GetTheme(themeName)
    local mode = (opts.Mode == "Glass" or opts.Transparent == true) and "Glass" or "Standard"
    local isMobile = Env.IsMobile()

    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2_new(1280, 720)
    local requestedSize = opts.Size or (isMobile and UDim2_fromOffset(560, 410) or UDim2_fromOffset(720, 490))
    local clampW = math_min(requestedSize.X.Offset, math_max(380, vp.X - 32))
    local clampH = math_min(requestedSize.Y.Offset, math_max(300, vp.Y - 40))

    local sg = UI.Create("ScreenGui", {
        Name = secureMode and Env.RandomName("LS") or "LazySunsetUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = opts.DisplayOrder or opts.ZIndex or 1000,
        IgnoreGuiInset = true,
    })
    sg:SetAttribute(tagAttr, true)
    Env.ProtectGui(sg)
    sg.Parent = guiParent
    janitor:Add(sg, "Destroy")

    local win = {
        Title = opts.Title or opts.Name or "Lazy Sunset",
        Subtitle = opts.Subtitle or opts.Author or ("v" .. LazySunset.Version),
        Icon = opts.Icon or "sparkles",
        Folder = opts.Folder or opts.FolderName or "LazySunset",
        ThemeName = type(themeName) == "string" and themeName or "Custom",
        Theme = theme,
        Mode = mode,
        GlassTransparency = opts.GlassTransparency or 0.34,
        CornerRadius = opts.CornerRadius or 12,
        Scale = opts.Scale or 1,
        FontRegular = opts.Font or Enum.Font.Gotham,
        FontSemibold = opts.FontSemibold or Enum.Font.GothamSemibold,
        FontBold = opts.FontBold or Enum.Font.GothamBold,
        Virtualize = opts.Virtualize ~= false,
        UnlockMouse = opts.UnlockMouse ~= false,
        DisplayOrder = opts.DisplayOrder or opts.ZIndex or 1000,
        Visible = true,
        Minimized = false,
        ScreenGui = sg,
        UIScale = uiScale,
        Flags = {},
        Tabs = {},
        _tabsOrdered = {},
        _activeTab = nil,
        _favorites = {},
        _quickBinds = {},
        _themeBindings = {},
        _modeBindings = {},
        _localeBindings = {},
        _commandIndex = {},
        _janitor = janitor,
        _destroyed = false,
    }
    sg.Destroying:Connect(function()
        if win and not win._destroyed and win.Destroy then
            win:Destroy()
        end
    end)

    local mainFrame = UI.Create("Frame", {
        Name = "MainWindow",
        AnchorPoint = Vector2_new(0.5, 0.5),
        Position = UDim2_fromScale(0.5, 0.5),
        Size = UDim2_fromOffset(clampW, clampH),
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = sg,
    })
    UI.Corner(mainFrame, 16)
    local mainStroke = UI.Stroke(mainFrame, nil, 1.2, 0.25)
    AttachSurfaceStyle(win, mainFrame, mainStroke, "Surface", 0)
    win.MainFrame = mainFrame
    local winScaleObj = UI.Create("UIScale", {
        Scale = win.Scale,
        Parent = mainFrame,
    })
    win.UIScale = winScaleObj
    win._winAnimScale = winScaleObj

    local modalUnlocker = UI.Create("TextButton", {
        Name = "CursorUnlocker",
        Size = UDim2_fromOffset(0, 0),
        BackgroundTransparency = 1,
        Text = "",
        Modal = win.UnlockMouse == true,
        ZIndex = 1,
        Parent = mainFrame,
    })
    win._modalUnlocker = modalUnlocker

    if opts.BackgroundImage then
        win._windowBgImage = opts.BackgroundImage
        win._windowBgAlpha = opts.BackgroundImageTransparency or 0.82
    end
    if opts.BackgroundImage or theme.BackgroundImage then
        local bgImg = UI.Create("ImageLabel", {
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            ImageTransparency = opts.BackgroundImageTransparency or theme.BackgroundImageTransparency or 0.82,
            ScaleType = (theme.BackgroundScaleType == "Fit") and Enum.ScaleType.Fit or Enum.ScaleType.Crop,
            ZIndex = 2,
            Parent = mainFrame,
        })
        UI.Corner(bgImg, 16)
        Icons.Apply(bgImg, opts.BackgroundImage or theme.BackgroundImage)
        win._bgImage = bgImg
    end
    if opts.BackgroundGradient and type(opts.BackgroundGradient) == "table" then
        local bgGrad = UI.Create("UIGradient", {
            Color = typeof(opts.BackgroundGradient) == "ColorSequence" and opts.BackgroundGradient or ColorSequence_new(
                opts.BackgroundGradient[1] or theme.Surface,
                opts.BackgroundGradient[2] or theme.PrimaryContainer
            ),
            Rotation = opts.BackgroundGradient.Rotation or 135,
            Parent = mainFrame,
        })
        win._bgGradient = bgGrad
    end

    local topBar = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 52),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = mainFrame,
    })

    local topLeft = UI.Create("Frame", {
        Position = UDim2_fromOffset(16, 0),
        Size = UDim2_new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = topBar,
    })
    local logoIcon = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0, 0.5),
        Position = UDim2_new(0, 0, 0.5, 0),
        Size = UDim2_fromOffset(22, 22),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = topLeft,
    })
    BindTheme(win, logoIcon, { ImageColor3 = "Primary" })
    Icons.Apply(logoIcon, win.Icon)

    local winTitleLbl = UI.Create("TextLabel", {
        Position = UDim2_fromOffset(30, 8),
        Size = UDim2_new(1, -34, 0, 20),
        BackgroundTransparency = 1,
        Font = win.FontBold,
        Text = win.Title,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = topLeft,
    })
    BindTheme(win, winTitleLbl, { TextColor3 = "OnSurface" })

    local winSubLbl = UI.Create("TextLabel", {
        Position = UDim2_fromOffset(30, 27),
        Size = UDim2_new(1, -34, 0, 14),
        BackgroundTransparency = 1,
        Font = win.FontRegular,
        Text = win.Subtitle,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = topLeft,
    })
    BindTheme(win, winSubLbl, { TextColor3 = "OnSurfaceVariant" })

    local topControls = UI.Create("Frame", {
        AnchorPoint = Vector2_new(1, 0.5),
        Position = UDim2_new(1, -14, 0.5, 0),
        Size = UDim2_fromOffset(190, 32),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = topBar,
    })
    UI.List(topControls, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

    local modePill = UI.Create("TextButton", {
        Size = UDim2_fromOffset(0, 26),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Font = win.FontSemibold,
        Text = win.Mode,
        TextSize = 11,
        ZIndex = 7,
        Parent = topControls,
    })
    UI.Corner(modePill, 13)
    UI.Padding(modePill, 0, 10, 0, 10)
    local modeStroke = UI.Stroke(modePill, nil, 1, 0.3)
    BindTheme(win, modePill, { BackgroundColor3 = "SurfaceContainerHigh", TextColor3 = "OnSurfaceVariant" })
    BindTheme(win, modeStroke, { Color = "OutlineVariant" })
    modePill.MouseButton1Click:Connect(function()
        win:SetMode(win.Mode == "Standard" and "Glass" or "Standard")
        modePill.Text = win.Mode
    end)

    local function makeTopCircleBtn(iconName, isClose, onClick)
        local b = UI.Create("TextButton", {
            Size = UDim2_fromOffset(28, 28),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 7,
            Parent = topControls,
        })
        UI.Corner(b, 14)
        local st = UI.Stroke(b, nil, 1, 0.4)
        BindTheme(win, b, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(win, st, { Color = "OutlineVariant" })

        local ic = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(14, 14),
            BackgroundTransparency = 1,
            ZIndex = 8,
            Parent = b,
        })
        BindTheme(win, ic, { ImageColor3 = isClose and "Error" or "OnSurfaceVariant" })
        Icons.Apply(ic, iconName)
        b.MouseButton1Click:Connect(onClick)
        return b
    end

    makeTopCircleBtn("minus", false, function()
        win:SetVisible(false)
    end)

    local isMaximized = false
    local savedSize = mainFrame.Size
    local savedPos = mainFrame.Position
    makeTopCircleBtn("maximize", false, function()
        isMaximized = not isMaximized
        if isMaximized then
            savedSize = mainFrame.Size
            savedPos = mainFrame.Position
            local curVp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2_new(1280, 720)
            TweenManager.Play(mainFrame, Tweens.Standard, {
                Size = UDim2_fromOffset(curVp.X - 48, curVp.Y - 64),
                Position = UDim2_fromScale(0.5, 0.5),
            }, "win_resize")
        else
            TweenManager.Play(mainFrame, Tweens.Standard, {
                Size = savedSize,
                Position = savedPos,
            }, "win_resize")
        end
    end)

    makeTopCircleBtn("x", true, function()
        if isMobile or opts.MinimizeOnClose then
            win:SetVisible(false)
        else
            win:Destroy()
        end
    end)

    MakeDraggable(win, topBar, mainFrame, nil, 4)

    local headerRule = UI.Create("Frame", {
        Position = UDim2_fromOffset(12, 52),
        Size = UDim2_new(1, -24, 0, 1),
        BorderSizePixel = 0,
        BackgroundTransparency = 0.55,
        ZIndex = 5,
        Parent = mainFrame,
    })
    BindTheme(win, headerRule, { BackgroundColor3 = "OutlineVariant" })

    local body = UI.Create("Frame", {
        Position = UDim2_fromOffset(12, 58),
        Size = UDim2_new(1, -24, 1, -70),
        BackgroundTransparency = 1,
        ZIndex = 4,
        Parent = mainFrame,
    })

    local sidebarWidth = isMobile and 172 or 206
    local sidebar = UI.Create("Frame", {
        Size = UDim2_new(0, sidebarWidth, 1, 0),
        ClipsDescendants = true,
        ZIndex = 5,
        Parent = body,
    })
    UI.Corner(sidebar, 14)
    local sideStroke = UI.Stroke(sidebar, nil, 1, 0.35)
    AttachSurfaceStyle(win, sidebar, sideStroke, "SurfaceContainerLow", 0)
    UI.Padding(sidebar, 10, 10, 10, 10)

    local sideSearch = UI.Create("TextButton", {
        Size = UDim2_new(1, 0, 0, 34),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 6,
        Parent = sidebar,
    })
    UI.Corner(sideSearch, 10)
    local searchStroke = UI.Stroke(sideSearch, nil, 1, 0.35)
    BindTheme(win, sideSearch, { BackgroundColor3 = "SurfaceContainer" })
    BindTheme(win, searchStroke, { Color = "OutlineVariant" })

    local sIc = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0, 0.5),
        Position = UDim2_new(0, 10, 0.5, 0),
        Size = UDim2_fromOffset(15, 15),
        BackgroundTransparency = 1,
        ZIndex = 7,
        Parent = sideSearch,
    })
    BindTheme(win, sIc, { ImageColor3 = "OnSurfaceVariant" })
    Icons.Apply(sIc, "search")

    local sLbl = UI.Create("TextLabel", {
        Position = UDim2_new(0, 32, 0, 0),
        Size = UDim2_new(1, -66, 1, 0),
        BackgroundTransparency = 1,
        Font = win.FontRegular,
        Text = T("SidebarSearch"),
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 7,
        Parent = sideSearch,
    })
    BindTheme(win, sLbl, { TextColor3 = "OnSurfaceVariant" })
    BindLocale(win, function()
        if sLbl.Parent then
            sLbl.Text = T("SidebarSearch")
        end
    end)

    local sHint = UI.Create("TextLabel", {
        AnchorPoint = Vector2_new(1, 0.5),
        Position = UDim2_new(1, -8, 0.5, 0),
        Size = UDim2_fromOffset(32, 18),
        Font = win.FontBold,
        Text = "^K",
        TextSize = 10,
        ZIndex = 7,
        Parent = sideSearch,
    })
    UI.Corner(sHint, 5)
    BindTheme(win, sHint, { BackgroundColor3 = "SurfaceContainerHigh", TextColor3 = "OnSurfaceVariant" })

    sideSearch.MouseButton1Click:Connect(function()
        win:OpenCommandPalette()
    end)

    local tabScroll = UI.Create("ScrollingFrame", {
        Position = UDim2_fromOffset(0, 42),
        Size = UDim2_new(1, 0, 1, -104),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        CanvasSize = UDim2_fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 6,
        Parent = sidebar,
    })
    BindTheme(win, tabScroll, { ScrollBarImageColor3 = "Primary" })
    UI.List(tabScroll, Enum.FillDirection.Vertical, 4)

    local profileCard = UI.Create("Frame", {
        AnchorPoint = Vector2_new(0, 1),
        Position = UDim2_fromScale(0, 1),
        Size = UDim2_new(1, 0, 0, 52),
        ZIndex = 6,
        Parent = sidebar,
    })
    UI.Corner(profileCard, 12)
    local profStroke = UI.Stroke(profileCard, nil, 1, 0.35)
    AttachSurfaceStyle(win, profileCard, profStroke, "SurfaceContainer", 0)

    local avatarImg = UI.Create("ImageLabel", {
        AnchorPoint = Vector2_new(0, 0.5),
        Position = UDim2_new(0, 8, 0.5, 0),
        Size = UDim2_fromOffset(34, 34),
        BackgroundTransparency = 0,
        ZIndex = 7,
        Parent = profileCard,
    })
    UI.Corner(avatarImg, 17)
    local avStroke = UI.Stroke(avatarImg, nil, 1.2, 0.2)
    BindTheme(win, avatarImg, { BackgroundColor3 = "SurfaceContainerHigh" })
    BindTheme(win, avStroke, { Color = "Primary" })

    local pDisplay = LocalPlayer and LocalPlayer.DisplayName or "Guest"
    local pUser = LocalPlayer and ("@" .. LocalPlayer.Name) or "@player"

    local profName = UI.Create("TextLabel", {
        Position = UDim2_fromOffset(48, 9),
        Size = UDim2_new(1, -54, 0, 17),
        BackgroundTransparency = 1,
        Font = win.FontBold,
        Text = pDisplay,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 7,
        Parent = profileCard,
    })
    BindTheme(win, profName, { TextColor3 = "OnSurface" })

    local profHandle = UI.Create("TextLabel", {
        Position = UDim2_fromOffset(48, 26),
        Size = UDim2_new(1, -54, 0, 15),
        BackgroundTransparency = 1,
        Font = win.FontRegular,
        Text = pUser,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 7,
        Parent = profileCard,
    })
    BindTheme(win, profHandle, { TextColor3 = "OnSurfaceVariant" })

    if LocalPlayer and Players then
        avatarImg.Image = LazySunset:PlayerThumbnail(LocalPlayer.UserId, "AvatarHeadShot", "100x100")
        janitor:Spawn(function()
            local ok, content = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            if ok and type(content) == "string" and avatarImg.Parent then
                avatarImg.Image = content
            end
        end)
    end

    local contentArea = UI.Create("Frame", {
        Position = UDim2_fromOffset(sidebarWidth + 12, 0),
        Size = UDim2_new(1, -(sidebarWidth + 12), 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 5,
        Parent = body,
    })

    local pageTitleLbl = UI.Create("TextLabel", {
        Position = UDim2_fromOffset(4, 2),
        Size = UDim2_new(1, -8, 0, 28),
        BackgroundTransparency = 1,
        Font = win.FontBold,
        Text = "",
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = contentArea,
    })
    BindTheme(win, pageTitleLbl, { TextColor3 = "OnSurface" })

    local pagesHolder = UI.Create("Frame", {
        Position = UDim2_fromOffset(0, 34),
        Size = UDim2_new(1, 0, 1, -34),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = contentArea,
    })
    win._pagesHolder = pagesHolder

    local resizeGrip = UI.Create("TextButton", {
        AnchorPoint = Vector2_new(1, 1),
        Position = UDim2_new(1, -4, 1, -4),
        Size = UDim2_fromOffset(18, 18),
        BackgroundTransparency = 1,
        Text = "◢",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        ZIndex = 20,
        Parent = mainFrame,
    })
    BindTheme(win, resizeGrip, { TextColor3 = "Outline" })

    if opts.Resizable ~= false then
        local rMove, rEnd
        local resizing = false
        local rStartX, rStartY = 0, 0
        local rStartW, rStartH = 0, 0
        janitor:Connect(resizeGrip.InputBegan, function(inp)
            if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            resizing = true
            rStartX, rStartY = UI.GetPointerPos(inp)
            rStartW = mainFrame.Size.X.Offset
            rStartH = mainFrame.Size.Y.Offset
            if rMove then rMove:Disconnect() end
            if rEnd then rEnd:Disconnect() end
            rMove = UserInputService.InputChanged:Connect(function(ch)
                if not resizing then return end
                if ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch then
                    local mx, my = UI.GetPointerPos(ch)
                    local s = win.Scale or 1
                    local nw = math_clamp(rStartW + (mx - rStartX) / s, 440, 1400)
                    local nh = math_clamp(rStartH + (my - rStartY) / s, 320, 950)
                    mainFrame.Size = UDim2_fromOffset(nw, nh)
                end
            end)
            rEnd = UserInputService.InputEnded:Connect(function(en)
                if en.UserInputType == Enum.UserInputType.MouseButton1 or en.UserInputType == Enum.UserInputType.Touch then
                    resizing = false
                    if rMove then rMove:Disconnect() rMove = nil end
                    if rEnd then rEnd:Disconnect() rEnd = nil end
                end
            end)
        end)
    else
        resizeGrip.Visible = false
    end

    InitNotifications(win)
    InitDialogAndLightbox(win)
    InitContextMenu(win)
    if type(opts.ContextMenu) == "table" then
        win:SetContextMenuConfig(opts.ContextMenu)
    elseif opts.ContextMenu == false then
        win:SetContextMenuConfig({ Enabled = false })
    end
    InitDropdownPortal(win)
    InitColorpickerPortal(win)
    InitCommandPalette(win)

    function win:Notify(nOpts)
        return CreateToastOnWindow(self, nOpts)
    end

    function win:Dialog(dOpts)
        return ShowDialogOnWindow(self, dOpts)
    end

    function win:SetVisible(v)
        local show = v == true
        if self.Visible == show and mainFrame.Visible == show then
            return
        end
        self.Visible = show
        if self._modalUnlocker then
            self._modalUnlocker.Modal = self.UnlockMouse and show
        end
        if show then
            mainFrame.Visible = true
            winScaleObj.Scale = self.Scale * 0.94
            TweenManager.Play(winScaleObj, Tweens.Standard, { Scale = self.Scale }, "win_vis")
            if self._openButton then
                self._openButton.Visible = false
            end
        else
            TweenManager.Play(winScaleObj, Tweens.Fast, { Scale = self.Scale * 0.94 }, "win_vis")
            if self._openButton then
                self._openButton.Visible = true
            end
            task_delay(0.16, function()
                if not self.Visible and mainFrame and mainFrame.Parent then
                    mainFrame.Visible = false
                end
            end)
        end
    end

    function win:Toggle()
        self:SetVisible(not self.Visible)
    end

    function win:SetTheme(nameOrTable)
        local resolved = LazySunset:GetTheme(nameOrTable)
        self.Theme = resolved
        self.ThemeName = type(nameOrTable) == "string" and nameOrTable or "Custom"
        ApplyThemeToWindow(self, true)
        return self
    end

    function win:AddTheme(name, tbl)
        return LazySunset:AddTheme(name, tbl)
    end

    function win:SetMode(newMode)
        if newMode ~= "Standard" and newMode ~= "Glass" then
            return self
        end
        self.Mode = newMode
        modePill.Text = newMode
        ApplyThemeToWindow(self, true)
        return self
    end

    function win:SetGlassTransparency(alpha)
        self.GlassTransparency = math_clamp(tonumber(alpha) or 0.34, 0.08, 0.85)
        if self.Mode == "Glass" then
            ApplyThemeToWindow(self, true)
        end
        return self
    end

    function win:SetScale(scale)
        self.Scale = math_clamp(tonumber(scale) or 1, 0.5, 1.8)
        if self.Visible then
            TweenManager.Play(winScaleObj, Tweens.Fast, { Scale = self.Scale }, "win_vis")
        else
            winScaleObj.Scale = self.Scale
        end
        return self
    end

    function win:_applyLocale()
        for i = #self._localeBindings, 1, -1 do
            local fn = self._localeBindings[i]
            if type(fn) == "function" then
                fn()
            end
        end
        if self._activeTab then
            pageTitleLbl.Text = T(self._activeTab._origTitle or self._activeTab.Title, self._activeTab.Title)
        end
    end

    function win:SetDisplayOrder(order)
        local n = tonumber(order) or 1000
        self.DisplayOrder = n
        sg.DisplayOrder = n
        return self
    end
    win.SetZIndex = win.SetDisplayOrder

    function win:SetUnlockMouse(enabled)
        self.UnlockMouse = enabled == true
        if self._modalUnlocker then
            self._modalUnlocker.Modal = self.UnlockMouse and self.Visible
        end
        return self
    end

    function win:_applyThemeBackground(t, animated)
        local imgAsset = self._windowBgImage or (t and t.BackgroundImage)
        local imgAlpha = self._windowBgImage and (self._windowBgAlpha or 0.82) or (t and t.BackgroundImageTransparency or 0.80)
        local scaleMode = (t and t.BackgroundScaleType == "Fit") and Enum.ScaleType.Fit or Enum.ScaleType.Crop
        if imgAsset and imgAsset ~= "" then
            if not self._bgImage then
                self._bgImage = UI.Create("ImageLabel", {
                    Size = UDim2_fromScale(1, 1),
                    BackgroundTransparency = 1,
                    ImageTransparency = 1,
                    ScaleType = scaleMode,
                    ZIndex = 2,
                    Parent = mainFrame,
                })
                UI.Corner(self._bgImage, 16)
            end
            self._bgImage.Visible = true
            self._bgImage.ScaleType = scaleMode
            Icons.Apply(self._bgImage, imgAsset)
            if animated then
                TweenManager.Play(self._bgImage, Tweens.Morph, { ImageTransparency = imgAlpha }, "bg_img")
            else
                self._bgImage.ImageTransparency = imgAlpha
            end
        elseif self._bgImage then
            self._bgImage.Visible = false
        end
    end

    function win:SetBackgroundImage(assetId, transparency, scaleType)
        self._windowBgImage = assetId
        self._windowBgAlpha = transparency or 0.82
        if self._bgImage and scaleType then
            self._bgImage.ScaleType = (scaleType == "Fit") and Enum.ScaleType.Fit or Enum.ScaleType.Crop
        end
        self:_applyThemeBackground(self.Theme, true)
        return self
    end

    function win:ClearBackgroundImage()
        self._windowBgImage = nil
        self._windowBgAlpha = nil
        self:_applyThemeBackground(self.Theme, true)
        return self
    end

    function win:FloatingHUD(hudOpts)
        return LazySunset._createFloatingHUD(self, hudOpts)
    end

    function win:RadialWheel(rOpts)
        return LazySunset._createRadialWheel(self, rOpts)
    end

    function win:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        janitor:Clean()
        for i, w in ipairs(LazySunset._windows) do
            if w == self then
                table_remove(LazySunset._windows, i)
                break
            end
        end
    end

    function win:_rebuildThemeCommands()
        for i = #self._commandIndex, 1, -1 do
            if self._commandIndex[i].kind == "Theme" then
                table_remove(self._commandIndex, i)
            end
        end
        for _, tName in ipairs(LazySunset:GetThemes()) do
            table_insert(self._commandIndex, {
                kind = "Theme",
                title = "Theme: " .. tName,
                subtitle = "Switch MD3 Color Palette",
                icon = "palette",
                searchText = string_lower("theme " .. tName),
                activate = function()
                    win:SetTheme(tName)
                end,
            })
        end
    end
    win:_rebuildThemeCommands()

    function win:_setElementQuickBind(element, keyCode)
        if element._quickBindKey then
            local list = self._quickBinds[element._quickBindKey]
            if list then
                for i = #list, 1, -1 do
                    if list[i] == element then
                        table_remove(list, i)
                    end
                end
            end
        end
        element._quickBindKey = keyCode
        if keyCode then
            self._quickBinds[keyCode] = self._quickBinds[keyCode] or {}
            table_insert(self._quickBinds[keyCode], element)
        end
        if element._syncMeta then
            element._syncMeta()
        end
        if self.ConfigManager then
            self.ConfigManager:_scheduleAutoSave()
        end
    end

    local toggleUiKey = ResolveKeyCode(opts.ToggleUIKeybind or opts.ToggleKey, Enum.KeyCode.LeftControl)

    janitor:Connect(UserInputService.InputBegan, function(inp, gp)
        if gp or win._destroyed then return end
        if inp.UserInputType == Enum.UserInputType.Keyboard then
            if inp.KeyCode == toggleUiKey then
                win:Toggle()
                return
            end
            local boundList = win._quickBinds[inp.KeyCode]
            if boundList then
                for i = 1, #boundList do
                    local el = boundList[i]
                    if el.Type == "Toggle" and el.Set then
                        el:Set(not el.Value)
                    elseif el.Type == "Button" and el.Callback then
                        task_spawn(el.Callback)
                    end
                end
            end
        end
    end)

    local function createSidebarButton(title, iconName, layoutOrder, onClick)
        local btn = UI.Create("TextButton", {
            Size = UDim2_new(1, 0, 0, 36),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = layoutOrder,
            ZIndex = 7,
            Parent = tabScroll,
        })
        UI.Corner(btn, 10)

        local pillBg = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 7,
            Parent = btn,
        })
        UI.Corner(pillBg, 10)
        BindTheme(win, pillBg, { BackgroundColor3 = "PrimaryContainer" })

        local isTabActive = false
        btn.MouseEnter:Connect(function()
            if not isTabActive then
                TweenManager.Play(pillBg, Tweens.Instant, { BackgroundTransparency = 0.85 }, "tab_bg")
            end
        end)
        btn.MouseLeave:Connect(function()
            if not isTabActive then
                TweenManager.Play(pillBg, Tweens.Instant, { BackgroundTransparency = 1 }, "tab_bg")
            end
        end)

        local activeBar = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 2, 0.5, 0),
            Size = UDim2_fromOffset(3, 0),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 9,
            Parent = btn,
        })
        UI.Corner(activeBar, 2)
        BindTheme(win, activeBar, { BackgroundColor3 = "Primary" })

        local ic = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 12, 0.5, 0),
            Size = UDim2_fromOffset(16, 16),
            BackgroundTransparency = 1,
            ZIndex = 8,
            Parent = btn,
        })
        BindTheme(win, ic, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(ic, iconName or "layers")

        local lbl = UI.Create("TextLabel", {
            Position = UDim2_new(0, 34, 0, 0),
            Size = UDim2_new(1, -40, 1, 0),
            BackgroundTransparency = 1,
            Font = win.FontSemibold,
            Text = title,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 8,
            Parent = btn,
        })
        BindTheme(win, lbl, { TextColor3 = "OnSurfaceVariant" })

        btn.MouseButton1Click:Connect(onClick)
        return {
            btn = btn,
            pillBg = pillBg,
            activeBar = activeBar,
            ic = ic,
            lbl = lbl,
            setActive = function(active)
                isTabActive = active
                if active then
                    activeBar.Visible = true
                    TweenManager.Play(pillBg, Tweens.Fast, { BackgroundTransparency = win.Mode == "Glass" and 0.62 or 0.42 }, "tab_bg")
                    TweenManager.Play(activeBar, Tweens.Standard, { Size = UDim2_fromOffset(3, 20) }, "tab_bar")
                    TweenManager.Play(ic, Tweens.Fast, { ImageColor3 = win.Theme.Primary }, "tab_ic")
                    TweenManager.Play(lbl, Tweens.Fast, { TextColor3 = win.Theme.OnSurface }, "tab_lbl")
                else
                    TweenManager.Play(pillBg, Tweens.Fast, { BackgroundTransparency = 1 }, "tab_bg")
                    TweenManager.Play(activeBar, Tweens.Fast, { Size = UDim2_fromOffset(3, 0) }, "tab_bar")
                    TweenManager.Play(ic, Tweens.Fast, { ImageColor3 = win.Theme.OnSurfaceVariant }, "tab_ic")
                    TweenManager.Play(lbl, Tweens.Fast, { TextColor3 = win.Theme.OnSurfaceVariant }, "tab_lbl")
                    task_delay(0.16, function()
                        if activeBar.Size.Y.Offset == 0 then
                            activeBar.Visible = false
                        end
                    end)
                end
            end,
        }
    end

    function win:_selectTab(tabObj)
        if self._activeTab == tabObj then
            return
        end
        if self._activeTab then
            local prev = self._activeTab
            if prev == self._favTabObj and self._restoreFavorites then
                self:_restoreFavorites()
            end
            prev._sideBtn.setActive(false)
            prev._rootPage.Visible = false
            if prev._scrollFrame then
                prev._scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
            end
        end
        self._activeTab = tabObj
        tabObj._sideBtn.setActive(true)
        tabObj._rootPage.Position = UDim2_fromOffset(14, 0)
        tabObj._rootPage.Visible = true
        TweenManager.Play(tabObj._rootPage, Tweens.Fast, { Position = UDim2_fromOffset(0, 0) }, "tab_slide")
        pageTitleLbl.Text = tabObj.Title
        if tabObj._onSelected then
            tabObj._onSelected()
        end
    end

    if opts.Favorites ~= false then
        local favPage = UI.Create("ScrollingFrame", {
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2_fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ZIndex = 6,
            Parent = pagesHolder,
        })
        BindTheme(win, favPage, { ScrollBarImageColor3 = "Primary" })
        UI.Padding(favPage, 4, 6, 12, 2)
        UI.List(favPage, Enum.FillDirection.Vertical, 8)

        local emptyFavLbl = UI.Create("TextLabel", {
            Size = UDim2_new(1, 0, 0, 90),
            BackgroundTransparency = 1,
            Font = win.FontRegular,
            Text = T("NoFavorites"),
            TextSize = 13,
            TextWrapped = true,
            ZIndex = 7,
            Parent = favPage,
        })
        BindTheme(win, emptyFavLbl, { TextColor3 = "OnSurfaceVariant" })

        local favTabObj = {
            Title = T("Favorites"),
            _origTitle = "Favorites",
            _rootPage = favPage,
            _scrollFrame = favPage,
            _sideBtn = createSidebarButton(T("Favorites"), "star", 0, function()
                win:_selectTab(win._favTabObj)
            end),
            _onSelected = function()
                favPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
                if win._refreshFavorites then
                    win._refreshFavorites()
                end
            end,
        }
        BindLocale(win, function()
            favTabObj.Title = T("Favorites")
            favTabObj._sideBtn.lbl.Text = favTabObj.Title
            emptyFavLbl.Text = T("NoFavorites")
        end)
        win._favTabObj = favTabObj

        local favRows = {}
        local mountedFavElems = {}

        function win:_restoreFavorites()
            for i = #mountedFavElems, 1, -1 do
                local elem = mountedFavElems[i]
                local card = elem._root
                if card and elem._favOrigParent and elem._favOrigParent.Parent ~= nil then
                    card.Parent = elem._favOrigParent
                    card.LayoutOrder = elem._favOrigOrder or card.LayoutOrder
                    if elem._favOrigSize then
                        card.Size = elem._favOrigSize
                    end
                end
                elem._favOrigParent = nil
                elem._favOrigOrder = nil
                elem._favOrigSize = nil
                mountedFavElems[i] = nil
            end
        end

        function win._refreshFavorites()
            win:_restoreFavorites()
            for _, r in ipairs(favRows) do
                r:Destroy()
            end
            table_clear(favRows)
            local count = 0
            for _, elem in ipairs(win._favorites) do
                if elem._tab and elem._tab._mount then
                    elem._tab:_mount()
                end
                if elem._container and elem._container._mount then
                    elem._container:_mount()
                end
                local card = elem._root
                if card then
                    count = count + 1
                    local slot = UI.Create("Frame", {
                        Size = UDim2_new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        LayoutOrder = count,
                        ZIndex = 8,
                        Parent = favPage,
                    })
                    UI.List(slot, Enum.FillDirection.Vertical, 4)

                    local metaBar = UI.Create("Frame", {
                        Size = UDim2_new(1, 0, 0, 18),
                        BackgroundTransparency = 1,
                        LayoutOrder = 1,
                        ZIndex = 9,
                        Parent = slot,
                    })

                    local tabName = elem._tab and elem._tab.Title or T("Favorites")
                    local tabTag = UI.Create("TextLabel", {
                        Position = UDim2_fromOffset(4, 0),
                        Size = UDim2_new(1, -36, 1, 0),
                        BackgroundTransparency = 1,
                        Font = win.FontMedium,
                        Text = tabName .. "  •  " .. elem.Type,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 9,
                        Parent = metaBar,
                    })
                    BindTheme(win, tabTag, { TextColor3 = "OnSurfaceVariant" })

                    local unpinBtn = UI.Create("TextButton", {
                        AnchorPoint = Vector2_new(1, 0.5),
                        Position = UDim2_new(1, -2, 0.5, 0),
                        Size = UDim2_fromOffset(22, 18),
                        AutoButtonColor = false,
                        BackgroundTransparency = 0.75,
                        Font = win.FontBold,
                        Text = "★",
                        TextSize = 12,
                        ZIndex = 10,
                        Parent = metaBar,
                    })
                    UI.Corner(unpinBtn, 5)
                    BindTheme(win, unpinBtn, { BackgroundColor3 = "SurfaceContainerHigh", TextColor3 = "Warning" })
                    unpinBtn.MouseButton1Click:Connect(function()
                        win:_toggleFavorite(elem)
                    end)

                    if elem._favOrigParent == nil then
                        elem._favOrigParent = card.Parent
                        elem._favOrigOrder = card.LayoutOrder
                        elem._favOrigSize = card.Size
                    end
                    if card.Size.X.Scale < 0.99 then
                        card.Size = UDim2_new(1, 0, card.Size.Y.Scale, card.Size.Y.Offset)
                    end
                    card.LayoutOrder = 2
                    card.Parent = slot
                    table_insert(mountedFavElems, elem)
                    table_insert(favRows, slot)
                end
            end
            emptyFavLbl.Visible = (count == 0)
        end

        function win:_toggleFavorite(elem)
            if self._activeTab == self._favTabObj and self._restoreFavorites then
                self:_restoreFavorites()
            end
            elem.Favorited = not elem.Favorited
            if elem.Favorited then
                table_insert(self._favorites, elem)
            else
                for i = #self._favorites, 1, -1 do
                    if self._favorites[i] == elem then
                        table_remove(self._favorites, i)
                    end
                end
            end
            if elem._syncMeta then
                elem._syncMeta()
            end
            if self._activeTab == self._favTabObj and self._refreshFavorites then
                self._refreshFavorites()
            end
            if self.ConfigManager then
                self.ConfigManager:_scheduleAutoSave()
            end
        end
    else
        function win:_toggleFavorite(elem)
            elem.Favorited = not elem.Favorited
            if elem._syncMeta then elem._syncMeta() end
        end
    end

    local tabCounter = 0
    function win:CreateTab(tabOpts, legacyIcon)
        if type(tabOpts) == "string" then
            tabOpts = { Title = tabOpts, Icon = legacyIcon }
        end
        tabOpts = tabOpts or {}
        tabCounter = tabCounter + 1
        local isFirst = (#self._tabsOrdered == 0)
        local tabTitle = tabOpts.Title or tabOpts.Name or ("Tab " .. tabCounter)

        local rootPage = UI.Create("Frame", {
            Name = "TabPage_" .. tabCounter,
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            Visible = isFirst,
            ZIndex = 6,
            Parent = pagesHolder,
        })

        local subTabBar = UI.Create("ScrollingFrame", {
            Size = UDim2_new(1, 0, 0, 36),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollingDirection = Enum.ScrollingDirection.X,
            CanvasSize = UDim2_fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            Visible = false,
            ZIndex = 7,
            Parent = rootPage,
        })
        BindTheme(self, subTabBar, { ScrollBarImageColor3 = "Primary" })
        UI.List(subTabBar, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

        local defaultScroll = UI.Create("ScrollingFrame", {
            Position = UDim2_fromOffset(0, 0),
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2_fromOffset(0, 0),
            AutomaticCanvasSize = (isFirst or not self.Virtualize) and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            ZIndex = 6,
            Parent = rootPage,
        })
        BindTheme(win, defaultScroll, { ScrollBarImageColor3 = "Primary" })
        UI.Padding(defaultScroll, 4, 6, 14, 2)
        UI.List(defaultScroll, Enum.FillDirection.Vertical, 8)

        local tabObj = {
            Title = tabTitle,
            Icon = tabOpts.Icon or "layers",
            _win = self,
            _rootPage = rootPage,
            _scrollFrame = defaultScroll,
            _contentParent = defaultScroll,
            _mounted = isFirst or not self.Virtualize,
            _mountQueue = {},
            _subTabs = {},
            _activeSubTab = nil,
            _subTabBar = subTabBar,
            _orderCounter = 0,
        }
        tabObj._tab = tabObj
        AttachContainerMethods(tabObj)

        tabObj._origTitle = tabTitle
        tabObj.Title = T(tabTitle, tabTitle)
        tabObj._sideBtn = createSidebarButton(tabObj.Title, tabObj.Icon, tabCounter, function()
            self:_selectTab(tabObj)
        end)
        BindLocale(self, function()
            tabObj.Title = T(tabObj._origTitle, tabObj._origTitle)
            tabObj._sideBtn.lbl.Text = tabObj.Title
        end)

        function tabObj:_selectSubTab(subObj)
            if self._activeSubTab == subObj then
                return
            end
            if self._activeSubTab then
                local prev = self._activeSubTab
                prev._scrollFrame.Visible = false
                prev._scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
                prev._setActive(false)
            end
            self._activeSubTab = subObj
            subObj._scrollFrame.Visible = true
            subObj._scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
            subObj._setActive(true)
            subObj:MountPending()
        end

        function tabObj:CreateSubTab(subOpts, subIcon)
            if type(subOpts) == "string" then
                subOpts = { Title = subOpts, Icon = subIcon }
            end
            subOpts = subOpts or {}
            local isFirstSub = (#self._subTabs == 0)

            if isFirstSub then
                subTabBar.Visible = true
                defaultScroll.Visible = false
                defaultScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
            end

            local subScroll = UI.Create("ScrollingFrame", {
                Position = UDim2_fromOffset(0, 44),
                Size = UDim2_new(1, 0, 1, -44),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                CanvasSize = UDim2_fromOffset(0, 0),
                AutomaticCanvasSize = (isFirstSub and self._mounted) and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
                Visible = isFirstSub,
                ZIndex = 6,
                Parent = rootPage,
            })
            BindTheme(win, subScroll, { ScrollBarImageColor3 = "Primary" })
            UI.Padding(subScroll, 4, 6, 14, 2)
            UI.List(subScroll, Enum.FillDirection.Vertical, 8)

            local pill = UI.Create("TextButton", {
                Size = UDim2_fromOffset(0, 32),
                AutomaticSize = Enum.AutomaticSize.X,
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = #self._subTabs + 1,
                ZIndex = 8,
                Parent = subTabBar,
            })
            UI.Corner(pill, 10)
            UI.Padding(pill, 0, 14, 0, 14)
            local pStroke = UI.Stroke(pill, nil, 1, 0.3)

            local pRow = UI.Create("Frame", {
                Size = UDim2_fromOffset(0, 32),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                ZIndex = 9,
                Parent = pill,
            })
            UI.List(pRow, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

            local pIc = nil
            if subOpts.Icon then
                pIc = UI.Create("ImageLabel", {
                    Size = UDim2_fromOffset(14, 14),
                    BackgroundTransparency = 1,
                    ZIndex = 9,
                    Parent = pRow,
                })
                Icons.Apply(pIc, subOpts.Icon)
            end

            local pLbl = UI.Create("TextLabel", {
                Size = UDim2_fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Font = win.FontSemibold,
                Text = subOpts.Title or subOpts.Name or ("Sub " .. (#self._subTabs + 1)),
                TextSize = 12,
                ZIndex = 9,
                Parent = pRow,
            })

            local subObj = {
                Title = pLbl.Text,
                Icon = subOpts.Icon,
                _win = win,
                _tab = self,
                _scrollFrame = subScroll,
                _contentParent = subScroll,
                _mounted = (isFirstSub and self._mounted) or not win.Virtualize,
                _mountQueue = {},
                _orderCounter = 0,
            }
            subObj._subTab = subObj
            AttachContainerMethods(subObj)

            subObj._setActive = function(active)
                if active then
                    TweenManager.Play(pill, Tweens.Fast, { BackgroundColor3 = win.Theme.Primary }, "sub_bg")
                    TweenManager.Play(pLbl, Tweens.Fast, { TextColor3 = win.Theme.OnPrimary }, "sub_lbl")
                    pStroke.Transparency = 1
                    if pIc then
                        TweenManager.Play(pIc, Tweens.Fast, { ImageColor3 = win.Theme.OnPrimary }, "sub_ic")
                    end
                else
                    TweenManager.Play(pill, Tweens.Fast, { BackgroundColor3 = win.Theme.SurfaceContainer }, "sub_bg")
                    TweenManager.Play(pLbl, Tweens.Fast, { TextColor3 = win.Theme.OnSurfaceVariant }, "sub_lbl")
                    pStroke.Color = win.Theme.OutlineVariant
                    pStroke.Transparency = 0.25
                    if pIc then
                        TweenManager.Play(pIc, Tweens.Fast, { ImageColor3 = win.Theme.OnSurfaceVariant }, "sub_ic")
                    end
                end
            end

            BindTheme(win, pill, {
                BackgroundColor3 = function(t)
                    return (self._activeSubTab == subObj) and t.Primary or t.SurfaceContainer
                end,
            })
            BindTheme(win, pLbl, {
                TextColor3 = function(t)
                    return (self._activeSubTab == subObj) and t.OnPrimary or t.OnSurfaceVariant
                end,
            })
            if pIc then
                BindTheme(win, pIc, {
                    ImageColor3 = function(t)
                        return (self._activeSubTab == subObj) and t.OnPrimary or t.OnSurfaceVariant
                    end,
                })
            end
            BindTheme(win, pStroke, { Color = "OutlineVariant" })

            pill.MouseButton1Click:Connect(function()
                self:_selectSubTab(subObj)
            end)

            table_insert(self._subTabs, subObj)
            if isFirstSub then
                self._activeSubTab = subObj
                subObj._setActive(true)
            else
                subObj._setActive(false)
            end

            table_insert(win._commandIndex, {
                kind = "SubTab",
                title = subObj.Title,
                subtitle = self.Title,
                icon = subOpts.Icon or self.Icon,
                searchText = string_lower(subObj.Title .. " " .. self.Title .. " subtab"),
                activate = function()
                    win:_selectTab(self)
                    self:_selectSubTab(subObj)
                end,
            })

            return subObj
        end
        tabObj.SubTab = tabObj.CreateSubTab

        tabObj._onSelected = function()
            if #tabObj._subTabs > 0 then
                if tabObj._activeSubTab then
                    tabObj._activeSubTab._scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
                    tabObj._activeSubTab:MountPending()
                end
            else
                defaultScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
                tabObj:MountPending()
            end
        end

        table_insert(self._tabsOrdered, tabObj)
        self.Tabs[tabTitle] = tabObj

        table_insert(self._commandIndex, {
            kind = "Tab",
            title = tabTitle,
            subtitle = "Navigation Tab",
            icon = tabObj.Icon,
            searchText = string_lower(tabTitle .. " tab"),
            activate = function()
                self:_selectTab(tabObj)
            end,
        })

        if isFirst then
            self._activeTab = tabObj
            tabObj._sideBtn.setActive(true)
            pageTitleLbl.Text = tabTitle
        end

        return tabObj
    end
    win.Tab = win.CreateTab

    if opts.OpenButton ~= false then
        win.OpenButton = InitOpenButton(win, type(opts.OpenButton) == "table" and opts.OpenButton or {})
    end

    local cfgOpts = opts.ConfigurationSaving or opts.Config or {}
    if cfgOpts ~= false then
        InitConfigManager(win, cfgOpts)
    end

    if opts.KeySystem then
        local ksOpts = type(opts.KeySettings) == "table" and opts.KeySettings or (type(opts.KeySystem) == "table" and opts.KeySystem or {})
        RunKeySystem(win, ksOpts, function()
            mainFrame.Visible = true
            win.Visible = true
            if win._openButton then
                win._openButton.Visible = false
            end
        end)
    end

    table_insert(LazySunset._windows, win)
    return win
end

function ContainerMixin:CreateButton(opts)
    opts = type(opts) == "table" and opts or { Title = tostring(opts) }
    local handle = RegisterElementHandle(self, opts, "Button", nil)
    local variant = opts.Variant or "Tonal"
    local hasCustomBtnLabel = opts.ButtonText ~= nil or opts.ButtonIcon ~= nil
    local rightReserve = hasCustomBtnLabel and 88 or 46

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(self._win, card, handle, rightReserve)

        local btn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = hasCustomBtnLabel and UDim2_fromOffset(0, 28) or UDim2_fromOffset(32, 28),
            AutomaticSize = hasCustomBtnLabel and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
            AutoButtonColor = false,
            Font = self._win.FontSemibold,
            Text = hasCustomBtnLabel and (opts.ButtonIcon and "" or opts.ButtonText) or "",
            TextSize = 12,
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(btn, 8)
        if hasCustomBtnLabel then
            UI.Padding(btn, 0, 11, 0, 11)
        end

        local iconName = opts.ButtonIcon or (not hasCustomBtnLabel and "mouse-pointer-click" or nil)
        if iconName then
            local bRow = UI.Create("Frame", {
                Size = UDim2_fromScale(1, 1),
                BackgroundTransparency = 1,
                ZIndex = 14,
                Parent = btn,
            })
            UI.List(bRow, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
            local bIc = UI.Create("ImageLabel", {
                Size = UDim2_fromOffset(14, 14),
                BackgroundTransparency = 1,
                ZIndex = 14,
                Parent = bRow,
            })
            Icons.Apply(bIc, iconName)
            if opts.ButtonText then
                local bLbl = UI.Create("TextLabel", {
                    Size = UDim2_fromOffset(0, 20),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Font = self._win.FontSemibold,
                    Text = opts.ButtonText,
                    TextSize = 12,
                    ZIndex = 14,
                    Parent = bRow,
                })
                if variant == "Filled" then
                    BindTheme(self._win, bLbl, { TextColor3 = "OnPrimary" })
                elseif variant == "Outlined" then
                    BindTheme(self._win, bLbl, { TextColor3 = "Primary" })
                else
                    BindTheme(self._win, bLbl, { TextColor3 = "OnSurface" })
                end
            end
            if variant == "Filled" then
                BindTheme(self._win, bIc, { ImageColor3 = "OnPrimary" })
            elseif variant == "Outlined" then
                BindTheme(self._win, bIc, { ImageColor3 = "Primary" })
            else
                BindTheme(self._win, bIc, { ImageColor3 = "Primary" })
            end
        end

        if variant == "Filled" then
            BindTheme(self._win, btn, { BackgroundColor3 = "Primary", TextColor3 = "OnPrimary" })
        elseif variant == "Outlined" then
            btn.BackgroundTransparency = 1
            local bs = UI.Stroke(btn, nil, 1, 0.2)
            BindTheme(self._win, bs, { Color = "Outline" })
            BindTheme(self._win, btn, { TextColor3 = "Primary" })
        else
            local bs = UI.Stroke(btn, nil, 1, 0.45)
            BindTheme(self._win, bs, { Color = "OutlineVariant" })
            BindTheme(self._win, btn, { BackgroundColor3 = "SurfaceContainerHigh", TextColor3 = "OnSurface" })
        end

        local stateLayer = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = btn,
        })
        UI.Corner(stateLayer, 8)
        BindTheme(self._win, stateLayer, { BackgroundColor3 = "OnSurface" })
        AttachPressEffect(btn, stateLayer, 0.92, 0.82)

        btn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            handle:_fire(true, false)
        end)
    end)

    function handle:Fire()
        if not self.Locked then
            self:_fire(true, false)
        end
    end

    return handle
end

function ContainerMixin:CreateToggle(opts)
    opts = opts or {}
    local defaultVal = opts.Value
    if defaultVal == nil then defaultVal = opts.CurrentValue end
    if defaultVal == nil then defaultVal = false end
    local style = opts.Style or "Switch"
    local handle = RegisterElementHandle(self, opts, "Toggle", defaultVal == true)

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(self._win, card, handle, 64)

        local clickArea = UI.Create("TextButton", {
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 14,
            Parent = card,
        })

        local function getAccentColors(t)
            local st = handle._customStyle
            local acc = st and st.AccentColor
            if acc then
                local c = type(acc) == "string" and HexToColor3(acc) or acc
                local onC = RelativeLuminance(c) > 0.45 and Color3_fromRGB(20, 20, 26) or Color3_fromRGB(255, 255, 255)
                return c, onC
            end
            return t.Primary, t.OnPrimary
        end

        if style == "Checkbox" then
            local box = UI.Create("Frame", {
                AnchorPoint = Vector2_new(1, 0.5),
                Position = UDim2_new(1, 0, 0.5, 0),
                Size = UDim2_fromOffset(24, 24),
                ZIndex = 13,
                Parent = card,
            })
            UI.Corner(box, 7)
            local boxStroke = UI.Stroke(box, nil, 1, 0.35)
            local checkIc = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(14, 14),
                BackgroundTransparency = 1,
                ZIndex = 14,
                Parent = box,
            })
            Icons.Apply(checkIc, "check")

            local function sync(val)
                local on = val == true
                local t = self._win.Theme
                local acc, onAcc = getAccentColors(t)
                TweenManager.Play(box, Tweens.Fast, {
                    BackgroundColor3 = on and acc or t.SurfaceContainerHigh,
                }, "chk_bg")
                TweenManager.Play(boxStroke, Tweens.Fast, {
                    Color = on and acc or t.OutlineVariant,
                    Transparency = on and 0 or 0.35,
                }, "chk_stroke")
                checkIc.Visible = on
                checkIc.ImageColor3 = onAcc
            end
            BindMode(self._win, function()
                if box.Parent then sync(handle.Value) end
            end)
            handle._syncUI = sync
        else

            local track = UI.Create("Frame", {
                AnchorPoint = Vector2_new(1, 0.5),
                Position = UDim2_new(1, 0, 0.5, 0),
                Size = UDim2_fromOffset(44, 24),
                ZIndex = 13,
                Parent = card,
            })
            UI.Corner(track, 12)
            local trackStroke = UI.Stroke(track, nil, 1, 0.25)

            local thumb = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_new(0, 12, 0.5, 0),
                Size = UDim2_fromOffset(16, 16),
                ZIndex = 14,
                Parent = track,
            })
            UI.Corner(thumb, 9)

            local function sync(val)
                local on = val == true
                local t = self._win.Theme
                local acc, onAcc = getAccentColors(t)
                TweenManager.Play(track, Tweens.Fast, {
                    BackgroundColor3 = on and acc or t.SurfaceContainerHigh,
                }, "sw_track")
                TweenManager.Play(trackStroke, Tweens.Fast, {
                    Color = on and acc or t.Outline,
                    Transparency = on and 0 or 0.35,
                }, "sw_stroke")
                TweenManager.Play(thumb, Tweens.Expressive, {
                    Position = on and UDim2_new(0, 32, 0.5, 0) or UDim2_new(0, 12, 0.5, 0),
                    Size = on and UDim2_fromOffset(18, 18) or UDim2_fromOffset(15, 15),
                }, "sw_thumb_geom")
                TweenManager.Play(thumb, Tweens.Fast, {
                    BackgroundColor3 = on and onAcc or t.OnSurfaceVariant,
                }, "sw_thumb_col")
            end
            BindMode(self._win, function()
                if track.Parent then sync(handle.Value) end
            end)
            handle._syncUI = sync
        end

        clickArea.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            handle:Set(not handle.Value)
        end)
    end)

    return handle
end

function ContainerMixin:CreateSlider(opts)
    opts = opts or {}
    local range = opts.Range
    local minVal = opts.Min or (range and range[1]) or 0
    local maxVal = opts.Max or (range and range[2]) or 100
    local step = opts.Step or opts.Increment or 1
    local suffix = opts.Suffix or ""
    local defaultVal = opts.Value
    if defaultVal == nil then defaultVal = opts.CurrentValue end
    if defaultVal == nil then defaultVal = minVal end
    defaultVal = math_clamp(defaultVal, minVal, maxVal)

    local handle = RegisterElementHandle(self, opts, "Slider", defaultVal)

    local function snap(v)
        local clamped = math_clamp(v, minVal, maxVal)
        local stepped = minVal + math_round((clamped - minVal) / step) * step
        stepped = math_clamp(stepped, minVal, maxVal)

        local decimals = step < 1 and math_max(1, math_ceil(-math_log10(step))) or 0
        if decimals > 0 then
            local mult = 10 ^ decimals
            stepped = math_round(stepped * mult) / mult
        else
            stepped = math_round(stepped)
        end
        return stepped
    end

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(self._win, card, handle, 230)

        local rightArea = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(220, 32),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = card,
        })

        local trackBg = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 0, 0.5, 0),
            Size = UDim2_new(1, -68, 0, 22),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 14,
            Parent = rightArea,
        })

        local trackBar = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_fromScale(0, 0.5),
            Size = UDim2_new(1, 0, 0, 5),
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = trackBg,
        })
        UI.Corner(trackBar, 3)
        BindTheme(self._win, trackBar, { BackgroundColor3 = "SurfaceContainerHigh" })

        local fillBar = UI.Create("Frame", {
            Size = UDim2_fromScale(0, 1),
            BorderSizePixel = 0,
            ZIndex = 15,
            Parent = trackBar,
        })
        UI.Corner(fillBar, 3)
        BindTheme(self._win, fillBar, { BackgroundColor3 = "Primary" })

        local knob = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0, 0.5),
            Size = UDim2_fromOffset(14, 14),
            ZIndex = 16,
            Parent = trackBar,
        })
        UI.Corner(knob, 9)
        local knobStroke = UI.Stroke(knob, nil, 1.5, 0)
        BindTheme(self._win, knob, { BackgroundColor3 = "OnPrimary" })
        BindTheme(self._win, knobStroke, { Color = "Primary" })

        local valBox = UI.Create("TextBox", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(56, 26),
            Font = self._win.FontSemibold,
            Text = tostring(handle.Value) .. suffix,
            TextSize = 11,
            ClearTextOnFocus = true,
            ZIndex = 14,
            Parent = rightArea,
        })
        UI.Corner(valBox, 7)
        local vbStroke = UI.Stroke(valBox, nil, 1, 0.35)
        BindTheme(self._win, valBox, { BackgroundColor3 = "SurfaceContainerHigh", TextColor3 = "OnSurface" })
        BindTheme(self._win, vbStroke, { Color = "OutlineVariant" })
        valBox.Focused:Connect(function()
            TweenManager.Play(vbStroke, Tweens.Fast, { Color = self._win.Theme.Primary, Transparency = 0 }, "sl_vb")
        end)
        valBox.FocusLost:Connect(function()
            TweenManager.Play(vbStroke, Tweens.Fast, { Color = self._win.Theme.OutlineVariant, Transparency = 0.35 }, "sl_vb")
        end)

        local function sync(val)
            local alpha = (maxVal > minVal) and math_clamp((val - minVal) / (maxVal - minVal), 0, 1) or 0
            TweenManager.Play(fillBar, Tweens.Instant, { Size = UDim2_fromScale(alpha, 1) }, "sl_fill")
            TweenManager.Play(knob, Tweens.Instant, { Position = UDim2_fromScale(alpha, 0.5) }, "sl_knob")
            if not valBox:IsFocused() then
                valBox.Text = tostring(val) .. suffix
            end
        end
        handle._syncUI = sync

        local dragAbsX, dragAbsW = nil, nil
        local function setFromPointer(px, useCached)
            local absX = (useCached and dragAbsX) or trackBar.AbsolutePosition.X
            local absW = (useCached and dragAbsW) or math_max(1, trackBar.AbsoluteSize.X)
            local ratio = math_clamp((px - absX) / absW, 0, 1)
            local newVal = snap(minVal + ratio * (maxVal - minVal))
            if newVal ~= handle.Value then
                handle:Set(newVal)
            end
        end

        local dragging = false
        local moveConn, endConn
        trackBg.InputBegan:Connect(function(inp)
            if handle.Locked then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragAbsX = trackBar.AbsolutePosition.X
                dragAbsW = math_max(1, trackBar.AbsoluteSize.X)
                TweenManager.Play(knob, Tweens.Instant, { Size = UDim2_fromOffset(18, 18) }, "sl_knob_sz")
                local mx = UI.GetPointerPos(inp)
                setFromPointer(mx, true)
                if moveConn then moveConn:Disconnect() end
                if endConn then endConn:Disconnect() end
                moveConn = UserInputService.InputChanged:Connect(function(ch)
                    if not dragging then return end
                    if ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch then
                        local cx = UI.GetPointerPos(ch)
                        setFromPointer(cx, true)
                    end
                end)
                endConn = UserInputService.InputEnded:Connect(function(en)
                    if en.UserInputType == Enum.UserInputType.MouseButton1 or en.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                        dragAbsX, dragAbsW = nil, nil
                        TweenManager.Play(knob, Tweens.Instant, { Size = UDim2_fromOffset(14, 14) }, "sl_knob_sz")
                        if moveConn then moveConn:Disconnect() moveConn = nil end
                        if endConn then endConn:Disconnect() endConn = nil end
                    end
                end)
            end
        end)

        valBox.FocusLost:Connect(function()
            local num = tonumber(string_match(valBox.Text or "", "%-?%d+%.?%d*"))
            if num then
                handle:Set(snap(num))
            else
                valBox.Text = tostring(handle.Value) .. suffix
            end
        end)
    end)

    return handle
end

function ContainerMixin:CreateDropdown(opts)
    opts = opts or {}
    local optionsList = opts.Options or opts.Values or {}
    local multi = opts.Multi == true or opts.MultipleOptions == true
    local allowNone = opts.AllowNone == true
    local searchable = opts.Searchable ~= false

    local defVal = opts.Value
    if defVal == nil then defVal = opts.CurrentOption end
    if multi then
        if type(defVal) ~= "table" then
            defVal = defVal ~= nil and { defVal } or {}
        end
    else
        if type(defVal) == "table" then
            defVal = defVal[1]
        end
        if defVal == nil and not allowNone then
            defVal = optionsList[1]
        end
    end

    local handle = RegisterElementHandle(self, opts, "Dropdown", defVal)

    local function formatDisplay(val)
        if multi then
            if type(val) ~= "table" or #val == 0 then
                return T("None")
            elseif #val <= 2 then
                return table_concat(val, ", ")
            else
                return tostring(#val) .. " " .. T("Selected")
            end
        else
            return val ~= nil and tostring(val) or T("None")
        end
    end

    local function isSelected(optStr)
        if multi then
            if type(handle.Value) ~= "table" then return false end
            for _, v in ipairs(handle.Value) do
                if v == optStr then return true end
            end
            return false
        else
            return handle.Value == optStr
        end
    end

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(self._win, card, handle, 185)

        local dropBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(175, 32),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(dropBtn, 8)
        local dStroke = UI.Stroke(dropBtn, nil, 1, 0.45)
        BindTheme(self._win, dropBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(self._win, dStroke, { Color = "OutlineVariant" })
        dropBtn.MouseEnter:Connect(function()
            TweenManager.Play(dStroke, Tweens.Instant, { Color = self._win.Theme.Primary, Transparency = 0.2 }, "drop_hover")
        end)
        dropBtn.MouseLeave:Connect(function()
            TweenManager.Play(dStroke, Tweens.Instant, { Color = self._win.Theme.OutlineVariant, Transparency = 0.45 }, "drop_hover")
        end)

        local selLbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(12, 0),
            Size = UDim2_new(1, -34, 1, 0),
            BackgroundTransparency = 1,
            Font = self._win.FontMedium or Enum.Font.GothamMedium,
            Text = formatDisplay(handle.Value),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 14,
            Parent = dropBtn,
        })
        BindTheme(self._win, selLbl, { TextColor3 = "OnSurface" })

        local chev = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, -10, 0.5, 0),
            Size = UDim2_fromOffset(14, 14),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = dropBtn,
        })
        BindTheme(self._win, chev, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(chev, "chevron-down")

        handle._syncUI = function(val)
            selLbl.Text = formatDisplay(val)
        end

        local win = self._win
        local function openMenu()
            if handle.Locked then return end
            if win._activeDropdownClose then
                win._activeDropdownClose()
            end
            local portal = win._dropdownPortal
            portal.Visible = true

            local menuW = math_max(210, dropBtn.AbsoluteSize.X)
            local absPos = dropBtn.AbsolutePosition
            local absSize = dropBtn.AbsoluteSize
            local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2_new(1280, 720)
            local estH = math_max(86, math_min(260, (#optionsList * 34) + (searchable and 52 or 16)))
            local px = math_clamp(absPos.X + absSize.X - menuW, 8, vp.X - menuW - 8)
            local py = absPos.Y + absSize.Y + 6
            if py + estH > vp.Y - 12 then
                py = math_max(12, absPos.Y - estH - 6)
            end

            local menu = UI.Create("Frame", {
                Position = UDim2_fromOffset(px, py),
                Size = UDim2_fromOffset(menuW, 20),
                ClipsDescendants = true,
                ZIndex = 112,
                Parent = portal,
            })
            UI.Corner(menu, 14)
            local mStroke = UI.Stroke(menu, nil, 1, 0.22)
            AttachSurfaceStyle(win, menu, mStroke, "SurfaceContainerHigh", 0)
            UI.Padding(menu, 8, 8, 8, 8)
            TweenManager.Play(menu, Tweens.Fast, { Size = UDim2_fromOffset(menuW, estH) }, "dd_open")

            local scrollTop = 0
            local searchBox = nil
            if searchable then
                local sbWrap = UI.Create("Frame", {
                    Size = UDim2_new(1, 0, 0, 32),
                    ZIndex = 113,
                    Parent = menu,
                })
                UI.Corner(sbWrap, 9)
                local sbStroke = UI.Stroke(sbWrap, nil, 1, 0.4)
                BindTheme(win, sbWrap, { BackgroundColor3 = "SurfaceContainer" })
                BindTheme(win, sbStroke, { Color = "OutlineVariant" })
                local sbIc = UI.Create("ImageLabel", {
                    AnchorPoint = Vector2_new(0, 0.5),
                    Position = UDim2_new(0, 9, 0.5, 0),
                    Size = UDim2_fromOffset(13, 13),
                    BackgroundTransparency = 1,
                    ZIndex = 114,
                    Parent = sbWrap,
                })
                BindTheme(win, sbIc, { ImageColor3 = "OnSurfaceVariant" })
                Icons.Apply(sbIc, "search")
                searchBox = UI.Create("TextBox", {
                    Position = UDim2_fromOffset(28, 0),
                    Size = UDim2_new(1, -36, 1, 0),
                    BackgroundTransparency = 1,
                    Font = win.FontRegular,
                    PlaceholderText = T("SearchOptions"),
                    Text = "",
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                    ZIndex = 114,
                    Parent = sbWrap,
                })
                BindTheme(win, searchBox, { TextColor3 = "OnSurface", PlaceholderColor3 = "OnSurfaceVariant" })
                scrollTop = 38
            end

            local listScroll = UI.Create("ScrollingFrame", {
                Position = UDim2_fromOffset(0, scrollTop),
                Size = UDim2_new(1, 0, 1, -scrollTop),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                CanvasSize = UDim2_fromOffset(0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ZIndex = 113,
                Parent = menu,
            })
            BindTheme(win, listScroll, { ScrollBarImageColor3 = "Primary" })
            UI.List(listScroll, Enum.FillDirection.Vertical, 3)

            local function closeMenu()
                win._activeDropdownClose = nil
                portal.Visible = false
                if menu and menu.Parent then
                    menu:Destroy()
                end
                TweenManager.Play(chev, Tweens.Fast, { Rotation = 0 }, "chev")
            end
            win._activeDropdownClose = closeMenu
            TweenManager.Play(chev, Tweens.Fast, { Rotation = 180 }, "chev")

            local function populate(filter)
                for _, c in ipairs(listScroll:GetChildren()) do
                    if c:IsA("TextButton") then c:Destroy() end
                end
                local q = string_lower(filter or "")
                for idx, optItem in ipairs(optionsList) do
                    local optText = type(optItem) == "table" and (optItem.Title or optItem.Text or tostring(optItem[1])) or tostring(optItem)
                    local optIcon = type(optItem) == "table" and optItem.Icon or nil
                    if q == "" or string_find(string_lower(optText), q, 1, true) then
                        local sel = isSelected(optText)
                        local row = UI.Create("TextButton", {
                            Size = UDim2_new(1, 0, 0, 30),
                            AutoButtonColor = false,
                            Text = "",
                            LayoutOrder = idx,
                            ZIndex = 114,
                            Parent = listScroll,
                        })
                        UI.Corner(row, 8)
                        BindTheme(win, row, {
                            BackgroundColor3 = sel and "PrimaryContainer" or "SurfaceContainer",
                        })
                        row.BackgroundTransparency = sel and 0.15 or 0.55

                        local xOff = 10
                        if optIcon then
                            local ic = UI.Create("ImageLabel", {
                                AnchorPoint = Vector2_new(0, 0.5),
                                Position = UDim2_new(0, 10, 0.5, 0),
                                Size = UDim2_fromOffset(14, 14),
                                BackgroundTransparency = 1,
                                ZIndex = 115,
                                Parent = row,
                            })
                            BindTheme(win, ic, { ImageColor3 = sel and "Primary" or "OnSurfaceVariant" })
                            Icons.Apply(ic, optIcon)
                            xOff = 30
                        end

                        local lbl = UI.Create("TextLabel", {
                            Position = UDim2_fromOffset(xOff, 0),
                            Size = UDim2_new(1, -(xOff + 26), 1, 0),
                            BackgroundTransparency = 1,
                            Font = win.FontMedium or Enum.Font.GothamMedium,
                            Text = optText,
                            TextSize = 12,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            TextTruncate = Enum.TextTruncate.AtEnd,
                            ZIndex = 115,
                            Parent = row,
                        })
                        BindTheme(win, lbl, { TextColor3 = sel and "OnPrimaryContainer" or "OnSurface" })

                        if sel then
                            local ck = UI.Create("ImageLabel", {
                                AnchorPoint = Vector2_new(1, 0.5),
                                Position = UDim2_new(1, -8, 0.5, 0),
                                Size = UDim2_fromOffset(14, 14),
                                BackgroundTransparency = 1,
                                ZIndex = 115,
                                Parent = row,
                            })
                            BindTheme(win, ck, { ImageColor3 = "Primary" })
                            Icons.Apply(ck, "check")
                        end

                        row.MouseButton1Click:Connect(function()
                            if multi then
                                local list = type(handle.Value) == "table" and { unpack(handle.Value) } or {}
                                local foundIdx = nil
                                for i, v in ipairs(list) do
                                    if v == optText then foundIdx = i break end
                                end
                                if foundIdx then
                                    if allowNone or #list > 1 then
                                        table_remove(list, foundIdx)
                                    end
                                else
                                    table_insert(list, optText)
                                end
                                handle:Set(list)
                                populate(searchBox and searchBox.Text or "")
                            else
                                if handle.Value == optText and allowNone then
                                    handle:Set(nil)
                                else
                                    handle:Set(optText)
                                end
                                closeMenu()
                            end
                        end)
                    end
                end
            end

            populate("")
            if searchBox then
                searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    populate(searchBox.Text)
                end)
            end
        end

        dropBtn.MouseButton1Click:Connect(openMenu)
    end)

    function handle:Refresh(newList, keepSelection)
        optionsList = newList or {}
        if not keepSelection then
            if multi then
                self:Set({}, true)
            else
                self:Set(allowNone and nil or optionsList[1], true)
            end
        end
        return self
    end

    return handle
end

function ContainerMixin:CreateInput(opts)
    opts = opts or {}
    local defaultVal = opts.Value or opts.Default or ""
    local multiLine = opts.MultiLine == true or opts.Textarea == true
    local numeric = opts.Numeric == true or opts.Filter == "Numeric"
    local filterFn = type(opts.Filter) == "function" and opts.Filter or nil
    local placeholder = opts.Placeholder or opts.PlaceholderText or "Enter text..."
    local handle = RegisterElementHandle(self, opts, "Input", tostring(defaultVal))

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)
        CreateTitleDescBlock(self._win, stack, handle, 0)

        local boxWrap = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, multiLine and 84 or 34),
            ZIndex = 12,
            Parent = stack,
        })
        UI.Corner(boxWrap, 8)
        local bStroke = UI.Stroke(boxWrap, nil, 1, 0.42)
        BindTheme(self._win, boxWrap, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(self._win, bStroke, { Color = "OutlineVariant" })

        local leftPad = 10
        if opts.InputIcon then
            local iIc = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0, 0.5),
                Position = UDim2_new(0, 10, 0, 18),
                Size = UDim2_fromOffset(15, 15),
                BackgroundTransparency = 1,
                ZIndex = 13,
                Parent = boxWrap,
            })
            BindTheme(self._win, iIc, { ImageColor3 = "OnSurfaceVariant" })
            Icons.Apply(iIc, opts.InputIcon)
            leftPad = 32
        end

        local tb = UI.Create("TextBox", {
            Position = UDim2_new(0, leftPad, 0, multiLine and 8 or 0),
            Size = UDim2_new(1, -(leftPad + 30), 1, multiLine and -16 or 0),
            BackgroundTransparency = 1,
            Font = self._win.FontRegular,
            PlaceholderText = placeholder,
            Text = tostring(handle.Value or ""),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = multiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
            MultiLine = multiLine,
            TextWrapped = multiLine,
            ClearTextOnFocus = opts.ClearOnFocus == true,
            ZIndex = 13,
            Parent = boxWrap,
        })
        BindTheme(self._win, tb, { TextColor3 = "OnSurface", PlaceholderColor3 = "OnSurfaceVariant" })

        local clearBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_new(1, -5, 0, 5),
            Size = UDim2_fromOffset(24, 24),
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Text = "",
            Visible = #(tb.Text or "") > 0,
            ZIndex = 14,
            Parent = boxWrap,
        })
        UI.Corner(clearBtn, 6)
        local clrIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(12, 12),
            BackgroundTransparency = 1,
            ZIndex = 15,
            Parent = clearBtn,
        })
        BindTheme(self._win, clrIc, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(clrIc, "x")
        clearBtn.MouseEnter:Connect(function()
            TweenManager.Play(clrIc, Tweens.Instant, { ImageColor3 = self._win.Theme.Error }, "in_clr")
        end)
        clearBtn.MouseLeave:Connect(function()
            TweenManager.Play(clrIc, Tweens.Instant, { ImageColor3 = self._win.Theme.OnSurfaceVariant }, "in_clr")
        end)

        handle._syncUI = function(val)
            local s = tostring(val or "")
            if tb.Text ~= s then tb.Text = s end
            clearBtn.Visible = #s > 0
        end

        tb:GetPropertyChangedSignal("Text"):Connect(function()
            local txt = tb.Text or ""
            if numeric then
                local clean = string_gsub(txt, "[^%d%.%-]", "")
                if clean ~= txt then
                    tb.Text = clean
                    return
                end
            elseif filterFn then
                local clean = filterFn(txt)
                if type(clean) == "string" and clean ~= txt then
                    tb.Text = clean
                    return
                end
            end
            clearBtn.Visible = #txt > 0
            if opts.LiveUpdate then
                handle:Set(txt)
            end
        end)

        tb.Focused:Connect(function()
            bStroke.Color = self._win.Theme.Primary
            bStroke.Thickness = 1.5
        end)
        tb.FocusLost:Connect(function(enterPressed)
            bStroke.Color = self._win.Theme.OutlineVariant
            bStroke.Thickness = 1
            handle:Set(tb.Text or "")
            if enterPressed and type(opts.OnSubmit) == "function" then
                task_spawn(opts.OnSubmit, handle.Value)
            end
        end)
        clearBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            tb.Text = ""
            handle:Set("")
        end)
    end)

    return handle
end

function ContainerMixin:CreateKeybind(opts)
    opts = opts or {}
    local rawKey = ResolveKeyCode(opts.Value or opts.CurrentKeybind or opts.Key, Enum.KeyCode.F)
    local keyMode = opts.Mode or "Toggle"
    local handle = RegisterElementHandle(self, opts, "Keybind", rawKey)
    local baseSet = handle.Set
    function handle:Set(val, silent)
        local resolved = ResolveKeyCode(val, self.Value)
        return baseSet(self, resolved, silent)
    end
    handle.Mode = keyMode
    handle.Active = (keyMode == "Always")
    local win = self._win
    win._registeredKeybinds = win._registeredKeybinds or {}

    local SHORT_KEY_NAMES = {
        LeftControl = "LCtrl", RightControl = "RCtrl",
        LeftShift = "LShift", RightShift = "RShift",
        LeftAlt = "LAlt", RightAlt = "RAlt",
        Backspace = "Back", Escape = "Esc", Return = "Enter",
    }
    local function keyName(kc)
        if typeof(kc) == "EnumItem" then
            return SHORT_KEY_NAMES[kc.Name] or kc.Name
        end
        if type(kc) == "string" then
            return SHORT_KEY_NAMES[kc] or kc
        end
        return "None"
    end

    local function hasConflict(kc)
        if opts.AllowDuplicate or not kc then return false end
        for _, kb in ipairs(win._registeredKeybinds) do
            if kb ~= handle and kb.Value == kc then
                return kb.Title
            end
        end
        return false
    end

    table_insert(win._registeredKeybinds, handle)

    win._janitor:Connect(UserInputService.InputBegan, function(inp, gp)
        if gp or handle.Locked or handle._listening then return end
        if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == handle.Value then
            if handle.Mode == "Toggle" then
                handle.Active = not handle.Active
                handle:_fire(handle.Value, false)
                if type(opts.OnToggle) == "function" then task_spawn(opts.OnToggle, handle.Active) end
            elseif handle.Mode == "Hold" then
                handle.Active = true
                handle:_fire(handle.Value, false)
                if type(opts.OnToggle) == "function" then task_spawn(opts.OnToggle, true) end
            end
        end
    end)

    win._janitor:Connect(UserInputService.InputEnded, function(inp)
        if handle.Locked or handle._listening then return end
        if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == handle.Value then
            if handle.Mode == "Hold" and handle.Active then
                handle.Active = false
                if type(opts.OnToggle) == "function" then task_spawn(opts.OnToggle, false) end
            end
        end
    end)

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(win, card, handle, 205)

        local rightBox = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(196, 30),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = card,
        })
        UI.List(rightBox, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

        local modeColors = {
            Toggle = "Primary",
            Hold = "Warning",
            Always = "Success",
        }

        local modeBtn = UI.Create("TextButton", {
            Size = UDim2_fromOffset(0, 26),
            AutomaticSize = Enum.AutomaticSize.X,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = rightBox,
        })
        UI.Corner(modeBtn, 7)
        UI.Padding(modeBtn, 0, 8, 0, 8)
        local modeStroke = UI.Stroke(modeBtn, nil, 1, 0.45)
        BindTheme(win, modeBtn, { BackgroundColor3 = "SurfaceContainerLow" })
        BindTheme(win, modeStroke, { Color = "OutlineVariant" })

        local modeInner = UI.Create("Frame", {
            Size = UDim2_fromOffset(0, 26),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = modeBtn,
        })
        UI.List(modeInner, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

        local modeDot = UI.Create("Frame", {
            Size = UDim2_fromOffset(6, 6),
            ZIndex = 14,
            Parent = modeInner,
        })
        UI.Corner(modeDot, 3)
        BindTheme(win, modeDot, { BackgroundColor3 = function(t) return t[modeColors[handle.Mode] or "Primary"] end })

        local modeLbl = UI.Create("TextLabel", {
            Size = UDim2_fromOffset(0, 26),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = win.FontSemibold,
            Text = handle.Mode,
            TextSize = 11,
            ZIndex = 14,
            Parent = modeInner,
        })
        BindTheme(win, modeLbl, { TextColor3 = "OnSurfaceVariant" })

        local keyBtn = UI.Create("TextButton", {
            Size = UDim2_fromOffset(0, 26),
            AutomaticSize = Enum.AutomaticSize.X,
            AutoButtonColor = false,
            Font = win.FontBold,
            Text = keyName(handle.Value),
            TextSize = 11,
            ZIndex = 13,
            Parent = rightBox,
        })
        UI.Corner(keyBtn, 7)
        UI.Padding(keyBtn, 0, 10, 0, 10)
        local keyStroke = UI.Stroke(keyBtn, nil, 1, 0.25)
        BindTheme(win, keyBtn, { BackgroundColor3 = "SurfaceContainerHigh", TextColor3 = "OnSurface" })
        BindTheme(win, keyStroke, { Color = "Outline" })

        local clearKeyBtn = UI.Create("TextButton", {
            Size = UDim2_fromOffset(24, 26),
            AutoButtonColor = false,
            Text = "",
            Visible = (opts.AllowNone ~= false) and (handle.Value ~= nil),
            ZIndex = 13,
            Parent = rightBox,
        })
        UI.Corner(clearKeyBtn, 7)
        local ckStroke = UI.Stroke(clearKeyBtn, nil, 1, 0.45)
        BindTheme(win, clearKeyBtn, { BackgroundColor3 = "SurfaceContainerLow" })
        BindTheme(win, ckStroke, { Color = "OutlineVariant" })
        local ckIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(12, 12),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = clearKeyBtn,
        })
        BindTheme(win, ckIc, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(ckIc, "x")
        clearKeyBtn.MouseEnter:Connect(function()
            TweenManager.Play(ckIc, Tweens.Instant, { ImageColor3 = win.Theme.Error }, "kb_clr")
        end)
        clearKeyBtn.MouseLeave:Connect(function()
            TweenManager.Play(ckIc, Tweens.Instant, { ImageColor3 = win.Theme.OnSurfaceVariant }, "kb_clr")
        end)

        handle._syncUI = function(val)
            keyBtn.Text = keyName(val)
            clearKeyBtn.Visible = (opts.AllowNone ~= false) and (val ~= nil)
        end

        modeBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            local nextMode = (handle.Mode == "Toggle" and "Hold") or (handle.Mode == "Hold" and "Always") or "Toggle"
            handle.Mode = nextMode
            handle.Active = (nextMode == "Always")
            modeLbl.Text = nextMode
            local tok = modeColors[nextMode] or "Primary"
            TweenManager.Play(modeDot, Tweens.Fast, { BackgroundColor3 = win.Theme[tok] }, "kb_mode")
        end)

        clearKeyBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            handle:Clear()
        end)

        keyBtn.MouseButton1Click:Connect(function()
            if handle.Locked or handle._listening then return end
            handle._listening = true
            keyBtn.Text = "..."
            TweenManager.Play(keyBtn, Tweens.Fast, { BackgroundColor3 = win.Theme.Primary, TextColor3 = win.Theme.OnPrimary }, "kb_listen")
            TweenManager.Play(keyStroke, Tweens.Fast, { Color = win.Theme.Primary }, "kb_listen_st")
            local conn
            conn = UserInputService.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Keyboard then
                    conn:Disconnect()
                    handle._listening = false
                    TweenManager.Play(keyBtn, Tweens.Fast, { BackgroundColor3 = win.Theme.SurfaceContainerHigh, TextColor3 = win.Theme.OnSurface }, "kb_listen")
                    TweenManager.Play(keyStroke, Tweens.Fast, { Color = win.Theme.Outline }, "kb_listen_st")
                    if inp.KeyCode == Enum.KeyCode.Escape then
                        keyBtn.Text = keyName(handle.Value)
                        return
                    end
                    if inp.KeyCode == Enum.KeyCode.Backspace or inp.KeyCode == Enum.KeyCode.Delete then
                        if opts.AllowNone ~= false then
                            handle:Clear()
                        else
                            keyBtn.Text = keyName(handle.Value)
                        end
                        return
                    end
                    local conflictTitle = hasConflict(inp.KeyCode)
                    if conflictTitle then
                        win:Notify({
                            Title = "Keybind Conflict",
                            Content = inp.KeyCode.Name .. " is already bound to " .. conflictTitle,
                            Type = "Warning",
                            Duration = 3,
                        })
                        keyBtn.Text = keyName(handle.Value)
                        return
                    end
                    handle:Set(inp.KeyCode)
                end
            end)
        end)
    end)

    function handle:Clear()
        self.Active = false
        return baseSet(self, nil, false)
    end

    function handle:GetState()
        return self.Mode == "Always" or self.Active
    end

    return handle
end

function ContainerMixin:CreateColorpicker(opts)
    opts = opts or {}
    local defaultColor = opts.Value or opts.Color or Color3_fromRGB(255, 123, 84)
    local handle = RegisterElementHandle(self, opts, "Colorpicker", defaultColor)
    handle.Alpha = opts.Alpha or 1

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(self._win, card, handle, 132)

        local rightPill = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(122, 28),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(rightPill, 8)
        local rpStroke = UI.Stroke(rightPill, nil, 1, 0.45)
        BindTheme(self._win, rightPill, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(self._win, rpStroke, { Color = "OutlineVariant" })

        local hexPreviewLbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(9, 0),
            Size = UDim2_new(1, -50, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = Color3ToHex(handle.Value),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 14,
            Parent = rightPill,
        })
        BindTheme(self._win, hexPreviewLbl, { TextColor3 = "OnSurface" })

        local swatch = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, -5, 0.5, 0),
            Size = UDim2_fromOffset(36, 18),
            BackgroundColor3 = handle.Value,
            ZIndex = 14,
            Parent = rightPill,
        })
        UI.Corner(swatch, 5)
        local swStroke = UI.Stroke(swatch, nil, 1, 0.25)
        BindTheme(self._win, swStroke, { Color = "Outline" })

        handle._syncUI = function(col)
            if typeof(col) == "Color3" then
                swatch.BackgroundColor3 = col
                hexPreviewLbl.Text = Color3ToHex(col)
            end
        end

        local win = self._win
        rightPill.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            if win._activeColorClose then
                win._activeColorClose()
            end
            local portal = win._colorPortal
            portal.Visible = true

            local absPos = rightPill.AbsolutePosition
            local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2_new(1280, 720)
            local popW, popH = 264, 304
            local px = math_clamp(absPos.X - popW + 136, 10, vp.X - popW - 10)
            local py = absPos.Y + 36
            if py + popH > vp.Y - 12 then
                py = math_max(12, absPos.Y - popH - 8)
            end

            local pop = UI.Create("Frame", {
                Position = UDim2_fromOffset(px, py + 8),
                Size = UDim2_fromOffset(popW, popH),
                ZIndex = 116,
                Parent = portal,
            })
            UI.Corner(pop, 16)
            local pStroke = UI.Stroke(pop, nil, 1, 0.2)
            AttachSurfaceStyle(win, pop, pStroke, "SurfaceContainerHigh", 0)
            UI.Padding(pop, 12, 12, 12, 12)
            TweenManager.Play(pop, Tweens.Fast, { Position = UDim2_fromOffset(px, py) }, "cp_pop")

            local h, s, v = handle.Value:ToHSV()

            local svBox = UI.Create("TextButton", {
                Size = UDim2_new(1, -28, 0, 145),
                BackgroundColor3 = Color3_fromHSV(h, 1, 1),
                AutoButtonColor = false,
                Text = "",
                ZIndex = 117,
                Parent = pop,
            })
            UI.Corner(svBox, 8)
            local satGrad = UI.Create("Frame", {
                Size = UDim2_fromScale(1, 1),
                BackgroundColor3 = Color3_fromRGB(255, 255, 255),
                ZIndex = 118,
                Parent = svBox,
            })
            UI.Corner(satGrad, 8)
            UI.Create("UIGradient", {
                Transparency = NumberSequence_new({
                    NumberSequenceKeypoint_new(0, 0),
                    NumberSequenceKeypoint_new(1, 1),
                }),
                Parent = satGrad,
            })
            local valGrad = UI.Create("Frame", {
                Size = UDim2_fromScale(1, 1),
                BackgroundColor3 = Color3_fromRGB(0, 0, 0),
                ZIndex = 119,
                Parent = svBox,
            })
            UI.Corner(valGrad, 8)
            UI.Create("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence_new({
                    NumberSequenceKeypoint_new(0, 1),
                    NumberSequenceKeypoint_new(1, 0),
                }),
                Parent = valGrad,
            })

            local svKnob = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(s, 1 - v),
                Size = UDim2_fromOffset(12, 12),
                BackgroundTransparency = 1,
                ZIndex = 120,
                Parent = svBox,
            })
            UI.Corner(svKnob, 6)
            UI.Stroke(svKnob, Color3_fromRGB(255, 255, 255), 2, 0)

            local hueBar = UI.Create("TextButton", {
                AnchorPoint = Vector2_new(1, 0),
                Position = UDim2_fromScale(1, 0),
                Size = UDim2_fromOffset(18, 145),
                BackgroundColor3 = Color3_fromRGB(255, 255, 255),
                AutoButtonColor = false,
                Text = "",
                ZIndex = 117,
                Parent = pop,
            })
            UI.Corner(hueBar, 6)
            UI.Create("UIGradient", {
                Rotation = 90,
                Color = ColorSequence_new({
                    ColorSequenceKeypoint_new(0.00, Color3_fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint_new(0.17, Color3_fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint_new(0.33, Color3_fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint_new(0.50, Color3_fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint_new(0.67, Color3_fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint_new(0.83, Color3_fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint_new(1.00, Color3_fromRGB(255, 0, 0)),
                }),
                Parent = hueBar,
            })
            local hueKnob = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, h),
                Size = UDim2_new(1, 4, 0, 4),
                BackgroundColor3 = Color3_fromRGB(255, 255, 255),
                ZIndex = 118,
                Parent = hueBar,
            })
            UI.Corner(hueKnob, 2)

            local alphaBar = UI.Create("TextButton", {
                Position = UDim2_fromOffset(0, 155),
                Size = UDim2_new(1, 0, 0, 14),
                BackgroundColor3 = Color3_fromRGB(255, 255, 255),
                AutoButtonColor = false,
                Text = "",
                ZIndex = 117,
                Parent = pop,
            })
            UI.Corner(alphaBar, 7)
            local alphaGrad = UI.Create("UIGradient", {
                Color = ColorSequence_new(Color3_fromRGB(30, 30, 30), handle.Value),
                Parent = alphaBar,
            })
            local alphaKnob = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(handle.Alpha or 1, 0.5),
                Size = UDim2_fromOffset(14, 14),
                BackgroundColor3 = Color3_fromRGB(255, 255, 255),
                ZIndex = 118,
                Parent = alphaBar,
            })
            UI.Corner(alphaKnob, 7)

            local hexBox = UI.Create("TextBox", {
                Position = UDim2_fromOffset(0, 180),
                Size = UDim2_new(0.48, -4, 0, 28),
                Font = win.FontSemibold,
                Text = Color3ToHex(handle.Value),
                TextSize = 11,
                ClearTextOnFocus = false,
                ZIndex = 117,
                Parent = pop,
            })
            UI.Corner(hexBox, 8)
            BindTheme(win, hexBox, { BackgroundColor3 = "SurfaceContainer", TextColor3 = "OnSurface" })

            local rgbBox = UI.Create("TextBox", {
                Position = UDim2_new(0.52, 0, 0, 180),
                Size = UDim2_new(0.48, 0, 0, 28),
                Font = win.FontSemibold,
                Text = string_format("%d,%d,%d", math_round(handle.Value.R * 255), math_round(handle.Value.G * 255), math_round(handle.Value.B * 255)),
                TextSize = 11,
                ClearTextOnFocus = false,
                ZIndex = 117,
                Parent = pop,
            })
            UI.Corner(rgbBox, 8)
            BindTheme(win, rgbBox, { BackgroundColor3 = "SurfaceContainer", TextColor3 = "OnSurface" })

            local previewBar = UI.Create("Frame", {
                Position = UDim2_fromOffset(0, 216),
                Size = UDim2_new(1, -64, 0, 24),
                BackgroundColor3 = handle.Value,
                BackgroundTransparency = 1 - (handle.Alpha or 1),
                ZIndex = 117,
                Parent = pop,
            })
            UI.Corner(previewBar, 8)

            local copyHexBtn = UI.Create("TextButton", {
                AnchorPoint = Vector2_new(1, 0),
                Position = UDim2_new(1, 0, 0, 216),
                Size = UDim2_fromOffset(58, 24),
                AutoButtonColor = false,
                Font = win.FontSemibold,
                Text = "Copy",
                TextSize = 11,
                ZIndex = 117,
                Parent = pop,
            })
            UI.Corner(copyHexBtn, 8)
            BindTheme(win, copyHexBtn, { BackgroundColor3 = "PrimaryContainer", TextColor3 = "OnPrimaryContainer" })
            copyHexBtn.MouseButton1Click:Connect(function()
                Env.SetClipboard(Color3ToHex(handle.Value))
                copyHexBtn.Text = "OK!"
                task_delay(1.0, function()
                    if copyHexBtn and copyHexBtn.Parent then copyHexBtn.Text = "Copy" end
                end)
            end)

            local presetRow = UI.Create("Frame", {
                Position = UDim2_fromOffset(0, 248),
                Size = UDim2_new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                ZIndex = 117,
                Parent = pop,
            })
            UI.List(presetRow, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
            local presets = {
                Color3_fromRGB(255, 123, 84),
                Color3_fromRGB(76, 141, 246),
                Color3_fromRGB(61, 214, 140),
                Color3_fromRGB(182, 157, 248),
                Color3_fromRGB(242, 107, 107),
                Color3_fromRGB(251, 191, 36),
                Color3_fromRGB(255, 255, 255),
            }

            local function applyHSV()
                local col = Color3_fromHSV(h, s, v)
                svBox.BackgroundColor3 = Color3_fromHSV(h, 1, 1)
                svKnob.Position = UDim2_fromScale(s, 1 - v)
                hueKnob.Position = UDim2_fromScale(0.5, h)
                alphaKnob.Position = UDim2_fromScale(handle.Alpha, 0.5)
                alphaGrad.Color = ColorSequence_new(Color3_fromRGB(30, 30, 30), col)
                previewBar.BackgroundColor3 = col
                previewBar.BackgroundTransparency = 1 - handle.Alpha
                if not hexBox:IsFocused() then hexBox.Text = Color3ToHex(col) end
                if not rgbBox:IsFocused() then
                    rgbBox.Text = string_format("%d,%d,%d", math_round(col.R * 255), math_round(col.G * 255), math_round(col.B * 255))
                end
                handle:Set(col)
            end

            for _, pCol in ipairs(presets) do
                local pb = UI.Create("TextButton", {
                    Size = UDim2_fromOffset(22, 22),
                    BackgroundColor3 = pCol,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 118,
                    Parent = presetRow,
                })
                UI.Corner(pb, 11)
                local ps = UI.Stroke(pb, nil, 1, 0.3)
                BindTheme(win, ps, { Color = "Outline" })
                pb.MouseButton1Click:Connect(function()
                    h, s, v = pCol:ToHSV()
                    applyHSV()
                end)
            end

            local function bindDrag(targetBtn, onMove)
                local dragging = false
                local mc, ec
                targetBtn.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        onMove(UI.GetPointerPos(inp))
                        if mc then mc:Disconnect() end
                        if ec then ec:Disconnect() end
                        mc = UserInputService.InputChanged:Connect(function(ch)
                            if dragging and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
                                onMove(UI.GetPointerPos(ch))
                            end
                        end)
                        ec = UserInputService.InputEnded:Connect(function(en)
                            if en.UserInputType == Enum.UserInputType.MouseButton1 or en.UserInputType == Enum.UserInputType.Touch then
                                dragging = false
                                if mc then mc:Disconnect() mc = nil end
                                if ec then ec:Disconnect() ec = nil end
                            end
                        end)
                    end
                end)
            end

            bindDrag(svBox, function(mx, my)
                s = math_clamp((mx - svBox.AbsolutePosition.X) / math_max(1, svBox.AbsoluteSize.X), 0, 1)
                v = 1 - math_clamp((my - svBox.AbsolutePosition.Y) / math_max(1, svBox.AbsoluteSize.Y), 0, 1)
                applyHSV()
            end)
            bindDrag(hueBar, function(_, my)
                h = math_clamp((my - hueBar.AbsolutePosition.Y) / math_max(1, hueBar.AbsoluteSize.Y), 0, 1)
                applyHSV()
            end)
            bindDrag(alphaBar, function(mx)
                handle.Alpha = math_clamp((mx - alphaBar.AbsolutePosition.X) / math_max(1, alphaBar.AbsoluteSize.X), 0, 1)
                applyHSV()
            end)

            hexBox.FocusLost:Connect(function()
                local c = HexToColor3(hexBox.Text)
                h, s, v = c:ToHSV()
                applyHSV()
            end)

            rgbBox.FocusLost:Connect(function()
                local r, g, b = string_match(rgbBox.Text or "", "(%d+)%s*,%s*(%d+)%s*,%s*(%d+)")
                if r and g and b then
                    local c = Color3_fromRGB(math_clamp(tonumber(r), 0, 255), math_clamp(tonumber(g), 0, 255), math_clamp(tonumber(b), 0, 255))
                    h, s, v = c:ToHSV()
                    applyHSV()
                end
            end)

            win._activeColorClose = function()
                win._activeColorClose = nil
                portal.Visible = false
                if pop and pop.Parent then pop:Destroy() end
            end
        end)
    end)

    return handle
end

function ContainerMixin:CreateParagraph(opts)
    opts = opts or {}
    local handle = RegisterElementHandle(self, opts, "Paragraph", nil)
    handle.Desc = opts.Content or opts.Desc or ""

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)
        CreateTitleDescBlock(self._win, stack, handle, 0)

        if opts.Image then
            local imgSize = opts.ImageSize or UDim2_new(opts.ImageWidth and 0 or 1, opts.ImageWidth or 0, 0, opts.ImageHeight or 120)
            local img = UI.Create("ImageLabel", {
                Size = imgSize,
                BackgroundTransparency = 1,
                ScaleType = (opts.ImageScaleType == "Crop") and Enum.ScaleType.Crop or Enum.ScaleType.Fit,
                ZIndex = 12,
                Parent = stack,
            })
            UI.Corner(img, 10)
            Icons.Apply(img, opts.Image)
        end

        if type(opts.Buttons) == "table" and #opts.Buttons > 0 then
            local bRow = UI.Create("Frame", {
                Size = UDim2_new(1, 0, 0, 32),
                BackgroundTransparency = 1,
                ZIndex = 12,
                Parent = stack,
            })
            UI.List(bRow, Enum.FillDirection.Horizontal, 8)
            for _, b in ipairs(opts.Buttons) do
                local btn = UI.Create("TextButton", {
                    Size = UDim2_fromOffset(0, 30),
                    AutomaticSize = Enum.AutomaticSize.X,
                    AutoButtonColor = false,
                    Font = self._win.FontSemibold,
                    Text = b.Title or "Action",
                    TextSize = 12,
                    ZIndex = 13,
                    Parent = bRow,
                })
                UI.Corner(btn, 8)
                UI.Padding(btn, 0, 12, 0, 12)
                BindTheme(self._win, btn, { BackgroundColor3 = "PrimaryContainer", TextColor3 = "OnPrimaryContainer" })
                btn.MouseButton1Click:Connect(function()
                    if type(b.Callback) == "function" then task_spawn(b.Callback) end
                end)
            end
        end
    end)

    return handle
end

function ContainerMixin:CreateSection(opts)
    if type(opts) == "string" then
        opts = { Title = opts }
    end
    opts = opts or {}
    local handle = RegisterElementHandle(self, opts, "Section", nil)

    EnqueueMount(self, handle, function(parent, order)
        local row = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 28),
            BackgroundTransparency = 1,
            LayoutOrder = order,
            ZIndex = 10,
            Parent = parent,
        })
        UI.Padding(row, 4, 4, 0, 4)

        local xOff = 0
        if opts.Icon then
            local ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0, 0.5),
                Position = UDim2_new(0, 0, 0.5, 0),
                Size = UDim2_fromOffset(15, 15),
                BackgroundTransparency = 1,
                ZIndex = 11,
                Parent = row,
            })
            BindTheme(self._win, ic, { ImageColor3 = "Primary" })
            Icons.Apply(ic, opts.Icon)
            xOff = 22
        end

        local lbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(xOff, 0),
            Size = UDim2_new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = self._win.FontSemibold,
            Text = string_upper(handle.Title),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 11,
            Parent = row,
        })
        BindTheme(self._win, lbl, { TextColor3 = "Primary" })

        local line = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_new(1, -(xOff + lbl.TextBounds.X + 14), 0, 1),
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            ZIndex = 10,
            Parent = row,
        })
        BindTheme(self._win, line, { BackgroundColor3 = "OutlineVariant" })
        lbl:GetPropertyChangedSignal("TextBounds"):Connect(function()
            line.Size = UDim2_new(1, -(xOff + lbl.TextBounds.X + 14), 0, 1)
        end)
        handle._root = row
    end)

    for k, fn in pairs(ContainerMixin) do
        if type(fn) == "function" and not handle[k] then
            handle[k] = function(_, ...)
                return self[k](self, ...)
            end
        end
    end
    return handle
end

function ContainerMixin:CreateGroup(opts)
    opts = opts or {}
    local direction = (opts.Direction == "Column") and "Column" or "Row"
    local gap = opts.Gap or 8
    local group = {
        Type = "Group",
        _win = self._win,
        _tab = self._tab,
        _subTab = self._subTab,
        _mounted = false,
        _mountQueue = {},
        _orderCounter = 0,
        _childrenRoots = {},
    }
    AttachContainerMethods(group)

    local groupFrame = UI.Create("Frame", {
        Size = UDim2_new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 10,
    })

    local layout = UI.List(
        groupFrame,
        direction == "Row" and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
        gap
    )
    if direction == "Row" and opts.Columns then
        pcall(function()
            layout.Wraps = true
        end)
    end
    group._contentParent = groupFrame
    group._root = groupFrame

    local function relayoutRow()
        if direction ~= "Row" then return end
        local items = {}
        for _, c in ipairs(groupFrame:GetChildren()) do
            if c:IsA("GuiObject") and c.Visible then
                table_insert(items, c)
            end
        end
        local n = #items
        if n == 0 then return end
        local cols = opts.Columns or n
        local totalGap = gap * (cols - 1)
        local perGap = totalGap / cols
        for _, item in ipairs(items) do
            local h = item.Size.Y.Offset
            item.Size = UDim2_new(1 / cols, -(perGap + 1), 0, h)
        end
    end

    groupFrame.ChildAdded:Connect(function()
        task_defer(relayoutRow)
    end)

    local dummyHandle = { _mounted = false }
    EnqueueMount(self, dummyHandle, function(parent, order)
        groupFrame.LayoutOrder = order
        groupFrame.Parent = parent
        group:MountPending()
        task_defer(relayoutRow)
    end)

    return group
end

function ContainerMixin:CreateCode(opts)
    opts = type(opts) == "table" and opts or { Code = tostring(opts) }
    local handle = RegisterElementHandle(self, opts, "Code", opts.Code or opts.Content or "")
    local lang = opts.Language or "LUAU"

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)

        local header = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 24),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })

        local titleLbl = UI.Create("TextLabel", {
            Size = UDim2_new(1, -130, 1, 0),
            BackgroundTransparency = 1,
            Font = self._win.FontSemibold,
            Text = handle.Title .. "  [" .. string_upper(lang) .. "]",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12,
            Parent = header,
        })
        BindTheme(self._win, titleLbl, { TextColor3 = "OnSurface" })

        local copyBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(28, 24),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = header,
        })
        UI.Corner(copyBtn, 7)
        local cpStroke = UI.Stroke(copyBtn, nil, 1, 0.45)
        BindTheme(self._win, copyBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(self._win, cpStroke, { Color = "OutlineVariant" })
        local copyIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(14, 14),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = copyBtn,
        })
        BindTheme(self._win, copyIc, { ImageColor3 = "OnSurface" })
        Icons.Apply(copyIc, "copy")
        copyBtn.MouseEnter:Connect(function()
            TweenManager.Play(cpStroke, Tweens.Instant, { Color = self._win.Theme.Primary, Transparency = 0.2 }, "cp_hover")
        end)
        copyBtn.MouseLeave:Connect(function()
            TweenManager.Play(cpStroke, Tweens.Instant, { Color = self._win.Theme.OutlineVariant, Transparency = 0.45 }, "cp_hover")
        end)

        local codeBox = UI.Create("ScrollingFrame", {
            Size = UDim2_new(1, 0, 0, math_clamp(opts.Height or 110, 56, 260)),
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            CanvasSize = UDim2_fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.XY,
            ZIndex = 12,
            Parent = stack,
        })
        UI.Corner(codeBox, 10)
        UI.Padding(codeBox, 10, 10, 10, 10)
        BindTheme(self._win, codeBox, { BackgroundColor3 = "SurfaceContainerLow", ScrollBarImageColor3 = "Primary" })

        local codeLbl = UI.Create("TextLabel", {
            Size = UDim2_fromOffset(0, 0),
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = tostring(handle.Value or ""),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 13,
            Parent = codeBox,
        })
        BindTheme(self._win, codeLbl, { TextColor3 = "OnSurface" })

        handle._syncUI = function(val)
            codeLbl.Text = tostring(val or "")
        end

        copyBtn.MouseButton1Click:Connect(function()
            Env.SetClipboard(tostring(handle.Value or ""))
            Icons.Apply(copyIc, "check")
            TweenManager.Play(copyIc, Tweens.Instant, { ImageColor3 = self._win.Theme.Success }, "cp_ic")
            task_delay(1.2, function()
                if copyBtn and copyBtn.Parent then
                    Icons.Apply(copyIc, "copy")
                    TweenManager.Play(copyIc, Tweens.Instant, { ImageColor3 = self._win.Theme.OnSurface }, "cp_ic")
                end
            end)
        end)
    end)

    return handle
end

function ContainerMixin:CreateStat(opts)
    opts = opts or {}
    local handle = RegisterElementHandle(self, opts, "Stat", opts.Value or "0")
    handle.Delta = opts.Delta or ""

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, 66)
        card.LayoutOrder = order

        local titleLbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(0, 0),
            Size = UDim2_new(1, -28, 0, 16),
            BackgroundTransparency = 1,
            Font = self._win.FontMedium or Enum.Font.GothamMedium,
            Text = handle.Title,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12,
            Parent = card,
        })
        BindTheme(self._win, titleLbl, { TextColor3 = "OnSurfaceVariant" })

        if handle.Icon then
            local ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(1, 0),
                Position = UDim2_fromScale(1, 0),
                Size = UDim2_fromOffset(16, 16),
                BackgroundTransparency = 1,
                ZIndex = 12,
                Parent = card,
            })
            BindTheme(self._win, ic, { ImageColor3 = "Primary" })
            Icons.Apply(ic, handle.Icon)
        end

        local valLbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(0, 20),
            Size = UDim2_new(0.65, 0, 0, 26),
            BackgroundTransparency = 1,
            Font = self._win.FontBold,
            Text = tostring(handle.Value),
            TextSize = 20,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12,
            Parent = card,
        })
        BindTheme(self._win, valLbl, { TextColor3 = "OnSurface" })

        local deltaLbl = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 1),
            Position = UDim2_fromScale(1, 1),
            Size = UDim2_new(0.35, 0, 0, 18),
            BackgroundTransparency = 1,
            Font = self._win.FontSemibold,
            Text = tostring(handle.Delta),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 12,
            Parent = card,
        })
        BindTheme(self._win, deltaLbl, { TextColor3 = "Success" })

        handle._syncUI = function(val)
            valLbl.Text = tostring(val)
            deltaLbl.Text = tostring(handle.Delta or "")
        end
    end)

    function handle:SetValue(val, delta)
        if delta ~= nil then self.Delta = delta end
        self:Set(val)
    end

    return handle
end

function ContainerMixin:CreateProgressBar(opts)
    opts = opts or {}
    local maxVal = opts.Max or 100
    local suffix = opts.Suffix or "%"
    local handle = RegisterElementHandle(self, opts, "ProgressBar", math_clamp(opts.Value or 0, 0, maxVal))

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)

        local topRow = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })
        local tLbl = UI.Create("TextLabel", {
            Size = UDim2_new(1, -70, 1, 0),
            BackgroundTransparency = 1,
            Font = self._win.FontSemibold,
            Text = handle.Title,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12,
            Parent = topRow,
        })
        BindTheme(self._win, tLbl, { TextColor3 = "OnSurface" })

        local pctLbl = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_fromScale(1, 0),
            Size = UDim2_fromOffset(64, 18),
            BackgroundTransparency = 1,
            Font = self._win.FontBold,
            Text = tostring(handle.Value) .. suffix,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 12,
            Parent = topRow,
        })
        BindTheme(self._win, pctLbl, { TextColor3 = "Primary" })

        local barBg = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 8),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 12,
            Parent = stack,
        })
        UI.Corner(barBg, 4)
        BindTheme(self._win, barBg, { BackgroundColor3 = "SurfaceContainerHigh" })

        local barFill = UI.Create("Frame", {
            Size = UDim2_fromScale(math_clamp(handle.Value / math_max(1, maxVal), 0, 1), 1),
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = barBg,
        })
        UI.Corner(barFill, 4)
        BindTheme(self._win, barFill, { BackgroundColor3 = "Primary" })

        handle._syncUI = function(val)
            local ratio = math_clamp((tonumber(val) or 0) / math_max(1, maxVal), 0, 1)
            TweenManager.Play(barFill, Tweens.Standard, { Size = UDim2_fromScale(ratio, 1) }, "prog_fill")
            pctLbl.Text = tostring(val) .. suffix
        end
    end)

    return handle
end

function ContainerMixin:CreateConsole(opts)
    opts = opts or {}
    local maxLines = opts.MaxLines or 120
    local handle = RegisterElementHandle(self, opts, "Console", {})
    handle._lines = {}

    local levelTokens = {
        Info = "OnSurface",
        Success = "Success",
        Warn = "Warning",
        Error = "Error",
    }

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)

        local header = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })
        local tLbl = UI.Create("TextLabel", {
            Size = UDim2_new(1, -80, 1, 0),
            BackgroundTransparency = 1,
            Font = self._win.FontSemibold,
            Text = handle.Title,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12,
            Parent = header,
        })
        BindTheme(self._win, tLbl, { TextColor3 = "OnSurface" })

        local clearBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(26, 24),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = header,
        })
        UI.Corner(clearBtn, 7)
        local clStroke = UI.Stroke(clearBtn, nil, 1, 0.45)
        BindTheme(self._win, clearBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(self._win, clStroke, { Color = "OutlineVariant" })
        local clearIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(13, 13),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = clearBtn,
        })
        BindTheme(self._win, clearIc, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(clearIc, "trash-2")
        clearBtn.MouseEnter:Connect(function()
            TweenManager.Play(clStroke, Tweens.Instant, { Color = self._win.Theme.Error, Transparency = 0.25 }, "cl_hover")
            TweenManager.Play(clearIc, Tweens.Instant, { ImageColor3 = self._win.Theme.Error }, "cl_ic")
        end)
        clearBtn.MouseLeave:Connect(function()
            TweenManager.Play(clStroke, Tweens.Instant, { Color = self._win.Theme.OutlineVariant, Transparency = 0.45 }, "cl_hover")
            TweenManager.Play(clearIc, Tweens.Instant, { ImageColor3 = self._win.Theme.OnSurfaceVariant }, "cl_ic")
        end)

        local logScroll = UI.Create("ScrollingFrame", {
            Size = UDim2_new(1, 0, 0, opts.Height or 140),
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2_fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 12,
            Parent = stack,
        })
        UI.Corner(logScroll, 10)
        UI.Padding(logScroll, 8, 10, 8, 10)
        UI.List(logScroll, Enum.FillDirection.Vertical, 3)
        BindTheme(self._win, logScroll, { BackgroundColor3 = "SurfaceContainerLow", ScrollBarImageColor3 = "Primary" })

        local lineFrames = {}
        local function renderLine(entry)
            local lbl = UI.Create("TextLabel", {
                Size = UDim2_fromScale(1, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = Enum.Font.Code,
                Text = entry.text,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                ZIndex = 13,
                Parent = logScroll,
            })
            BindTheme(self._win, lbl, { TextColor3 = levelTokens[entry.level] or "OnSurface" })
            table_insert(lineFrames, lbl)
            if #lineFrames > maxLines then
                local oldest = table_remove(lineFrames, 1)
                if oldest and oldest.Parent then oldest:Destroy() end
            end
        end

        for _, entry in ipairs(handle._lines) do
            renderLine(entry)
        end

        handle._onLog = function(entry)
            renderLine(entry)
            task_defer(function()
                if logScroll.Parent then
                    logScroll.CanvasPosition = Vector2_new(0, 999999)
                end
            end)
        end

        clearBtn.MouseButton1Click:Connect(function()
            handle:Clear()
        end)
        handle._clearUI = function()
            for _, lf in ipairs(lineFrames) do
                if lf and lf.Parent then lf:Destroy() end
            end
            table_clear(lineFrames)
        end
    end)

    function handle:Log(msg, level)
        local entry = {
            level = level or "Info",
            text = string_format("[%s] %s", os_date("%H:%M:%S"), tostring(msg)),
        }
        table_insert(self._lines, entry)
        if #self._lines > maxLines then
            table_remove(self._lines, 1)
        end
        if self._mounted and self._onLog then
            self._onLog(entry)
        end
    end

    function handle:Info(msg) self:Log(msg, "Info") end
    function handle:Success(msg) self:Log(msg, "Success") end
    function handle:Warn(msg) self:Log(msg, "Warn") end
    function handle:Error(msg) self:Log(msg, "Error") end
    function handle:Clear()
        table_clear(self._lines)
        if self._clearUI then self._clearUI() end
    end

    return handle
end

function ContainerMixin:CreateDivider(opts)
    local text = type(opts) == "string" and opts or (type(opts) == "table" and opts.Title or nil)
    local handle = { Type = "Divider", _mounted = false }
    EnqueueMount(self, handle, function(parent, order)
        local holder = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, text and 20 or 10),
            BackgroundTransparency = 1,
            LayoutOrder = order,
            ZIndex = 10,
            Parent = parent,
        })
        if text and text ~= "" then
            local lbl = UI.Create("TextLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(0, 16),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Font = self._win.FontMedium or Enum.Font.GothamMedium,
                Text = text,
                TextSize = 11,
                ZIndex = 11,
                Parent = holder,
            })
            BindTheme(self._win, lbl, { TextColor3 = "OnSurfaceVariant" })
        else
            local line = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_new(1, 0, 0, 1),
                BorderSizePixel = 0,
                ZIndex = 10,
                Parent = holder,
            })
            BindTheme(self._win, line, { BackgroundColor3 = "OutlineVariant" })
        end
        handle._root = holder
    end)
    return handle
end

function ContainerMixin:CreateSpace(opts)
    local height = type(opts) == "number" and opts or (type(opts) == "table" and (opts.Height or opts.Size) or 10)
    local handle = { Type = "Space", _mounted = false }
    EnqueueMount(self, handle, function(parent, order)
        local sp = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, height),
            BackgroundTransparency = 1,
            LayoutOrder = order,
            Parent = parent,
        })
        handle._root = sp
    end)
    return handle
end

function ContainerMixin:CreateImageCard(opts)
    opts = opts or {}
    local handle = RegisterElementHandle(self, opts, "ImageCard", opts.Image or "")
    local height = opts.Height or 160
    local imgSize = opts.Size or UDim2_new(opts.Width and 0 or 1, opts.Width or 0, 0, height)
    local scaleMode = (opts.ScaleType == "Crop" or opts.ScaleType == Enum.ScaleType.Crop) and Enum.ScaleType.Crop or Enum.ScaleType.Fit

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)

        local imgBtn = UI.Create("ImageButton", {
            Size = imgSize,
            AutoButtonColor = false,
            ScaleType = scaleMode,
            ZIndex = 12,
            Parent = stack,
        })
        handle._imgBtn = imgBtn
        UI.Corner(imgBtn, 10)
        BindTheme(self._win, imgBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        if opts.AspectRatio then
            UI.Create("UIAspectRatioConstraint", {
                AspectRatio = opts.AspectRatio,
                Parent = imgBtn,
            })
        end
        Icons.Apply(imgBtn, handle.Value)

        local zoomHint = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 1),
            Position = UDim2_new(1, -8, 1, -8),
            Size = UDim2_fromOffset(66, 22),
            Font = self._win.FontSemibold,
            Text = "Expand",
            TextSize = 10,
            BackgroundTransparency = 0.25,
            ZIndex = 13,
            Parent = imgBtn,
        })
        UI.Corner(zoomHint, 6)
        BindTheme(self._win, zoomHint, { BackgroundColor3 = "Surface", TextColor3 = "OnSurface" })

        if handle.Title ~= "" or handle.Desc ~= "" then
            CreateTitleDescBlock(self._win, stack, handle, 0)
        end

        if type(opts.Buttons) == "table" and #opts.Buttons > 0 then
            local bRow = UI.Create("Frame", {
                Size = UDim2_new(1, 0, 0, 32),
                BackgroundTransparency = 1,
                ZIndex = 12,
                Parent = stack,
            })
            UI.List(bRow, Enum.FillDirection.Horizontal, 8)
            for _, b in ipairs(opts.Buttons) do
                local btn = UI.Create("TextButton", {
                    Size = UDim2_fromOffset(0, 30),
                    AutomaticSize = Enum.AutomaticSize.X,
                    AutoButtonColor = false,
                    Font = self._win.FontSemibold,
                    Text = b.Title or "Open",
                    TextSize = 12,
                    ZIndex = 13,
                    Parent = bRow,
                })
                UI.Corner(btn, 8)
                UI.Padding(btn, 0, 12, 0, 12)
                BindTheme(self._win, btn, { BackgroundColor3 = "PrimaryContainer", TextColor3 = "OnPrimaryContainer" })
                btn.MouseButton1Click:Connect(function()
                    if type(b.Callback) == "function" then task_spawn(b.Callback) end
                end)
            end
        end

        handle._syncUI = function(newImg)
            Icons.Apply(imgBtn, newImg)
        end

        if opts.Lightbox ~= false then
            imgBtn.MouseButton1Click:Connect(function()
                ShowLightbox(self._win, handle.Value, handle.Title, handle.Desc)
            end)
        end
    end)

    function handle:SetSize(w, h)
        if typeof(w) == "UDim2" then
            imgSize = w
        else
            imgSize = UDim2_new(w and 0 or 1, w or 0, 0, h or height)
        end
        if self._imgBtn then
            self._imgBtn.Size = imgSize
        end
        return self
    end

    function handle:SetHeight(h)
        return self:SetSize(nil, h)
    end

    return handle
end

function ContainerMixin:CreateRangeSlider(opts)
    opts = opts or {}
    local minVal = opts.Min or 0
    local maxVal = opts.Max or 100
    local step = opts.Step or 1
    local suffix = opts.Suffix or ""
    local rawDef = opts.Value or { minVal + (maxVal - minVal) * 0.25, minVal + (maxVal - minVal) * 0.75 }
    local defLow = math_clamp(rawDef[1] or minVal, minVal, maxVal)
    local defHigh = math_clamp(rawDef[2] or maxVal, defLow, maxVal)

    local handle = RegisterElementHandle(self, opts, "RangeSlider", { defLow, defHigh })

    local function snap(v)
        local clamped = math_clamp(v, minVal, maxVal)
        local stepped = minVal + math_round((clamped - minVal) / step) * step
        return math_clamp(stepped, minVal, maxVal)
    end

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)

        local topRow = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })
        CreateTitleDescBlock(self._win, topRow, handle, 115)

        local readLbl = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_new(1, 0, 0, 0),
            Size = UDim2_fromOffset(105, 18),
            BackgroundTransparency = 1,
            Font = self._win.FontBold,
            Text = tostring(handle.Value[1]) .. " - " .. tostring(handle.Value[2]) .. suffix,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 12,
            Parent = topRow,
        })
        BindTheme(self._win, readLbl, { TextColor3 = "Primary" })

        local trackArea = UI.Create("TextButton", {
            Size = UDim2_new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = stack,
        })
        local track = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_fromScale(0, 0.5),
            Size = UDim2_new(1, 0, 0, 6),
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = trackArea,
        })
        UI.Corner(track, 3)
        BindTheme(self._win, track, { BackgroundColor3 = "SurfaceContainerHigh" })

        local rangeFill = UI.Create("Frame", {
            Size = UDim2_fromScale(0.5, 1),
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = track,
        })
        UI.Corner(rangeFill, 3)
        BindTheme(self._win, rangeFill, { BackgroundColor3 = "Primary" })

        local function makeKnob()
            local k = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0, 0.5),
                Size = UDim2_fromOffset(16, 16),
                ZIndex = 15,
                Parent = track,
            })
            UI.Corner(k, 8)
            local ks = UI.Stroke(k, nil, 2, 0)
            BindTheme(self._win, k, { BackgroundColor3 = "OnPrimary" })
            BindTheme(self._win, ks, { Color = "Primary" })
            return k
        end
        local knobLow = makeKnob()
        local knobHigh = makeKnob()

        local function sync(val)
            local lo = math_clamp(val[1] or minVal, minVal, maxVal)
            local hi = math_clamp(val[2] or maxVal, lo, maxVal)
            local span = math_max(1e-5, maxVal - minVal)
            local a1 = (lo - minVal) / span
            local a2 = (hi - minVal) / span
            rangeFill.Position = UDim2_fromScale(a1, 0)
            rangeFill.Size = UDim2_fromScale(math_max(0, a2 - a1), 1)
            knobLow.Position = UDim2_fromScale(a1, 0.5)
            knobHigh.Position = UDim2_fromScale(a2, 0.5)
            readLbl.Text = tostring(lo) .. " - " .. tostring(hi) .. suffix
        end
        handle._syncUI = sync

        local activeIdx = nil
        local moveConn, endConn
        trackArea.InputBegan:Connect(function(inp)
            if handle.Locked then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                local mx = UI.GetPointerPos(inp)
                local ratio = math_clamp((mx - track.AbsolutePosition.X) / math_max(1, track.AbsoluteSize.X), 0, 1)
                local val = snap(minVal + ratio * (maxVal - minVal))
                local d1 = math_abs(val - handle.Value[1])
                local d2 = math_abs(val - handle.Value[2])
                activeIdx = (d1 <= d2) and 1 or 2

                local function apply(px)
                    local r = math_clamp((px - track.AbsolutePosition.X) / math_max(1, track.AbsoluteSize.X), 0, 1)
                    local nv = snap(minVal + r * (maxVal - minVal))
                    local lo, hi = handle.Value[1], handle.Value[2]
                    if activeIdx == 1 then
                        lo = math_min(nv, hi)
                    else
                        hi = math_max(nv, lo)
                    end
                    if lo ~= handle.Value[1] or hi ~= handle.Value[2] then
                        handle:Set({ lo, hi })
                    end
                end
                apply(mx)

                if moveConn then moveConn:Disconnect() end
                if endConn then endConn:Disconnect() end
                moveConn = UserInputService.InputChanged:Connect(function(ch)
                    if activeIdx and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
                        apply(UI.GetPointerPos(ch))
                    end
                end)
                endConn = UserInputService.InputEnded:Connect(function(en)
                    if en.UserInputType == Enum.UserInputType.MouseButton1 or en.UserInputType == Enum.UserInputType.Touch then
                        activeIdx = nil
                        if moveConn then moveConn:Disconnect() moveConn = nil end
                        if endConn then endConn:Disconnect() endConn = nil end
                    end
                end)
            end
        end)
    end)

    return handle
end

function ContainerMixin:CreateChipGroup(opts)
    opts = opts or {}
    local chipsList = opts.Options or opts.Chips or {}
    local multi = opts.Multi == true
    local def = opts.Value
    if multi then
        def = type(def) == "table" and def or {}
    else
        def = def or chipsList[1]
    end
    local handle = RegisterElementHandle(self, opts, "ChipGroup", def)

    local function isSelected(item)
        if multi then
            for _, v in ipairs(handle.Value or {}) do
                if v == item then return true end
            end
            return false
        end
        return handle.Value == item
    end

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)
        CreateTitleDescBlock(self._win, stack, handle, 0)

        local flow = UI.Create("ScrollingFrame", {
            Size = UDim2_new(1, 0, 0, 40),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollingDirection = Enum.ScrollingDirection.X,
            CanvasSize = UDim2_fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            ZIndex = 12,
            Parent = stack,
        })
        BindTheme(self._win, flow, { ScrollBarImageColor3 = "Primary" })
        UI.Padding(flow, 2, 2, 6, 2)
        UI.List(flow, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

        local chipEntries = {}
        local function syncChips()
            local t = self._win.Theme
            for _, entry in ipairs(chipEntries) do
                local sel = isSelected(entry.text)
                TweenManager.Play(entry.chip, Tweens.Fast, {
                    BackgroundColor3 = sel and t.Primary or t.SurfaceContainer,
                }, "chip_bg")
                TweenManager.Play(entry.stroke, Tweens.Fast, {
                    Color = sel and t.Primary or t.OutlineVariant,
                    Transparency = sel and 1 or 0.25,
                }, "chip_st")
                TweenManager.Play(entry.lbl, Tweens.Fast, {
                    TextColor3 = sel and t.OnPrimary or t.OnSurfaceVariant,
                }, "chip_lbl")
                if entry.ic then
                    TweenManager.Play(entry.ic, Tweens.Fast, {
                        ImageColor3 = sel and t.OnPrimary or t.OnSurfaceVariant,
                    }, "chip_ic")
                end
            end
        end

        local function rebuild()
            for _, entry in ipairs(chipEntries) do
                if entry.chip and entry.chip.Parent then entry.chip:Destroy() end
            end
            table_clear(chipEntries)
            for idx, item in ipairs(chipsList) do
                local text = type(item) == "table" and (item.Title or tostring(item[1])) or tostring(item)
                local chipIcon = type(item) == "table" and item.Icon or nil
                local sel = isSelected(text)
                local chip = UI.Create("TextButton", {
                    Size = UDim2_fromOffset(0, 32),
                    AutomaticSize = Enum.AutomaticSize.X,
                    AutoButtonColor = false,
                    Text = "",
                    LayoutOrder = idx,
                    ZIndex = 13,
                    Parent = flow,
                })
                UI.Corner(chip, 10)
                UI.Padding(chip, 0, 14, 0, chipIcon and 11 or 14)
                local cStroke = UI.Stroke(chip, nil, 1, sel and 1 or 0.25)
                BindTheme(self._win, chip, {
                    BackgroundColor3 = function(t) return isSelected(text) and t.Primary or t.SurfaceContainer end,
                })
                BindTheme(self._win, cStroke, {
                    Color = function(t) return isSelected(text) and t.Primary or t.OutlineVariant end,
                })

                local cRow = UI.Create("Frame", {
                    Size = UDim2_fromOffset(0, 32),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    ZIndex = 14,
                    Parent = chip,
                })
                UI.List(cRow, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

                local cIc = nil
                if chipIcon then
                    cIc = UI.Create("ImageLabel", {
                        Size = UDim2_fromOffset(14, 14),
                        BackgroundTransparency = 1,
                        ZIndex = 14,
                        Parent = cRow,
                    })
                    BindTheme(self._win, cIc, {
                        ImageColor3 = function(t) return isSelected(text) and t.OnPrimary or t.OnSurfaceVariant end,
                    })
                    Icons.Apply(cIc, chipIcon)
                end

                local cLbl = UI.Create("TextLabel", {
                    Size = UDim2_fromOffset(0, 32),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Font = self._win.FontSemibold,
                    Text = text,
                    TextSize = 12,
                    ZIndex = 14,
                    Parent = cRow,
                })
                BindTheme(self._win, cLbl, {
                    TextColor3 = function(t) return isSelected(text) and t.OnPrimary or t.OnSurfaceVariant end,
                })

                chip.MouseButton1Click:Connect(function()
                    if handle.Locked then return end
                    if multi then
                        local nextTbl = { unpack(handle.Value or {}) }
                        local found = nil
                        for i, v in ipairs(nextTbl) do
                            if v == text then found = i break end
                        end
                        if found then table_remove(nextTbl, found) else table_insert(nextTbl, text) end
                        handle:Set(nextTbl)
                    else
                        handle:Set(text)
                    end
                end)
                table_insert(chipEntries, { text = text, chip = chip, stroke = cStroke, lbl = cLbl, ic = cIc })
            end
            syncChips()
        end

        handle._syncUI = syncChips
        handle._rebuild = rebuild
        rebuild()
    end)

    function handle:Refresh(newChips)
        chipsList = newChips or {}
        if self._mounted and self._rebuild then
            self._rebuild()
        end
        return self
    end

    return handle
end

function ContainerMixin:CreateStepper(opts)
    opts = opts or {}
    local minVal = opts.Min or 0
    local maxVal = opts.Max or 100
    local step = opts.Step or 1
    local suffix = opts.Suffix or ""
    local def = math_clamp(opts.Value or minVal, minVal, maxVal)
    local handle = RegisterElementHandle(self, opts, "Stepper", def)

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(self._win, card, handle, 138)

        local ctrl = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(128, 32),
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(ctrl, 10)
        local cStroke = UI.Stroke(ctrl, nil, 1, 0.3)
        BindTheme(self._win, ctrl, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(self._win, cStroke, { Color = "OutlineVariant" })

        local minusBtn = UI.Create("TextButton", {
            Size = UDim2_fromOffset(34, 32),
            BackgroundTransparency = 1,
            Font = self._win.FontBold,
            Text = "−",
            TextSize = 16,
            ZIndex = 14,
            Parent = ctrl,
        })
        BindTheme(self._win, minusBtn, { TextColor3 = "Primary" })

        local valLbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(34, 0),
            Size = UDim2_new(1, -68, 1, 0),
            BackgroundTransparency = 1,
            Font = self._win.FontBold,
            Text = tostring(handle.Value) .. suffix,
            TextSize = 12,
            ZIndex = 14,
            Parent = ctrl,
        })
        BindTheme(self._win, valLbl, { TextColor3 = "OnSurface" })

        local plusBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_fromScale(1, 0),
            Size = UDim2_fromOffset(34, 32),
            BackgroundTransparency = 1,
            Font = self._win.FontBold,
            Text = "+",
            TextSize = 16,
            ZIndex = 14,
            Parent = ctrl,
        })
        BindTheme(self._win, plusBtn, { TextColor3 = "Primary" })

        handle._syncUI = function(val)
            valLbl.Text = tostring(val) .. suffix
        end

        local function bump(delta)
            local nv = math_clamp((tonumber(handle.Value) or minVal) + delta, minVal, maxVal)
            if nv ~= handle.Value then
                handle:Set(nv)
            end
        end

        local function attachHold(btn, dir)
            local holdThread = nil
            local function stop()
                if holdThread then
                    pcall(task_cancel, holdThread)
                    holdThread = nil
                end
            end
            btn.InputBegan:Connect(function(inp)
                if handle.Locked then return end
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    stop()
                    bump(dir * step)
                    holdThread = task_spawn(function()
                        task_wait(0.32)
                        local delaySec = 0.14
                        while true do
                            bump(dir * step)
                            task_wait(delaySec)
                            delaySec = math_max(0.045, delaySec * 0.82)
                        end
                    end)
                end
            end)
            btn.InputEnded:Connect(stop)
            btn.MouseLeave:Connect(stop)
        end

        attachHold(minusBtn, -1)
        attachHold(plusBtn, 1)
    end)

    return handle
end

function ContainerMixin:CreatePlayerPicker(opts)
    opts = opts or {}
    local multi = opts.Multi == true
    local showDistance = opts.ShowDistance ~= false
    local excludeSelf = opts.ExcludeLocalPlayer == true
    local handle = RegisterElementHandle(self, opts, "PlayerPicker", multi and {} or nil)

    local function isSelected(plrName)
        if multi then
            for _, n in ipairs(handle.Value or {}) do
                if n == plrName then return true end
            end
            return false
        end
        return handle.Value == plrName
    end

    local function formatDisplay(val)
        if multi then
            if type(val) ~= "table" or #val == 0 then
                return T("None")
            elseif #val == 1 then
                return tostring(val[1])
            else
                return tostring(#val) .. " " .. T("Selected")
            end
        end
        return (val and val ~= "") and tostring(val) or T("None")
    end

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(self._win, card, handle, 195)

        local dropBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(184, 34),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(dropBtn, 10)
        local dStroke = UI.Stroke(dropBtn, nil, 1, 0.3)
        BindTheme(self._win, dropBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(self._win, dStroke, { Color = "OutlineVariant" })

        local selAvatar = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 8, 0.5, 0),
            Size = UDim2_fromOffset(20, 20),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = dropBtn,
        })
        UI.Corner(selAvatar, 10)

        local selLbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(34, 0),
            Size = UDim2_new(1, -56, 1, 0),
            BackgroundTransparency = 1,
            Font = self._win.FontMedium or Enum.Font.GothamMedium,
            Text = formatDisplay(handle.Value),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 14,
            Parent = dropBtn,
        })
        BindTheme(self._win, selLbl, { TextColor3 = "OnSurface" })

        local chev = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, -10, 0.5, 0),
            Size = UDim2_fromOffset(14, 14),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = dropBtn,
        })
        BindTheme(self._win, chev, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(chev, "chevron-down")

        local function syncDisplay(val)
            selLbl.Text = formatDisplay(val)
            local targetName = multi and (type(val) == "table" and val[1]) or val
            local plr = targetName and Players and Players:FindFirstChild(tostring(targetName))
            if plr then
                selAvatar.Image = LazySunset:PlayerThumbnail(plr.UserId, "AvatarHeadShot", "100x100")
            else
                Icons.Apply(selAvatar, "users")
            end
        end
        handle._syncUI = syncDisplay
        syncDisplay(handle.Value)

        local win = self._win
        dropBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            if win._activeDropdownClose then
                win._activeDropdownClose()
            end
            local portal = win._dropdownPortal
            portal.Visible = true

            local menuW = math_max(255, dropBtn.AbsoluteSize.X)
            local absPos = dropBtn.AbsolutePosition
            local absSize = dropBtn.AbsoluteSize
            local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2_new(1280, 720)
            local estH = 260
            local px = math_clamp(absPos.X + absSize.X - menuW, 8, vp.X - menuW - 8)
            local py = absPos.Y + absSize.Y + 6
            if py + estH > vp.Y - 12 then
                py = math_max(12, absPos.Y - estH - 6)
            end

            local menu = UI.Create("Frame", {
                Position = UDim2_fromOffset(px, py),
                Size = UDim2_fromOffset(menuW, 20),
                ClipsDescendants = true,
                ZIndex = 112,
                Parent = portal,
            })
            UI.Corner(menu, 12)
            local mStroke = UI.Stroke(menu, nil, 1, 0.2)
            AttachSurfaceStyle(win, menu, mStroke, "SurfaceContainerHigh", 0)
            UI.Padding(menu, 8, 8, 8, 8)
            TweenManager.Play(menu, Tweens.Fast, { Size = UDim2_fromOffset(menuW, estH) }, "pp_open")

            local sbWrap = UI.Create("Frame", {
                Size = UDim2_new(1, 0, 0, 32),
                ZIndex = 113,
                Parent = menu,
            })
            UI.Corner(sbWrap, 8)
            BindTheme(win, sbWrap, { BackgroundColor3 = "SurfaceContainer" })

            local sBox = UI.Create("TextBox", {
                Position = UDim2_fromOffset(10, 0),
                Size = UDim2_new(1, -20, 1, 0),
                BackgroundTransparency = 1,
                Font = win.FontRegular,
                PlaceholderText = T("SearchPlayers"),
                Text = "",
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                ZIndex = 114,
                Parent = sbWrap,
            })
            BindTheme(win, sBox, { TextColor3 = "OnSurface", PlaceholderColor3 = "OnSurfaceVariant" })

            local listScroll = UI.Create("ScrollingFrame", {
                Position = UDim2_fromOffset(0, 38),
                Size = UDim2_new(1, 0, 1, -38),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                CanvasSize = UDim2_fromOffset(0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ZIndex = 113,
                Parent = menu,
            })
            BindTheme(win, listScroll, { ScrollBarImageColor3 = "Primary" })
            UI.List(listScroll, Enum.FillDirection.Vertical, 4)

            local rowByPlayer = {}
            local menuOpen = true

            local function populate()
                if not menuOpen then return end
                for _, c in ipairs(listScroll:GetChildren()) do
                    if c:IsA("GuiObject") then c:Destroy() end
                end
                table_clear(rowByPlayer)
                if not Players then return end
                local q = string_lower(sBox.Text or "")
                for idx, plr in ipairs(Players:GetPlayers()) do
                    if not (excludeSelf and plr == LocalPlayer) then
                        local matchStr = string_lower(plr.Name .. " " .. plr.DisplayName)
                        if q == "" or string_find(matchStr, q, 1, true) then
                            local sel = isSelected(plr.Name)
                            local row = UI.Create("TextButton", {
                                Size = UDim2_new(1, 0, 0, 40),
                                AutoButtonColor = false,
                                Text = "",
                                LayoutOrder = idx,
                                ZIndex = 114,
                                Parent = listScroll,
                            })
                            UI.Corner(row, 8)
                            BindTheme(win, row, {
                                BackgroundColor3 = sel and "PrimaryContainer" or "SurfaceContainer",
                            })

                            local av = UI.Create("ImageLabel", {
                                AnchorPoint = Vector2_new(0, 0.5),
                                Position = UDim2_new(0, 8, 0.5, 0),
                                Size = UDim2_fromOffset(26, 26),
                                Image = LazySunset:PlayerThumbnail(plr.UserId, "AvatarHeadShot", "100x100"),
                                ZIndex = 115,
                                Parent = row,
                            })
                            UI.Corner(av, 13)

                            local nLbl = UI.Create("TextLabel", {
                                Position = UDim2_fromOffset(42, 4),
                                Size = UDim2_new(1, -102, 0, 16),
                                BackgroundTransparency = 1,
                                Font = win.FontSemibold,
                                Text = plr.DisplayName,
                                TextSize = 12,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                TextTruncate = Enum.TextTruncate.AtEnd,
                                ZIndex = 115,
                                Parent = row,
                            })
                            BindTheme(win, nLbl, { TextColor3 = sel and "OnPrimaryContainer" or "OnSurface" })

                            local uLbl = UI.Create("TextLabel", {
                                Position = UDim2_fromOffset(42, 20),
                                Size = UDim2_new(1, -102, 0, 14),
                                BackgroundTransparency = 1,
                                Font = win.FontRegular,
                                Text = "@" .. plr.Name,
                                TextSize = 10,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                TextTruncate = Enum.TextTruncate.AtEnd,
                                ZIndex = 115,
                                Parent = row,
                            })
                            BindTheme(win, uLbl, { TextColor3 = "OnSurfaceVariant" })

                            local distLbl = UI.Create("TextLabel", {
                                AnchorPoint = Vector2_new(1, 0.5),
                                Position = UDim2_new(1, -8, 0.5, 0),
                                Size = UDim2_fromOffset(50, 18),
                                BackgroundTransparency = 1,
                                Font = win.FontMedium or Enum.Font.GothamMedium,
                                Text = "",
                                TextSize = 11,
                                TextXAlignment = Enum.TextXAlignment.Right,
                                ZIndex = 115,
                                Parent = row,
                            })
                            BindTheme(win, distLbl, { TextColor3 = "Primary" })

                            row.MouseButton1Click:Connect(function()
                                if multi then
                                    local list = { unpack(handle.Value or {}) }
                                    local found = nil
                                    for i, n in ipairs(list) do
                                        if n == plr.Name then found = i break end
                                    end
                                    if found then table_remove(list, found) else table_insert(list, plr.Name) end
                                    handle:Set(list)
                                    populate()
                                else
                                    handle:Set(plr.Name)
                                    if win._activeDropdownClose then win._activeDropdownClose() end
                                end
                            end)

                            rowByPlayer[plr] = { frame = row, distLbl = distLbl }
                        end
                    end
                end
            end

            populate()
            local txtConn = sBox:GetPropertyChangedSignal("Text"):Connect(populate)
            local addConn = Players and Players.PlayerAdded:Connect(populate)
            local remConn = Players and Players.PlayerRemoving:Connect(populate)

            if showDistance and Players then
                task_spawn(function()
                    while menuOpen and not win._destroyed do
                        local myRoot = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if myRoot then
                            local myPos = myRoot.Position
                            for plr, info in pairs(rowByPlayer) do
                                local pRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                                if pRoot and info.distLbl and info.distLbl.Parent then
                                    info.distLbl.Text = tostring(math_round((pRoot.Position - myPos).Magnitude)) .. "m"
                                elseif info.distLbl and info.distLbl.Parent then
                                    info.distLbl.Text = "--"
                                end
                            end
                        end
                        task_wait(0.75)
                    end
                end)
            end

            TweenManager.Play(chev, Tweens.Fast, { Rotation = 180 }, "pp_chev")
            win._activeDropdownClose = function()
                menuOpen = false
                win._activeDropdownClose = nil
                if txtConn then txtConn:Disconnect() end
                if addConn then addConn:Disconnect() end
                if remConn then remConn:Disconnect() end
                portal.Visible = false
                if menu and menu.Parent then menu:Destroy() end
                TweenManager.Play(chev, Tweens.Fast, { Rotation = 0 }, "pp_chev")
            end
        end)
    end)

    return handle
end

function ContainerMixin:CreateAccordion(opts)
    opts = opts or {}
    local expanded = opts.Expanded == true
    local acc = RegisterElementHandle(self, opts, "Accordion", expanded)
    acc._win = self._win
    acc._tab = self._tab
    acc._subTab = self._subTab
    acc._mounted = false
    acc._mountQueue = {}
    acc._orderCounter = 0
    AttachContainerMethods(acc)

    function acc:_expandIfAccordion()
        if not self.Value then
            self:Set(true)
        end
    end

    EnqueueMount(self, acc, function(parent, order)
        local card = BuildElementCard(self, acc, nil)
        card.LayoutOrder = order
        card.ClipsDescendants = true

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)

        local headerBtn = UI.Create("TextButton", {
            Size = UDim2_new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 12,
            Parent = stack,
        })
        CreateTitleDescBlock(self._win, headerBtn, acc, 34)

        local chev = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(16, 16),
            BackgroundTransparency = 1,
            Rotation = acc.Value and 180 or 0,
            ZIndex = 13,
            Parent = headerBtn,
        })
        BindTheme(self._win, chev, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(chev, "chevron-down")

        local bodyFrame = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Visible = acc.Value == true,
            ZIndex = 11,
            Parent = stack,
        })
        UI.List(bodyFrame, Enum.FillDirection.Vertical, 8)
        acc._contentParent = bodyFrame

        acc._syncUI = function(isExp)
            local open = isExp == true
            if open then
                acc:MountPending()
            end
            bodyFrame.Visible = open
            TweenManager.Play(chev, Tweens.Fast, { Rotation = open and 180 or 0 }, "acc_chev")
        end

        if acc.Value then
            acc:MountPending()
        end

        headerBtn.MouseButton1Click:Connect(function()
            acc:Set(not acc.Value)
        end)
    end)

    return acc
end

function ContainerMixin:CreateCallout(opts)
    opts = opts or {}
    local cType = opts.Type or "Info"
    local token = (cType == "Success" and "Success") or (cType == "Warning" and "Warning") or (cType == "Error" and "Error") or "Primary"
    local icon = opts.Icon or ((cType == "Success" and "check") or (cType == "Warning" and "alert-triangle") or (cType == "Error" and "x") or "info")
    local handle = RegisterElementHandle(self, opts, "Callout", nil)

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        BindTheme(self._win, handle._stroke, { Color = token })

        local row = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(row, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

        local badge = UI.Create("Frame", {
            Size = UDim2_fromOffset(30, 30),
            ZIndex = 12,
            Parent = row,
        })
        UI.Corner(badge, 9)
        BindTheme(self._win, badge, { BackgroundColor3 = token })
        badge.BackgroundTransparency = 0.84

        local ic = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(16, 16),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = badge,
        })
        BindTheme(self._win, ic, { ImageColor3 = token })
        Icons.Apply(ic, icon)

        local reserve = 42 + ((opts.ActionText and type(opts.ActionCallback) == "function") and 128 or 0) + ((opts.Dismissible ~= false) and 32 or 0)
        local textWrap = UI.Create("Frame", {
            Size = UDim2_new(1, -reserve, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = row,
        })
        local savedIcon = handle.Icon
        handle.Icon = nil
        CreateTitleDescBlock(self._win, textWrap, handle, 0)
        handle.Icon = savedIcon

        if opts.ActionText and type(opts.ActionCallback) == "function" then
            local actBtn = UI.Create("TextButton", {
                Size = UDim2_fromOffset(0, 28),
                AutomaticSize = Enum.AutomaticSize.X,
                AutoButtonColor = false,
                Font = self._win.FontSemibold,
                Text = opts.ActionText,
                TextSize = 11,
                ZIndex = 13,
                Parent = row,
            })
            UI.Corner(actBtn, 8)
            UI.Padding(actBtn, 0, 10, 0, 10)
            BindTheme(self._win, actBtn, { BackgroundColor3 = token, TextColor3 = "OnPrimary" })
            actBtn.MouseButton1Click:Connect(function()
                task_spawn(opts.ActionCallback)
            end)
        end

        if opts.Dismissible ~= false then
            local closeBtn = UI.Create("TextButton", {
                Size = UDim2_fromOffset(24, 24),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Text = "×",
                TextSize = 16,
                ZIndex = 13,
                Parent = row,
            })
            BindTheme(self._win, closeBtn, { TextColor3 = "OnSurfaceVariant" })
            closeBtn.MouseButton1Click:Connect(function()
                handle:SetVisible(false)
            end)
        end
    end)

    return handle
end

function ContainerMixin:CreateLiveGraph(opts)
    opts = opts or {}
    local maxPoints = math_clamp(opts.MaxPoints or 32, 8, 64)
    local suffix = opts.Suffix or ""
    local handle = RegisterElementHandle(self, opts, "LiveGraph", 0)
    handle._points = {}

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)

        local header = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 24),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })

        local tLbl = UI.Create("TextLabel", {
            Size = UDim2_new(0.45, 0, 1, 0),
            BackgroundTransparency = 1,
            Font = self._win.FontSemibold,
            Text = handle.Title,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 12,
            Parent = header,
        })
        BindTheme(self._win, tLbl, { TextColor3 = "OnSurface" })

        local statsRow = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_new(0.55, 0, 0, 22),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = header,
        })
        UI.List(statsRow, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

        local function makeBadge(bgToken, txtToken, initial)
            local b = UI.Create("TextLabel", {
                Size = UDim2_fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                Font = self._win.FontSemibold,
                Text = initial,
                TextSize = 10,
                ZIndex = 13,
                Parent = statsRow,
            })
            UI.Corner(b, 6)
            UI.Padding(b, 0, 7, 0, 7)
            BindTheme(self._win, b, { BackgroundColor3 = bgToken, TextColor3 = txtToken })
            return b
        end

        local minLbl = makeBadge("SurfaceContainerHigh", "OnSurfaceVariant", "MIN --")
        local avgLbl = makeBadge("SurfaceContainerHigh", "OnSurfaceVariant", "AVG --")
        local curLbl = makeBadge("PrimaryContainer", "OnPrimaryContainer", "0" .. suffix)

        local graphBg = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, opts.Height or 88),
            ClipsDescendants = true,
            ZIndex = 12,
            Parent = stack,
        })
        UI.Corner(graphBg, 10)
        local gStroke = UI.Stroke(graphBg, nil, 1, 0.45)
        BindTheme(self._win, graphBg, { BackgroundColor3 = "SurfaceContainerLow" })
        BindTheme(self._win, gStroke, { Color = "OutlineVariant" })

        for _, yPct in ipairs({ 0.25, 0.5, 0.75 }) do
            local line = UI.Create("Frame", {
                Position = UDim2_fromScale(0, yPct),
                Size = UDim2_new(1, 0, 0, 1),
                BorderSizePixel = 0,
                BackgroundTransparency = 0.65,
                ZIndex = 12,
                Parent = graphBg,
            })
            BindTheme(self._win, line, { BackgroundColor3 = "OutlineVariant" })
        end

        local lineCanvas = UI.Create("Frame", {
            Position = UDim2_fromOffset(10, 10),
            Size = UDim2_new(1, -20, 1, -20),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = graphBg,
        })

        local segments = {}
        local dots = {}
        for i = 1, maxPoints - 1 do
            local seg = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Size = UDim2_fromOffset(0, 2),
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 13,
                Parent = lineCanvas,
            })
            UI.Corner(seg, 2)
            BindTheme(self._win, seg, { BackgroundColor3 = "Primary" })
            segments[i] = seg
        end
        for i = 1, maxPoints do
            local isLast = (i == maxPoints)
            local dot = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Size = UDim2_fromOffset(isLast and 8 or 4, isLast and 8 or 4),
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = isLast and 15 or 14,
                Parent = lineCanvas,
            })
            UI.Corner(dot, 99)
            BindTheme(self._win, dot, { BackgroundColor3 = isLast and "Secondary" or "Primary" })
            dots[i] = dot
        end

        local function redraw()
            local pts = handle._points
            local count = #pts
            if count == 0 then return end
            local dataLo, dataHi, sum = pts[1], pts[1], 0
            for i = 1, count do
                local v = pts[i]
                if v < dataLo then dataLo = v end
                if v > dataHi then dataHi = v end
                sum = sum + v
            end
            local lo = opts.Min or dataLo
            local hi = opts.Max or dataHi
            if hi - lo < 1 then
                lo = lo - 1
                hi = hi + 1
            end
            local span = math_max(1e-5, hi - lo)
            local w = math_max(40, lineCanvas.AbsoluteSize.X)
            local h = math_max(24, lineCanvas.AbsoluteSize.Y)
            local offset = maxPoints - count
            local coords = {}
            for i = 1, maxPoints do
                local valIdx = i - offset
                local dot = dots[i]
                if valIdx >= 1 then
                    local norm = math_clamp((pts[valIdx] - lo) / span, 0.04, 0.96)
                    local px = ((i - 1) / math_max(1, maxPoints - 1)) * w
                    local py = (1 - norm) * h
                    coords[i] = { x = px, y = py }
                    dot.Position = UDim2_fromOffset(px, py)
                    dot.Visible = (valIdx == count) or (i % 2 == 0)
                else
                    dot.Visible = false
                end
            end
            for i = 1, maxPoints - 1 do
                local seg = segments[i]
                local p1, p2 = coords[i], coords[i + 1]
                if p1 and p2 then
                    local dx = p2.x - p1.x
                    local dy = p2.y - p1.y
                    local dist = math.sqrt(dx * dx + dy * dy)
                    seg.Position = UDim2_fromOffset((p1.x + p2.x) * 0.5, (p1.y + p2.y) * 0.5)
                    seg.Size = UDim2_fromOffset(math_max(1, dist + 1), 2.5)
                    seg.Rotation = math.deg(math.atan2(dy, dx))
                    seg.Visible = true
                else
                    seg.Visible = false
                end
            end
            minLbl.Text = "MIN " .. tostring(math_round(dataLo))
            avgLbl.Text = "AVG " .. tostring(math_round(sum / count))
            curLbl.Text = tostring(pts[count]) .. suffix
        end
        self._win._janitor:Add(lineCanvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(redraw))

        handle._redraw = redraw
        redraw()

        if type(opts.Feed) == "function" then
            local interval = math_clamp(opts.Interval or 0.5, 0.25, 2.0)
            self._win._janitor:Spawn(function()
                while not self._win._destroyed and card.Parent do
                    local subOk = (not self._subTab) or (self._tab and self._tab._activeSubTab == self._subTab)
                    if self._tab == self._win._activeTab and subOk and self._win.Visible then
                        local ok, v = pcall(opts.Feed)
                        if ok and type(v) == "number" then
                            handle:Push(v)
                        end
                    end
                    task_wait(interval)
                end
            end)
        end
    end)

    function handle:Push(val)
        local n = tonumber(val) or 0
        self.Value = n
        table_insert(self._points, n)
        if #self._points > maxPoints then
            table_remove(self._points, 1)
        end
        if self._mounted and self._redraw then
            self._redraw()
        end
    end

    return handle
end

function ContainerMixin:CreateKeyValueTable(opts)
    opts = opts or {}
    local rows = opts.Rows or {}
    local handle = RegisterElementHandle(self, opts, "KeyValueTable", rows)

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 6)
        if handle.Title ~= "" then
            CreateTitleDescBlock(self._win, stack, handle, 0)
        end

        local rowsHolder = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })
        UI.List(rowsHolder, Enum.FillDirection.Vertical, 4)

        local function renderRows(list)
            for _, c in ipairs(rowsHolder:GetChildren()) do
                if c:IsA("GuiObject") then c:Destroy() end
            end
            for i, entry in ipairs(list or {}) do
                local k = tostring(entry.Key or entry[1] or "Key")
                local v = tostring(entry.Value or entry[2] or "")
                local rBtn = UI.Create("TextButton", {
                    Size = UDim2_new(1, 0, 0, 28),
                    AutoButtonColor = false,
                    Text = "",
                    LayoutOrder = i,
                    ZIndex = 13,
                    Parent = rowsHolder,
                })
                UI.Corner(rBtn, 8)
                UI.Padding(rBtn, 0, 10, 0, 10)
                BindTheme(self._win, rBtn, { BackgroundColor3 = "SurfaceContainerLow" })

                local kLbl = UI.Create("TextLabel", {
                    Size = UDim2_new(0.45, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Font = self._win.FontMedium or Enum.Font.GothamMedium,
                    Text = k,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 14,
                    Parent = rBtn,
                })
                BindTheme(self._win, kLbl, { TextColor3 = "OnSurfaceVariant" })

                local vLbl = UI.Create("TextLabel", {
                    AnchorPoint = Vector2_new(1, 0),
                    Position = UDim2_fromScale(1, 0),
                    Size = UDim2_new(0.55, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Font = self._win.FontSemibold,
                    Text = v,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 14,
                    Parent = rBtn,
                })
                BindTheme(self._win, vLbl, { TextColor3 = "OnSurface" })

                rBtn.MouseButton1Click:Connect(function()
                    Env.SetClipboard(v)
                    self._win:Notify({ Title = T("Copied"), Content = k .. ": " .. v, Type = "Success", Duration = 2 })
                end)
            end
        end

        handle._syncUI = renderRows
        renderRows(handle.Value)
    end)

    function handle:SetRows(newRows)
        self:Set(newRows or {})
    end

    function handle:UpdateRow(key, newVal)
        local list = self.Value or {}
        local updated = false
        for _, entry in ipairs(list) do
            if entry.Key == key or entry[1] == key then
                if entry.Key ~= nil then entry.Value = newVal else entry[2] = newVal end
                updated = true
                break
            end
        end
        if not updated then
            table_insert(list, { Key = key, Value = newVal })
        end
        self:Set(list)
    end

    return handle
end

function ContainerMixin:CreateImageCarousel(opts)
    opts = opts or {}
    local images = opts.Images or {}
    local height = opts.Height or 170
    local viewSize = opts.Size or UDim2_new(opts.Width and 0 or 1, opts.Width or 0, 0, height)
    local scaleMode = (opts.ScaleType == "Crop" or opts.ScaleType == Enum.ScaleType.Crop) and Enum.ScaleType.Crop or Enum.ScaleType.Fit
    local handle = RegisterElementHandle(self, opts, "ImageCarousel", 1)

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)
        CreateTitleDescBlock(self._win, stack, handle, 0)

        local viewport = UI.Create("Frame", {
            Size = viewSize,
            ClipsDescendants = true,
            ZIndex = 12,
            Parent = stack,
        })
        handle._viewport = viewport
        UI.Corner(viewport, 10)
        BindTheme(self._win, viewport, { BackgroundColor3 = "SurfaceContainerLow" })
        if opts.AspectRatio then
            UI.Create("UIAspectRatioConstraint", {
                AspectRatio = opts.AspectRatio,
                Parent = viewport,
            })
        end

        local imgBtn = UI.Create("ImageButton", {
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            ScaleType = scaleMode,
            ZIndex = 12,
            Parent = viewport,
        })

        local captionLbl = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(0, 1),
            Position = UDim2_new(0, 10, 1, -8),
            Size = UDim2_new(1, -20, 0, 22),
            Font = self._win.FontSemibold,
            Text = "",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 0.35,
            ZIndex = 13,
            Parent = viewport,
        })
        UI.Corner(captionLbl, 6)
        UI.Padding(captionLbl, 0, 8, 0, 8)
        BindTheme(self._win, captionLbl, { BackgroundColor3 = "Surface", TextColor3 = "OnSurface" })

        local counterBadge = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_new(1, -10, 0, 10),
            Size = UDim2_fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            Font = Enum.Font.Code,
            Text = "1 / " .. tostring(math_max(1, #images)),
            TextSize = 11,
            BackgroundTransparency = 0.25,
            ZIndex = 14,
            Parent = viewport,
        })
        UI.Corner(counterBadge, 99)
        UI.Padding(counterBadge, 0, 9, 0, 9)
        BindTheme(self._win, counterBadge, { BackgroundColor3 = "Surface", TextColor3 = "OnSurface" })

        local function makeArrow(xScale, xOff, iconName, delta)
            local ab = UI.Create("TextButton", {
                AnchorPoint = Vector2_new(delta < 0 and 0 or 1, 0.5),
                Position = UDim2_new(xScale, xOff, 0.5, 0),
                Size = UDim2_fromOffset(32, 32),
                AutoButtonColor = false,
                Text = "",
                BackgroundTransparency = 0.16,
                ZIndex = 14,
                Parent = viewport,
            })
            UI.Corner(ab, 99)
            local ast = UI.Stroke(ab, nil, 1, 0.4)
            BindTheme(self._win, ab, { BackgroundColor3 = "SurfaceContainerHigh" })
            BindTheme(self._win, ast, { Color = "OutlineVariant" })
            local aic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(16, 16),
                BackgroundTransparency = 1,
                ZIndex = 15,
                Parent = ab,
            })
            BindTheme(self._win, aic, { ImageColor3 = "OnSurface" })
            Icons.Apply(aic, iconName)
            ab.MouseButton1Click:Connect(function()
                if #images == 0 then return end
                local nextIdx = ((handle.Value - 1 + delta) % #images) + 1
                handle:Set(nextIdx)
            end)
        end
        makeArrow(0, 8, "chevron-left", -1)
        makeArrow(1, -8, "chevron-right", 1)

        local dotsRow = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 14),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })
        UI.List(dotsRow, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

        local dots = {}
        for i = 1, #images do
            local dot = UI.Create("TextButton", {
                Size = UDim2_fromOffset(8, 8),
                AutoButtonColor = false,
                Text = "",
                ZIndex = 13,
                Parent = dotsRow,
            })
            UI.Corner(dot, 4)
            dot.MouseButton1Click:Connect(function()
                handle:Set(i)
            end)
            dots[i] = dot
        end

        local function sync(idx)
            if #images == 0 then return end
            local i = math_clamp(tonumber(idx) or 1, 1, #images)
            local item = images[i]
            local src = type(item) == "table" and (item.Image or item[1]) or item
            local cap = type(item) == "table" and (item.Title or item.Desc or "") or ""
            Icons.Apply(imgBtn, src)
            captionLbl.Text = cap
            captionLbl.Visible = cap ~= ""
            counterBadge.Text = tostring(i) .. " / " .. tostring(#images)
            for dIdx, d in ipairs(dots) do
                local active = (dIdx == i)
                TweenManager.Play(d, Tweens.Fast, {
                    Size = active and UDim2_fromOffset(18, 8) or UDim2_fromOffset(8, 8),
                    BackgroundColor3 = active and self._win.Theme.Primary or self._win.Theme.Outline,
                }, "dot")
            end
        end
        handle._syncUI = sync

        imgBtn.MouseButton1Click:Connect(function()
            if #images == 0 then return end
            ShowLightbox(self._win, images, handle.Value, handle.Title, function(newIdx)
                handle:Set(newIdx)
            end)
        end)
    end)

    function handle:SetSize(w, h)
        if typeof(w) == "UDim2" then
            viewSize = w
        else
            viewSize = UDim2_new(w and 0 or 1, w or 0, 0, h or height)
        end
        if self._viewport then
            self._viewport.Size = viewSize
        end
        return self
    end

    function handle:SetHeight(h)
        return self:SetSize(nil, h)
    end

    return handle
end

function ContainerMixin:CreateMusicPlayer(opts)
    opts = opts or {}
    local tracks = type(opts.Tracks) == "table" and opts.Tracks or {
        {
            Title = opts.Title or "Bad Apple!! feat. nomico",
            Artist = opts.Artist or opts.Album or "Alstroemeria Records",
            Duration = opts.Duration or 317,
            Cover = opts.Cover or "rbxassetid://4483362458",
            SoundId = opts.SoundId,
        },
    }
    local handle = RegisterElementHandle(self, opts, "MusicPlayer", 1)
    handle.Tracks = tracks
    handle.CurrentIndex = math_clamp(opts.StartIndex or 1, 1, math_max(1, #tracks))
    handle.Playing = opts.AutoPlay == true
    handle.Loop = opts.Loop == true
    handle.Volume = math_clamp(opts.Volume or 0.7, 0, 1)
    handle.Position = 0

    local win = self._win
    local soundObj = nil
    local playlistOpen = false

    local function formatTime(sec)
        sec = math_max(0, math_floor(tonumber(sec) or 0))
        local m = math_floor(sec / 60)
        local s = sec % 60
        return string_format("%d:%02d", m, s)
    end

    local function getCurrentTrack()
        return handle.Tracks[handle.CurrentIndex] or {
            Title = "No Track",
            Artist = "Unknown Artist",
            Duration = 180,
            Cover = "",
        }
    end

    local function ensureSound()
        if soundObj and soundObj.Parent then
            return soundObj
        end
        local ok, s = pcall(function()
            local snd = Instance.new("Sound")
            snd.Name = "LazySunsetMusicPlayer"
            snd.Volume = handle.Volume
            snd.Looped = handle.Loop
            snd.Parent = win.ScreenGui or GetService("SoundService")
            return snd
        end)
        if ok and s then
            soundObj = s
            win._janitor:Add(function()
                if soundObj then
                    pcall(function()
                        soundObj:Stop()
                        soundObj:Destroy()
                    end)
                    soundObj = nil
                end
            end)
            return soundObj
        end
        return nil
    end

    local function resolveSoundAsset(rawId)
        if not rawId or rawId == "" then
            return nil
        end
        if type(rawId) == "number" then
            return "rbxassetid://" .. tostring(rawId)
        end
        if type(rawId) == "string" then
            if string_sub(rawId, 1, 13) == "rbxassetid://" or string_sub(rawId, 1, 11) == "rbxthumb://" then
                return rawId
            end
            if Env.GetCustomAsset and (string_find(rawId, "%.mp3") or string_find(rawId, "%.ogg") or string_find(rawId, "%.wav") or string_find(rawId, "http")) then
                local custom = Env.GetCustomAsset(rawId)
                if custom then
                    return custom
                end
            end
            return rawId
        end
        return nil
    end

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local rootStack = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(rootStack, Enum.FillDirection.Vertical, 8)

        local stage = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 148),
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            ZIndex = 11,
            Parent = rootStack,
        })

        local vizBox = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 2, 0.5, 0),
            Size = UDim2_fromOffset(122, 122),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stage,
        })

        local glowRing = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(82, 82),
            BackgroundTransparency = 0.88,
            ZIndex = 12,
            Parent = vizBox,
        })
        UI.Corner(glowRing, 99)
        BindTheme(win, glowRing, { BackgroundColor3 = "Primary" })

        local coverRing = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(74, 74),
            ZIndex = 14,
            Parent = vizBox,
        })
        UI.Corner(coverRing, 99)
        local coverStroke = UI.Stroke(coverRing, nil, 1.5, 0.25)
        BindTheme(win, coverRing, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(win, coverStroke, { Color = "Primary" })

        local coverImg = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_new(1, -4, 1, -4),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 15,
            Parent = coverRing,
        })
        UI.Corner(coverImg, 99)

        local BAR_COUNT = 36
        local bars = {}
        local radius = 40
        for i = 1, BAR_COUNT do
            local angleDeg = (i - 1) * (360 / BAR_COUNT)
            local angleRad = math.rad(angleDeg - 90)
            local px = 61 + math.cos(angleRad) * radius
            local py = 61 + math.sin(angleRad) * radius
            local restWave = 4 + math_floor((0.5 + 0.5 * math.sin(i * 0.65)) * 8)
            local bar = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 1),
                Position = UDim2_fromOffset(px, py),
                Size = UDim2_fromOffset(3, restWave),
                Rotation = angleDeg,
                BorderSizePixel = 0,
                ZIndex = 13,
                Parent = vizBox,
            })
            UI.Corner(bar, 3)
            BindTheme(win, bar, { BackgroundColor3 = "Primary" })
            bars[i] = bar
        end

        local centerCol = UI.Create("Frame", {
            Position = UDim2_fromOffset(134, 2),
            Size = UDim2_new(1, -138, 1, -4),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stage,
        })

        local headerRow = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 36),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = centerCol,
        })

        local titleLbl = UI.Create("TextLabel", {
            Size = UDim2_new(1, -110, 0, 19),
            BackgroundTransparency = 1,
            Font = win.FontBold,
            Text = "",
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = headerRow,
        })
        BindTheme(win, titleLbl, { TextColor3 = "OnSurface" })

        local artistLbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(0, 19),
            Size = UDim2_new(1, -110, 0, 15),
            BackgroundTransparency = 1,
            Font = win.FontRegular,
            Text = "",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = headerRow,
        })
        BindTheme(win, artistLbl, { TextColor3 = "OnSurfaceVariant" })

        local headerRight = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(104, 26),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = headerRow,
        })
        UI.List(headerRight, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

        local statusPill = UI.Create("Frame", {
            Size = UDim2_fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            ZIndex = 14,
            Parent = headerRight,
        })
        UI.Corner(statusPill, 99)
        UI.Padding(statusPill, 0, 8, 0, 8)
        BindTheme(win, statusPill, { BackgroundColor3 = "SurfaceContainerHigh" })
        local stRow = UI.Create("Frame", {
            Size = UDim2_fromScale(0, 1),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            ZIndex = 15,
            Parent = statusPill,
        })
        UI.List(stRow, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
        local statusDot = UI.Create("Frame", {
            Size = UDim2_fromOffset(6, 6),
            BorderSizePixel = 0,
            ZIndex = 15,
            Parent = stRow,
        })
        UI.Corner(statusDot, 99)
        BindTheme(win, statusDot, { BackgroundColor3 = "OnSurfaceVariant" })
        local statusLbl = UI.Create("TextLabel", {
            Size = UDim2_fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = win.FontSemibold,
            Text = opts.SourceLabel or "Paused",
            TextSize = 10,
            ZIndex = 15,
            Parent = stRow,
        })
        BindTheme(win, statusLbl, { TextColor3 = "OnSurfaceVariant" })

        local listBtn = UI.Create("TextButton", {
            Size = UDim2_fromOffset(26, 26),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 14,
            Parent = headerRight,
        })
        UI.Corner(listBtn, 8)
        BindTheme(win, listBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        local listIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(14, 14),
            BackgroundTransparency = 1,
            ZIndex = 15,
            Parent = listBtn,
        })
        BindTheme(win, listIc, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(listIc, "list")

        local ctrlRow = UI.Create("Frame", {
            Position = UDim2_fromOffset(0, 40),
            Size = UDim2_new(1, 0, 0, 40),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = centerCol,
        })
        UI.List(ctrlRow, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

        handle.Shuffle = opts.Shuffle == true

        local function makeIconBtn(sz, iconName, isPrimary)
            local b = UI.Create("TextButton", {
                Size = UDim2_fromOffset(sz, sz),
                AutoButtonColor = false,
                BackgroundTransparency = isPrimary and 0 or 1,
                Text = "",
                ZIndex = 14,
                Parent = ctrlRow,
            })
            UI.Corner(b, 99)
            if isPrimary then
                BindTheme(win, b, { BackgroundColor3 = "Primary" })
            else
                BindTheme(win, b, { BackgroundColor3 = "SurfaceContainerHigh" })
            end
            local bScale = UI.Create("UIScale", { Scale = 1, Parent = b })
            local ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(isPrimary and 18 or 15, isPrimary and 18 or 15),
                BackgroundTransparency = 1,
                ZIndex = 15,
                Parent = b,
            })
            BindTheme(win, ic, { ImageColor3 = isPrimary and "OnPrimary" or "OnSurfaceVariant" })
            Icons.Apply(ic, iconName)

            b.MouseEnter:Connect(function()
                TweenManager.Play(bScale, Tweens.Expressive, { Scale = isPrimary and 1.08 or 1.12 }, "mp_hover")
                if not isPrimary then
                    TweenManager.Play(b, Tweens.Instant, { BackgroundTransparency = 0.5 }, "mp_bg")
                end
            end)
            b.MouseLeave:Connect(function()
                TweenManager.Play(bScale, Tweens.Fast, { Scale = 1 }, "mp_hover")
                if not isPrimary then
                    TweenManager.Play(b, Tweens.Instant, { BackgroundTransparency = 1 }, "mp_bg")
                end
            end)
            b.MouseButton1Down:Connect(function()
                TweenManager.Play(bScale, Tweens.Instant, { Scale = 0.92 }, "mp_hover")
            end)
            b.MouseButton1Up:Connect(function()
                TweenManager.Play(bScale, Tweens.Expressive, { Scale = isPrimary and 1.08 or 1.12 }, "mp_hover")
            end)
            return b, ic
        end

        local shufBtn, shufIc = makeIconBtn(28, "shuffle", false)
        local prevBtn, prevIc = makeIconBtn(30, "skip-back", false)
        local playBtn, playIc = makeIconBtn(38, handle.Playing and "pause" or "play", true)
        local nextBtn, nextIc = makeIconBtn(30, "skip-forward", false)
        local loopBtn, loopIc = makeIconBtn(28, "repeat", false)
        prevIc.ImageColor3 = win.Theme.OnSurface
        nextIc.ImageColor3 = win.Theme.OnSurface

        local scrubRow = UI.Create("Frame", {
            Position = UDim2_fromOffset(0, 86),
            Size = UDim2_new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = centerCol,
        })

        local curTimeLbl = UI.Create("TextLabel", {
            Size = UDim2_fromOffset(34, 22),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = "0:00",
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 13,
            Parent = scrubRow,
        })
        BindTheme(win, curTimeLbl, { TextColor3 = "OnSurfaceVariant" })

        local durTimeLbl = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_new(1, 0, 0, 0),
            Size = UDim2_fromOffset(34, 22),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = "0:00",
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 13,
            Parent = scrubRow,
        })
        BindTheme(win, durTimeLbl, { TextColor3 = "OnSurfaceVariant" })

        local scrubHit = UI.Create("TextButton", {
            Position = UDim2_fromOffset(38, 0),
            Size = UDim2_new(1, -76, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 14,
            Parent = scrubRow,
        })
        local scrubTrack = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 0, 0.5, 0),
            Size = UDim2_new(1, 0, 0, 4),
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = scrubHit,
        })
        UI.Corner(scrubTrack, 3)
        BindTheme(win, scrubTrack, { BackgroundColor3 = "SurfaceContainerHigh" })

        local scrubFill = UI.Create("Frame", {
            Size = UDim2_fromScale(0, 1),
            BorderSizePixel = 0,
            ZIndex = 15,
            Parent = scrubTrack,
        })
        UI.Corner(scrubFill, 3)
        BindTheme(win, scrubFill, { BackgroundColor3 = "Primary" })

        local scrubThumb = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0, 0.5),
            Size = UDim2_fromOffset(10, 10),
            BorderSizePixel = 0,
            ZIndex = 16,
            Parent = scrubTrack,
        })
        UI.Corner(scrubThumb, 99)
        BindTheme(win, scrubThumb, { BackgroundColor3 = "OnSurface" })

        scrubHit.MouseEnter:Connect(function()
            TweenManager.Play(scrubThumb, Tweens.Expressive, { Size = UDim2_fromOffset(14, 14) }, "scrub_knob")
        end)
        scrubHit.MouseLeave:Connect(function()
            TweenManager.Play(scrubThumb, Tweens.Fast, { Size = UDim2_fromOffset(10, 10) }, "scrub_knob")
        end)

        local volRow = UI.Create("Frame", {
            Position = UDim2_fromOffset(0, 114),
            Size = UDim2_new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = centerCol,
        })

        local muteBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 0, 0.5, 0),
            Size = UDim2_fromOffset(24, 24),
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 14,
            Parent = volRow,
        })
        UI.Corner(muteBtn, 6)
        local volIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(15, 15),
            BackgroundTransparency = 1,
            ZIndex = 15,
            Parent = muteBtn,
        })
        BindTheme(win, volIc, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(volIc, handle.Volume > 0 and "volume-2" or "volume-x")

        local volHit = UI.Create("TextButton", {
            Position = UDim2_fromOffset(28, 0),
            Size = UDim2_new(1, -68, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 14,
            Parent = volRow,
        })
        local volTrack = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 0, 0.5, 0),
            Size = UDim2_new(1, 0, 0, 4),
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = volHit,
        })
        UI.Corner(volTrack, 3)
        BindTheme(win, volTrack, { BackgroundColor3 = "SurfaceContainerHigh" })

        local volFill = UI.Create("Frame", {
            Size = UDim2_fromScale(handle.Volume, 1),
            BorderSizePixel = 0,
            ZIndex = 15,
            Parent = volTrack,
        })
        UI.Corner(volFill, 3)
        BindTheme(win, volFill, { BackgroundColor3 = "Primary" })

        local volThumb = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(handle.Volume, 0.5),
            Size = UDim2_fromOffset(10, 10),
            BorderSizePixel = 0,
            ZIndex = 16,
            Parent = volTrack,
        })
        UI.Corner(volThumb, 99)
        BindTheme(win, volThumb, { BackgroundColor3 = "OnSurface" })

        volHit.MouseEnter:Connect(function()
            TweenManager.Play(volThumb, Tweens.Expressive, { Size = UDim2_fromOffset(14, 14) }, "vol_knob")
        end)
        volHit.MouseLeave:Connect(function()
            TweenManager.Play(volThumb, Tweens.Fast, { Size = UDim2_fromOffset(10, 10) }, "vol_knob")
        end)

        local volPctLbl = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(36, 20),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = tostring(math_floor(handle.Volume * 100)) .. "%",
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 13,
            Parent = volRow,
        })
        BindTheme(win, volPctLbl, { TextColor3 = "OnSurfaceVariant" })

        local playlistFrame = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Visible = false,
            LayoutOrder = 2,
            ZIndex = 12,
            Parent = rootStack,
        })
        UI.List(playlistFrame, Enum.FillDirection.Vertical, 5)
        local plScale = UI.Create("UIScale", { Scale = 1, Parent = playlistFrame })

        local playlistRows = {}
        local function rebuildPlaylist(animateIn)
            for _, r in ipairs(playlistRows) do r:Destroy() end
            table_clear(playlistRows)

            local qHdr = UI.Create("Frame", {
                Size = UDim2_new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                LayoutOrder = 0,
                ZIndex = 13,
                Parent = playlistFrame,
            })
            local qTitle = UI.Create("TextLabel", {
                Position = UDim2_fromOffset(4, 0),
                Size = UDim2_new(1, -8, 1, 0),
                BackgroundTransparency = 1,
                Font = win.FontBold,
                Text = "UP NEXT  •  " .. tostring(#handle.Tracks) .. " TRACKS",
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 13,
                Parent = qHdr,
            })
            BindTheme(win, qTitle, { TextColor3 = "OnSurfaceVariant" })
            table_insert(playlistRows, qHdr)

            for idx, tr in ipairs(handle.Tracks) do
                local active = (idx == handle.CurrentIndex)
                local rowBtn = UI.Create("TextButton", {
                    Size = UDim2_new(1, 0, 0, 40),
                    AutoButtonColor = false,
                    BackgroundTransparency = active and 0.12 or 0.35,
                    Text = "",
                    LayoutOrder = idx,
                    ZIndex = 13,
                    Parent = playlistFrame,
                })
                UI.Corner(rowBtn, 9)
                local rStroke = UI.Stroke(rowBtn, nil, 1, active and 0.35 or 0.72)
                BindTheme(win, rowBtn, { BackgroundColor3 = active and "PrimaryContainer" or "SurfaceContainerHigh" })
                BindTheme(win, rStroke, { Color = active and "Primary" or "OutlineVariant" })

                local activeBar = UI.Create("Frame", {
                    AnchorPoint = Vector2_new(0, 0.5),
                    Position = UDim2_new(0, 5, 0.5, 0),
                    Size = UDim2_fromOffset(3, active and 18 or 0),
                    BorderSizePixel = 0,
                    Visible = active,
                    ZIndex = 15,
                    Parent = rowBtn,
                })
                UI.Corner(activeBar, 2)
                BindTheme(win, activeBar, { BackgroundColor3 = "Primary" })

                local thumb = UI.Create("ImageLabel", {
                    AnchorPoint = Vector2_new(0, 0.5),
                    Position = UDim2_new(0, active and 13 or 8, 0.5, 0),
                    Size = UDim2_fromOffset(28, 28),
                    BackgroundTransparency = 0.2,
                    ScaleType = Enum.ScaleType.Crop,
                    ZIndex = 14,
                    Parent = rowBtn,
                })
                UI.Corner(thumb, 6)
                BindTheme(win, thumb, { BackgroundColor3 = "SurfaceContainer" })
                Icons.Apply(thumb, tr.Cover or "music")

                local textX = active and 49 or 44
                local rTitle = UI.Create("TextLabel", {
                    Position = UDim2_fromOffset(textX, 5),
                    Size = UDim2_new(1, -(textX + 46), 0, 16),
                    BackgroundTransparency = 1,
                    Font = active and win.FontBold or win.FontSemibold,
                    Text = tr.Title or "Track",
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 14,
                    Parent = rowBtn,
                })
                BindTheme(win, rTitle, { TextColor3 = active and "OnPrimaryContainer" or "OnSurface" })

                local rArtist = UI.Create("TextLabel", {
                    Position = UDim2_fromOffset(textX, 21),
                    Size = UDim2_new(1, -(textX + 46), 0, 13),
                    BackgroundTransparency = 1,
                    Font = win.FontRegular,
                    Text = tr.Artist or "Unknown Artist",
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 14,
                    Parent = rowBtn,
                })
                BindTheme(win, rArtist, { TextColor3 = "OnSurfaceVariant" })

                local dLbl = UI.Create("TextLabel", {
                    AnchorPoint = Vector2_new(1, 0.5),
                    Position = UDim2_new(1, -10, 0.5, 0),
                    Size = UDim2_fromOffset(38, 20),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Code,
                    Text = formatTime(tr.Duration or 180),
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    ZIndex = 14,
                    Parent = rowBtn,
                })
                BindTheme(win, dLbl, { TextColor3 = active and "Primary" or "OnSurfaceVariant" })

                rowBtn.MouseEnter:Connect(function()
                    TweenManager.Play(rowBtn, Tweens.Instant, { BackgroundTransparency = active and 0.04 or 0.12 }, "pl_row")
                    TweenManager.Play(rStroke, Tweens.Instant, { Transparency = active and 0.2 or 0.45 }, "pl_stroke")
                    TweenManager.Play(thumb, Tweens.Fast, { Size = UDim2_fromOffset(30, 30) }, "pl_thumb")
                end)
                rowBtn.MouseLeave:Connect(function()
                    TweenManager.Play(rowBtn, Tweens.Instant, { BackgroundTransparency = active and 0.12 or 0.35 }, "pl_row")
                    TweenManager.Play(rStroke, Tweens.Instant, { Transparency = active and 0.35 or 0.72 }, "pl_stroke")
                    TweenManager.Play(thumb, Tweens.Fast, { Size = UDim2_fromOffset(28, 28) }, "pl_thumb")
                end)

                if animateIn then
                    rowBtn.BackgroundTransparency = 1
                    TweenManager.Play(rowBtn, Tweens.Fast, { BackgroundTransparency = active and 0.12 or 0.35 }, "pl_in_" .. idx)
                end

                rowBtn.MouseButton1Click:Connect(function()
                    handle:SetTrack(idx, true)
                end)
                table_insert(playlistRows, rowBtn)
            end
        end

        local function syncTrackVisuals()
            local tr = getCurrentTrack()
            titleLbl.Text = tr.Title or "Unknown Track"
            artistLbl.Text = tr.Artist or "Unknown Artist"
            local dur = (soundObj and soundObj.IsLoaded and soundObj.TimeLength > 0) and soundObj.TimeLength or (tr.Duration or 180)
            durTimeLbl.Text = formatTime(dur)
            curTimeLbl.Text = formatTime(handle.Position)
            local ratio = dur > 0 and math_clamp(handle.Position / dur, 0, 1) or 0
            scrubFill.Size = UDim2_fromScale(ratio, 1)
            scrubThumb.Position = UDim2_fromScale(ratio, 0.5)
            Icons.Apply(coverImg, tr.Cover or "music")
            Icons.Apply(playIc, handle.Playing and "pause" or "play")
            Icons.Apply(volIc, handle.Volume > 0 and "volume-2" or "volume-x")
            volFill.Size = UDim2_fromScale(handle.Volume, 1)
            volThumb.Position = UDim2_fromScale(handle.Volume, 0.5)
            volPctLbl.Text = tostring(math_floor(handle.Volume * 100)) .. "%"
            TweenManager.Play(loopIc, Tweens.Instant, { ImageColor3 = handle.Loop and win.Theme.Primary or win.Theme.OnSurfaceVariant }, "mp_loop")
            TweenManager.Play(shufIc, Tweens.Instant, { ImageColor3 = handle.Shuffle and win.Theme.Primary or win.Theme.OnSurfaceVariant }, "mp_shuf")
            TweenManager.Play(statusDot, Tweens.Fast, { BackgroundColor3 = handle.Playing and win.Theme.Success or win.Theme.OnSurfaceVariant }, "mp_dot")
            statusLbl.Text = handle.Playing and "Playing" or (opts.SourceLabel or "Paused")
            TweenManager.Play(glowRing, Tweens.Smooth, { BackgroundTransparency = handle.Playing and 0.80 or 0.90 }, "mp_glow")
            if playlistOpen then
                rebuildPlaylist()
            end
        end

        local function loadCurrentSound(autoStart)
            local tr = getCurrentTrack()
            local asset = resolveSoundAsset(tr.SoundId)
            if asset then
                local s = ensureSound()
                if s then
                    s.SoundId = asset
                    s.TimePosition = 0
                    s.Volume = handle.Volume
                    s.Looped = handle.Loop
                    if autoStart then
                        pcall(function() s:Play() end)
                    else
                        pcall(function() s:Pause() end)
                    end
                end
            elseif soundObj then
                pcall(function() soundObj:Stop() end)
            end
        end

        function handle:Play()
            self.Playing = true
            local tr = getCurrentTrack()
            if tr.SoundId then
                local s = ensureSound()
                if s and (s.SoundId == "" or s.SoundId ~= resolveSoundAsset(tr.SoundId)) then
                    loadCurrentSound(true)
                elseif s then
                    pcall(function() s:Resume() end)
                end
            end
            syncTrackVisuals()
            if type(opts.OnPlay) == "function" then task_spawn(opts.OnPlay, tr, self.CurrentIndex) end
            return self
        end

        function handle:Pause()
            self.Playing = false
            if soundObj then
                pcall(function() soundObj:Pause() end)
            end
            for i = 1, BAR_COUNT do
                local restWave = 4 + math_floor((0.5 + 0.5 * math.sin(i * 0.65)) * 8)
                TweenManager.Play(bars[i], Tweens.Fast, { Size = UDim2_fromOffset(3, restWave) }, "viz_" .. i)
            end
            syncTrackVisuals()
            if type(opts.OnPause) == "function" then task_spawn(opts.OnPause, getCurrentTrack(), self.CurrentIndex) end
            return self
        end

        function handle:Toggle()
            if self.Playing then return self:Pause() else return self:Play() end
        end

        function handle:SetTrack(idx, autoPlay)
            if #self.Tracks == 0 then return self end
            self.CurrentIndex = ((idx - 1) % #self.Tracks) + 1
            self.Position = 0
            local shouldPlay = autoPlay ~= nil and autoPlay or self.Playing
            self.Playing = shouldPlay
            loadCurrentSound(shouldPlay)
            syncTrackVisuals()
            if type(opts.OnTrackChanged) == "function" then task_spawn(opts.OnTrackChanged, getCurrentTrack(), self.CurrentIndex) end
            return self
        end

        function handle:Next()
            if self.Shuffle and #self.Tracks > 1 then
                local nextIdx = self.CurrentIndex
                for _ = 1, 4 do
                    local r = math.random(1, #self.Tracks)
                    if r ~= self.CurrentIndex then nextIdx = r break end
                end
                return self:SetTrack(nextIdx, self.Playing)
            end
            return self:SetTrack(self.CurrentIndex + 1, self.Playing)
        end

        function handle:Prev()
            if self.Position > 4 then
                return self:Seek(0)
            end
            return self:SetTrack(self.CurrentIndex - 1, self.Playing)
        end

        function handle:Seek(sec)
            local tr = getCurrentTrack()
            local dur = (soundObj and soundObj.IsLoaded and soundObj.TimeLength > 0) and soundObj.TimeLength or (tr.Duration or 180)
            self.Position = math_clamp(tonumber(sec) or 0, 0, dur)
            if soundObj and soundObj.IsLoaded then
                pcall(function() soundObj.TimePosition = self.Position end)
            end
            syncTrackVisuals()
            return self
        end

        function handle:SetVolume(vol)
            self.Volume = math_clamp(tonumber(vol) or 0.7, 0, 1)
            if soundObj then soundObj.Volume = self.Volume end
            syncTrackVisuals()
            return self
        end

        function handle:AddTrack(trackTbl)
            if type(trackTbl) == "table" then
                table_insert(self.Tracks, trackTbl)
                if playlistOpen then rebuildPlaylist() end
            end
            return self
        end

        playBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            handle:Toggle()
        end)
        nextBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            handle:Next()
        end)
        prevBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            handle:Prev()
        end)
        loopBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            handle.Loop = not handle.Loop
            if soundObj then soundObj.Looped = handle.Loop end
            syncTrackVisuals()
        end)
        shufBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            handle.Shuffle = not handle.Shuffle
            syncTrackVisuals()
        end)
        listBtn.MouseButton1Click:Connect(function()
            playlistOpen = not playlistOpen
            TweenManager.Play(listIc, Tweens.Instant, { ImageColor3 = playlistOpen and win.Theme.Primary or win.Theme.OnSurfaceVariant }, "mp_list")
            if playlistOpen then
                playlistFrame.Visible = true
                plScale.Scale = 0.95
                rebuildPlaylist(true)
                TweenManager.Play(plScale, Tweens.Expressive, { Scale = 1 }, "mp_pl_scale")
            else
                TweenManager.Play(plScale, Tweens.Instant, { Scale = 0.96 }, "mp_pl_scale")
                task_delay(0.09, function()
                    if not playlistOpen and playlistFrame.Parent then
                        playlistFrame.Visible = false
                    end
                end)
            end
        end)
        local lastNonZeroVol = handle.Volume > 0 and handle.Volume or 0.75
        muteBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            if handle.Volume > 0 then
                lastNonZeroVol = handle.Volume
                handle:SetVolume(0)
            else
                handle:SetVolume(lastNonZeroVol)
            end
        end)

        local volDragging = false
        local function setVolFromX(px)
            local w = volTrack.AbsoluteSize.X
            if w <= 0 then return end
            local ratio = math_clamp((px - volTrack.AbsolutePosition.X) / w, 0, 1)
            handle:SetVolume(ratio)
        end
        volHit.InputBegan:Connect(function(inp)
            if handle.Locked then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                volDragging = true
                setVolFromX(UI.GetPointerPos(inp))
            end
        end)
        win._janitor:Add(UserInputService.InputChanged:Connect(function(inp)
            if volDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                setVolFromX(UI.GetPointerPos(inp))
            end
        end))
        win._janitor:Add(UserInputService.InputEnded:Connect(function(inp)
            if volDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                volDragging = false
            end
        end))

        local scrubbing = false
        local function scrubFromX(px)
            local w = scrubTrack.AbsoluteSize.X
            if w <= 0 then return end
            local ratio = math_clamp((px - scrubTrack.AbsolutePosition.X) / w, 0, 1)
            local tr = getCurrentTrack()
            local dur = (soundObj and soundObj.IsLoaded and soundObj.TimeLength > 0) and soundObj.TimeLength or (tr.Duration or 180)
            handle:Seek(ratio * dur)
        end
        scrubHit.InputBegan:Connect(function(inp)
            if handle.Locked then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                scrubbing = true
                scrubFromX(UI.GetPointerPos(inp))
            end
        end)
        win._janitor:Add(UserInputService.InputChanged:Connect(function(inp)
            if scrubbing and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                scrubFromX(UI.GetPointerPos(inp))
            end
        end))
        win._janitor:Add(UserInputService.InputEnded:Connect(function(inp)
            if scrubbing and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                scrubbing = false
            end
        end))

        local vizAccum, timeAccum, phase, avgLoud, smoothBeat = 0, 0, 0, 60, 0
        win._janitor:Add(RunService.Heartbeat:Connect(function(dt)
            if win._destroyed or not handle.Playing or not card.Visible or not win.Visible then
                return
            end
            phase = phase + dt * 5.2
            vizAccum = vizAccum + dt
            timeAccum = timeAccum + dt

            if vizAccum >= 0.033 then
                local step = vizAccum
                vizAccum = 0
                local rawLoud = (soundObj and soundObj.IsPlaying) and soundObj.PlaybackLoudness or 0
                if rawLoud > 0 then
                    avgLoud = avgLoud * 0.88 + rawLoud * 0.12
                    local spike = math_clamp((rawLoud - avgLoud) / math_max(32, avgLoud), 0, 1.35)
                    smoothBeat = math_max(spike, smoothBeat * 0.78)
                else
                    smoothBeat = smoothBeat * 0.82
                end
                local loudness = rawLoud > 0 and math_clamp(rawLoud / 360, 0.08, 1) or 0.35

                if opts.SpinCover ~= false then
                    coverImg.Rotation = (coverImg.Rotation + step * (24 + smoothBeat * 36)) % 360
                end

                for i = 1, BAR_COUNT do
                    local bandMod = 0.55 + 0.45 * math.sin(phase * 1.3 + i * 0.62)
                    local energy = math_clamp(loudness * 0.75 + smoothBeat * 0.55, 0.08, 1.25)
                    local h = 4 + math_floor(bandMod * energy * 18)
                    bars[i].Size = UDim2_fromOffset(3, h)
                end

                local ringSz = 74 + math_floor(smoothBeat * 6)
                coverRing.Size = UDim2_fromOffset(ringSz, ringSz)
                coverStroke.Transparency = math_clamp(0.32 - smoothBeat * 0.25, 0.04, 0.5)
                local pulse = 82 + math_floor(loudness * 8 + smoothBeat * 18)
                glowRing.Size = UDim2_fromOffset(pulse, pulse)
                glowRing.BackgroundTransparency = math_clamp(0.86 - smoothBeat * 0.18, 0.58, 0.92)
            end

            if timeAccum >= 0.25 then
                local elapsed = timeAccum
                timeAccum = 0
                local tr = getCurrentTrack()
                local dur = (soundObj and soundObj.IsLoaded and soundObj.TimeLength > 0) and soundObj.TimeLength or (tr.Duration or 180)
                if soundObj and soundObj.IsPlaying then
                    handle.Position = soundObj.TimePosition
                elseif not scrubbing then
                    handle.Position = handle.Position + elapsed
                end
                if handle.Position >= dur then
                    if handle.Loop then
                        handle:Seek(0)
                    else
                        handle:Next()
                        return
                    end
                end
                curTimeLbl.Text = formatTime(handle.Position)
                durTimeLbl.Text = formatTime(dur)
                local ratio = dur > 0 and math_clamp(handle.Position / dur, 0, 1) or 0
                scrubFill.Size = UDim2_fromScale(ratio, 1)
                scrubThumb.Position = UDim2_fromScale(ratio, 0.5)
            end
        end))

        loadCurrentSound(handle.Playing)
        syncTrackVisuals()
    end)

    return handle
end

function ContainerMixin:CreateDatepicker(opts)
    opts = opts or {}
    local now = os.date("*t")
    local def = type(opts.Value) == "table" and opts.Value or { year = opts.Year or now.year, month = opts.Month or now.month, day = opts.Day or now.day }
    local handle = RegisterElementHandle(self, opts, "Datepicker", def)
    local win = self._win

    local MONTH_NAMES = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }
    local WEEK_DAYS = { "Mo", "Tu", "We", "Th", "Fr", "Sa", "Su" }

    local function fmtDate(d)
        if type(d) ~= "table" then return "YYYY-MM-DD" end
        return string_format("%04d-%02d-%02d", d.year or 2026, d.month or 1, d.day or 1)
    end

    local function daysInMonth(y, m)
        local t = os.time({ year = (m == 12 and y + 1 or y), month = (m == 12 and 1 or m + 1), day = 0 })
        return tonumber(os.date("%d", t)) or 30
    end

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(win, card, handle, 146)

        local dateBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(136, 30),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(dateBtn, 8)
        local dStroke = UI.Stroke(dateBtn, nil, 1, 0.45)
        BindTheme(win, dateBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(win, dStroke, { Color = "OutlineVariant" })

        local calIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 9, 0.5, 0),
            Size = UDim2_fromOffset(14, 14),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = dateBtn,
        })
        BindTheme(win, calIc, { ImageColor3 = "Primary" })
        Icons.Apply(calIc, "calendar")

        local dateLbl = UI.Create("TextLabel", {
            Position = UDim2_fromOffset(28, 0),
            Size = UDim2_new(1, -36, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = fmtDate(handle.Value),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 14,
            Parent = dateBtn,
        })
        BindTheme(win, dateLbl, { TextColor3 = "OnSurface" })

        handle._syncUI = function(v)
            dateLbl.Text = fmtDate(v)
        end

        dateBtn.MouseEnter:Connect(function()
            TweenManager.Play(dStroke, Tweens.Instant, { Color = win.Theme.Primary, Transparency = 0.2 }, "dp_hv")
        end)
        dateBtn.MouseLeave:Connect(function()
            TweenManager.Play(dStroke, Tweens.Instant, { Color = win.Theme.OutlineVariant, Transparency = 0.45 }, "dp_hv")
        end)

        dateBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            if win._activeDropdownClose then win._activeDropdownClose() end
            local portal = win._dropdownPortal
            portal.Visible = true

            local viewY = (handle.Value and handle.Value.year) or now.year
            local viewM = (handle.Value and handle.Value.month) or now.month

            local absPos = dateBtn.AbsolutePosition
            local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2_new(1280, 720)
            local popW, popH = 246, 266
            local px = math_clamp(absPos.X - popW + 136, 10, vp.X - popW - 10)
            local py = absPos.Y + 36
            if py + popH > vp.Y - 12 then py = math_max(12, absPos.Y - popH - 6) end

            local pop = UI.Create("Frame", {
                Position = UDim2_fromOffset(px, py),
                Size = UDim2_fromOffset(popW, popH),
                ZIndex = 115,
                Parent = portal,
            })
            UI.Corner(pop, 12)
            local pStroke = UI.Stroke(pop, nil, 1, 0.25)
            AttachSurfaceStyle(win, pop, pStroke, "SurfaceContainerHigh", 0)
            UI.Padding(pop, 10, 10, 10, 10)
            local pScale = UI.Create("UIScale", { Scale = 0.94, Parent = pop })
            TweenManager.Play(pScale, Tweens.Expressive, { Scale = 1 }, "dp_open")

            local hdr = UI.Create("Frame", {
                Size = UDim2_new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                ZIndex = 116,
                Parent = pop,
            })

            local monthLbl = UI.Create("TextLabel", {
                Size = UDim2_new(1, -60, 1, 0),
                BackgroundTransparency = 1,
                Font = win.FontSemibold,
                Text = "",
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 116,
                Parent = hdr,
            })
            BindTheme(win, monthLbl, { TextColor3 = "OnSurface" })

            local function makeNavBtn(xOff, iconName, onClick)
                local nb = UI.Create("TextButton", {
                    AnchorPoint = Vector2_new(1, 0.5),
                    Position = UDim2_new(1, xOff, 0.5, 0),
                    Size = UDim2_fromOffset(24, 24),
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 117,
                    Parent = hdr,
                })
                UI.Corner(nb, 6)
                BindTheme(win, nb, { BackgroundColor3 = "SurfaceContainer" })
                local nic = UI.Create("ImageLabel", {
                    AnchorPoint = Vector2_new(0.5, 0.5),
                    Position = UDim2_fromScale(0.5, 0.5),
                    Size = UDim2_fromOffset(14, 14),
                    BackgroundTransparency = 1,
                    ZIndex = 118,
                    Parent = nb,
                })
                BindTheme(win, nic, { ImageColor3 = "OnSurface" })
                Icons.Apply(nic, iconName)
                nb.MouseButton1Click:Connect(onClick)
            end

            local grid = UI.Create("Frame", {
                Position = UDim2_fromOffset(0, 32),
                Size = UDim2_new(1, 0, 0, 182),
                BackgroundTransparency = 1,
                ZIndex = 116,
                Parent = pop,
            })
            UI.Create("UIGridLayout", {
                CellSize = UDim2_fromOffset(30, 24),
                CellPadding = UDim2_fromOffset(2, 2),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = grid,
            })

            local function closeCal()
                if pop and pop.Parent then pop:Destroy() end
                portal.Visible = false
                win._activeDropdownClose = nil
            end
            win._activeDropdownClose = closeCal

            local cells = {}
            local function renderCal()
                for _, c in ipairs(cells) do c:Destroy() end
                table_clear(cells)
                monthLbl.Text = (MONTH_NAMES[viewM] or "") .. " " .. tostring(viewY)
                local ord = 0
                for _, wd in ipairs(WEEK_DAYS) do
                    ord = ord + 1
                    local wl = UI.Create("TextLabel", {
                        BackgroundTransparency = 1,
                        Font = win.FontBold,
                        Text = wd,
                        TextSize = 10,
                        LayoutOrder = ord,
                        ZIndex = 117,
                        Parent = grid,
                    })
                    BindTheme(win, wl, { TextColor3 = "OnSurfaceVariant" })
                    table_insert(cells, wl)
                end
                local firstWday = tonumber(os.date("*t", os.time({ year = viewY, month = viewM, day = 1 })).wday) or 1
                local offset = (firstWday + 5) % 7
                for _ = 1, offset do
                    ord = ord + 1
                    local sp = UI.Create("Frame", { BackgroundTransparency = 1, LayoutOrder = ord, Parent = grid })
                    table_insert(cells, sp)
                end
                local total = daysInMonth(viewY, viewM)
                for day = 1, total do
                    ord = ord + 1
                    local sel = handle.Value and handle.Value.year == viewY and handle.Value.month == viewM and handle.Value.day == day
                    local db = UI.Create("TextButton", {
                        AutoButtonColor = false,
                        BackgroundTransparency = sel and 0 or 0.55,
                        Font = sel and win.FontBold or win.FontRegular,
                        Text = tostring(day),
                        TextSize = 11,
                        LayoutOrder = ord,
                        ZIndex = 117,
                        Parent = grid,
                    })
                    UI.Corner(db, 6)
                    BindTheme(win, db, {
                        BackgroundColor3 = sel and "Primary" or "SurfaceContainer",
                        TextColor3 = sel and "OnPrimary" or "OnSurface",
                    })
                    db.MouseButton1Click:Connect(function()
                        handle:Set({ year = viewY, month = viewM, day = day })
                        closeCal()
                    end)
                    table_insert(cells, db)
                end
            end

            makeNavBtn(-28, "chevron-left", function()
                viewM = viewM - 1
                if viewM < 1 then viewM = 12; viewY = viewY - 1 end
                renderCal()
            end)
            makeNavBtn(0, "chevron-right", function()
                viewM = viewM + 1
                if viewM > 12 then viewM = 1; viewY = viewY + 1 end
                renderCal()
            end)

            local todayBtn = UI.Create("TextButton", {
                AnchorPoint = Vector2_new(0, 1),
                Position = UDim2_fromScale(0, 1),
                Size = UDim2_new(1, 0, 0, 26),
                AutoButtonColor = false,
                Font = win.FontSemibold,
                Text = "Today  (" .. fmtDate(now) .. ")",
                TextSize = 11,
                ZIndex = 117,
                Parent = pop,
            })
            UI.Corner(todayBtn, 7)
            BindTheme(win, todayBtn, { BackgroundColor3 = "PrimaryContainer", TextColor3 = "OnPrimaryContainer" })
            todayBtn.MouseButton1Click:Connect(function()
                handle:Set({ year = now.year, month = now.month, day = now.day })
                closeCal()
            end)

            renderCal()
        end)
    end)

    return handle
end

function ContainerMixin:CreateLink(opts)
    opts = opts or {}
    local url = opts.Url or opts.URL or opts.Link or "https://github.com/JustASocial/lazy-sunset"
    opts.Desc = opts.Desc or url
    opts.Icon = opts.Icon or "globe"
    local handle = RegisterElementHandle(self, opts, "Link", url)
    local win = self._win

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(win, card, handle, 74)

        local actRow = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(66, 28),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = card,
        })
        UI.List(actRow, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

        local function makeLinkBtn(iconName, isPrimary)
            local b = UI.Create("TextButton", {
                Size = UDim2_fromOffset(28, 28),
                AutoButtonColor = false,
                Text = "",
                ZIndex = 14,
                Parent = actRow,
            })
            UI.Corner(b, 8)
            local st = UI.Stroke(b, nil, 1, isPrimary and 1 or 0.45)
            BindTheme(win, b, { BackgroundColor3 = isPrimary and "PrimaryContainer" or "SurfaceContainerHigh" })
            BindTheme(win, st, { Color = "OutlineVariant" })
            local ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(14, 14),
                BackgroundTransparency = 1,
                ZIndex = 15,
                Parent = b,
            })
            BindTheme(win, ic, { ImageColor3 = isPrimary and "Primary" or "OnSurface" })
            Icons.Apply(ic, iconName)
            return b, ic
        end

        local copyBtn, copyIc = makeLinkBtn("copy", false)
        local openBtn = makeLinkBtn("external-link", true)

        copyBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            Env.SetClipboard(tostring(handle.Value or ""))
            Icons.Apply(copyIc, "check")
            TweenManager.Play(copyIc, Tweens.Instant, { ImageColor3 = win.Theme.Success }, "lnk_cp")
            win:Notify({ Title = T("Copied"), Content = tostring(handle.Value or ""), Type = "Success", Duration = 2 })
            task_delay(1.2, function()
                if copyBtn.Parent then
                    Icons.Apply(copyIc, "copy")
                    TweenManager.Play(copyIc, Tweens.Instant, { ImageColor3 = win.Theme.OnSurface }, "lnk_cp")
                end
            end)
        end)

        openBtn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            Env.SetClipboard(tostring(handle.Value or ""))
            handle:_fire(handle.Value, false)
            win:Notify({ Title = handle.Title, Content = "URL copied: " .. tostring(handle.Value or ""), Type = "Info", Duration = 2.5 })
        end)
    end)

    return handle
end

function ContainerMixin:CreateRating(opts)
    opts = opts or {}
    local maxStars = math_clamp(opts.Max or 5, 3, 10)
    local def = math_clamp(opts.Value or 4, 0, maxStars)
    local handle = RegisterElementHandle(self, opts, "Rating", def)
    local win = self._win

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(win, card, handle, maxStars * 30 + 48)

        local rightBox = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(maxStars * 30 + 42, 30),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = card,
        })
        UI.List(rightBox, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

        local starBtns = {}
        local hoverIdx = nil

        local valLbl = UI.Create("TextLabel", {
            Size = UDim2_fromOffset(36, 24),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = tostring(handle.Value) .. "/" .. tostring(maxStars),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Right,
            LayoutOrder = maxStars + 1,
            ZIndex = 14,
            Parent = rightBox,
        })
        BindTheme(win, valLbl, { TextColor3 = "OnSurfaceVariant" })

        local function syncStars(val)
            local activeCount = hoverIdx or val or 0
            valLbl.Text = tostring(val or 0) .. "/" .. tostring(maxStars)
            for idx, entry in ipairs(starBtns) do
                local lit = idx <= activeCount
                TweenManager.Play(entry.btn, Tweens.Instant, {
                    BackgroundColor3 = lit and win.Theme.PrimaryContainer or win.Theme.SurfaceContainerHigh,
                    BackgroundTransparency = lit and 0 or 0.45,
                }, "rat_bg_" .. idx)
                TweenManager.Play(entry.stroke, Tweens.Instant, {
                    Color = lit and win.Theme.Warning or win.Theme.OutlineVariant,
                    Transparency = lit and 0.25 or 0.55,
                }, "rat_st_" .. idx)
                TweenManager.Play(entry.ic, Tweens.Instant, {
                    ImageColor3 = lit and win.Theme.Warning or win.Theme.OnSurfaceVariant,
                    ImageTransparency = lit and 0 or 0.35,
                }, "rat_col_" .. idx)
            end
        end
        handle._syncUI = syncStars

        for i = 1, maxStars do
            local sb = UI.Create("TextButton", {
                Size = UDim2_fromOffset(26, 26),
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                ZIndex = 14,
                Parent = rightBox,
            })
            UI.Corner(sb, 7)
            local sStroke = UI.Stroke(sb, nil, 1, 0.55)
            local sScale = UI.Create("UIScale", { Scale = 1, Parent = sb })
            local sic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(14, 14),
                BackgroundTransparency = 1,
                ZIndex = 15,
                Parent = sb,
            })
            Icons.Apply(sic, "star")
            sb.MouseEnter:Connect(function()
                hoverIdx = i
                TweenManager.Play(sScale, Tweens.Expressive, { Scale = 1.12 }, "rat_sc_" .. i)
                syncStars(handle.Value)
            end)
            sb.MouseLeave:Connect(function()
                hoverIdx = nil
                TweenManager.Play(sScale, Tweens.Fast, { Scale = 1 }, "rat_sc_" .. i)
                syncStars(handle.Value)
            end)
            sb.MouseButton1Click:Connect(function()
                if handle.Locked then return end
                handle:Set(i)
            end)
            starBtns[i] = { btn = sb, stroke = sStroke, ic = sic, scale = sScale }
        end
        syncStars(handle.Value)
    end)

    return handle
end

function ContainerMixin:CreateQuote(opts)
    opts = opts or {}
    local quoteText = opts.Quote or opts.Text or opts.Content or "Simplicity is the ultimate sophistication."
    local author = opts.Author or ""
    local handle = RegisterElementHandle(self, opts, "Quote", quoteText)
    local win = self._win

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local accentBar = UI.Create("Frame", {
            Size = UDim2_new(0, 3, 1, -4),
            Position = UDim2_fromOffset(0, 2),
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(accentBar, 2)
        BindTheme(win, accentBar, { BackgroundColor3 = "Primary" })

        local stack = UI.Create("Frame", {
            Position = UDim2_fromOffset(12, 0),
            Size = UDim2_new(1, -46, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 4)

        local qLbl = UI.Create("TextLabel", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = win.FontMedium,
            Text = "“" .. tostring(handle.Value) .. "”",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 13,
            Parent = stack,
        })
        BindTheme(win, qLbl, { TextColor3 = "OnSurface" })

        local aLbl = UI.Create("TextLabel", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = win.FontRegular,
            Text = author ~= "" and ("— " .. author) or "",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = author ~= "",
            ZIndex = 13,
            Parent = stack,
        })
        BindTheme(win, aLbl, { TextColor3 = "OnSurfaceVariant" })

        local copyBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_new(1, 0, 0, 0),
            Size = UDim2_fromOffset(26, 26),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 14,
            Parent = card,
        })
        UI.Corner(copyBtn, 7)
        BindTheme(win, copyBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        local cpIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(13, 13),
            BackgroundTransparency = 1,
            ZIndex = 15,
            Parent = copyBtn,
        })
        BindTheme(win, cpIc, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(cpIc, "copy")
        copyBtn.MouseButton1Click:Connect(function()
            Env.SetClipboard(tostring(handle.Value or ""))
            Icons.Apply(cpIc, "check")
            TweenManager.Play(cpIc, Tweens.Instant, { ImageColor3 = win.Theme.Success }, "qt_cp")
            task_delay(1.2, function()
                if copyBtn.Parent then
                    Icons.Apply(cpIc, "copy")
                    TweenManager.Play(cpIc, Tweens.Instant, { ImageColor3 = win.Theme.OnSurfaceVariant }, "qt_cp")
                end
            end)
        end)

        handle._syncUI = function(v)
            qLbl.Text = "“" .. tostring(v or "") .. "”"
        end
    end)

    return handle
end

function ContainerMixin:CreateToast(opts)
    opts = opts or {}
    opts.Icon = opts.Icon or "bell"
    local toastType = opts.ToastType or opts.Type or "Info"
    local handle = RegisterElementHandle(self, opts, "Toast", opts.Content or "Notification triggered!")
    local win = self._win

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(win, card, handle, 46)

        local btn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(32, 28),
            AutoButtonColor = false,
            Text = "",
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(btn, 8)
        BindTheme(win, btn, { BackgroundColor3 = "PrimaryContainer" })
        local ic = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(14, 14),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = btn,
        })
        BindTheme(win, ic, { ImageColor3 = "Primary" })
        Icons.Apply(ic, "bell")

        btn.MouseButton1Click:Connect(function()
            if handle.Locked then return end
            win:Notify({
                Title = handle.Title,
                Content = tostring(handle.Value or ""),
                Type = toastType,
                Duration = opts.Duration or 3,
            })
        end)
    end)

    function handle:Show(customContent, customType)
        win:Notify({
            Title = self.Title,
            Content = customContent or tostring(self.Value or ""),
            Type = customType or toastType,
            Duration = opts.Duration or 3,
        })
        return self
    end

    return handle
end

function ContainerMixin:CreateVideoPlayer(opts)
    opts = opts or {}
    local videos = type(opts.Videos) == "table" and opts.Videos or {
        { Title = opts.Title or "Video Clip", Video = opts.Video or opts.Url or opts.Source or "" },
    }
    local handle = RegisterElementHandle(self, opts, "VideoPlayer", 1)
    handle.Videos = videos
    handle.CurrentIndex = math_clamp(opts.StartIndex or 1, 1, math_max(1, #videos))
    handle.Playing = opts.AutoPlay == true
    handle.Loop = opts.Looped ~= false
    handle.Volume = math_clamp(opts.Volume or 0.75, 0, 1)
    handle.Speed = opts.Speed or 1
    local win = self._win

    local function fmtVidTime(sec)
        sec = math_max(0, math_floor(tonumber(sec) or 0))
        return string_format("%d:%02d", math_floor(sec / 60), sec % 60)
    end

    local function resolveVid(raw)
        if not raw or raw == "" then return "" end
        if type(raw) == "number" then return "rbxassetid://" .. tostring(raw) end
        if Env.GetCustomAsset and (string_find(raw, "http") or string_find(raw, "%.mp4") or string_find(raw, "%.webm")) then
            return Env.GetCustomAsset(raw) or raw
        end
        return raw
    end

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)
        CreateTitleDescBlock(win, stack, handle, 0)

        local viewport = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, opts.Height or 180),
            ClipsDescendants = true,
            ZIndex = 12,
            Parent = stack,
        })
        UI.Corner(viewport, 10)
        local vpStroke = UI.Stroke(viewport, nil, 1, 0.35)
        BindTheme(win, viewport, { BackgroundColor3 = "SurfaceContainerLow" })
        BindTheme(win, vpStroke, { Color = "OutlineVariant" })

        local vf = UI.Create("VideoFrame", {
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            Looped = handle.Loop,
            Volume = handle.Volume,
            Playing = handle.Playing,
            ZIndex = 12,
            Parent = viewport,
        })
        pcall(function() vf.PlaybackSpeed = handle.Speed end)

        local topOvr = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 32),
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = viewport,
        })
        BindTheme(win, topOvr, { BackgroundColor3 = "Surface" })
        UI.Padding(topOvr, 0, 10, 0, 10)

        local vidTitleLbl = UI.Create("TextLabel", {
            Size = UDim2_new(1, -54, 1, 0),
            BackgroundTransparency = 1,
            Font = win.FontSemibold,
            Text = "",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 14,
            Parent = topOvr,
        })
        BindTheme(win, vidTitleLbl, { TextColor3 = "OnSurface" })

        local vidIdxLbl = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_fromScale(1, 0),
            Size = UDim2_fromOffset(48, 32),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = "1/1",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 14,
            Parent = topOvr,
        })
        BindTheme(win, vidIdxLbl, { TextColor3 = "OnSurfaceVariant" })

        local vidHit = UI.Create("TextButton", {
            Size = UDim2_fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 13,
            Parent = viewport,
        })

        local centerBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(48, 48),
            AutoButtonColor = false,
            BackgroundTransparency = 0.15,
            Text = "",
            ZIndex = 14,
            Parent = viewport,
        })
        UI.Corner(centerBtn, 99)
        local cStroke = UI.Stroke(centerBtn, nil, 1.5, 0.2)
        BindTheme(win, centerBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
        BindTheme(win, cStroke, { Color = "Primary" })
        local centerScale = UI.Create("UIScale", { Scale = 1, Parent = centerBtn })
        local centerIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(22, 22),
            BackgroundTransparency = 1,
            ZIndex = 15,
            Parent = centerBtn,
        })
        BindTheme(win, centerIc, { ImageColor3 = "Primary" })

        local seekRow = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = stack,
        })
        local curLbl = UI.Create("TextLabel", {
            Size = UDim2_fromOffset(34, 20),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = "0:00",
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 13,
            Parent = seekRow,
        })
        BindTheme(win, curLbl, { TextColor3 = "OnSurfaceVariant" })

        local durLbl = UI.Create("TextLabel", {
            AnchorPoint = Vector2_new(1, 0),
            Position = UDim2_fromScale(1, 0),
            Size = UDim2_fromOffset(34, 20),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = "0:00",
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 13,
            Parent = seekRow,
        })
        BindTheme(win, durLbl, { TextColor3 = "OnSurfaceVariant" })

        local progHit = UI.Create("TextButton", {
            Position = UDim2_fromOffset(38, 0),
            Size = UDim2_new(1, -76, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 14,
            Parent = seekRow,
        })
        local progTrack = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 0, 0.5, 0),
            Size = UDim2_new(1, 0, 0, 4),
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = progHit,
        })
        UI.Corner(progTrack, 3)
        BindTheme(win, progTrack, { BackgroundColor3 = "SurfaceContainerHigh" })
        local progFill = UI.Create("Frame", {
            Size = UDim2_fromScale(0, 1),
            BorderSizePixel = 0,
            ZIndex = 15,
            Parent = progTrack,
        })
        UI.Corner(progFill, 3)
        BindTheme(win, progFill, { BackgroundColor3 = "Primary" })
        local progKnob = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0, 0.5),
            Size = UDim2_fromOffset(10, 10),
            BorderSizePixel = 0,
            ZIndex = 16,
            Parent = progTrack,
        })
        UI.Corner(progKnob, 99)
        BindTheme(win, progKnob, { BackgroundColor3 = "OnSurface" })

        local ctrlBar = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 30),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = stack,
        })

        local leftCtrls = UI.Create("Frame", {
            Size = UDim2_new(1, -124, 1, 0),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = ctrlBar,
        })
        UI.List(leftCtrls, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

        local function makeVBtn(parentFrame, iconName, isPrimary)
            local b = UI.Create("TextButton", {
                Size = UDim2_fromOffset(28, 28),
                AutoButtonColor = false,
                Text = "",
                ZIndex = 14,
                Parent = parentFrame,
            })
            UI.Corner(b, 8)
            BindTheme(win, b, { BackgroundColor3 = isPrimary and "Primary" or "SurfaceContainerHigh" })
            local ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(14, 14),
                BackgroundTransparency = 1,
                ZIndex = 15,
                Parent = b,
            })
            BindTheme(win, ic, { ImageColor3 = isPrimary and "OnPrimary" or "OnSurface" })
            Icons.Apply(ic, iconName)
            return b, ic
        end

        local prevBtn = makeVBtn(leftCtrls, "skip-back", false)
        local playBtn, playIc = makeVBtn(leftCtrls, handle.Playing and "pause" or "play", true)
        local nextBtn = makeVBtn(leftCtrls, "skip-forward", false)
        local muteBtn, muteIc = makeVBtn(leftCtrls, handle.Volume > 0 and "volume-2" or "volume-x", false)

        local volHit = UI.Create("TextButton", {
            Size = UDim2_fromOffset(66, 24),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 14,
            Parent = leftCtrls,
        })
        local volTrack = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 0, 0.5, 0),
            Size = UDim2_new(1, 0, 0, 4),
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = volHit,
        })
        UI.Corner(volTrack, 3)
        BindTheme(win, volTrack, { BackgroundColor3 = "SurfaceContainerHigh" })
        local volFill = UI.Create("Frame", {
            Size = UDim2_fromScale(handle.Volume, 1),
            BorderSizePixel = 0,
            ZIndex = 15,
            Parent = volTrack,
        })
        UI.Corner(volFill, 3)
        BindTheme(win, volFill, { BackgroundColor3 = "Primary" })
        local volKnob = UI.Create("Frame", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(handle.Volume, 0.5),
            Size = UDim2_fromOffset(10, 10),
            BorderSizePixel = 0,
            ZIndex = 16,
            Parent = volTrack,
        })
        UI.Corner(volKnob, 99)
        BindTheme(win, volKnob, { BackgroundColor3 = "OnSurface" })

        local rightCtrls = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(120, 28),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = ctrlBar,
        })
        UI.List(rightCtrls, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

        local speedBtn = UI.Create("TextButton", {
            Size = UDim2_fromOffset(36, 28),
            AutoButtonColor = false,
            Font = Enum.Font.Code,
            Text = tostring(handle.Speed) .. "x",
            TextSize = 11,
            ZIndex = 14,
            Parent = rightCtrls,
        })
        UI.Corner(speedBtn, 8)
        BindTheme(win, speedBtn, { BackgroundColor3 = "SurfaceContainerHigh", TextColor3 = "OnSurface" })

        local listBtn = makeVBtn(rightCtrls, "list", false)
        local loopBtn, loopIc = makeVBtn(rightCtrls, "repeat", false)
        local fullBtn = makeVBtn(rightCtrls, "maximize", false)

        local vListFrame = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 12,
            Parent = stack,
        })
        UI.List(vListFrame, Enum.FillDirection.Vertical, 4)

        local vListOpen = false
        local vRows = {}
        local function rebuildVideoList()
            for _, r in ipairs(vRows) do r:Destroy() end
            table_clear(vRows)
            for idx, v in ipairs(handle.Videos) do
                local active = (idx == handle.CurrentIndex)
                local rb = UI.Create("TextButton", {
                    Size = UDim2_new(1, 0, 0, 30),
                    AutoButtonColor = false,
                    Text = "",
                    LayoutOrder = idx,
                    ZIndex = 13,
                    Parent = vListFrame,
                })
                UI.Corner(rb, 8)
                UI.Padding(rb, 0, 10, 0, 10)
                BindTheme(win, rb, { BackgroundColor3 = active and "PrimaryContainer" or "SurfaceContainerHigh" })
                local rl = UI.Create("TextLabel", {
                    Size = UDim2_fromScale(1, 1),
                    BackgroundTransparency = 1,
                    Font = active and win.FontSemibold or win.FontRegular,
                    Text = tostring(idx) .. ".  " .. (v.Title or ("Clip #" .. idx)),
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 14,
                    Parent = rb,
                })
                BindTheme(win, rl, { TextColor3 = active and "OnPrimaryContainer" or "OnSurface" })
                rb.MouseButton1Click:Connect(function()
                    handle:SetVideoIndex(idx, true)
                end)
                table_insert(vRows, rb)
            end
        end

        local function syncVideoUI()
            local item = handle.Videos[handle.CurrentIndex] or { Title = "Video Clip", Video = "" }
            vidTitleLbl.Text = item.Title or ("Clip #" .. handle.CurrentIndex)
            vidIdxLbl.Text = tostring(handle.CurrentIndex) .. "/" .. tostring(#handle.Videos)
            Icons.Apply(playIc, handle.Playing and "pause" or "play")
            Icons.Apply(centerIc, handle.Playing and "pause" or "play")
            centerBtn.Visible = not handle.Playing
            Icons.Apply(muteIc, handle.Volume > 0 and "volume-2" or "volume-x")
            volFill.Size = UDim2_fromScale(handle.Volume, 1)
            volKnob.Position = UDim2_fromScale(handle.Volume, 0.5)
            speedBtn.Text = tostring(handle.Speed) .. "x"
            TweenManager.Play(loopIc, Tweens.Instant, { ImageColor3 = handle.Loop and win.Theme.Primary or win.Theme.OnSurfaceVariant }, "vp_loop")
            if vListOpen then rebuildVideoList() end
        end

        function handle:SetVideoIndex(idx, autoPlay)
            if #self.Videos == 0 then return self end
            self.CurrentIndex = ((idx - 1) % #self.Videos) + 1
            local item = self.Videos[self.CurrentIndex]
            local src = resolveVid(type(item) == "table" and (item.Video or item.Url) or item)
            vf.Video = src
            vf.TimePosition = 0
            if autoPlay ~= nil then self.Playing = autoPlay end
            vf.Playing = self.Playing
            syncVideoUI()
            return self
        end

        function handle:Play()
            self.Playing = true
            vf.Playing = true
            syncVideoUI()
            return self
        end
        function handle:Pause()
            self.Playing = false
            vf.Playing = false
            syncVideoUI()
            return self
        end
        function handle:Toggle()
            if self.Playing then return self:Pause() else return self:Play() end
        end
        function handle:SetVideo(src)
            self.Videos[self.CurrentIndex] = { Title = handle.Title, Video = src or "" }
            return self:SetVideoIndex(self.CurrentIndex, self.Playing)
        end
        function handle:SetVolume(vol)
            self.Volume = math_clamp(tonumber(vol) or 0.75, 0, 1)
            vf.Volume = self.Volume
            syncVideoUI()
            return self
        end

        local function togglePlay()
            if handle.Locked then return end
            handle:Toggle()
        end
        playBtn.MouseButton1Click:Connect(togglePlay)
        centerBtn.MouseButton1Click:Connect(togglePlay)
        vidHit.MouseButton1Click:Connect(togglePlay)

        viewport.MouseEnter:Connect(function()
            centerBtn.Visible = true
            TweenManager.Play(centerScale, Tweens.Expressive, { Scale = 1.06 }, "vp_cbtn")
        end)
        viewport.MouseLeave:Connect(function()
            TweenManager.Play(centerScale, Tweens.Fast, { Scale = 1 }, "vp_cbtn")
            if handle.Playing then centerBtn.Visible = false end
        end)

        prevBtn.MouseButton1Click:Connect(function() handle:SetVideoIndex(handle.CurrentIndex - 1, true) end)
        nextBtn.MouseButton1Click:Connect(function() handle:SetVideoIndex(handle.CurrentIndex + 1, true) end)

        local lastVol = handle.Volume > 0 and handle.Volume or 0.75
        muteBtn.MouseButton1Click:Connect(function()
            if handle.Volume > 0 then
                lastVol = handle.Volume
                handle:SetVolume(0)
            else
                handle:SetVolume(lastVol)
            end
        end)

        local speeds = { 1, 1.5, 2, 0.5 }
        local spIdx = 1
        speedBtn.MouseButton1Click:Connect(function()
            spIdx = (spIdx % #speeds) + 1
            handle.Speed = speeds[spIdx]
            pcall(function() vf.PlaybackSpeed = handle.Speed end)
            syncVideoUI()
        end)

        listBtn.MouseButton1Click:Connect(function()
            vListOpen = not vListOpen
            vListFrame.Visible = vListOpen
            if vListOpen then rebuildVideoList() end
        end)

        loopBtn.MouseButton1Click:Connect(function()
            handle.Loop = not handle.Loop
            vf.Looped = handle.Loop
            syncVideoUI()
        end)

        fullBtn.MouseButton1Click:Connect(function()
            local scrim = win._modalScrim
            scrim.Visible = true
            TweenManager.Play(scrim, Tweens.Fast, { BackgroundTransparency = 0.25 }, "scrim")
            local pop = UI.Create("Frame", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromScale(0.76, 0.76),
                ClipsDescendants = true,
                ZIndex = 135,
                Parent = scrim,
            })
            UI.Corner(pop, 14)
            local st = UI.Stroke(pop, nil, 1, 0.3)
            AttachSurfaceStyle(win, pop, st, "SurfaceContainer", 0)
            local popVf = UI.Create("VideoFrame", {
                Size = UDim2_fromScale(1, 1),
                BackgroundTransparency = 1,
                Video = vf.Video,
                TimePosition = vf.TimePosition,
                Playing = handle.Playing,
                Looped = handle.Loop,
                Volume = handle.Volume,
                ZIndex = 136,
                Parent = pop,
            })
            local cBtn = UI.Create("TextButton", {
                AnchorPoint = Vector2_new(1, 0),
                Position = UDim2_new(1, -10, 0, 10),
                Size = UDim2_fromOffset(30, 30),
                AutoButtonColor = false,
                Text = "",
                ZIndex = 138,
                Parent = pop,
            })
            UI.Corner(cBtn, 99)
            BindTheme(win, cBtn, { BackgroundColor3 = "SurfaceContainerHigh" })
            local cic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(14, 14),
                BackgroundTransparency = 1,
                ZIndex = 139,
                Parent = cBtn,
            })
            BindTheme(win, cic, { ImageColor3 = "OnSurface" })
            Icons.Apply(cic, "x")
            cBtn.MouseButton1Click:Connect(function()
                pcall(function() vf.TimePosition = popVf.TimePosition end)
                pop:Destroy()
                scrim.Visible = false
            end)
        end)

        local seeking, volDragging = false, false
        local function seekAt(px)
            if vf.TimeLength > 0 then
                local r = math_clamp((px - progTrack.AbsolutePosition.X) / math_max(1, progTrack.AbsoluteSize.X), 0, 1)
                vf.TimePosition = r * vf.TimeLength
                progFill.Size = UDim2_fromScale(r, 1)
                progKnob.Position = UDim2_fromScale(r, 0.5)
                curLbl.Text = fmtVidTime(vf.TimePosition)
            end
        end
        local function volAt(px)
            local r = math_clamp((px - volTrack.AbsolutePosition.X) / math_max(1, volTrack.AbsoluteSize.X), 0, 1)
            handle:SetVolume(r)
        end
        progHit.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                seeking = true
                seekAt(UI.GetPointerPos(inp))
            end
        end)
        volHit.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                volDragging = true
                volAt(UI.GetPointerPos(inp))
            end
        end)
        win._janitor:Add(UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                if seeking then seekAt(UI.GetPointerPos(inp)) end
                if volDragging then volAt(UI.GetPointerPos(inp)) end
            end
        end))
        win._janitor:Add(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                seeking = false
                volDragging = false
            end
        end))

        local accum = 0
        win._janitor:Add(RunService.Heartbeat:Connect(function(dt)
            if win._destroyed or not handle.Playing or not card.Visible or not win.Visible then return end
            accum = accum + dt
            if accum >= 0.2 then
                accum = 0
                if vf.TimeLength > 0 then
                    local ratio = math_clamp(vf.TimePosition / vf.TimeLength, 0, 1)
                    progFill.Size = UDim2_fromScale(ratio, 1)
                    progKnob.Position = UDim2_fromScale(ratio, 0.5)
                    curLbl.Text = fmtVidTime(vf.TimePosition)
                    durLbl.Text = fmtVidTime(vf.TimeLength)
                end
            end
        end))

        handle:SetVideoIndex(handle.CurrentIndex, handle.Playing)
    end)

    return handle
end
ContainerMixin.CreateMP4Player = ContainerMixin.CreateVideoPlayer

function ContainerMixin:CreateTreeView(opts)
    opts = opts or {}
    local function buildFromInstance(inst, depth)
        if not inst or depth > 3 then return nil end
        local kids = {}
        local rawKids = inst:GetChildren()
        for i = 1, math_min(20, #rawKids) do
            local ch = buildFromInstance(rawKids[i], depth + 1)
            if ch then table_insert(kids, ch) end
        end
        return {
            Title = inst.Name,
            ClassName = inst.ClassName,
            Instance = inst,
            Icon = #kids > 0 and "folder" or "file",
            Expanded = depth == 0,
            Children = #kids > 0 and kids or nil,
        }
    end

    local nodes = opts.Nodes or opts.Items
    if not nodes and typeof(opts.RootInstance) == "Instance" then
        nodes = { buildFromInstance(opts.RootInstance, 0) }
    end
    nodes = nodes or {
        { Title = "Workspace", ClassName = "Workspace", Icon = "folder", Expanded = true, Children = {
            { Title = "PlayerGui", ClassName = "PlayerGui", Icon = "folder", Children = { { Title = "MainHUD.lua", ClassName = "LocalScript", Icon = "file" } } },
            { Title = "MapConfig.json", ClassName = "ModuleScript", Icon = "file" },
        } },
    }
    local handle = RegisterElementHandle(self, opts, "TreeView", nil)
    local win = self._win

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)
        CreateTitleDescBlock(win, stack, handle, 0)

        local toolBar = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 28),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })
        local searchWrap = UI.Create("Frame", {
            Size = UDim2_new(1, -64, 1, 0),
            ZIndex = 12,
            Parent = toolBar,
        })
        UI.Corner(searchWrap, 7)
        local sStroke = UI.Stroke(searchWrap, nil, 1, 0.45)
        BindTheme(win, searchWrap, { BackgroundColor3 = "SurfaceContainerLow" })
        BindTheme(win, sStroke, { Color = "OutlineVariant" })
        local sIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0, 0.5),
            Position = UDim2_new(0, 8, 0.5, 0),
            Size = UDim2_fromOffset(13, 13),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = searchWrap,
        })
        BindTheme(win, sIc, { ImageColor3 = "OnSurfaceVariant" })
        Icons.Apply(sIc, "search")
        local searchTb = UI.Create("TextBox", {
            Position = UDim2_fromOffset(26, 0),
            Size = UDim2_new(1, -30, 1, 0),
            BackgroundTransparency = 1,
            Font = win.FontRegular,
            PlaceholderText = "Filter nodes...",
            Text = "",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ZIndex = 13,
            Parent = searchWrap,
        })
        BindTheme(win, searchTb, { TextColor3 = "OnSurface", PlaceholderColor3 = "OnSurfaceVariant" })

        local function makeTBtn(xOff, iconName, onClick)
            local b = UI.Create("TextButton", {
                AnchorPoint = Vector2_new(1, 0.5),
                Position = UDim2_new(1, xOff, 0.5, 0),
                Size = UDim2_fromOffset(28, 28),
                AutoButtonColor = false,
                Text = "",
                ZIndex = 13,
                Parent = toolBar,
            })
            UI.Corner(b, 7)
            BindTheme(win, b, { BackgroundColor3 = "SurfaceContainerHigh" })
            local ic = UI.Create("ImageLabel", {
                AnchorPoint = Vector2_new(0.5, 0.5),
                Position = UDim2_fromScale(0.5, 0.5),
                Size = UDim2_fromOffset(14, 14),
                BackgroundTransparency = 1,
                ZIndex = 14,
                Parent = b,
            })
            BindTheme(win, ic, { ImageColor3 = "OnSurface" })
            Icons.Apply(ic, iconName)
            b.MouseButton1Click:Connect(onClick)
        end

        local treeBox = UI.Create("ScrollingFrame", {
            Size = UDim2_new(1, 0, 0, opts.Height or 165),
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2_fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 12,
            Parent = stack,
        })
        UI.Corner(treeBox, 10)
        UI.Padding(treeBox, 6, 8, 6, 8)
        UI.List(treeBox, Enum.FillDirection.Vertical, 2)
        BindTheme(win, treeBox, { BackgroundColor3 = "SurfaceContainerLow", ScrollBarImageColor3 = "Primary" })

        local rowObjs = {}
        local function setAllExpanded(list, state)
            for _, node in ipairs(list) do
                if type(node.Children) == "table" and #node.Children > 0 then
                    node.Expanded = state
                    setAllExpanded(node.Children, state)
                end
            end
        end

        local function nodeMatches(node, q)
            if q == "" then return true end
            if string_find(string_lower(tostring(node.Title or "")), q, 1, true) then return true end
            for _, ch in ipairs(node.Children or {}) do
                if nodeMatches(ch, q) then return true end
            end
            return false
        end

        local function renderTree()
            for _, r in ipairs(rowObjs) do r:Destroy() end
            table_clear(rowObjs)
            local q = string_lower(searchTb.Text or "")
            local rowOrd = 0

            local function walk(list, depth, pathPrefix)
                for _, node in ipairs(list) do
                    if nodeMatches(node, q) then
                        rowOrd = rowOrd + 1
                        local hasKids = type(node.Children) == "table" and #node.Children > 0
                        local fullPath = pathPrefix ~= "" and (pathPrefix .. "/" .. tostring(node.Title)) or tostring(node.Title)
                        local isSel = (handle.Value == fullPath)

                        local rBtn = UI.Create("TextButton", {
                            Size = UDim2_new(1, 0, 0, 26),
                            AutoButtonColor = false,
                            BackgroundTransparency = isSel and 0.1 or 1,
                            Text = "",
                            LayoutOrder = rowOrd,
                            ZIndex = 13,
                            Parent = treeBox,
                        })
                        UI.Corner(rBtn, 6)
                        BindTheme(win, rBtn, { BackgroundColor3 = isSel and "PrimaryContainer" or "SurfaceContainerHigh" })

                        local padL = 6 + depth * 15
                        if hasKids then
                            local chev = UI.Create("ImageLabel", {
                                AnchorPoint = Vector2_new(0, 0.5),
                                Position = UDim2_new(0, padL, 0.5, 0),
                                Size = UDim2_fromOffset(12, 12),
                                BackgroundTransparency = 1,
                                Rotation = (node.Expanded or q ~= "") and 90 or 0,
                                ZIndex = 14,
                                Parent = rBtn,
                            })
                            BindTheme(win, chev, { ImageColor3 = "OnSurfaceVariant" })
                            Icons.Apply(chev, "chevron-right")
                        end

                        local nIc = UI.Create("ImageLabel", {
                            AnchorPoint = Vector2_new(0, 0.5),
                            Position = UDim2_new(0, padL + 15, 0.5, 0),
                            Size = UDim2_fromOffset(13, 13),
                            BackgroundTransparency = 1,
                            ZIndex = 14,
                            Parent = rBtn,
                        })
                        BindTheme(win, nIc, { ImageColor3 = isSel and "Primary" or (hasKids and "Secondary" or "OnSurfaceVariant") })
                        Icons.Apply(nIc, node.Icon or (hasKids and "folder" or "file"))

                        local nLbl = UI.Create("TextLabel", {
                            Position = UDim2_fromOffset(padL + 33, 0),
                            Size = UDim2_new(1, -(padL + 64), 1, 0),
                            BackgroundTransparency = 1,
                            Font = isSel and win.FontSemibold or win.FontRegular,
                            Text = tostring(node.Title or "Node") .. (node.ClassName and ("  [" .. node.ClassName .. "]") or ""),
                            TextSize = 11,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            TextTruncate = Enum.TextTruncate.AtEnd,
                            ZIndex = 14,
                            Parent = rBtn,
                        })
                        BindTheme(win, nLbl, { TextColor3 = isSel and "OnPrimaryContainer" or "OnSurface" })

                        local cpBtn = UI.Create("TextButton", {
                            AnchorPoint = Vector2_new(1, 0.5),
                            Position = UDim2_new(1, -4, 0.5, 0),
                            Size = UDim2_fromOffset(20, 20),
                            AutoButtonColor = false,
                            BackgroundTransparency = 1,
                            Text = "",
                            ZIndex = 15,
                            Parent = rBtn,
                        })
                        local cpIc = UI.Create("ImageLabel", {
                            AnchorPoint = Vector2_new(0.5, 0.5),
                            Position = UDim2_fromScale(0.5, 0.5),
                            Size = UDim2_fromOffset(12, 12),
                            BackgroundTransparency = 1,
                            ZIndex = 15,
                            Parent = cpBtn,
                        })
                        BindTheme(win, cpIc, { ImageColor3 = "OnSurfaceVariant" })
                        Icons.Apply(cpIc, "copy")
                        cpBtn.MouseButton1Click:Connect(function()
                            Env.SetClipboard(fullPath)
                            Icons.Apply(cpIc, "check")
                            TweenManager.Play(cpIc, Tweens.Instant, { ImageColor3 = win.Theme.Success }, "tr_cp")
                            win:Notify({ Title = T("Copied"), Content = fullPath, Type = "Success", Duration = 1.5 })
                            task_delay(1.1, function()
                                if cpIc.Parent then
                                    Icons.Apply(cpIc, "copy")
                                    TweenManager.Play(cpIc, Tweens.Instant, { ImageColor3 = win.Theme.OnSurfaceVariant }, "tr_cp")
                                end
                            end)
                        end)

                        rBtn.MouseEnter:Connect(function()
                            if not isSel then TweenManager.Play(rBtn, Tweens.Instant, { BackgroundTransparency = 0.55 }, "tr_hv") end
                        end)
                        rBtn.MouseLeave:Connect(function()
                            if not isSel then TweenManager.Play(rBtn, Tweens.Instant, { BackgroundTransparency = 1 }, "tr_hv") end
                        end)
                        rBtn.MouseButton1Click:Connect(function()
                            if hasKids then
                                node.Expanded = not node.Expanded
                            end
                            handle:Set(fullPath)
                            if type(opts.OnSelect) == "function" then
                                task_spawn(opts.OnSelect, node, fullPath)
                            end
                            renderTree()
                        end)
                        table_insert(rowObjs, rBtn)

                        if hasKids and (node.Expanded or q ~= "") then
                            walk(node.Children, depth + 1, fullPath)
                        end
                    end
                end
            end
            walk(nodes, 0, "")
        end

        makeTBtn(-32, "chevron-down", function() setAllExpanded(nodes, true); renderTree() end)
        makeTBtn(0, "chevron-up", function() setAllExpanded(nodes, false); renderTree() end)
        searchTb:GetPropertyChangedSignal("Text"):Connect(renderTree)
        renderTree()
    end)

    return handle
end

function ContainerMixin:CreateTable(opts)
    opts = opts or {}
    local cols = opts.Columns or { "Name", "Value", "Status" }
    local rows = opts.Rows or {
        { "WalkSpeed", "16", "Active" },
        { "JumpPower", "50", "Active" },
        { "FOV", "120", "Idle" },
    }
    local editable = opts.Editable ~= false
    local handle = RegisterElementHandle(self, opts, "Table", rows)
    local win = self._win

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order

        local stack = UI.Create("Frame", {
            Size = UDim2_fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 11,
            Parent = card,
        })
        UI.List(stack, Enum.FillDirection.Vertical, 8)

        local hdrTop = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 24),
            BackgroundTransparency = 1,
            ZIndex = 12,
            Parent = stack,
        })
        local tLbl = UI.Create("TextLabel", {
            Size = UDim2_new(1, -34, 1, 0),
            BackgroundTransparency = 1,
            Font = win.FontSemibold,
            Text = handle.Title,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12,
            Parent = hdrTop,
        })
        BindTheme(win, tLbl, { TextColor3 = "OnSurface" })

        local addBtn = UI.Create("TextButton", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, 0, 0.5, 0),
            Size = UDim2_fromOffset(26, 22),
            AutoButtonColor = false,
            Text = "",
            Visible = opts.AllowAddRow ~= false,
            ZIndex = 13,
            Parent = hdrTop,
        })
        UI.Corner(addBtn, 6)
        BindTheme(win, addBtn, { BackgroundColor3 = "PrimaryContainer" })
        local addIc = UI.Create("ImageLabel", {
            AnchorPoint = Vector2_new(0.5, 0.5),
            Position = UDim2_fromScale(0.5, 0.5),
            Size = UDim2_fromOffset(13, 13),
            BackgroundTransparency = 1,
            ZIndex = 14,
            Parent = addBtn,
        })
        BindTheme(win, addIc, { ImageColor3 = "Primary" })
        Icons.Apply(addIc, "plus")

        local sheetFrame = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, opts.Height or 154),
            ClipsDescendants = true,
            ZIndex = 12,
            Parent = stack,
        })
        UI.Corner(sheetFrame, 10)
        local sStroke = UI.Stroke(sheetFrame, nil, 1, 0.45)
        BindTheme(win, sheetFrame, { BackgroundColor3 = "SurfaceContainerLow" })
        BindTheme(win, sStroke, { Color = "OutlineVariant" })

        local colCount = math_max(1, #cols)
        local sortCol, sortAsc = nil, true

        local colHdr = UI.Create("Frame", {
            Size = UDim2_new(1, 0, 0, 28),
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = sheetFrame,
        })
        BindTheme(win, colHdr, { BackgroundColor3 = "SurfaceContainerHigh" })

        local rowsScroll = UI.Create("ScrollingFrame", {
            Position = UDim2_fromOffset(0, 28),
            Size = UDim2_new(1, 0, 1, -28),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2_fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 13,
            Parent = sheetFrame,
        })
        UI.List(rowsScroll, Enum.FillDirection.Vertical, 1)
        BindTheme(win, rowsScroll, { ScrollBarImageColor3 = "Primary" })

        local rowFrames = {}
        local function renderSheet()
            for _, r in ipairs(rowFrames) do r:Destroy() end
            table_clear(rowFrames)
            local data = handle.Value or {}
            for rIdx, rowData in ipairs(data) do
                local rf = UI.Create("Frame", {
                    Size = UDim2_new(1, 0, 0, 26),
                    BackgroundTransparency = (rIdx % 2 == 0) and 0.45 or 0.85,
                    BorderSizePixel = 0,
                    LayoutOrder = rIdx,
                    ZIndex = 13,
                    Parent = rowsScroll,
                })
                BindTheme(win, rf, { BackgroundColor3 = "SurfaceContainer" })

                local numLbl = UI.Create("TextLabel", {
                    Size = UDim2_fromOffset(26, 26),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Code,
                    Text = tostring(rIdx),
                    TextSize = 10,
                    ZIndex = 14,
                    Parent = rf,
                })
                BindTheme(win, numLbl, { TextColor3 = "OnSurfaceVariant" })

                for cIdx = 1, colCount do
                    local cellW = 1 / colCount
                    local cell = UI.Create(editable and "TextBox" or "TextLabel", {
                        Position = UDim2_new(cellW * (cIdx - 1), 28 * (1 - (cIdx - 1) / colCount), 0, 0),
                        Size = UDim2_new(cellW, -math_floor(28 / colCount) - 2, 1, 0),
                        BackgroundTransparency = 1,
                        Font = win.FontRegular,
                        Text = tostring(rowData[cIdx] or ""),
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ClearTextOnFocus = false,
                        ZIndex = 14,
                        Parent = rf,
                    })
                    BindTheme(win, cell, { TextColor3 = "OnSurface" })
                    if editable then
                        cell.FocusLost:Connect(function()
                            local newVal = cell.Text or ""
                            if rowData[cIdx] ~= newVal then
                                rowData[cIdx] = newVal
                                if type(opts.OnCellChanged) == "function" then
                                    task_spawn(opts.OnCellChanged, rIdx, cIdx, newVal)
                                end
                            end
                        end)
                    end
                end
                table_insert(rowFrames, rf)
            end
        end

        for cIdx, colName in ipairs(cols) do
            local cellW = 1 / colCount
            local cb = UI.Create("TextButton", {
                Position = UDim2_new(cellW * (cIdx - 1), 28 * (1 - (cIdx - 1) / colCount), 0, 0),
                Size = UDim2_new(cellW, -math_floor(28 / colCount) - 2, 1, 0),
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Font = win.FontBold,
                Text = tostring(colName),
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 14,
                Parent = colHdr,
            })
            BindTheme(win, cb, { TextColor3 = "OnSurface" })
            cb.MouseButton1Click:Connect(function()
                if sortCol == cIdx then sortAsc = not sortAsc else sortCol = cIdx; sortAsc = true end
                table.sort(handle.Value, function(a, b)
                    local sa, sb = tostring(a[cIdx] or ""), tostring(b[cIdx] or "")
                    if sortAsc then return sa < sb else return sa > sb end
                end)
                renderSheet()
            end)
        end

        addBtn.MouseButton1Click:Connect(function()
            local newRow = {}
            for cIdx = 1, colCount do newRow[cIdx] = "" end
            table_insert(handle.Value, newRow)
            renderSheet()
        end)

        handle._syncUI = renderSheet
        renderSheet()
    end)

    return handle
end
ContainerMixin.CreateSpreadsheet = ContainerMixin.CreateTable

function ContainerMixin:CreateSpinner(opts)
    opts = opts or {}
    local handle = RegisterElementHandle(self, opts, "Spinner", opts.Active ~= false)
    local win = self._win

    EnqueueMount(self, handle, function(parent, order)
        local card = BuildElementCard(self, handle, nil)
        card.LayoutOrder = order
        CreateTitleDescBlock(win, card, handle, 44)

        local ring = UI.Create("Frame", {
            AnchorPoint = Vector2_new(1, 0.5),
            Position = UDim2_new(1, -2, 0.5, 0),
            Size = UDim2_fromOffset(24, 24),
            BackgroundTransparency = 1,
            Visible = handle.Value == true,
            ZIndex = 13,
            Parent = card,
        })
        UI.Corner(ring, 99)
        local rStroke = UI.Stroke(ring, nil, 2.5, 0)
        BindTheme(win, rStroke, { Color = "Primary" })
        local grad = UI.Create("UIGradient", {
            Transparency = NumberSequence_new({
                NumberSequenceKeypoint_new(0, 0),
                NumberSequenceKeypoint_new(0.65, 0.85),
                NumberSequenceKeypoint_new(1, 1),
            }),
            Parent = rStroke,
        })

        handle._syncUI = function(v)
            ring.Visible = v == true
        end

        win._janitor:Add(RunService.Heartbeat:Connect(function(dt)
            if win._destroyed or not handle.Value or not card.Visible or not win.Visible then return end
            grad.Rotation = (grad.Rotation + dt * 320) % 360
        end))
    end)

    function handle:Start() return self:Set(true) end
    function handle:Stop() return self:Set(false) end

    return handle
end

ContainerMixin.CreateMP3Player = ContainerMixin.CreateMusicPlayer

ContainerMixin.Button = ContainerMixin.CreateButton
ContainerMixin.Toggle = ContainerMixin.CreateToggle
ContainerMixin.Slider = ContainerMixin.CreateSlider
ContainerMixin.Dropdown = ContainerMixin.CreateDropdown
ContainerMixin.Input = ContainerMixin.CreateInput
ContainerMixin.Keybind = ContainerMixin.CreateKeybind
ContainerMixin.Colorpicker = ContainerMixin.CreateColorpicker
ContainerMixin.Paragraph = ContainerMixin.CreateParagraph
ContainerMixin.Section = ContainerMixin.CreateSection
ContainerMixin.Group = ContainerMixin.CreateGroup
ContainerMixin.Code = ContainerMixin.CreateCode
ContainerMixin.Stat = ContainerMixin.CreateStat
ContainerMixin.ProgressBar = ContainerMixin.CreateProgressBar
ContainerMixin.Console = ContainerMixin.CreateConsole
ContainerMixin.Divider = ContainerMixin.CreateDivider
ContainerMixin.Space = ContainerMixin.CreateSpace
ContainerMixin.ImageCard = ContainerMixin.CreateImageCard
ContainerMixin.RangeSlider = ContainerMixin.CreateRangeSlider
ContainerMixin.ChipGroup = ContainerMixin.CreateChipGroup
ContainerMixin.Stepper = ContainerMixin.CreateStepper
ContainerMixin.PlayerPicker = ContainerMixin.CreatePlayerPicker
ContainerMixin.Accordion = ContainerMixin.CreateAccordion
ContainerMixin.Callout = ContainerMixin.CreateCallout
ContainerMixin.LiveGraph = ContainerMixin.CreateLiveGraph
ContainerMixin.KeyValueTable = ContainerMixin.CreateKeyValueTable
ContainerMixin.ImageCarousel = ContainerMixin.CreateImageCarousel
ContainerMixin.MusicPlayer = ContainerMixin.CreateMusicPlayer
ContainerMixin.MP3Player = ContainerMixin.CreateMusicPlayer
ContainerMixin.Datepicker = ContainerMixin.CreateDatepicker
ContainerMixin.Link = ContainerMixin.CreateLink
ContainerMixin.Rating = ContainerMixin.CreateRating
ContainerMixin.Quote = ContainerMixin.CreateQuote
ContainerMixin.Toast = ContainerMixin.CreateToast
ContainerMixin.VideoPlayer = ContainerMixin.CreateVideoPlayer
ContainerMixin.MP4Player = ContainerMixin.CreateVideoPlayer
ContainerMixin.TreeView = ContainerMixin.CreateTreeView
ContainerMixin.Table = ContainerMixin.CreateTable
ContainerMixin.Spreadsheet = ContainerMixin.CreateTable
ContainerMixin.Spinner = ContainerMixin.CreateSpinner

return LazySunset

end)()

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
    KeySystem = false,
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
Window:_selectTab(MediaTab)
Window:_selectTab(TelemetryTab)
Window:_selectTab(SettingsTab)
Window:_selectTab(CombatTab)
CombatTab:_selectSubTab(TargetSub)
CombatTab:_selectSubTab(VisualSub)
CombatTab:_selectSubTab(FarmSub)
print("ALL_TABS_MOUNTED_OK")

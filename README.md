# Lazy Sunset (`lazy-sunset`)

A high-performance, 100% procedural **Modern Material Design 3 (MD3)** Roblox Luau UI library engineered for massive hubs (**30,000+ lines of code** and **200–500+ UI elements**) with zero idle frame drops, `<15ms` non-blocking startup, Smart Tab Virtualization, Dual Render Engine (`Standard` & `Liquid Glass`), and cross-executor compatibility.

---

## Quick Start (`loadstring`)

```lua
local LazySunset = loadstring(game:HttpGet("https://raw.githubusercontent.com/JustASocial/lazy-sunset/main/main.lua"))()

local Window = LazySunset:CreateWindow({
    Title = "My Hub",
    Subtitle = "Material Design 3",
    Icon = "sparkles",
    Theme = "Lazy Sunset",
    Mode = "Glass", -- "Standard" | "Glass"
    ToggleUIKeybind = Enum.KeyCode.LeftControl,
    SecureMode = true,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MyHubConfigs",
        FileName = "default",
        AutoSave = true,
    },
})

local MainTab = Window:CreateTab({ Title = "Main", Icon = "home" })

local FarmToggle = MainTab:CreateToggle({
    Title = "Auto Farm",
    Desc = "Engages nearby enemies automatically.",
    Value = false,
    Flag = "AutoFarm",
    Callback = function(state)
        print("Auto Farm:", state)
    end,
})
```

> Both Rayfield-style (`Tab:CreateToggle`, `Tab:CreateButton`) and WindUI-style (`Tab:Toggle`, `Tab:Button`) method names are supported everywhere.

---

## Dual Render Engine (`Standard` & `Glass`)

Switch rendering modes at runtime without rebuilding the UI:

```lua
Window:SetMode("Standard") -- Opaque tonal MD3 surfaces, crisp 1px borders, minimal GPU overdraw
Window:SetMode("Glass")    -- Layered Liquid Glass with adjustable transparency & specular UIGradient edges
Window:SetGlassTransparency(0.34)
```

| Mode | Visual Surface | Border Style | Best For |
| :--- | :--- | :--- | :--- |
| **`Standard`** | Solid MD3 tonal surfaces (`Surface`, `SurfaceContainer`, `SurfaceContainerHigh`) | Crisp 1px `Outline` / `OutlineVariant` | Maximum contrast & lowest GPU cost |
| **`Glass`** | Translucent layered acrylic surfaces with dark modal scrims | Glossy specular `UIGradient` catchlight edge | Modern Liquid Glass aesthetics |

---

## Built-in Material Design 3 Themes (5 Themes + Seed Generator)

Every theme implements all 16 MD3 color tokens: `Primary`, `OnPrimary`, `PrimaryContainer`, `OnPrimaryContainer`, `Secondary`, `Surface`, `SurfaceContainerLow`, `SurfaceContainer`, `SurfaceContainerHigh`, `Outline`, `OutlineVariant`, `OnSurface`, `OnSurfaceVariant`, `Error`, `Success`, `Warning`.

| Theme Name | Primary Accent | Surface Base | Character |
| :--- | :--- | :--- | :--- |
| **`Lazy Sunset`** *(Default)* | `#FF7B54` (Sunset Coral) | `#141218` (Twilight Graphite) | Warm coral & amber on deep dark slate |
| **`Obsidian Cobalt`** | `#4C8DF6` (MD3 Cobalt) | `#0F131A` (Night Slate) | Crisp high-tech blue on obsidian |
| **`Emerald Mist`** | `#3DD68C` (Mint Emerald) | `#0E1513` (Pine Slate) | Fresh emerald on deep forest dark |
| **`Amethyst Night`** | `#B69DF8` (Lavender) | `#131118` (Deep Charcoal) | Soft royal violet on dark charcoal |
| **`Porcelain Light`** | `#4F46E5` (Indigo) | `#F5F6FA` (Milky Gray) | Clean daytime MD3 light palette |

### Theme Customization API

```lua
-- Smooth Tween-morphed theme switch
Window:SetTheme("Obsidian Cobalt")

-- Generate a full 16-token MD3 palette from any seed Color3 or Hex
local customTheme = LazySunset:GenerateThemeFromSeed(Color3.fromRGB(0, 200, 180), true)
LazySunset:AddTheme("Cyber Teal", customTheme)
Window:SetTheme("Cyber Teal")

-- Export / Import JSON
local json = LazySunset:ExportThemeJSON("Lazy Sunset")
local imported = LazySunset:ImportThemeJSON(json, "Imported Sunset")

-- Custom Background Image, Scale & Corner Radius
Window:SetBackgroundImage("rbxassetid://4483362458", 0.85)
Window:SetScale(1.1)
```

---

## Architecture for 30,000+ Line Hubs

Lazy Sunset is engineered from the ground up to maintain **0 FPS drop** and **`<15ms` startup** even in massive multi-game scripts:

1. **Zero Idle `RenderStepped` / `Heartbeat` Loops**
   - Window dragging, corner resizing, `Slider`, `RangeSlider`, `Colorpicker`, `FloatingHUD` drag, and `RadialWheel` pointer tracking connect `UserInputService.InputChanged` **only while actively pressed/open** and disconnect immediately on release.
   - `LiveGraph` and `FloatingHUD` run throttled `0.25s–1.0s` updates and automatically pause when their tab or window is hidden.
   - `PlayerPicker` updates strictly on `Players.PlayerAdded` / `Players.PlayerRemoving` events.
2. **Non-Blocking Async Startup (`<15ms`)**
   - `CreateWindow` and element constructors never yield the main thread.
   - `Footagesus/Icons` packs (`lucide`, `craft`, `geist`, `solar`, `sfsymbols`, `gravity`), `Players:GetUserThumbnailAsync`, custom URL assets, and remote `KeySystem` checks run asynchronously inside `task.spawn` with instant built-in fallbacks.
3. **Smart Tab Virtualization (Synchronous Handle API)**
   - Elements on unopened tabs/subtabs do not instantiate Roblox `GuiObject` trees or run `UIListLayout` / `AutomaticSize` until the user opens that tab.
   - Calling `Tab:CreateToggle(...)` **synchronously returns the full Element Handle** immediately (`Value`, `Flag`, `:Set()`, `:Get()`, `:OnChanged()`, `:Lock()`, `:Reset()`), so config loading and flag manipulation work before a tab is ever opened.
4. **`O(1)` Flat Registries (Zero `GetDescendants()`)**
   - `Window._themeBindings`: flat property map updated directly on theme/mode switches.
   - `Window.Flags[flag]`: direct `O(1)` lookup table for every flagged element.
   - `Window._commandIndex`: pre-indexed search array powering instant `Ctrl+K` `CommandPalette` filtering.
5. **Tween Manager & No Thread Spam**
   - Weak-keyed `ActiveTweens[instance][slot]` cancels previous tweens on the same property group before playing a new tween.
6. **Debounced Config I/O**
   - `AutoSave` batches rapid changes (such as dragging sliders) into a single `writefile` disk write `0.5s` after the final edit.
7. **Memory Guard (`Janitor`) & Zero Global Pollution**
   - Tracks every `RBXScriptConnection`, `Instance`, `Tween`, and background thread. Calling `Window:Destroy()` or re-executing the script cleans 100% of resources with zero writes to `_G` or `getgenv`.

---

## Cross-Executor Compatibility & Security

- **Services:** `cloneref` / `clonereference` wrapper for all Roblox services.
- **GUI Container:** Automatic `gethui()` → `syn.protect_gui` / `CoreGui` → `PlayerGui` fallback.
- **Secure Mode:** Randomized instance names (`SecureMode = true`) and clean re-execution replacement.
- **Polyfills:** `pcall`-guarded wrappers for `writefile`, `readfile`, `isfile`, `isfolder`, `makefolder`, `delfile`, `listfiles`, `setclipboard`, `getcustomasset`, and `request` / `http_request` / `game:HttpGet`.
- **PC + Mobile/Touch:** Full touch drag support, 8px drag-vs-tap threshold on `OpenButton`, and `0.45s` long-press (Mobile) or Right-Click (PC) for the universal element context menu.

---

## Icon System

Powered asynchronously by [`Footagesus/Icons`](https://github.com/Footagesus/Icons) (`Main-v2.lua` packs) with a built-in offline fallback dictionary:

- **Default pack (`lucide`):** `Icon = "sword"` or `"lucide:sword"`
- **Other packs:** `"craft:..."`, `"geist:..."`, `"solar:..."`, `"sfsymbols:..."`, `"gravity:..."`
- **Direct Roblox assets:** `"rbxassetid://4483362458"`, `4483362458`, `"rbxthumb://..."`, or URLs (`getcustomasset` fallback)
- **Thumbnail helpers:** `LazySunset:PlayerThumbnail(userId)`, `LazySunset:GameThumbnail(placeId)`, `LazySunset:GameIcon(placeId)`

---

## Complete API Reference

### Window, Navigation & Global Systems

| Method / Feature | Description |
| :--- | :--- |
| `LazySunset:CreateWindow(opts)` | Creates main window (`Title`, `Subtitle`, `Icon`, `Theme`, `Mode`, `GlassTransparency`, `Size`, `Scale`, `CornerRadius`, `DisplayOrder`/`ZIndex`, `UnlockMouse`, `BackgroundImage`, `BackgroundGradient`, `ToggleUIKeybind`, `SecureMode`, `Virtualize`, `Favorites`, `OpenButton`, `ConfigurationSaving`, `KeySystem`, `KeySettings`). |
| `Window:SetUnlockMouse(bool)` | Enables/disables native `Modal` cursor unlocking in FPS/First-Person games while the GUI is visible. |
| `Window:SetDisplayOrder(n)` | Sets `ScreenGui.DisplayOrder` (`SetZIndex` alias) to layer the GUI above or below other interfaces. |
| `Window:CreateTab(opts)` | Adds a sidebar tab with glowing active indicator bar. |
| `Tab:CreateSubTab(opts)` | Adds horizontal segmented MD3 sub-tabs below the page title. |
| `Window:Notify(opts)` | Displays stacked animated MD3 toast (`Title`, `Content`, `Type`: `"Info"|"Success"|"Warning"|"Error"`, `Duration`, `Icon`). |
| `Window:Dialog(opts)` | Displays modal dialog with backdrop scrim and `Filled`/`Tonal`/`Outlined`/`Danger` buttons. |
| `Window:OpenCommandPalette()` | Opens global search (`Ctrl+K` or sidebar search bar) to jump to any tab, sub-tab, element, or theme. |
| `Window:FloatingHUD(opts)` | Creates draggable corner HUD/Watermark (`ShowFPS`, `ShowPing`, `ShowTime`, `Interval`, `Tags`, `:SetTag()`, `:SetVisible()`). |
| `Window:RadialWheel(opts)` | Hold-to-open quick wheel up to 8 slots (`Key`, `Radius`, `Slots = { { Title, Icon, Callback } }`). |
| `Window.ConfigManager` | `:Save(name)`, `:Load(name)`, `:Delete(name)`, `:List()`, `:SetAutoLoad(name)`, `:GetAutoLoad()`, `:ResetAll()`, `:Export()`, `:Import(json)`. |
| `LazySunset:SetLocale(lang)` | Switches localization (`"en"`, `"ru"`, or custom via `LazySunset:AddLocale(lang, dict)`). |
| **Element Context Menu** | Right-click (PC) or Long-Press (Mobile) any card to Pin to **Favorites**, Bind Key, Reset to Default, or Copy Flag/Value. |

---

### Base Elements (16)

1. **`CreateButton`** — `Variant = "Filled" | "Tonal" | "Outlined"`, `Title`, `Desc`, `Icon`, `ButtonText`, `Callback`.
2. **`CreateToggle`** — `Style = "Switch" | "Checkbox"`, `Value`, `Flag`, `:Set()`, `:OnChanged()`.
3. **`CreateSlider`** — `Min`, `Max` (or `Range`), `Step`, `Suffix`, `Value`, editable right-side numeric input.
4. **`CreateDropdown`** — Single & `Multi = true`, built-in search (`Searchable`), option icons, `AllowNone`, `:Refresh(list, keepSelection)`.
5. **`CreateInput`** — Single-line or `MultiLine = true` textarea, `Numeric = true` / custom `Filter`, `InputIcon`, clear button.
6. **`CreateKeybind`** — `Mode = "Toggle" | "Hold" | "Always"`, conflict protection, `:GetState()`.
7. **`CreateColorpicker`** — Full HSV SV-square, Hue bar, Alpha slider, Hex & RGB input fields.
8. **`CreateParagraph`** — `Title`, `Content`, optional `Image`, optional inline `Buttons`.
9. **`CreateSection`** — Styled section header with icon and rule; delegates child methods to parent container.
10. **`CreateGroup`** — `Direction = "Row" | "Column"`, `Columns`, `Gap` container for side-by-side layouts.
11. **`CreateCode`** — Monospace code block with language badge and one-click `Copy` button.
12. **`CreateStat`** — Compact metric card (`Title`, `Value`, `Delta`, `Icon`, `:SetValue(val, delta)`).
13. **`CreateProgressBar`** — Smooth animated progress bar (`Value`, `Max`, `Suffix`, `:Set()`).
14. **`CreateConsole`** — Scrollable log output with `MaxLines` ring buffer (`:Log()`, `:Info()`, `:Success()`, `:Warn()`, `:Error()`, `:Clear()`).
15. **`CreateDivider`** — Clean horizontal rule with optional centered text.
16. **`CreateSpace`** — Configurable vertical spacer (`Height`).

---

### Extended MD3 Elements & Mechanics (20)

| # | Element / Mechanic | Highlights |
| :-: | :--- | :--- |
| 1 | **`ImageCard`** | `rbxassetid://`, numeric ID, `rbxthumb://`, or URL; custom `Size`/`Width`/`Height`/`AspectRatio`, `:SetSize()`, `ScaleType = "Fit"|"Crop"`, fullscreen **Lightbox**. |
| 2 | **`SubTabs`** | Horizontal segmented MD3 tabs under page header with horizontal scroll and lazy mounting. |
| 3 | **`RangeSlider`** | Dual-handle Min–Max slider on a single track (`Value = { min, max }`, `Step`, `Suffix`). |
| 4 | **`ChipGroup`** | Choice (single) and Filter (`Multi = true`) MD3 chips with optional per-chip `Icon`, auto-wrap, and `:Refresh()`. |
| 5 | **`Stepper`** | `- / value / +` counter with smooth hold acceleration and zero idle threads. |
| 6 | **`PlayerPicker`** | Compact dropdown player selector with async avatars, search, live distance while open, and Single/Multi support. |
| 7 | **`Accordion`** | Smoothly collapsible container with lazy child mounting (`Expanded`, `:Set(bool)`). |
| 8 | **`Callout`** | Semantic alert banner (`Type = "Info"|"Success"|"Warning"|"Error"`), action button, dismissible. |
| 9 | **`LiveGraph`** | Gradient MD3 sparkline with gridlines, `MIN`/`AVG`/`MAX`/`CUR` badges, `:Push(val)`, and throttled `Feed` paused when hidden. |
| 10 | **`KeyValueTable`** | Structured `Key — Value` rows with click-to-copy and `:SetRows()` / `:UpdateRow()`. |
| 11 | **`ImageCarousel`** | Full-view (`Fit` default) multi-image gallery with custom `Size`/`Height`, `:SetSize()`, animated dots, and Lightbox zoom. |
| 12 | **`RadialWheel`** | Up to 8 quick-access slots triggered on key hold (`Key`, `Slots`), event-driven pointer angle tracking. |
| 13 | **`CommandPalette`** | Instant `Ctrl+K` / sidebar search across tabs, subtabs, elements, and themes with scroll-to & highlight. |
| 14 | **`DualRenderEngine`** | Live `Standard` <-> `Glass` switching via `Window:SetMode()` + per-element `Style` / `:Customize()` overrides. |
| 15 | **`MD3 Seed Generator`** | `GenerateThemeFromSeed(color, isDark)` + theme `BackgroundImage` support + `ExportThemeJSON` / `ImportThemeJSON`. |
| 16 | **`Element Context Menu`** | Right-click (PC) or Long-Press (Mobile) for Bind Key, Favorite, Reset, Copy Flag/Value. |
| 17 | **`Favorites`** | Dedicated auto-tab in the sidebar syncing pinned elements with live toggle/run controls. |
| 18 | **`FloatingHUD`** | Draggable corner watermark/stats widget active even while the main window is hidden. |
| 19 | **`Extended ConfigManager`** | Named profiles, debounced `AutoSave` (0.5s), `AutoLoad`, `ResetAll`, clipboard `Export`/`Import`. |
| 20 | **`KeySystem + Dialog + Notify + Locale + OpenButton`** | Async KeySystem, stacked Toasts, modal Dialogs, `"en"`/`"ru"` localization, and drag-vs-tap `OpenButton`. |

---

## Repository Structure

```text
lazy-sunset/
├── main.lua      # Autonomous Lazy Sunset library module
├── example.lua   # Full showcase script covering every feature & element
└── README.md     # Documentation & API reference
```

---

## License

MIT License — Open-source and free to use in your Roblox Luau projects.

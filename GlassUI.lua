--[[
    GlassUI - Modern Translucent Glassmorphism UI Library for Roblox (Runtime / Executor)
    Single-file, zero external asset dependencies, programmatic Instance.new UI.

    Features:
    - Frosted dark glassmorphism aesthetic with crisp borders & smooth TweenService animations
    - Top bar: Custom branding, Profile/Config selector + Save button, Live global Search (Ctrl+K),
      "Stop all" master toggle kill-switch, Pin, Minimize, Close
    - Left sidebar: Tab navigation with active glow pill + Bottom Player Profile card (Avatar + Role badge)
    - 2-column Bento Card layout (Left / Right / Auto-balanced sections)
    - Components: Toggle (with optional inline Keybind & Badge), Slider (with Suffix, Precision & Reset button),
      Dropdown (overlay-rendered, never clipped, single or multi-select), Button, TextBox Input, Keybind, Label
    - Bottom live Status Bar (Ping, FPS, Hide keybind hint)
    - Bottom-right Toast Notifications (with status dot & optional keybind cap)
    - Config/Profile Save & Load (writefile/readfile with automatic in-memory fallback)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

local GlassUI = {
    Version = "1.0.0",
    Windows = {},
}

--------------------------------------------------------------------------------
-- Theme Palette
--------------------------------------------------------------------------------
local DefaultTheme = {
    Accent = Color3.fromRGB(56, 139, 253),
    AccentBright = Color3.fromRGB(96, 165, 250),
    AccentDark = Color3.fromRGB(37, 99, 235),

    WindowTop = Color3.fromRGB(26, 31, 41),
    WindowBottom = Color3.fromRGB(16, 20, 27),
    WindowTransparency = 0.14,

    CardBg = Color3.fromRGB(30, 37, 48),
    CardTransparency = 0.46,

    SurfaceBg = Color3.fromRGB(255, 255, 255),
    SurfaceTransparency = 0.93,
    SurfaceHoverTransparency = 0.88,

    Border = Color3.fromRGB(255, 255, 255),
    BorderTransparency = 0.85,
    WindowBorder = Color3.fromRGB(165, 185, 215),
    WindowBorderTransparency = 0.72,
    DividerTransparency = 0.90,

    TextPrimary = Color3.fromRGB(240, 244, 250),
    TextSecondary = Color3.fromRGB(194, 203, 217),
    TextMuted = Color3.fromRGB(134, 146, 165),

    ToggleOffBg = Color3.fromRGB(80, 89, 104),
    ToggleOffKnob = Color3.fromRGB(224, 230, 238),
    ToggleOnKnob = Color3.fromRGB(255, 255, 255),

    SliderTrack = Color3.fromRGB(72, 82, 98),
    SliderKnob = Color3.fromRGB(214, 232, 255),

    Success = Color3.fromRGB(52, 211, 153),
    Warning = Color3.fromRGB(251, 191, 36),
    Danger = Color3.fromRGB(248, 113, 113),

    FontRegular = Enum.Font.Gotham,
    FontMedium = Enum.Font.GothamMedium,
    FontSemiBold = Enum.Font.GothamSemibold,
    FontBold = Enum.Font.GothamBold,
}

--------------------------------------------------------------------------------
-- Utility Helpers
--------------------------------------------------------------------------------
local function mergeTheme(custom)
    local t = {}
    for k, v in pairs(DefaultTheme) do
        t[k] = v
    end
    if type(custom) == "table" then
        for k, v in pairs(custom) do
            t[k] = v
        end
    end
    return t
end

local function create(className, props, children)
    local inst = Instance.new(className)
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then
                inst[k] = v
            end
        end
    end
    if children then
        for _, child in ipairs(children) do
            child.Parent = inst
        end
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

local function addCorner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
        Parent = parent,
    })
end

local function addStroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or Color3.fromRGB(255, 255, 255),
        Transparency = transparency ~= nil and transparency or 0.85,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function addPadding(parent, top, right, bottom, left)
    return create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or top or 0),
        PaddingBottom = UDim.new(0, bottom or top or 0),
        PaddingLeft = UDim.new(0, left or right or top or 0),
        Parent = parent,
    })
end

local function tween(obj, duration, props, style, dir)
    local info = TweenInfo.new(
        duration or 0.18,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    )
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res then
            return res
        end
    end
    local ok, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and coreGui then
        local canParent = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = coreGui
            probe:Destroy()
        end)
        if canParent then
            return coreGui
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function protectGui(gui)
    if type(syn) == "table" and type(syn.protect_gui) == "function" then
        pcall(syn.protect_gui, gui)
    elseif type(protect_gui) == "function" then
        pcall(protect_gui, gui)
    end
end

local function safeCallback(fn, ...)
    if type(fn) ~= "function" then
        return
    end
    local ok, err = pcall(fn, ...)
    if not ok then
        warn("[GlassUI Callback Error] " .. tostring(err))
    end
end

local function roundNumber(val, decimals)
    local mult = 10 ^ (decimals or 0)
    return math.floor(val * mult + 0.5) / mult
end

local function formatNumber(val, decimals)
    decimals = decimals or 0
    if decimals <= 0 then
        return tostring(math.floor(val + 0.5))
    end
    local str = string.format("%." .. tostring(decimals) .. "f", val)
    str = str:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
    return str
end

local KeyCodeShortNames = {
    RightShift = "RShift",
    LeftShift = "LShift",
    RightControl = "RCtrl",
    LeftControl = "LCtrl",
    RightAlt = "RAlt",
    LeftAlt = "LAlt",
    Backspace = "Bksp",
    Return = "Enter",
    Escape = "Esc",
    Insert = "Insert",
    Delete = "Del",
    Space = "Space",
    One = "1", Two = "2", Three = "3", Four = "4", Five = "5",
    Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
}

local function normalizeKeyCode(key)
    if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
        return key
    elseif type(key) == "string" and #key > 0 then
        local exact = Enum.KeyCode[key]
        if exact then
            return exact
        end
        local upper = Enum.KeyCode[key:upper()]
        if upper then
            return upper
        end
    end
    return nil
end

local function keyCodeToLabel(kc)
    if not kc then
        return "None"
    end
    return KeyCodeShortNames[kc.Name] or kc.Name
end

--------------------------------------------------------------------------------
-- Filesystem Abstraction (with automatic in-memory fallback)
--------------------------------------------------------------------------------
local hasFS = (type(writefile) == "function")
    and (type(readfile) == "function")
    and (type(isfile) == "function")
    and (type(isfolder) == "function")
    and (type(makefolder) == "function")

local function fsEnsureFolder(path)
    if not hasFS then return end
    local ok, exists = pcall(isfolder, path)
    if ok and not exists then
        pcall(makefolder, path)
    end
end

local function fsWrite(path, content)
    if not hasFS then return false end
    local ok = pcall(writefile, path, content)
    return ok
end

local function fsRead(path)
    if not hasFS then return nil end
    local ok, exists = pcall(isfile, path)
    if ok and exists then
        local rok, data = pcall(readfile, path)
        if rok then return data end
    end
    return nil
end

local function fsListJson(folder)
    if not hasFS or type(listfiles) ~= "function" then
        return {}
    end
    local ok, files = pcall(listfiles, folder)
    if not ok or type(files) ~= "table" then
        return {}
    end
    local names = {}
    for _, filePath in ipairs(files) do
        local base = filePath:match("([^/\\]+)%.json$")
        if base then
            table.insert(names, base)
        end
    end
    return names
end

--------------------------------------------------------------------------------
-- Procedural Crisp Vector Icons (zero external assets / zero tofu risk)
-- Also accepts "rbxassetid://..." or numeric IDs for custom ImageLabel icons.
--------------------------------------------------------------------------------
local function createIcon(iconName, size, color, parent)
    size = size or 16
    color = color or Color3.fromRGB(205, 214, 228)

    local holder = create("Frame", {
        Name = "Icon",
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        Parent = parent,
    })

    if type(iconName) == "number" or (type(iconName) == "string" and (iconName:find("rbxassetid://") or iconName:match("^%d+$"))) then
        local asset = type(iconName) == "number" and ("rbxassetid://" .. tostring(iconName))
            or (iconName:find("rbxassetid://") and iconName or ("rbxassetid://" .. iconName))
        create("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = asset,
            ImageColor3 = color,
            ScaleType = Enum.ScaleType.Fit,
            Parent = holder,
        })
        return holder
    end

    local key = type(iconName) == "string" and iconName:lower() or "dot"
    local elements = {}

    local function bar(x, y, w, h, rot, radius)
        local f = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            Rotation = rot or 0,
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            Parent = holder,
        })
        if radius then
            addCorner(f, radius)
        end
        table.insert(elements, { inst = f, kind = "bg" })
        return f
    end

    local function ring(x, y, w, h, thick, radius)
        local f = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            BackgroundTransparency = 1,
            Parent = holder,
        })
        addCorner(f, radius or 99)
        local st = addStroke(f, color, 0, thick or 1.4)
        table.insert(elements, { inst = st, kind = "stroke" })
        return f
    end

    if key == "home" or key == "dashboard" then
        bar(0.32, 0.31, 0.44, 0.11, -38, 2)
        bar(0.68, 0.31, 0.44, 0.11, 38, 2)
        ring(0.5, 0.64, 0.56, 0.46, 1.4, 2)
        bar(0.5, 0.74, 0.18, 0.24, 0, 1)
    elseif key == "target" or key == "farm" or key == "crosshair" then
        ring(0.5, 0.5, 0.62, 0.62, 1.4, 99)
        bar(0.5, 0.5, 0.16, 0.16, 0, 99)
        bar(0.5, 0.12, 0.10, 0.22, 0, 1)
        bar(0.5, 0.88, 0.10, 0.22, 0, 1)
        bar(0.12, 0.5, 0.22, 0.10, 0, 1)
        bar(0.88, 0.5, 0.22, 0.10, 0, 1)
    elseif key == "sword" or key == "combat" or key == "pvp" then
        bar(0.5, 0.5, 0.84, 0.11, -45, 2)
        bar(0.5, 0.5, 0.84, 0.11, 45, 2)
        bar(0.28, 0.72, 0.28, 0.09, 45, 1)
        bar(0.72, 0.72, 0.28, 0.09, -45, 1)
    elseif key == "eye" or key == "visuals" or key == "esp" then
        ring(0.5, 0.5, 0.86, 0.48, 1.4, 99)
        bar(0.5, 0.5, 0.26, 0.26, 0, 99)
    elseif key == "bolt" or key == "movement" or key == "speed" then
        bar(0.45, 0.30, 0.14, 0.46, 22, 1)
        bar(0.50, 0.50, 0.44, 0.11, 0, 1)
        bar(0.55, 0.70, 0.14, 0.46, 22, 1)
    elseif key == "pin" or key == "teleport" or key == "teleports" or key == "map" then
        ring(0.5, 0.36, 0.48, 0.48, 1.4, 99)
        bar(0.5, 0.36, 0.16, 0.16, 0, 99)
        bar(0.41, 0.67, 0.34, 0.10, 56, 1)
        bar(0.59, 0.67, 0.34, 0.10, -56, 1)
    elseif key == "box" or key == "items" or key == "dungeon" or key == "bag" then
        ring(0.5, 0.58, 0.76, 0.54, 1.4, 2)
        ring(0.5, 0.26, 0.36, 0.22, 1.3, 2)
        bar(0.5, 0.52, 0.72, 0.09, 0, 1)
    elseif key == "settings" or key == "config" or key == "gear" then
        ring(0.5, 0.5, 0.58, 0.58, 1.5, 99)
        ring(0.5, 0.5, 0.24, 0.24, 1.3, 99)
        bar(0.5, 0.12, 0.14, 0.16, 0, 1)
        bar(0.5, 0.88, 0.14, 0.16, 0, 1)
        bar(0.12, 0.5, 0.16, 0.14, 0, 1)
        bar(0.88, 0.5, 0.16, 0.14, 0, 1)
    elseif key == "search" then
        ring(0.42, 0.42, 0.56, 0.56, 1.4, 99)
        bar(0.75, 0.75, 0.34, 0.12, 45, 2)
    elseif key == "save" then
        ring(0.5, 0.5, 0.76, 0.76, 1.4, 2)
        ring(0.5, 0.26, 0.40, 0.24, 1.2, 1)
        ring(0.5, 0.68, 0.48, 0.28, 1.2, 1)
    elseif key == "power" then
        ring(0.5, 0.54, 0.68, 0.68, 1.5, 99)
        bar(0.5, 0.24, 0.14, 0.40, 0, 2)
    elseif key == "tack" or key == "windowpin" then
        bar(0.58, 0.36, 0.42, 0.14, 45, 1)
        bar(0.48, 0.48, 0.50, 0.12, 45, 1)
        bar(0.28, 0.72, 0.40, 0.11, -45, 1)
    elseif key == "minimize" or key == "minus" then
        bar(0.5, 0.5, 0.68, 0.11, 0, 2)
    elseif key == "close" or key == "x" then
        bar(0.5, 0.5, 0.74, 0.11, 45, 2)
        bar(0.5, 0.5, 0.74, 0.11, -45, 2)
    elseif key == "chevron" or key == "down" then
        bar(0.36, 0.52, 0.36, 0.12, 42, 2)
        bar(0.64, 0.52, 0.36, 0.12, -42, 2)
    elseif key == "reset" or key == "undo" then
        ring(0.52, 0.54, 0.62, 0.62, 1.4, 99)
        bar(0.28, 0.30, 0.26, 0.11, -45, 1)
        bar(0.28, 0.30, 0.26, 0.11, 45, 1)
    elseif key == "crown" or key == "vip" or key == "premium" then
        bar(0.5, 0.74, 0.72, 0.11, 0, 1)
        bar(0.20, 0.52, 0.11, 0.44, -12, 1)
        bar(0.80, 0.52, 0.11, 0.44, 12, 1)
        bar(0.36, 0.52, 0.11, 0.38, 28, 1)
        bar(0.64, 0.52, 0.11, 0.38, -28, 1)
    elseif key == "check" then
        bar(0.34, 0.60, 0.34, 0.13, 45, 2)
        bar(0.62, 0.48, 0.56, 0.13, -45, 2)
    elseif key == "sliders" then
        bar(0.5, 0.26, 0.78, 0.10, 0, 2)
        bar(0.5, 0.52, 0.78, 0.10, 0, 2)
        bar(0.5, 0.78, 0.78, 0.10, 0, 2)
        bar(0.32, 0.26, 0.20, 0.20, 0, 99)
        bar(0.68, 0.52, 0.20, 0.20, 0, 99)
        bar(0.42, 0.78, 0.20, 0.20, 0, 99)
    else
        bar(0.5, 0.5, 0.42, 0.42, 0, 99)
    end

    local function setColor(newColor)
        for _, item in ipairs(elements) do
            if item.kind == "bg" then
                item.inst.BackgroundColor3 = newColor
            elseif item.kind == "stroke" then
                item.inst.Color = newColor
            end
        end
    end

    return holder, setColor
end

--------------------------------------------------------------------------------
-- Window Constructor
--------------------------------------------------------------------------------
function GlassUI:CreateWindow(options)
    options = options or {}
    local Theme = mergeTheme(options.Theme)

    local titleText = options.Title or "Script Hub"
    local toggleKey = normalizeKeyCode(options.ToggleKey) or Enum.KeyCode.Insert
    local windowSize = options.Size or UDim2.fromOffset(850, 520)
    local configFolder = options.ConfigFolder or "GlassUI_Configs"
    local defaultProfile = options.DefaultProfile or "Default"
    local initialProfiles = options.Profiles or { defaultProfile }
    local showProfileBar = options.ShowProfileBar ~= false
    local showStopAll = options.ShowStopAll ~= false
    local showSearch = options.ShowSearch ~= false
    local showUserCard = options.ShowUserCard ~= false
    local userRole = options.UserRole or "Premium"
    local displayName = options.UserName or (LocalPlayer and LocalPlayer.Name) or "Player"
    local guiName = "GlassUI_" .. titleText:gsub("%s+", "_")

    -- Clean up previous window of the same name on re-execution
    local guiParent = getGuiParent()
    local existing = guiParent:FindFirstChild(guiName)
    if existing then
        pcall(function() existing:Destroy() end)
    end

    local ScreenGui = create("ScreenGui", {
        Name = guiName,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    })
    protectGui(ScreenGui)
    ScreenGui.Parent = guiParent

    local Window = {
        Theme = Theme,
        ScreenGui = ScreenGui,
        Flags = {},
        Controls = {},       -- Flag -> control handle (for config save/load)
        Toggles = {},        -- All toggle handles (for Stop All)
        Keybinds = {},       -- Array of { Key = Enum.KeyCode, Callback = fn }
        Tabs = {},
        ActiveTab = nil,
        Connections = {},
        Visible = true,
        Minimized = false,
        Pinned = false,
        Destroyed = false,
        CurrentProfile = defaultProfile,
        Profiles = {},
        MemoryProfiles = {},
        ConfigFolder = configFolder,
        ToggleKey = toggleKey,
        _activeDropdownClose = nil,
    }

    local function connect(signal, fn)
        local conn = signal:Connect(fn)
        table.insert(Window.Connections, conn)
        return conn
    end

    -- Initialize profile list (merge provided + disk)
    local profileSet = {}
    for _, name in ipairs(initialProfiles) do
        if not profileSet[name] then
            profileSet[name] = true
            table.insert(Window.Profiles, name)
        end
    end
    fsEnsureFolder(configFolder)
    for _, diskName in ipairs(fsListJson(configFolder)) do
        if not profileSet[diskName] then
            profileSet[diskName] = true
            table.insert(Window.Profiles, diskName)
        end
    end
    if not profileSet[defaultProfile] then
        table.insert(Window.Profiles, 1, defaultProfile)
    end

    ----------------------------------------------------------------------------
    -- Overlay Layer (for Dropdown menus above all cards)
    ----------------------------------------------------------------------------
    local OverlayLayer = create("Frame", {
        Name = "OverlayLayer",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 100,
        Parent = ScreenGui,
    })

    local OverlayBlocker = create("TextButton", {
        Name = "OverlayBlocker",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Visible = false,
        ZIndex = 100,
        Parent = OverlayLayer,
    })

    local function closeActiveDropdown()
        if Window._activeDropdownClose then
            local fn = Window._activeDropdownClose
            Window._activeDropdownClose = nil
            fn()
        end
        OverlayBlocker.Visible = false
    end

    connect(OverlayBlocker.MouseButton1Click, closeActiveDropdown)

    ----------------------------------------------------------------------------
    -- Notification Container (Bottom-Right Toast Stack)
    ----------------------------------------------------------------------------
    local NotifyHolder = create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -20, 1, -20),
        Size = UDim2.fromOffset(320, 420),
        BackgroundTransparency = 1,
        ZIndex = 120,
        Parent = ScreenGui,
    })

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
        Parent = NotifyHolder,
    })

    function Window:Notify(opts)
        if Window.Destroyed then return end
        opts = type(opts) == "string" and { Text = opts } or (opts or {})
        local text = opts.Text or opts.Title or "Notification"
        local duration = opts.Duration or 3
        local keyText = opts.Keybind and (typeof(opts.Keybind) == "EnumItem" and keyCodeToLabel(opts.Keybind) or tostring(opts.Keybind)) or nil
        local kind = (opts.Type or "info"):lower()

        local dotColor = Theme.Accent
        if kind == "success" then dotColor = Theme.Success
        elseif kind == "warning" then dotColor = Theme.Warning
        elseif kind == "error" or kind == "danger" then dotColor = Theme.Danger
        elseif opts.Color then dotColor = opts.Color end

        local wrap = create("Frame", {
            Name = "ToastWrap",
            Size = UDim2.fromOffset(0, 40),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            Parent = NotifyHolder,
        })

        local toast = create("Frame", {
            Name = "Toast",
            Position = UDim2.fromOffset(48, 0),
            Size = UDim2.fromOffset(0, 40),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Color3.fromRGB(22, 27, 36),
            BackgroundTransparency = 1,
            ZIndex = 121,
            Parent = wrap,
        })
        addCorner(toast, 10)
        local toastStroke = addStroke(toast, Theme.WindowBorder, 1, 1)
        addPadding(toast, 0, 14, 0, 14)

        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 9),
            Parent = toast,
        })

        -- Glowing status dot
        local dotGlow = create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = dotColor,
            BackgroundTransparency = 0.72,
            ZIndex = 122,
            Parent = toast,
        })
        addCorner(dotGlow, 99)

        local dotCore = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = dotColor,
            BorderSizePixel = 0,
            ZIndex = 123,
            Parent = dotGlow,
        })
        addCorner(dotCore, 99)

        local msgLabel = create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = Theme.FontMedium,
            Text = text,
            TextColor3 = Theme.TextPrimary,
            TextSize = 13,
            TextTransparency = 1,
            ZIndex = 122,
            Parent = toast,
        })

        local sepLabel, capFrame, capText, capStroke
        if keyText and #keyText > 0 then
            sepLabel = create("TextLabel", {
                LayoutOrder = 3,
                Size = UDim2.fromOffset(8, 20),
                BackgroundTransparency = 1,
                Font = Theme.FontBold,
                Text = "·",
                TextColor3 = Theme.TextMuted,
                TextSize = 14,
                TextTransparency = 1,
                ZIndex = 122,
                Parent = toast,
            })

            capFrame = create("Frame", {
                LayoutOrder = 4,
                Size = UDim2.fromOffset(math.max(22, #keyText * 7 + 12), 22),
                BackgroundColor3 = Theme.SurfaceBg,
                BackgroundTransparency = 1,
                ZIndex = 122,
                Parent = toast,
            })
            addCorner(capFrame, 5)
            capStroke = addStroke(capFrame, Theme.Border, 1, 1)

            capText = create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Font = Theme.FontMedium,
                Text = keyText,
                TextColor3 = Theme.TextSecondary,
                TextSize = 11,
                TextTransparency = 1,
                ZIndex = 123,
                Parent = capFrame,
            })
        end

        -- Animate in
        tween(toast, 0.24, { Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 0.14 }, Enum.EasingStyle.Quint)
        tween(toastStroke, 0.24, { Transparency = 0.72 })
        tween(msgLabel, 0.22, { TextTransparency = 0 })
        if sepLabel then tween(sepLabel, 0.22, { TextTransparency = 0 }) end
        if capFrame then
            tween(capFrame, 0.22, { BackgroundTransparency = 0.92 })
            tween(capStroke, 0.22, { Transparency = 0.80 })
            tween(capText, 0.22, { TextTransparency = 0 })
        end

        task.delay(duration, function()
            if not wrap or not wrap.Parent then return end
            tween(toast, 0.24, { Position = UDim2.fromOffset(48, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(toastStroke, 0.22, { Transparency = 1 })
            tween(msgLabel, 0.20, { TextTransparency = 1 })
            tween(dotGlow, 0.20, { BackgroundTransparency = 1 })
            tween(dotCore, 0.20, { BackgroundTransparency = 1 })
            if sepLabel then tween(sepLabel, 0.20, { TextTransparency = 1 }) end
            if capFrame then
                tween(capFrame, 0.20, { BackgroundTransparency = 1 })
                tween(capStroke, 0.20, { Transparency = 1 })
                tween(capText, 0.20, { TextTransparency = 1 })
            end
            task.wait(0.26)
            if wrap and wrap.Parent then
                wrap:Destroy()
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- Main Glass Window Container
    ----------------------------------------------------------------------------
    local MainFrame = create("Frame", {
        Name = "MainWindow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = windowSize,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = Theme.WindowTransparency,
        ClipsDescendants = true,
        Parent = ScreenGui,
    })
    addCorner(MainFrame, 14)
    addStroke(MainFrame, Theme.WindowBorder, Theme.WindowBorderTransparency, 1)

    create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.WindowTop),
            ColorSequenceKeypoint.new(1, Theme.WindowBottom),
        }),
        Parent = MainFrame,
    })

    -- Subtle inner top highlight sheen for authentic glass edge
    create("Frame", {
        Name = "TopSheen",
        Size = UDim2.new(1, -28, 0, 1),
        Position = UDim2.fromOffset(14, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.86,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = MainFrame,
    })

    local UIScale = create("UIScale", {
        Scale = 0.96,
        Parent = MainFrame,
    })
    tween(UIScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    ----------------------------------------------------------------------------
    -- Top Header Bar (54px)
    ----------------------------------------------------------------------------
    local HeaderHeight = 54
    local SidebarWidth = 184

    local Header = create("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, HeaderHeight),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = MainFrame,
    })

    -- Header bottom divider
    create("Frame", {
        Name = "HeaderDivider",
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = Theme.DividerTransparency,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = Header,
    })

    -- Brand Area (Logo badge + Title)
    local BrandFrame = create("Frame", {
        Name = "Brand",
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(0, SidebarWidth - 14, 1, 0),
        BackgroundTransparency = 1,
        Parent = Header,
    })

    local LogoBox = create("Frame", {
        Name = "LogoBox",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Color3.fromRGB(14, 19, 30),
        BackgroundTransparency = 0.1,
        Parent = BrandFrame,
    })
    addCorner(LogoBox, 8)
    addStroke(LogoBox, Theme.Accent, 0.45, 1.2)

    if options.LogoImage then
        create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            Image = options.LogoImage,
            ScaleType = Enum.ScaleType.Fit,
            Parent = LogoBox,
        })
    else
        local glyph = options.LogoText or string.sub(titleText, 1, 1):upper()
        local logoTxt = create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Font = Theme.FontBold,
            Text = glyph,
            TextColor3 = Theme.AccentBright,
            TextSize = 17,
            Parent = LogoBox,
        })
        create("UIGradient", {
            Rotation = 45,
            Color = ColorSequence.new(Color3.fromRGB(125, 195, 255), Theme.Accent),
            Parent = logoTxt,
        })
    end

    create("TextLabel", {
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 40, 0.5, 0),
        Size = UDim2.new(1, -44, 0, 24),
        BackgroundTransparency = 1,
        Font = Theme.FontBold,
        Text = titleText,
        TextColor3 = Theme.TextPrimary,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = BrandFrame,
    })

    ----------------------------------------------------------------------------
    -- Header Controls (Profile selector + Save, Search bar, Stop all, Window buttons)
    ----------------------------------------------------------------------------
    local HeaderControls = create("Frame", {
        Name = "HeaderControls",
        Position = UDim2.fromOffset(SidebarWidth + 14, 0),
        Size = UDim2.new(1, -(SidebarWidth + 28), 1, 0),
        BackgroundTransparency = 1,
        Parent = Header,
    })

    -- Helper for sleek glass pill buttons in header
    local function makeHeaderPill(size, parent)
        local btn = create("TextButton", {
            Size = size,
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = Theme.SurfaceTransparency,
            AutoButtonColor = false,
            Text = "",
            Parent = parent,
        })
        addCorner(btn, 7)
        local st = addStroke(btn, Theme.Border, Theme.BorderTransparency, 1)
        connect(btn.MouseEnter, function()
            tween(btn, 0.14, { BackgroundTransparency = Theme.SurfaceHoverTransparency })
            tween(st, 0.14, { Transparency = 0.74 })
        end)
        connect(btn.MouseLeave, function()
            tween(btn, 0.14, { BackgroundTransparency = Theme.SurfaceTransparency })
            tween(st, 0.14, { Transparency = Theme.BorderTransparency })
        end)
        return btn, st
    end

    -- Helper for overlay dropdown menu (shared by Profile selector & Dropdown elements)
    local function openOverlayMenu(anchorObj, items, selectedLookup, onPick, multi, widthOverride)
        closeActiveDropdown()

        local absPos = anchorObj.AbsolutePosition
        local absSize = anchorObj.AbsoluteSize
        local overlayPos = OverlayLayer.AbsolutePosition
        local vpSize = OverlayLayer.AbsoluteSize
        local menuWidth = math.max(widthOverride or absSize.X, 130)
        local maxVisible = math.min(#items, 6)
        local itemH = 28
        local listH = maxVisible * (itemH + 2) + 10

        local relX = absPos.X - overlayPos.X
        local relY = absPos.Y - overlayPos.Y
        local posX = math.clamp(relX + absSize.X - menuWidth, 8, math.max(8, vpSize.X - menuWidth - 8))
        local posY = relY + absSize.Y + 6
        if posY + listH > vpSize.Y - 12 then
            posY = math.max(8, relY - listH - 6)
        end

        OverlayBlocker.Visible = true

        local menu = create("Frame", {
            Name = "DropdownMenu",
            Position = UDim2.fromOffset(posX, posY - 4),
            Size = UDim2.fromOffset(menuWidth, listH),
            BackgroundColor3 = Color3.fromRGB(22, 27, 36),
            BackgroundTransparency = 0.05,
            ClipsDescendants = true,
            ZIndex = 105,
            Parent = OverlayLayer,
        })
        addCorner(menu, 9)
        addStroke(menu, Theme.WindowBorder, 0.68, 1)

        local scroll = create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.fromOffset(0, #items * (itemH + 2) + 10),
            ZIndex = 106,
            Parent = menu,
        })
        addPadding(scroll, 5, 5, 5, 5)
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2),
            Parent = scroll,
        })

        local rowRefs = {}
        local function refreshChecks()
            for _, r in ipairs(rowRefs) do
                local active = selectedLookup(r.value)
                r.label.TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary
                r.bg.BackgroundTransparency = active and 0.88 or 1
                r.check.Visible = active
            end
        end

        for idx, optVal in ipairs(items) do
            local row = create("TextButton", {
                LayoutOrder = idx,
                Size = UDim2.new(1, 0, 0, itemH),
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 107,
                Parent = scroll,
            })
            addCorner(row, 6)

            local lbl = create("TextLabel", {
                Position = UDim2.fromOffset(9, 0),
                Size = UDim2.new(1, -30, 1, 0),
                BackgroundTransparency = 1,
                Font = Theme.FontMedium,
                Text = tostring(optVal),
                TextColor3 = Theme.TextSecondary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 108,
                Parent = row,
            })

            local checkIcon = createIcon("check", 12, Theme.AccentBright, row)
            checkIcon.AnchorPoint = Vector2.new(1, 0.5)
            checkIcon.Position = UDim2.new(1, -8, 0.5, 0)
            checkIcon.ZIndex = 108
            checkIcon.Visible = false

            table.insert(rowRefs, { value = optVal, bg = row, label = lbl, check = checkIcon })

            connect(row.MouseEnter, function()
                if not selectedLookup(optVal) then
                    tween(row, 0.1, { BackgroundTransparency = 0.93 })
                end
            end)
            connect(row.MouseLeave, function()
                if not selectedLookup(optVal) then
                    tween(row, 0.1, { BackgroundTransparency = 1 })
                end
            end)
            connect(row.MouseButton1Click, function()
                onPick(optVal)
                if multi then
                    refreshChecks()
                else
                    closeActiveDropdown()
                end
            end)
        end

        refreshChecks()
        tween(menu, 0.16, { Position = UDim2.fromOffset(posX, posY) }, Enum.EasingStyle.Quad)

        Window._activeDropdownClose = function()
            if menu and menu.Parent then
                menu:Destroy()
            end
        end
    end

    -- Config Save / Load API
    function Window:SaveConfig(profileName)
        profileName = profileName or Window.CurrentProfile
        local data = {}
        for flag, ctrl in pairs(Window.Controls) do
            if ctrl.Serialize then
                data[flag] = ctrl:Serialize()
            end
        end
        Window.MemoryProfiles[profileName] = data
        fsEnsureFolder(Window.ConfigFolder)
        local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
        if ok then
            fsWrite(Window.ConfigFolder .. "/" .. profileName .. ".json", encoded)
        end
        Window:Notify({
            Text = "Saved profile: " .. profileName,
            Type = "success",
            Duration = 2.4,
        })
    end

    function Window:LoadConfig(profileName)
        profileName = profileName or Window.CurrentProfile
        Window.CurrentProfile = profileName
        local data = nil
        local raw = fsRead(Window.ConfigFolder .. "/" .. profileName .. ".json")
        if raw then
            local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
            if ok and type(decoded) == "table" then
                data = decoded
            end
        end
        if not data then
            data = Window.MemoryProfiles[profileName]
        end
        if type(data) == "table" then
            for flag, val in pairs(data) do
                local ctrl = Window.Controls[flag]
                if ctrl and ctrl.Deserialize then
                    pcall(function() ctrl:Deserialize(val) end)
                end
            end
        end
        Window:Notify({
            Text = "Loaded profile: " .. profileName,
            Type = "info",
            Duration = 2.2,
        })
    end

    -- Left-aligned Profile Selector + Save Button
    local ProfileValueLabel
    if showProfileBar then
        local ProfileGroup = create("Frame", {
            Name = "ProfileGroup",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(118, 30),
            BackgroundTransparency = 1,
            Parent = HeaderControls,
        })

        local ProfileBtn = makeHeaderPill(UDim2.fromOffset(78, 30), ProfileGroup)
        ProfileValueLabel = create("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -28, 1, 0),
            BackgroundTransparency = 1,
            Font = Theme.FontMedium,
            Text = Window.CurrentProfile,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = ProfileBtn,
        })
        local profChevron = createIcon("chevron", 11, Theme.TextMuted, ProfileBtn)
        profChevron.AnchorPoint = Vector2.new(1, 0.5)
        profChevron.Position = UDim2.new(1, -8, 0.5, 0)

        connect(ProfileBtn.MouseButton1Click, function()
            openOverlayMenu(
                ProfileBtn,
                Window.Profiles,
                function(v) return v == Window.CurrentProfile end,
                function(picked)
                    ProfileValueLabel.Text = picked
                    Window:LoadConfig(picked)
                end,
                false,
                130
            )
        end)

        local SaveBtn = makeHeaderPill(UDim2.fromOffset(30, 30), ProfileGroup)
        SaveBtn.Position = UDim2.fromOffset(84, 0)
        local saveIcon = createIcon("save", 14, Theme.TextSecondary, SaveBtn)
        saveIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        saveIcon.Position = UDim2.fromScale(0.5, 0.5)

        connect(SaveBtn.MouseButton1Click, function()
            Window:SaveConfig(Window.CurrentProfile)
        end)
    end

    -- Right-aligned Controls Group (Search, Stop All, Pin, Minimize, Close)
    local RightGroup = create("Frame", {
        Name = "RightGroup",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(440, 30),
        BackgroundTransparency = 1,
        Parent = HeaderControls,
    })

    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        Parent = RightGroup,
    })

    -- Search Box ("Search features..." + Ctrl K badge)
    local SearchInput
    if showSearch then
        local SearchBox = create("Frame", {
            Name = "SearchBox",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(205, 30),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = Theme.SurfaceTransparency,
            Parent = RightGroup,
        })
        addCorner(SearchBox, 7)
        local searchStroke = addStroke(SearchBox, Theme.Border, Theme.BorderTransparency, 1)

        local searchIcon = createIcon("search", 13, Theme.TextMuted, SearchBox)
        searchIcon.AnchorPoint = Vector2.new(0, 0.5)
        searchIcon.Position = UDim2.new(0, 10, 0.5, 0)

        SearchInput = create("TextBox", {
            Position = UDim2.fromOffset(29, 0),
            Size = UDim2.new(1, -76, 1, 0),
            BackgroundTransparency = 1,
            Font = Theme.FontRegular,
            PlaceholderText = "Search features...",
            PlaceholderColor3 = Theme.TextMuted,
            Text = "",
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            Parent = SearchBox,
        })

        local CtrlKBadge = create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(38, 18),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.94,
            Parent = SearchBox,
        })
        addCorner(CtrlKBadge, 4)
        addStroke(CtrlKBadge, Theme.Border, 0.84, 1)
        create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Font = Theme.FontMedium,
            Text = "Ctrl K",
            TextColor3 = Theme.TextMuted,
            TextSize = 10,
            Parent = CtrlKBadge,
        })

        connect(SearchInput.Focused, function()
            tween(searchStroke, 0.14, { Color = Theme.Accent, Transparency = 0.35 })
        end)
        connect(SearchInput.FocusLost, function()
            tween(searchStroke, 0.14, { Color = Theme.Border, Transparency = Theme.BorderTransparency })
        end)
    end

    -- "Stop all" Button
    if showStopAll then
        local StopBtn = makeHeaderPill(UDim2.fromOffset(82, 30), RightGroup)
        StopBtn.LayoutOrder = 2

        local pwrIcon = createIcon("power", 13, Theme.TextPrimary, StopBtn)
        pwrIcon.AnchorPoint = Vector2.new(0, 0.5)
        pwrIcon.Position = UDim2.new(0, 10, 0.5, 0)

        create("TextLabel", {
            Position = UDim2.fromOffset(27, 0),
            Size = UDim2.new(1, -33, 1, 0),
            BackgroundTransparency = 1,
            Font = Theme.FontMedium,
            Text = "Stop all",
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = StopBtn,
        })

        connect(StopBtn.MouseButton1Click, function()
            local stopped = 0
            for _, tog in ipairs(Window.Toggles) do
                if tog:Get() then
                    tog:Set(false)
                    stopped = stopped + 1
                end
            end
            Window:Notify({
                Text = stopped > 0 and ("Stopped " .. tostring(stopped) .. " active feature" .. (stopped > 1 and "s" or "")) or "No active features",
                Type = stopped > 0 and "warning" or "info",
                Duration = 2.4,
            })
        end)
    end

    -- Window Chrome Buttons: Pin, Minimize, Close
    local function makeChromeBtn(iconName, order, onClick)
        local btn = create("TextButton", {
            LayoutOrder = order,
            Size = UDim2.fromOffset(26, 26),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            Parent = RightGroup,
        })
        addCorner(btn, 6)
        local ico, setIcoColor = createIcon(iconName, 13, Theme.TextSecondary, btn)
        ico.AnchorPoint = Vector2.new(0.5, 0.5)
        ico.Position = UDim2.fromScale(0.5, 0.5)

        connect(btn.MouseEnter, function()
            tween(btn, 0.12, { BackgroundTransparency = 0.90 })
            setIcoColor(Theme.TextPrimary)
        end)
        connect(btn.MouseLeave, function()
            tween(btn, 0.12, { BackgroundTransparency = 1 })
            setIcoColor(iconName == "tack" and Window.Pinned and Theme.AccentBright or Theme.TextSecondary)
        end)
        connect(btn.MouseButton1Click, function()
            onClick(setIcoColor)
        end)
        return btn, setIcoColor
    end

    makeChromeBtn("tack", 3, function(setIcoColor)
        Window.Pinned = not Window.Pinned
        setIcoColor(Window.Pinned and Theme.AccentBright or Theme.TextSecondary)
        Window:Notify({
            Text = Window.Pinned and "Window position pinned" or "Window position unpinned",
            Type = "info",
            Duration = 1.8,
        })
    end)

    local BodyContainer -- forward declare for minimize
    makeChromeBtn("minimize", 4, function()
        closeActiveDropdown()
        Window.Minimized = not Window.Minimized
        if Window.Minimized then
            BodyContainer.Visible = false
            tween(MainFrame, 0.22, { Size = UDim2.fromOffset(windowSize.X.Offset, HeaderHeight) }, Enum.EasingStyle.Quint)
        else
            tween(MainFrame, 0.22, { Size = windowSize }, Enum.EasingStyle.Quint)
            task.delay(0.1, function()
                if not Window.Minimized and BodyContainer then
                    BodyContainer.Visible = true
                end
            end)
        end
    end)

    makeChromeBtn("close", 5, function()
        Window:Destroy()
    end)

    ----------------------------------------------------------------------------
    -- Smooth Dragging via Header (Mouse + Touch)
    ----------------------------------------------------------------------------
    do
        local dragging = false
        local dragStart, startPos

        connect(Header.InputBegan, function(input)
            if Window.Pinned then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                closeActiveDropdown()
                dragging = true
                dragStart = input.Position
                startPos = MainFrame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)

        connect(UserInputService.InputChanged, function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - dragStart
                MainFrame.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- Body Container (Left Sidebar + Right Main Content)
    ----------------------------------------------------------------------------
    BodyContainer = create("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, HeaderHeight),
        Size = UDim2.new(1, 0, 1, -HeaderHeight),
        BackgroundTransparency = 1,
        Parent = MainFrame,
    })

    -- Left Sidebar
    local Sidebar = create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, SidebarWidth, 1, 0),
        BackgroundColor3 = Color3.fromRGB(10, 13, 18),
        BackgroundTransparency = 0.78,
        BorderSizePixel = 0,
        Parent = BodyContainer,
    })

    -- Sidebar vertical divider
    create("Frame", {
        Name = "SidebarDivider",
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = Theme.DividerTransparency,
        BorderSizePixel = 0,
        Parent = Sidebar,
    })

    local userCardSpace = showUserCard and 74 or 12

    local TabListScroll = create("ScrollingFrame", {
        Name = "TabList",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -1, 1, -userCardSpace),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Sidebar,
    })
    addPadding(TabListScroll, 12, 10, 10, 10)
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = TabListScroll,
    })

    -- Bottom User Profile Card
    if showUserCard then
        local UserCard = create("Frame", {
            Name = "UserCard",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -12),
            Size = UDim2.new(1, -20, 0, 52),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.92,
            Parent = Sidebar,
        })
        addCorner(UserCard, 10)
        addStroke(UserCard, Theme.Border, 0.86, 1)

        local AvatarBg = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = Color3.fromRGB(35, 43, 58),
            ClipsDescendants = true,
            Parent = UserCard,
        })
        addCorner(AvatarBg, 8)
        addStroke(AvatarBg, Theme.Border, 0.80, 1)

        local AvatarImg = create("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Crop,
            Parent = AvatarBg,
        })

        task.spawn(function()
            if LocalPlayer and LocalPlayer.UserId and LocalPlayer.UserId > 0 then
                local ok, thumb = pcall(function()
                    return Players:GetUserThumbnailAsync(
                        LocalPlayer.UserId,
                        Enum.ThumbnailType.HeadShot,
                        Enum.ThumbnailSize.Size100x100
                    )
                end)
                if ok and thumb and AvatarImg and AvatarImg.Parent then
                    AvatarImg.Image = thumb
                end
            end
        end)

        create("TextLabel", {
            Position = UDim2.fromOffset(49, 8),
            Size = UDim2.new(1, -55, 0, 16),
            BackgroundTransparency = 1,
            Font = Theme.FontSemiBold,
            Text = displayName,
            TextColor3 = Theme.TextPrimary,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = UserCard,
        })

        local RolePill = create("Frame", {
            Position = UDim2.fromOffset(49, 27),
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.82,
            Parent = UserCard,
        })
        addCorner(RolePill, 99)
        addStroke(RolePill, Theme.AccentBright, 0.52, 1)
        addPadding(RolePill, 0, 8, 0, 8)

        create("TextLabel", {
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = Theme.FontMedium,
            Text = userRole,
            TextColor3 = Color3.fromRGB(162, 206, 255),
            TextSize = 9,
            Parent = RolePill,
        })
    end

    ----------------------------------------------------------------------------
    -- Right Content Area (Pages + Search View + Bottom Status Bar)
    ----------------------------------------------------------------------------
    local FooterHeight = 30
    local ContentArea = create("Frame", {
        Name = "ContentArea",
        Position = UDim2.fromOffset(SidebarWidth, 0),
        Size = UDim2.new(1, -SidebarWidth, 1, 0),
        BackgroundTransparency = 1,
        Parent = BodyContainer,
    })

    local PageHeaderLabel = create("TextLabel", {
        Name = "PageGreeting",
        Position = UDim2.fromOffset(18, 14),
        Size = UDim2.new(1, -36, 0, 28),
        BackgroundTransparency = 1,
        Font = Theme.FontSemiBold,
        Text = options.Greeting or ("Welcome back, " .. displayName),
        TextColor3 = Theme.TextPrimary,
        TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = ContentArea,
    })

    local PagesContainer = create("Frame", {
        Name = "PagesContainer",
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 1, -(48 + FooterHeight)),
        BackgroundTransparency = 1,
        Parent = ContentArea,
    })

    -- Helper to create a 2-column Bento scrollable page
    local function createBentoPage(name)
        local scroll = create("ScrollingFrame", {
            Name = name,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.35,
            CanvasSize = UDim2.fromOffset(0, 0),
            Visible = false,
            Parent = PagesContainer,
        })
        addPadding(scroll, 4, 18, 12, 18)

        local cols = create("Frame", {
            Name = "Columns",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = scroll,
        })

        local leftCol = create("Frame", {
            Name = "LeftColumn",
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(0.5, -6, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = cols,
        })
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 12),
            Parent = leftCol,
        })

        local rightCol = create("Frame", {
            Name = "RightColumn",
            Position = UDim2.new(0.5, 6, 0, 0),
            Size = UDim2.new(0.5, -6, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = cols,
        })
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 12),
            Parent = rightCol,
        })

        local function syncCanvas()
            local h = math.max(leftCol.AbsoluteSize.Y, rightCol.AbsoluteSize.Y)
            scroll.CanvasSize = UDim2.fromOffset(0, h + 20)
        end

        connect(leftCol:GetPropertyChangedSignal("AbsoluteSize"), syncCanvas)
        connect(rightCol:GetPropertyChangedSignal("AbsoluteSize"), syncCanvas)

        return scroll, leftCol, rightCol, syncCanvas
    end

    -- Dedicated Search Results Page
    local SearchPage, SearchLeft, SearchRight, SyncSearchCanvas = createBentoPage("SearchResults")
    local SearchEmptyLabel = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 120),
        BackgroundTransparency = 1,
        Font = Theme.FontMedium,
        Text = "No matching features found.",
        TextColor3 = Theme.TextMuted,
        TextSize = 13,
        Visible = false,
        Parent = SearchPage,
    })

    -- Bottom Status Bar (Ping · FPS · [Insert] Hide)
    local FooterLabel = create("TextLabel", {
        Name = "StatusFooter",
        Position = UDim2.new(0, 18, 1, -FooterHeight),
        Size = UDim2.new(1, -36, 0, FooterHeight),
        BackgroundTransparency = 1,
        Font = Theme.FontRegular,
        Text = "0 ms  ·  60 FPS  ·  [" .. keyCodeToLabel(toggleKey) .. "] Hide",
        TextColor3 = Theme.TextMuted,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ContentArea,
    })

    -- Live Ping & FPS updater
    do
        local frameCount = 0
        local lastTick = os.clock()
        local currentFps = 60

        connect(RunService.RenderStepped, function()
            frameCount = frameCount + 1
            local now = os.clock()
            local elapsed = now - lastTick
            if elapsed >= 0.5 then
                currentFps = math.floor(frameCount / elapsed + 0.5)
                frameCount = 0
                lastTick = now

                local pingMs = 0
                pcall(function()
                    local net = Stats:FindFirstChild("Network")
                    local srv = net and net:FindFirstChild("ServerStatsItem")
                    local dataPing = srv and srv:FindFirstChild("Data Ping")
                    if dataPing then
                        pingMs = math.floor(dataPing:GetValue() + 0.5)
                    end
                end)

                FooterLabel.Text = string.format(
                    "%d ms  ·  %d FPS  ·  [%s] Hide",
                    pingMs,
                    currentFps,
                    keyCodeToLabel(Window.ToggleKey)
                )
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- Live Global Search Logic
    ----------------------------------------------------------------------------
    local allSections = {}
    local isSearching = false

    local function applySearchFilter(query)
        closeActiveDropdown()
        local trimmed = (query or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()

        if trimmed == "" then
            if isSearching then
                isSearching = false
                SearchPage.Visible = false
                SearchEmptyLabel.Visible = false
                for _, sec in ipairs(allSections) do
                    sec.Card.Parent = sec.OriginColumn
                    sec.Card.LayoutOrder = sec.OriginOrder
                    sec.Card.Visible = true
                    for _, item in ipairs(sec.Items) do
                        item.Row.Visible = true
                    end
                end
                if Window.ActiveTab then
                    Window.ActiveTab.Page.Visible = true
                    PageHeaderLabel.Text = Window.ActiveTab.HeaderText
                end
            end
            return
        end

        isSearching = true
        for _, tab in ipairs(Window.Tabs) do
            tab.Page.Visible = false
        end
        SearchPage.Visible = true
        PageHeaderLabel.Text = 'Search results for "' .. query .. '"'

        local matchCount = 0
        for _, sec in ipairs(allSections) do
            local secMatches = sec.Title:lower():find(trimmed, 1, true) ~= nil
            local anyItem = false
            for _, item in ipairs(sec.Items) do
                local itemMatch = secMatches or (item.Name:lower():find(trimmed, 1, true) ~= nil)
                item.Row.Visible = itemMatch
                if itemMatch then
                    anyItem = true
                end
            end
            if anyItem then
                matchCount = matchCount + 1
                sec.Card.Parent = (matchCount % 2 == 1) and SearchLeft or SearchRight
                sec.Card.LayoutOrder = matchCount
                sec.Card.Visible = true
            else
                sec.Card.Parent = sec.OriginColumn
                sec.Card.Visible = false
            end
        end
        SearchEmptyLabel.Visible = (matchCount == 0)
        task.defer(SyncSearchCanvas)
    end

    if SearchInput then
        connect(SearchInput:GetPropertyChangedSignal("Text"), function()
            applySearchFilter(SearchInput.Text)
        end)
    end

    ----------------------------------------------------------------------------
    -- Global Input Handling (Hide ToggleKey, Ctrl+K Search, Inline Keybinds)
    ----------------------------------------------------------------------------
    Window._listeningKeybind = false

    function Window:SetVisible(state)
        closeActiveDropdown()
        Window.Visible = state
        if state then
            MainFrame.Visible = true
            UIScale.Scale = 0.96
            tween(UIScale, 0.20, { Scale = 1 }, Enum.EasingStyle.Quad)
        else
            tween(UIScale, 0.14, { Scale = 0.96 }, Enum.EasingStyle.Quad)
            task.delay(0.14, function()
                if not Window.Visible and MainFrame then
                    MainFrame.Visible = false
                end
            end)
        end
    end

    connect(UserInputService.InputBegan, function(input, gameProcessed)
        if Window.Destroyed then return end
        if Window._listeningKeybind then return end

        -- Ctrl + K focuses search bar
        if SearchInput and input.KeyCode == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            if not Window.Visible then
                Window:SetVisible(true)
            end
            SearchInput:CaptureFocus()
            return
        end

        if UserInputService:GetFocusedTextBox() then return end

        if input.KeyCode == Window.ToggleKey then
            Window:SetVisible(not Window.Visible)
            return
        end

        if gameProcessed then return end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            for _, bind in ipairs(Window.Keybinds) do
                if bind.Key and input.KeyCode == bind.Key then
                    safeCallback(bind.Callback)
                end
            end
        end
    end)

    function Window:SetToggleKey(newKey)
        local kc = normalizeKeyCode(newKey)
        if kc then
            Window.ToggleKey = kc
        end
    end

    function Window:Destroy()
        if Window.Destroyed then return end
        Window.Destroyed = true
        closeActiveDropdown()
        for _, conn in ipairs(Window.Connections) do
            pcall(function() conn:Disconnect() end)
        end
        Window.Connections = {}
        if ScreenGui and ScreenGui.Parent then
            ScreenGui:Destroy()
        end
    end

    ----------------------------------------------------------------------------
    -- Tab API
    ----------------------------------------------------------------------------
    function Window:SelectTab(targetTab)
        if isSearching and SearchInput then
            SearchInput.Text = ""
            applySearchFilter("")
        end
        closeActiveDropdown()

        for _, tab in ipairs(Window.Tabs) do
            local active = (tab == targetTab)
            tab.Page.Visible = active
            tween(tab.Button, 0.16, { BackgroundTransparency = active and 0.90 or 1 })
            tween(tab.Stroke, 0.16, { Transparency = active and 0.84 or 1 })
            tween(tab.Indicator, 0.18, {
                BackgroundTransparency = active and 0 or 1,
                Size = UDim2.fromOffset(3, active and 18 or 6),
            })
            tween(tab.Label, 0.16, { TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary })
            tab.SetIconColor(active and Theme.TextPrimary or Theme.TextMuted)
        end

        Window.ActiveTab = targetTab
        PageHeaderLabel.Text = targetTab.HeaderText
    end

    function Window:AddTab(tabOpts)
        tabOpts = type(tabOpts) == "string" and { Name = tabOpts } or (tabOpts or {})
        local tabName = tabOpts.Name or ("Tab " .. tostring(#Window.Tabs + 1))
        local tabIcon = tabOpts.Icon or "dot"
        local headerText = tabOpts.Header or (tabOpts.Greeting) or (#Window.Tabs == 0 and (options.Greeting or ("Welcome back, " .. displayName)) or tabName)

        local tabBtn = create("TextButton", {
            Name = "Tab_" .. tabName,
            LayoutOrder = #Window.Tabs + 1,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            Parent = TabListScroll,
        })
        addCorner(tabBtn, 8)
        local tabStroke = addStroke(tabBtn, Theme.Border, 1, 1)

        -- Left blue accent bar for active tab
        local indicator = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(3, 6),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = tabBtn,
        })
        addCorner(indicator, 99)

        local icoFrame, setIconColor = createIcon(tabIcon, 15, Theme.TextMuted, tabBtn)
        icoFrame.AnchorPoint = Vector2.new(0, 0.5)
        icoFrame.Position = UDim2.new(0, 12, 0.5, 0)

        local tabLabel = create("TextLabel", {
            Position = UDim2.fromOffset(35, 0),
            Size = UDim2.new(1, -42, 1, 0),
            BackgroundTransparency = 1,
            Font = Theme.FontMedium,
            Text = tabName,
            TextColor3 = Theme.TextSecondary,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tabBtn,
        })

        local page, leftCol, rightCol, syncCanvas = createBentoPage("Page_" .. tabName)

        local Tab = {
            Name = tabName,
            HeaderText = headerText,
            Button = tabBtn,
            Stroke = tabStroke,
            Indicator = indicator,
            Label = tabLabel,
            SetIconColor = setIconColor or function() end,
            Page = page,
            LeftColumn = leftCol,
            RightColumn = rightCol,
            LeftCount = 0,
            RightCount = 0,
            Sections = {},
        }

        connect(tabBtn.MouseEnter, function()
            if Window.ActiveTab ~= Tab then
                tween(tabBtn, 0.14, { BackgroundTransparency = 0.94 })
            end
        end)
        connect(tabBtn.MouseLeave, function()
            if Window.ActiveTab ~= Tab then
                tween(tabBtn, 0.14, { BackgroundTransparency = 1 })
            end
        end)
        connect(tabBtn.MouseButton1Click, function()
            Window:SelectTab(Tab)
        end)

        table.insert(Window.Tabs, Tab)
        if #Window.Tabs == 1 then
            Window:SelectTab(Tab)
        end

        ------------------------------------------------------------------------
        -- Section Card API (Bento Card inside Left or Right Column)
        ------------------------------------------------------------------------
        function Tab:AddSection(secOpts)
            secOpts = type(secOpts) == "string" and { Title = secOpts } or (secOpts or {})
            local secTitle = secOpts.Title or secOpts.Name or "SECTION"
            local side = (secOpts.Side or "Auto"):lower()

            local targetCol, orderNum
            if side == "left" then
                Tab.LeftCount = Tab.LeftCount + 1
                targetCol = Tab.LeftColumn
                orderNum = Tab.LeftCount
            elseif side == "right" then
                Tab.RightCount = Tab.RightCount + 1
                targetCol = Tab.RightColumn
                orderNum = Tab.RightCount
            else
                if Tab.LeftCount <= Tab.RightCount then
                    Tab.LeftCount = Tab.LeftCount + 1
                    targetCol = Tab.LeftColumn
                    orderNum = Tab.LeftCount
                else
                    Tab.RightCount = Tab.RightCount + 1
                    targetCol = Tab.RightColumn
                    orderNum = Tab.RightCount
                end
            end

            local Card = create("Frame", {
                Name = "Section_" .. secTitle,
                LayoutOrder = orderNum,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.CardBg,
                BackgroundTransparency = Theme.CardTransparency,
                Parent = targetCol,
            })
            addCorner(Card, 12)
            addStroke(Card, Theme.Border, 0.87, 1)
            addPadding(Card, 12, 14, 12, 14)

            create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 8),
                Parent = Card,
            })

            create("TextLabel", {
                Name = "SectionTitle",
                LayoutOrder = 0,
                Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1,
                Font = Theme.FontSemiBold,
                Text = secTitle:upper(),
                TextColor3 = Theme.TextMuted,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Card,
            })

            local Section = {
                Title = secTitle,
                Card = Card,
                OriginColumn = targetCol,
                OriginOrder = orderNum,
                Items = {},
            }
            table.insert(Tab.Sections, Section)
            table.insert(allSections, Section)

            local function registerRow(name, row)
                table.insert(Section.Items, { Name = name, Row = row })
                task.defer(syncCanvas)
            end

            -- Helper for inline Keybind Cap (clickable to rebind)
            local function attachKeycap(parentRow, initialKey, onTrigger, onChanged)
                local currentKey = normalizeKeyCode(initialKey)
                local bindEntry = { Key = currentKey, Callback = onTrigger }
                table.insert(Window.Keybinds, bindEntry)

                local cap = create("TextButton", {
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(math.max(20, #keyCodeToLabel(currentKey) * 7 + 10), 19),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = 0.94,
                    AutoButtonColor = false,
                    Font = Theme.FontMedium,
                    Text = keyCodeToLabel(currentKey),
                    TextColor3 = Theme.TextMuted,
                    TextSize = 10,
                    Parent = parentRow,
                })
                addCorner(cap, 5)
                local capStroke = addStroke(cap, Theme.Border, 0.82, 1)

                local function setKey(newKc, fromUser)
                    currentKey = newKc
                    bindEntry.Key = newKc
                    local txt = keyCodeToLabel(newKc)
                    cap.Text = txt
                    cap.Size = UDim2.fromOffset(math.max(20, #txt * 7 + 10), 19)
                    if fromUser then
                        safeCallback(onChanged, newKc)
                    end
                end

                connect(cap.MouseButton1Click, function()
                    if Window._listeningKeybind then return end
                    Window._listeningKeybind = true
                    cap.Text = "..."
                    cap.TextColor3 = Theme.AccentBright
                    tween(capStroke, 0.12, { Color = Theme.Accent, Transparency = 0.3 })

                    local listener
                    listener = UserInputService.InputBegan:Connect(function(inp)
                        if inp.UserInputType == Enum.UserInputType.Keyboard then
                            listener:Disconnect()
                            task.defer(function() Window._listeningKeybind = false end)
                            if inp.KeyCode == Enum.KeyCode.Escape then
                                setKey(currentKey, false)
                            elseif inp.KeyCode == Enum.KeyCode.Backspace then
                                setKey(nil, true)
                            else
                                setKey(inp.KeyCode, true)
                            end
                            cap.TextColor3 = Theme.TextMuted
                            tween(capStroke, 0.12, { Color = Theme.Border, Transparency = 0.82 })
                        end
                    end)
                end)

                return {
                    Get = function() return currentKey end,
                    Set = setKey,
                    Button = cap,
                }
            end

            --------------------------------------------------------------------
            -- Component 1: Toggle (supports inline Keybind & Crown/VIP Badge)
            --------------------------------------------------------------------
            function Section:AddToggle(opts)
                opts = opts or {}
                local name = opts.Name or "Toggle"
                local flag = opts.Flag or (secTitle .. "_" .. name)
                local value = opts.Default == true
                local notifyOnKey = opts.NotifyOnKeybind ~= false

                local row = create("Frame", {
                    Name = "Toggle_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    Parent = Card,
                })

                -- Left side (Label + optional Keycap + optional Badge icon)
                local leftMeta = create("Frame", {
                    Size = UDim2.new(1, -46, 1, 0),
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Parent = row,
                })
                create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 7),
                    Parent = leftMeta,
                })

                create("TextLabel", {
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(0, 20),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Font = Theme.FontRegular,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = leftMeta,
                })

                -- Switch Pill on Right (38x20)
                local switchBtn = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(38, 20),
                    BackgroundColor3 = value and Theme.Accent or Theme.ToggleOffBg,
                    BackgroundTransparency = value and 0 or 0.25,
                    AutoButtonColor = false,
                    Text = "",
                    Parent = row,
                })
                addCorner(switchBtn, 99)
                local switchStroke = addStroke(switchBtn, value and Theme.AccentBright or Theme.Border, value and 0.45 or 0.82, 1)

                local knob = create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundColor3 = value and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
                    BorderSizePixel = 0,
                    Parent = switchBtn,
                })
                addCorner(knob, 99)

                local keyHandle = nil

                local ToggleHandle = {}
                function ToggleHandle:Set(newVal, silent)
                    newVal = newVal == true
                    if value == newVal then return end
                    value = newVal
                    Window.Flags[flag] = value

                    tween(switchBtn, 0.18, {
                        BackgroundColor3 = value and Theme.Accent or Theme.ToggleOffBg,
                        BackgroundTransparency = value and 0 or 0.25,
                    })
                    tween(switchStroke, 0.18, {
                        Color = value and Theme.AccentBright or Theme.Border,
                        Transparency = value and 0.45 or 0.82,
                    })
                    tween(knob, 0.18, {
                        Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                        BackgroundColor3 = value and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
                    }, Enum.EasingStyle.Quint)

                    if not silent then
                        safeCallback(opts.Callback, value)
                    end
                end

                function ToggleHandle:Get()
                    return value
                end

                function ToggleHandle:Serialize()
                    return {
                        Value = value,
                        Key = keyHandle and keyHandle.Get() and keyHandle.Get().Name or nil,
                    }
                end

                function ToggleHandle:Deserialize(data)
                    if type(data) == "table" then
                        if data.Value ~= nil then
                            ToggleHandle:Set(data.Value)
                        end
                        if keyHandle and data.Key then
                            keyHandle.Set(normalizeKeyCode(data.Key))
                        end
                    elseif type(data) == "boolean" then
                        ToggleHandle:Set(data)
                    end
                end

                if opts.Keybind then
                    keyHandle = attachKeycap(leftMeta, opts.Keybind, function()
                        ToggleHandle:Set(not value)
                        if notifyOnKey then
                            Window:Notify({
                                Text = name .. (value and " on" or " off"),
                                Keybind = keyHandle.Get(),
                                Type = value and "info" or "warning",
                                Duration = 2.2,
                            })
                        end
                    end)
                end

                if opts.Badge then
                    local badgeIcon = createIcon(opts.Badge == true and "crown" or tostring(opts.Badge), 13, Theme.TextMuted, leftMeta)
                    badgeIcon.LayoutOrder = 3
                end

                connect(switchBtn.MouseButton1Click, function()
                    ToggleHandle:Set(not value)
                end)

                Window.Flags[flag] = value
                Window.Controls[flag] = ToggleHandle
                table.insert(Window.Toggles, ToggleHandle)
                registerRow(name, row)
                return ToggleHandle
            end

            --------------------------------------------------------------------
            -- Component 2: Slider (with live Suffix + Precision + Reset button)
            --------------------------------------------------------------------
            function Section:AddSlider(opts)
                opts = opts or {}
                local name = opts.Name or "Slider"
                local flag = opts.Flag or (secTitle .. "_" .. name)
                local minVal = opts.Min or 0
                local maxVal = opts.Max or 100
                local decimals = opts.Decimals or (opts.Increment and opts.Increment < 1 and 1 or 0)
                local defaultVal = math.clamp(opts.Default ~= nil and opts.Default or minVal, minVal, maxVal)
                local suffix = opts.Suffix or ""
                local value = roundNumber(defaultVal, decimals)

                local row = create("Frame", {
                    Name = "Slider_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    Parent = Card,
                })

                create("TextLabel", {
                    Size = UDim2.new(0, 104, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Theme.FontRegular,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = row,
                })

                -- Reset button on far right
                local resetBtn = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = row,
                })
                local resetIco, setResetColor = createIcon("reset", 12, Theme.TextMuted, resetBtn)
                resetIco.AnchorPoint = Vector2.new(0.5, 0.5)
                resetIco.Position = UDim2.fromScale(0.5, 0.5)

                connect(resetBtn.MouseEnter, function() setResetColor(Theme.TextPrimary) end)
                connect(resetBtn.MouseLeave, function() setResetColor(Theme.TextMuted) end)

                -- Value display
                local valueLabel = create("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -20, 0.5, 0),
                    Size = UDim2.fromOffset(40, 20),
                    BackgroundTransparency = 1,
                    Font = Theme.FontMedium,
                    Text = formatNumber(value, decimals) .. suffix,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = row,
                })

                -- Track Hitbox
                local trackHit = create("TextButton", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 108, 0.5, 0),
                    Size = UDim2.new(1, -172, 0, 20),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = row,
                })

                local trackBg = create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.new(1, 0, 0, 4),
                    BackgroundColor3 = Theme.SliderTrack,
                    BackgroundTransparency = 0.25,
                    BorderSizePixel = 0,
                    Parent = trackHit,
                })
                addCorner(trackBg, 99)

                local initPct = (maxVal > minVal) and ((value - minVal) / (maxVal - minVal)) or 0
                local trackFill = create("Frame", {
                    Size = UDim2.new(initPct, 0, 1, 0),
                    BackgroundColor3 = Theme.Accent,
                    BorderSizePixel = 0,
                    Parent = trackBg,
                })
                addCorner(trackFill, 99)

                local thumb = create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(initPct, 0, 0.5, 0),
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundColor3 = Theme.SliderKnob,
                    BorderSizePixel = 0,
                    Parent = trackBg,
                })
                addCorner(thumb, 99)
                addStroke(thumb, Color3.fromRGB(255, 255, 255), 0.35, 1)

                local SliderHandle = {}

                function SliderHandle:Set(newVal, silent)
                    local clamped = math.clamp(roundNumber(tonumber(newVal) or minVal, decimals), minVal, maxVal)
                    value = clamped
                    Window.Flags[flag] = value
                    local pct = (maxVal > minVal) and ((value - minVal) / (maxVal - minVal)) or 0
                    trackFill.Size = UDim2.new(pct, 0, 1, 0)
                    thumb.Position = UDim2.new(pct, 0, 0.5, 0)
                    valueLabel.Text = formatNumber(value, decimals) .. suffix
                    if not silent then
                        safeCallback(opts.Callback, value)
                    end
                end

                function SliderHandle:Get()
                    return value
                end

                function SliderHandle:Reset()
                    SliderHandle:Set(defaultVal)
                end

                function SliderHandle:Serialize()
                    return value
                end

                function SliderHandle:Deserialize(v)
                    if type(v) == "number" then
                        SliderHandle:Set(v)
                    end
                end

                local sliding = false
                local function updateFromX(inputX)
                    local rel = math.clamp((inputX - trackBg.AbsolutePosition.X) / math.max(1, trackBg.AbsoluteSize.X), 0, 1)
                    local raw = minVal + (maxVal - minVal) * rel
                    if opts.Increment and opts.Increment > 0 then
                        raw = math.floor(raw / opts.Increment + 0.5) * opts.Increment
                    end
                    SliderHandle:Set(raw)
                end

                connect(trackHit.InputBegan, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = true
                        tween(thumb, 0.1, { Size = UDim2.fromOffset(14, 14) })
                        updateFromX(input.Position.X)
                        input.Changed:Connect(function()
                            if input.UserInputState == Enum.UserInputState.End then
                                sliding = false
                                tween(thumb, 0.1, { Size = UDim2.fromOffset(12, 12) })
                            end
                        end)
                    end
                end)

                connect(UserInputService.InputChanged, function(input)
                    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        updateFromX(input.Position.X)
                    end
                end)

                connect(resetBtn.MouseButton1Click, function()
                    SliderHandle:Reset()
                end)

                Window.Flags[flag] = value
                Window.Controls[flag] = SliderHandle
                registerRow(name, row)
                return SliderHandle
            end

            --------------------------------------------------------------------
            -- Component 3: Dropdown (Single or Multi-Select, Overlay Menu)
            --------------------------------------------------------------------
            function Section:AddDropdown(opts)
                opts = opts or {}
                local name = opts.Name or "Dropdown"
                local flag = opts.Flag or (secTitle .. "_" .. name)
                local items = opts.Options or opts.Items or {}
                local multi = opts.Multi == true

                local selected
                if multi then
                    selected = {}
                    if type(opts.Default) == "table" then
                        for _, v in ipairs(opts.Default) do
                            selected[v] = true
                        end
                    end
                else
                    selected = opts.Default ~= nil and opts.Default or items[1] or "None"
                end

                local function formatSelected()
                    if not multi then
                        return tostring(selected or "None")
                    end
                    local list = {}
                    for _, item in ipairs(items) do
                        if selected[item] then
                            table.insert(list, tostring(item))
                        end
                    end
                    if #list == 0 then return "None" end
                    if #list <= 2 then return table.concat(list, ", ") end
                    return tostring(#list) .. " selected"
                end

                local row = create("Frame", {
                    Name = "Dropdown_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    Parent = Card,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -126, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Theme.FontRegular,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = row,
                })

                local trigger = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(118, 25),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = Theme.SurfaceTransparency,
                    AutoButtonColor = false,
                    Text = "",
                    Parent = row,
                })
                addCorner(trigger, 6)
                local trigStroke = addStroke(trigger, Theme.Border, Theme.BorderTransparency, 1)

                local valLbl = create("TextLabel", {
                    Position = UDim2.fromOffset(9, 0),
                    Size = UDim2.new(1, -26, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Theme.FontRegular,
                    Text = formatSelected(),
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = trigger,
                })

                local chev = createIcon("chevron", 10, Theme.TextMuted, trigger)
                chev.AnchorPoint = Vector2.new(1, 0.5)
                chev.Position = UDim2.new(1, -7, 0.5, 0)

                connect(trigger.MouseEnter, function()
                    tween(trigger, 0.12, { BackgroundTransparency = Theme.SurfaceHoverTransparency })
                    tween(trigStroke, 0.12, { Transparency = 0.72 })
                end)
                connect(trigger.MouseLeave, function()
                    tween(trigger, 0.12, { BackgroundTransparency = Theme.SurfaceTransparency })
                    tween(trigStroke, 0.12, { Transparency = Theme.BorderTransparency })
                end)

                local DropdownHandle = {}

                function DropdownHandle:Set(newVal, silent)
                    if multi then
                        selected = {}
                        if type(newVal) == "table" then
                            for k, v in pairs(newVal) do
                                if type(k) == "number" then
                                    selected[v] = true
                                elseif v == true then
                                    selected[k] = true
                                end
                            end
                        end
                    else
                        selected = newVal
                    end
                    Window.Flags[flag] = selected
                    valLbl.Text = formatSelected()
                    if not silent then
                        safeCallback(opts.Callback, selected)
                    end
                end

                function DropdownHandle:Get()
                    return selected
                end

                function DropdownHandle:SetOptions(newList)
                    items = newList or {}
                    if not multi and not table.find(items, selected) then
                        selected = items[1] or "None"
                        valLbl.Text = formatSelected()
                    end
                end

                function DropdownHandle:Serialize()
                    if multi then
                        local arr = {}
                        for k, v in pairs(selected) do
                            if v then table.insert(arr, k) end
                        end
                        return arr
                    end
                    return selected
                end

                function DropdownHandle:Deserialize(v)
                    DropdownHandle:Set(v)
                end

                connect(trigger.MouseButton1Click, function()
                    openOverlayMenu(
                        trigger,
                        items,
                        function(optVal)
                            return multi and (selected[optVal] == true) or (selected == optVal)
                        end,
                        function(picked)
                            if multi then
                                selected[picked] = not selected[picked]
                                Window.Flags[flag] = selected
                                valLbl.Text = formatSelected()
                                safeCallback(opts.Callback, selected)
                            else
                                DropdownHandle:Set(picked)
                            end
                        end,
                        multi,
                        140
                    )
                end)

                Window.Flags[flag] = selected
                Window.Controls[flag] = DropdownHandle
                registerRow(name, row)
                return DropdownHandle
            end

            --------------------------------------------------------------------
            -- Component 4: Button
            --------------------------------------------------------------------
            function Section:AddButton(opts)
                opts = opts or {}
                local name = opts.Name or "Button"
                local accentStyle = opts.Primary == true

                local btn = create("TextButton", {
                    Name = "Button_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 29),
                    BackgroundColor3 = accentStyle and Theme.Accent or Theme.SurfaceBg,
                    BackgroundTransparency = accentStyle and 0.20 or Theme.SurfaceTransparency,
                    AutoButtonColor = false,
                    Font = Theme.FontMedium,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 12,
                    Parent = Card,
                })
                addCorner(btn, 7)
                local st = addStroke(btn, accentStyle and Theme.AccentBright or Theme.Border, accentStyle and 0.45 or Theme.BorderTransparency, 1)

                connect(btn.MouseEnter, function()
                    tween(btn, 0.12, { BackgroundTransparency = accentStyle and 0.08 or Theme.SurfaceHoverTransparency })
                    tween(st, 0.12, { Transparency = accentStyle and 0.25 or 0.72 })
                end)
                connect(btn.MouseLeave, function()
                    tween(btn, 0.12, { BackgroundTransparency = accentStyle and 0.20 or Theme.SurfaceTransparency })
                    tween(st, 0.12, { Transparency = accentStyle and 0.45 or Theme.BorderTransparency })
                end)
                connect(btn.MouseButton1Click, function()
                    safeCallback(opts.Callback)
                end)

                registerRow(name, btn)
                return {
                    SetText = function(_, t) btn.Text = tostring(t) end,
                    Instance = btn,
                }
            end

            --------------------------------------------------------------------
            -- Component 5: Text Input
            --------------------------------------------------------------------
            function Section:AddInput(opts)
                opts = opts or {}
                local name = opts.Name or "Input"
                local flag = opts.Flag or (secTitle .. "_" .. name)
                local value = tostring(opts.Default or "")

                local row = create("Frame", {
                    Name = "Input_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    Parent = Card,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -126, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Theme.FontRegular,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = row,
                })

                local boxWrap = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(118, 25),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = Theme.SurfaceTransparency,
                    Parent = row,
                })
                addCorner(boxWrap, 6)
                local boxStroke = addStroke(boxWrap, Theme.Border, Theme.BorderTransparency, 1)

                local box = create("TextBox", {
                    Position = UDim2.fromOffset(8, 0),
                    Size = UDim2.new(1, -16, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Theme.FontRegular,
                    PlaceholderText = opts.Placeholder or "Type here...",
                    PlaceholderColor3 = Theme.TextMuted,
                    Text = value,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                    Parent = boxWrap,
                })

                local InputHandle = {}
                function InputHandle:Set(newText, silent)
                    value = tostring(newText or "")
                    box.Text = value
                    Window.Flags[flag] = value
                    if not silent then
                        safeCallback(opts.Callback, value)
                    end
                end
                function InputHandle:Get() return value end
                function InputHandle:Serialize() return value end
                function InputHandle:Deserialize(v) InputHandle:Set(v) end

                connect(box.Focused, function()
                    tween(boxStroke, 0.14, { Color = Theme.Accent, Transparency = 0.35 })
                end)
                connect(box.FocusLost, function(enterPressed)
                    tween(boxStroke, 0.14, { Color = Theme.Border, Transparency = Theme.BorderTransparency })
                    value = box.Text
                    Window.Flags[flag] = value
                    safeCallback(opts.Callback, value, enterPressed)
                end)

                Window.Flags[flag] = value
                Window.Controls[flag] = InputHandle
                registerRow(name, row)
                return InputHandle
            end

            --------------------------------------------------------------------
            -- Component 6: Standalone Keybind
            --------------------------------------------------------------------
            function Section:AddKeybind(opts)
                opts = opts or {}
                local name = opts.Name or "Keybind"
                local flag = opts.Flag or (secTitle .. "_" .. name)

                local row = create("Frame", {
                    Name = "Keybind_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    Parent = Card,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -66, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Theme.FontRegular,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = row,
                })

                local holder = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(60, 22),
                    BackgroundTransparency = 1,
                    Parent = row,
                })
                create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Parent = holder,
                })

                local kb = attachKeycap(holder, opts.Default or Enum.KeyCode.RightShift, function()
                    safeCallback(opts.Callback, kb.Get())
                end, function(newKey)
                    Window.Flags[flag] = newKey
                    safeCallback(opts.OnChanged, newKey)
                end)

                local KeyHandle = {
                    Get = kb.Get,
                    Set = function(_, kc)
                        local norm = normalizeKeyCode(kc)
                        kb.Set(norm)
                        Window.Flags[flag] = norm
                    end,
                    Serialize = function()
                        local k = kb.Get()
                        return k and k.Name or nil
                    end,
                    Deserialize = function(_, v)
                        kb.Set(normalizeKeyCode(v))
                        Window.Flags[flag] = kb.Get()
                    end,
                }

                Window.Flags[flag] = kb.Get()
                Window.Controls[flag] = KeyHandle
                registerRow(name, row)
                return KeyHandle
            end

            --------------------------------------------------------------------
            -- Component 7: Label / Info Row
            --------------------------------------------------------------------
            function Section:AddLabel(text)
                local lbl = create("TextLabel", {
                    Name = "Label",
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Font = Theme.FontRegular,
                    Text = tostring(text or ""),
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 12,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Card,
                })
                registerRow(tostring(text or ""), lbl)
                return {
                    Set = function(_, newText) lbl.Text = tostring(newText) end,
                    Instance = lbl,
                }
            end

            return Section
        end

        return Tab
    end

    table.insert(GlassUI.Windows, Window)
    return Window
end

return GlassUI

--[[
    GlassUI v2.1 — Liquid Glass UI Library for Roblox (Runtime / Executor)
    Single-file, real Lucide vector icons, BuilderSans typography, Apple Liquid Glass aesthetic.

    Features:
    - Liquid Glass frosted look: smooth Lighting BlurEffect (works on ALL Roblox graphics levels 1-10)
      + smoked midnight-blue slate tint (#0F172A -> #162032) + top-down glass reflection + luminous 1px rims
    - Real Lucide vector icons (65+ verified assets) + 45° tilted Pin + custom neon logo via rbxassetid or getcustomasset URL
    - Modern BuilderSans FontFace typography with high-contrast readable slate/off-white hierarchy
    - Unified Profile + Save glass pill, framed Stop all pill, live Ctrl+K search, floating sidebar tab pill
    - Zero-clipping 2-column Bento layout with dedicated 36px live Status Bar (Ping · FPS · [Insert] Hide)
    - Refined 38x20 toggles, auto-sized compact dropdowns, wide balanced sliders with subtle reset icon
    - Bottom-right Liquid Glass toast notifications on shortcut toggles & manual Window:Notify()
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

local GlassUI = {
    Version = "3.0.1",
    Windows = {},
}

--------------------------------------------------------------------------------
-- Verified Lucide Vector Icons (Official Roblox Lucide Pack)
--------------------------------------------------------------------------------
local LucideIcons = {
    ["activity"]       = "rbxassetid://10709752035",
    ["alert-triangle"] = "rbxassetid://10709753149",
    ["arrow-right"]    = "rbxassetid://10709768347",
    ["arrow-up-right"] = "rbxassetid://10709768787",
    ["backpack"]       = "rbxassetid://10709769841",
    ["bell"]           = "rbxassetid://10709775704",
    ["box"]            = "rbxassetid://10709782497",
    ["briefcase"]      = "rbxassetid://10709782662",
    ["check"]          = "rbxassetid://10709790644",
    ["check-circle"]   = "rbxassetid://10709790387",
    ["chevron-down"]   = "rbxassetid://10709790948",
    ["chevron-right"]  = "rbxassetid://10709791437",
    ["chevron-up"]     = "rbxassetid://10709791523",
    ["clipboard"]      = "rbxassetid://10709799288",
    ["code"]           = "rbxassetid://10709810463",
    ["compass"]        = "rbxassetid://10709811445",
    ["copy"]           = "rbxassetid://10709812159",
    ["cpu"]            = "rbxassetid://10709813383",
    ["crosshair"]      = "rbxassetid://10709818534",
    ["crown"]          = "rbxassetid://10709818626",
    ["eye"]            = "rbxassetid://10723346959",
    ["feather"]        = "rbxassetid://10723354671",
    ["flame"]          = "rbxassetid://10723376114",
    ["folder"]         = "rbxassetid://10723387563",
    ["gamepad-2"]      = "rbxassetid://10723395215",
    ["gauge"]          = "rbxassetid://10723395708",
    ["gem"]            = "rbxassetid://10723396000",
    ["globe"]          = "rbxassetid://10723404337",
    ["heart"]          = "rbxassetid://10723406885",
    ["home"]           = "rbxassetid://10723407389",
    ["info"]           = "rbxassetid://10723415903",
    ["key"]            = "rbxassetid://10723416652",
    ["key-round"]      = "rbxassetid://83619031955390",
    ["layers"]         = "rbxassetid://10723424505",
    ["loader-2"]       = "rbxassetid://10723433935",
    ["lock"]           = "rbxassetid://10723434711",
    ["map-pin"]        = "rbxassetid://10734886004",
    ["minus"]          = "rbxassetid://10734896206",
    ["moon"]           = "rbxassetid://10734897102",
    ["move"]           = "rbxassetid://10734900011",
    ["navigation"]     = "rbxassetid://10734906744",
    ["package"]        = "rbxassetid://10734909540",
    ["palette"]        = "rbxassetid://10734910430",
    ["pin"]            = "rbxassetid://120978111007514",
    ["pin-off"]        = "rbxassetid://127696372451750",
    ["play"]           = "rbxassetid://10734923549",
    ["power"]          = "rbxassetid://10734930466",
    ["refresh-cw"]     = "rbxassetid://10734933222",
    ["rocket"]         = "rbxassetid://10734934585",
    ["rotate-ccw"]     = "rbxassetid://10734940376",
    ["save"]           = "rbxassetid://10734941499",
    ["search"]         = "rbxassetid://10734943674",
    ["settings"]       = "rbxassetid://10734950309",
    ["shield"]         = "rbxassetid://10734951847",
    ["sliders"]        = "rbxassetid://10734963400",
    ["square"]         = "rbxassetid://10734965702",
    ["star"]           = "rbxassetid://10734966248",
    ["sun"]            = "rbxassetid://10734974297",
    ["sword"]          = "rbxassetid://10734975486",
    ["swords"]         = "rbxassetid://10734975692",
    ["target"]         = "rbxassetid://10734977012",
    ["terminal"]       = "rbxassetid://10734982144",
    ["trash"]          = "rbxassetid://10747362393",
    ["trash-2"]        = "rbxassetid://10747362241",
    ["trophy"]         = "rbxassetid://10747363809",
    ["unlock"]         = "rbxassetid://10747366027",
    ["user"]           = "rbxassetid://10747373176",
    ["users"]          = "rbxassetid://10747373426",
    ["wind"]           = "rbxassetid://10747382750",
    ["wrench"]         = "rbxassetid://10747383470",
    ["x"]              = "rbxassetid://10747384394",
    ["x-circle"]       = "rbxassetid://10747383819",
}

local IconAliases = {
    dashboard = "home",
    farm      = "crosshair",
    combat    = "swords",
    pvp       = "swords",
    visuals   = "eye",
    esp       = "eye",
    movement  = "wind",
    bolt      = "wind",
    speed     = "wind",
    teleport  = "map-pin",
    teleports = "map-pin",
    map       = "map-pin",
    items     = "briefcase",
    dungeon   = "briefcase",
    bag       = "briefcase",
    config    = "settings",
    gear      = "settings",
    tack      = "pin",
    windowpin = "pin",
    minimize  = "minus",
    close     = "x",
    chevron   = "chevron-down",
    down      = "chevron-down",
    reset     = "rotate-ccw",
    undo      = "rotate-ccw",
    vip       = "crown",
    premium   = "crown",
}

local SpriteIcons = {
    ["discord"] = {
        Image = "rbxassetid://116504596652500",
        RectOffset = Vector2.new(0, 192),
        RectSize = Vector2.new(96, 96),
    },
}

local ASSETS = {
    Shadow     = "rbxassetid://8992230677",
    NoiseLight = "rbxassetid://9968344105",
    NoiseGrain = "rbxassetid://9968344227",
    RadialGlow = "rbxassetid://284205403", -- Verified pure-alpha soft circular radial glow
}

GlassUI.Icons = LucideIcons

--------------------------------------------------------------------------------
-- Modern Typography (BuilderSans FontFace)
--------------------------------------------------------------------------------
local function makeFont(weight, fallbackEnum)
    local ok, fontObj = pcall(function()
        return Font.new("rbxasset://fonts/families/BuilderSans.json", weight, Enum.FontStyle.Normal)
    end)
    if ok and fontObj then
        return fontObj
    end
    return Font.fromEnum(fallbackEnum or Enum.Font.GothamMedium)
end

local Fonts = {
    Regular  = makeFont(Enum.FontWeight.Medium, Enum.Font.GothamMedium),
    Medium   = makeFont(Enum.FontWeight.Medium, Enum.Font.GothamMedium),
    SemiBold = makeFont(Enum.FontWeight.SemiBold, Enum.Font.GothamSemibold),
    Bold     = makeFont(Enum.FontWeight.Bold, Enum.Font.GothamBold),
}

--------------------------------------------------------------------------------
-- Smoked Midnight-Blue Liquid Glass Palette
--------------------------------------------------------------------------------
local DefaultTheme = {
    Accent       = Color3.fromRGB(59, 130, 246),  -- #3B82F6
    AccentBright = Color3.fromRGB(96, 165, 250),  -- #60A5FA
    AccentDeep   = Color3.fromRGB(37, 99, 235),   -- #2563EB

    -- Deep smoked midnight-slate glass (#0F172A / #162032)
    WindowTop          = Color3.fromRGB(22, 33, 52),  -- #162134
    WindowMid          = Color3.fromRGB(17, 26, 43),  -- #111A2B
    WindowBottom       = Color3.fromRGB(14, 22, 38),  -- #0E1626
    WindowTransparency = 0.22,

    CardBg           = Color3.fromRGB(22, 32, 52),    -- Floating frosted slate cards
    CardTransparency = 0.46,

    SurfaceBg                = Color3.fromRGB(255, 255, 255),
    SurfaceTransparency      = 0.92, -- rgba(255,255,255,0.08)
    SurfaceHoverTransparency = 0.86,

    Border             = Color3.fromRGB(255, 255, 255),
    WindowBorderTop    = Color3.fromRGB(226, 238, 255),
    WindowBorderBottom = Color3.fromRGB(148, 163, 184),
    DividerTransparency = 0.87,

    -- High-contrast crisp text hierarchy matching reference
    TextTitle     = Color3.fromRGB(255, 255, 255), -- #FFFFFF (Script Hub, Welcome back)
    TextPrimary   = Color3.fromRGB(241, 245, 249), -- #F1F5F9 (option labels, active items, buttons)
    TextValue     = Color3.fromRGB(248, 250, 252), -- #F8FAFC (slider numeric values)
    TextSecondary = Color3.fromRGB(203, 213, 225), -- #CBD5E1 (inactive sidebar links)
    TextSection   = Color3.fromRGB(148, 163, 184), -- #94A3B8 (card uppercase headers)
    TextMuted     = Color3.fromRGB(148, 163, 184), -- #94A3B8 (placeholders, footer)
    KeycapText    = Color3.fromRGB(203, 213, 225), -- #CBD5E1

    ToggleOffBg   = Color3.fromRGB(82, 96, 118),   -- Clean slate pill OFF
    ToggleOffKnob = Color3.fromRGB(226, 232, 240), -- #E2E8F0
    ToggleOnKnob  = Color3.fromRGB(255, 255, 255),

    SliderTrack = Color3.fromRGB(74, 88, 110),
    SliderKnob  = Color3.fromRGB(226, 232, 240),   -- Soft frosted ice gray #E2E8F0

    Success = Color3.fromRGB(52, 211, 153),
    Warning = Color3.fromRGB(251, 191, 36),
    Danger  = Color3.fromRGB(248, 113, 113),

    FontRegular  = Fonts.Regular,
    FontMedium   = Fonts.Medium,
    FontSemiBold = Fonts.SemiBold,
    FontBold     = Fonts.Bold,
}

--------------------------------------------------------------------------------
-- Utility Helpers
--------------------------------------------------------------------------------
local function mergeTheme(custom)
    local t = {}
    for k, v in pairs(DefaultTheme) do t[k] = v end
    if type(custom) == "table" then
        for k, v in pairs(custom) do t[k] = v end
    end
    return t
end

local function create(className, props, children)
    local inst = Instance.new(className)
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then inst[k] = v end
        end
    end
    if children then
        for _, child in ipairs(children) do child.Parent = inst end
    end
    if props and props.Parent then inst.Parent = props.Parent end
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
        Transparency = transparency ~= nil and transparency or 0.80,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

-- Luminous Liquid Glass border: UIStroke.Transparency = 0 so UIGradient controls exact top->bottom alpha
local function addGlassRim(parent, topAlphaTrans, bottomAlphaTrans, topColor, bottomColor, thickness)
    local st = addStroke(parent, Color3.fromRGB(255, 255, 255), 0, thickness or 1)
    local grad = create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(
            topColor or Color3.fromRGB(226, 238, 255),
            bottomColor or Color3.fromRGB(148, 163, 184)
        ),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, topAlphaTrans or 0.76),
            NumberSequenceKeypoint.new(0.55, ((topAlphaTrans or 0.76) + (bottomAlphaTrans or 0.85)) * 0.5),
            NumberSequenceKeypoint.new(1, bottomAlphaTrans or 0.85),
        }),
        Parent = st,
    })
    return st, grad
end

-- Subtle Apple Liquid Glass top reflection sheen (rgba(255,255,255,0.08) -> 0.0)
local function addGlassSheen(parent, height, topTrans, zIndex, cornerRadius)
    local sheen = create("Frame", {
        Name = "LiquidSheen",
        Size = UDim2.new(1, 0, 0, height or 90),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = zIndex or 3,
        Parent = parent,
    })
    if cornerRadius then
        addCorner(sheen, cornerRadius)
    end
    create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, topTrans or 0.92),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = sheen,
    })
    return sheen
end

local function addDropShadow(parent, transparency, pad, zIndex)
    pad = pad or 48
    return create("ImageLabel", {
        Name = "DropShadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 5),
        Size = UDim2.new(1, pad * 2, 1, pad * 2),
        BackgroundTransparency = 1,
        Image = ASSETS.Shadow,
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = transparency or 0.42,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(99, 99, 99, 99),
        ZIndex = zIndex or 0,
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
        if ok and res then return res end
    end
    local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
    if ok and coreGui then
        local canParent = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = coreGui
            probe:Destroy()
        end)
        if canParent then return coreGui end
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
    if type(fn) ~= "function" then return end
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
    RightShift = "RShift", LeftShift = "LShift",
    RightControl = "RCtrl", LeftControl = "LCtrl",
    RightAlt = "RAlt", LeftAlt = "LAlt",
    Backspace = "Bksp", Return = "Enter", Escape = "Esc",
    Insert = "Insert", Delete = "Del", Space = "Space",
    One = "1", Two = "2", Three = "3", Four = "4", Five = "5",
    Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
}

local function normalizeKeyCode(key)
    if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
        return key
    elseif type(key) == "string" and #key > 0 then
        return Enum.KeyCode[key] or Enum.KeyCode[key:upper()]
    end
    return nil
end

local function keyCodeToLabel(kc)
    if not kc then return "None" end
    return KeyCodeShortNames[kc.Name] or kc.Name
end

--------------------------------------------------------------------------------
-- Real Lucide Icon Resolver
--------------------------------------------------------------------------------
local function resolveIconAsset(iconInput)
    if type(iconInput) == "number" then
        return "rbxassetid://" .. tostring(iconInput)
    end
    if type(iconInput) ~= "string" or #iconInput == 0 then
        return LucideIcons["layers"]
    end
    if iconInput:find("rbxassetid://") or iconInput:find("rbxasset://") or iconInput:find("rbxthumb://") then
        return iconInput
    end
    if iconInput:match("^%d+$") then
        return "rbxassetid://" .. iconInput
    end
    local key = iconInput:lower():gsub("^lucide%-", "")
    if LucideIcons[key] then return LucideIcons[key] end
    local alias = IconAliases[key]
    if alias and LucideIcons[alias] then return LucideIcons[alias] end
    return LucideIcons["layers"]
end

local function createIcon(iconName, size, color, parent, zIndex, rotation)
    size = size or 16
    color = color or Color3.fromRGB(203, 213, 225)

    local spriteKey = type(iconName) == "string" and iconName:lower():gsub("^lucide%-", "") or nil
    local sprite = spriteKey and SpriteIcons[spriteKey] or nil

    local img = create("ImageLabel", {
        Name = "Icon",
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        Image = sprite and sprite.Image or resolveIconAsset(iconName),
        ImageRectOffset = sprite and sprite.RectOffset or Vector2.new(0, 0),
        ImageRectSize = sprite and sprite.RectSize or Vector2.new(0, 0),
        ImageColor3 = color,
        Rotation = rotation or 0,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = zIndex or 5,
        Parent = parent,
    })

    local function setColor(newColor, animate)
        if animate then
            tween(img, 0.14, { ImageColor3 = newColor })
        else
            img.ImageColor3 = newColor
        end
    end

    return img, setColor
end

--------------------------------------------------------------------------------
-- Filesystem Abstraction & Remote Custom Asset Loader (getcustomasset)
--------------------------------------------------------------------------------
local hasFS = (type(writefile) == "function")
    and (type(readfile) == "function")
    and (type(isfile) == "function")
    and (type(isfolder) == "function")
    and (type(makefolder) == "function")

local getCustomAssetFn = (type(getcustomasset) == "function" and getcustomasset)
    or (type(getsynasset) == "function" and getsynasset)
    or nil

local function fsEnsureFolder(path)
    if not hasFS then return end
    local ok, exists = pcall(isfolder, path)
    if ok and not exists then pcall(makefolder, path) end
end

local function fsWrite(path, content)
    if not hasFS then return false end
    return pcall(writefile, path, content)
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
    if not hasFS or type(listfiles) ~= "function" then return {} end
    local ok, files = pcall(listfiles, folder)
    if not ok or type(files) ~= "table" then return {} end
    local names = {}
    for _, filePath in ipairs(files) do
        local base = filePath:match("([^/\\]+)%.json$")
        if base then table.insert(names, base) end
    end
    return names
end

local function loadCustomImageFromUrl(url, cacheFolder, cacheFileName, onReady)
    if not url or not hasFS or not getCustomAssetFn then return end
    task.spawn(function()
        pcall(function()
            fsEnsureFolder(cacheFolder)
            local filePath = cacheFolder .. "/" .. cacheFileName
            local existsOk, exists = pcall(isfile, filePath)
            if not (existsOk and exists) then
                local body = game:HttpGet(url)
                if type(body) == "string" and #body > 64 then
                    writefile(filePath, body)
                else
                    return
                end
            end
            local assetId = getCustomAssetFn(filePath)
            if assetId and #tostring(assetId) > 0 then
                onReady(assetId)
            end
        end)
    end)
end

local function fsDelete(path)
    if type(delfile) ~= "function" then return end
    local ok, exists = pcall(isfile, path)
    if ok and exists then pcall(delfile, path) end
end

local function copyToClipboard(text)
    local fn = (type(setclipboard) == "function" and setclipboard)
        or (type(toclipboard) == "function" and toclipboard)
        or (type(syn) == "table" and type(syn.write_clipboard) == "function" and syn.write_clipboard)
    if fn then
        return pcall(fn, tostring(text))
    end
    return false
end

local function readFromClipboard()
    local fn = (type(getclipboard) == "function" and getclipboard)
        or (type(readclipboard) == "function" and readclipboard)
    if fn then
        local ok, res = pcall(fn)
        if ok and type(res) == "string" then
            return res
        end
    end
    return nil
end

--------------------------------------------------------------------------------
-- Shared Compact Frosted Toast Notification System (34px, circular blue glow)
--------------------------------------------------------------------------------
local function createToastHost(parentGui, Theme)
    local NotifyHolder = create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.fromOffset(360, 420),
        BackgroundTransparency = 1,
        ZIndex = 120,
        Parent = parentGui,
    })

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
        Parent = NotifyHolder,
    })

    return function(opts)
        if not NotifyHolder or not NotifyHolder.Parent then return end
        opts = type(opts) == "string" and { Text = opts } or (opts or {})
        local text = opts.Text or opts.Title or "Notification"
        local duration = opts.Duration or 3
        local keyText = opts.Keybind and (typeof(opts.Keybind) == "EnumItem" and keyCodeToLabel(opts.Keybind) or tostring(opts.Keybind)) or nil
        local kind = (opts.Type or "info"):lower()

        local dotColor = Color3.fromRGB(37, 137, 255)
        if kind == "success" then dotColor = Theme.Success
        elseif kind == "warning" then dotColor = Theme.Warning
        elseif kind == "error" or kind == "danger" then dotColor = Theme.Danger
        elseif opts.Color then dotColor = opts.Color end

        local keyCapW = (keyText and #keyText > 0) and (#keyText == 1 and 19 or math.max(20, #keyText * 6 + 9)) or 0

        local toast = create("Frame", {
            Name = "Toast",
            AnchorPoint = Vector2.new(1, 1),
            Size = UDim2.fromOffset(0, 34),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Color3.fromRGB(38, 42, 48),
            BackgroundTransparency = 1,
            ZIndex = 121,
            Parent = NotifyHolder,
        })
        addCorner(toast, 9)
        local toastStroke = addStroke(toast, Color3.fromRGB(255, 255, 255), 1, 1)
        local toastScale = create("UIScale", { Scale = 0.92, Parent = toast })
        addPadding(toast, 0, 10, 0, 12)

        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = toast,
        })

        local dotWrap = create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(10, 10),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 122,
            Parent = toast,
        })
        local dotHalo = create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = ASSETS.RadialGlow,
            ImageColor3 = dotColor,
            ImageTransparency = 1,
            ZIndex = 122,
            Parent = dotWrap,
        })
        local dotCore = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(7, 7),
            BackgroundColor3 = dotColor,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 123,
            Parent = dotWrap,
        })
        create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = dotCore })
        addCorner(dotCore, 99)

        local msgLabel = create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = text,
            TextColor3 = Color3.fromRGB(238, 241, 246),
            TextSize = 13,
            TextTransparency = 1,
            ZIndex = 122,
            Parent = toast,
        })

        local sepLabel, capFrame, capText, capStroke
        if keyText and #keyText > 0 then
            sepLabel = create("TextLabel", {
                LayoutOrder = 3,
                Size = UDim2.fromOffset(4, 18),
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = "·",
                TextColor3 = Theme.TextMuted,
                TextSize = 13,
                TextTransparency = 1,
                ZIndex = 122,
                Parent = toast,
            })

            capFrame = create("Frame", {
                LayoutOrder = 4,
                Size = UDim2.fromOffset(keyCapW, 19),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 1,
                ZIndex = 122,
                Parent = toast,
            })
            addCorner(capFrame, 5)
            capStroke = addStroke(capFrame, Color3.fromRGB(255, 255, 255), 1, 1)

            capText = create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                FontFace = Theme.FontMedium,
                Text = keyText,
                TextColor3 = Color3.fromRGB(185, 193, 204),
                TextSize = 11,
                TextTransparency = 1,
                ZIndex = 123,
                Parent = capFrame,
            })
        end

        tween(toastScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        tween(toast, 0.20, { BackgroundTransparency = 0.24 })
        tween(toastStroke, 0.20, { Transparency = 0.85 })
        tween(dotHalo, 0.20, { ImageTransparency = 0.58 })
        tween(dotCore, 0.18, { BackgroundTransparency = 0 })
        tween(msgLabel, 0.18, { TextTransparency = 0 })
        if sepLabel then tween(sepLabel, 0.18, { TextTransparency = 0 }) end
        if capFrame then
            tween(capFrame, 0.18, { BackgroundTransparency = 0.90 })
            tween(capStroke, 0.18, { Transparency = 0.78 })
            tween(capText, 0.18, { TextTransparency = 0 })
        end

        task.delay(duration, function()
            if not toast or not toast.Parent then return end
            tween(toastScale, 0.20, { Scale = 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(toast, 0.20, { BackgroundTransparency = 1 })
            tween(toastStroke, 0.18, { Transparency = 1 })
            tween(dotHalo, 0.18, { ImageTransparency = 1 })
            tween(dotCore, 0.18, { BackgroundTransparency = 1 })
            tween(msgLabel, 0.18, { TextTransparency = 1 })
            if sepLabel then tween(sepLabel, 0.18, { TextTransparency = 1 }) end
            if capFrame then
                tween(capFrame, 0.18, { BackgroundTransparency = 1 })
                tween(capStroke, 0.18, { Transparency = 1 })
                tween(capText, 0.18, { TextTransparency = 1 })
            end
            task.wait(0.22)
            if toast and toast.Parent then toast:Destroy() end
        end)
    end
end

--------------------------------------------------------------------------------
-- Liquid Glass Lighting Blur Controller (works on ALL Roblox graphics levels 1-10)
--------------------------------------------------------------------------------
local function createBlurController(enabled, blurSize)
    if not enabled then
        return {
            SetActive = function() end,
            Destroy = function() end,
        }
    end

    local targetSize = blurSize or 10
    local startSize = 0
    pcall(function()
        local stray = Lighting:FindFirstChild("GlassUI_LiquidBlur")
        if stray and stray:IsA("BlurEffect") then
            startSize = stray.Size
            stray:Destroy()
        end
    end)

    local blur = create("BlurEffect", {
        Name = "GlassUI_LiquidBlur",
        Size = startSize,
        Enabled = true,
        Parent = Lighting,
    })
    tween(blur, 0.28, { Size = targetSize }, Enum.EasingStyle.Quad)

    return {
        SetActive = function(_, active)
            if not blur or not blur.Parent then return end
            tween(blur, 0.22, { Size = active and targetSize or 0 }, Enum.EasingStyle.Quad)
        end,
        Destroy = function()
            if not blur or not blur.Parent then return end
            tween(blur, 0.16, { Size = 0 })
            task.delay(0.18, function()
                pcall(function()
                    if blur and blur.Parent then blur:Destroy() end
                end)
            end)
        end,
    }
end

--------------------------------------------------------------------------------
-- Window Constructor
--------------------------------------------------------------------------------
function GlassUI:CreateWindow(options)
    options = options or {}
    local Theme = mergeTheme(options.Theme)

    local titleText       = options.Title or "SynoraHub"
    local toggleKey       = normalizeKeyCode(options.ToggleKey) or Enum.KeyCode.Insert
    local windowSize      = options.Size or UDim2.fromOffset(880, 505)
    local configFolder    = options.ConfigFolder or "SynoraHub_Configs"
    local defaultProfile  = options.DefaultProfile or "Default"
    local initialProfiles = options.Profiles or { defaultProfile }
    local useBlur         = options.Blur ~= false
    local blurSize        = options.BlurSize or 10
    local showProfileBar  = options.ShowProfileBar ~= false
    local showStopAll     = options.ShowStopAll ~= false
    local showSearch      = options.ShowSearch ~= false
    local showUserCard    = options.ShowUserCard ~= false
    local isPremium       = options.IsPremium
    if isPremium == nil then
        isPremium = (options.UserRole == nil) or (tostring(options.UserRole):lower() == "premium")
    end
    local userRole        = options.UserRole or (isPremium and "Premium" or "Free")
    local keyExpiresAt    = options.KeyExpiresAt
    if not keyExpiresAt and type(options.KeyTimeRemaining) == "number" then
        keyExpiresAt = os.time() + math.max(0, math.floor(options.KeyTimeRemaining))
    end
    local displayName     = options.UserName or (LocalPlayer and LocalPlayer.Name) or "Player"
    local guiName         = "GlassUI_" .. titleText:gsub("%s+", "_")

    -- Clean up previous window of the same name on re-execution
    local guiParent = getGuiParent()
    local existing = guiParent:FindFirstChild(guiName)
    if existing then
        pcall(function() existing:Destroy() end)
    end
    pcall(function()
        local oldBlur = Lighting:FindFirstChild("GlassUI_LiquidBlur")
        if oldBlur then oldBlur:Destroy() end
        local oldDof = Lighting:FindFirstChild("GlassUI_AcrylicDOF")
        if oldDof then oldDof:Destroy() end
        local cam = workspace.CurrentCamera
        if cam then
            local oldPlane = cam:FindFirstChild("GlassUI_AcrylicBlur")
            if oldPlane then oldPlane:Destroy() end
        end
    end)

    local ScreenGui = create("ScreenGui", {
        Name = guiName,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    })
    protectGui(ScreenGui)
    ScreenGui.Parent = guiParent

    local BlurCtrl = createBlurController(useBlur, blurSize)

    local Window = {
        Theme = Theme,
        ScreenGui = ScreenGui,
        Flags = {},
        Controls = {},
        Toggles = {},
        Keybinds = {},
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
        IsPremium = isPremium,
        KeyExpiresAt = keyExpiresAt,
        _activeDropdownClose = nil,
        _listeningKeybind = false,
    }

    local function connect(signal, fn)
        local conn = signal:Connect(fn)
        table.insert(Window.Connections, conn)
        return conn
    end

    -- Initialize profile list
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
    -- Overlay Layer (Dropdown menus above all cards, never clipped)
    ----------------------------------------------------------------------------
    local OverlayLayer = create("Frame", {
        Name = "OverlayLayer",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 200,
        Parent = ScreenGui,
    })

    local OverlayBlocker = create("TextButton", {
        Name = "OverlayBlocker",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Visible = false,
        ZIndex = 200,
        Parent = OverlayLayer,
    })

    Window._activeDropdownAnchor = nil
    local function closeActiveDropdown()
        Window._activeDropdownAnchor = nil
        if Window._activeDropdownClose then
            local fn = Window._activeDropdownClose
            Window._activeDropdownClose = nil
            fn()
        end
        OverlayBlocker.Visible = false
    end

    connect(OverlayBlocker.MouseButton1Click, closeActiveDropdown)

    ----------------------------------------------------------------------------
    -- Floating Bottom-Right Liquid Glass Toast Notifications
    ----------------------------------------------------------------------------
    local NotifyHolder = create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.fromOffset(360, 420),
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

        local dotColor = Color3.fromRGB(37, 137, 255) -- Electric blue dot matching reference
        if kind == "success" then dotColor = Theme.Success
        elseif kind == "warning" then dotColor = Theme.Warning
        elseif kind == "error" or kind == "danger" then dotColor = Theme.Danger
        elseif opts.Color then dotColor = opts.Color end

        local keyCapW = (keyText and #keyText > 0) and (#keyText == 1 and 19 or math.max(20, #keyText * 6 + 9)) or 0

        -- Compact smoked neutral frosted pill (34px height, 9px radius, #262A30 at 0.24 transparency)
        local toast = create("Frame", {
            Name = "Toast",
            AnchorPoint = Vector2.new(1, 1),
            Size = UDim2.fromOffset(0, 34),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Color3.fromRGB(38, 42, 48),
            BackgroundTransparency = 1,
            ZIndex = 121,
            Parent = NotifyHolder,
        })
        addCorner(toast, 9)
        local toastStroke = addStroke(toast, Color3.fromRGB(255, 255, 255), 1, 1)
        local toastScale = create("UIScale", { Scale = 0.92, Parent = toast })
        addPadding(toast, 0, 10, 0, 12)

        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = toast,
        })

        -- True circular radial glow (20x20) + 7x7 electric blue dot, zero square artifact
        local dotWrap = create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(10, 10),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 122,
            Parent = toast,
        })
        local dotHalo = create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = ASSETS.RadialGlow,
            ImageColor3 = dotColor,
            ImageTransparency = 1,
            ZIndex = 122,
            Parent = dotWrap,
        })
        local dotCore = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(7, 7),
            BackgroundColor3 = dotColor,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 123,
            Parent = dotWrap,
        })
        create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = dotCore })
        addCorner(dotCore, 99)

        local msgLabel = create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = text,
            TextColor3 = Color3.fromRGB(238, 241, 246),
            TextSize = 13,
            TextTransparency = 1,
            ZIndex = 122,
            Parent = toast,
        })

        local sepLabel, capFrame, capText, capStroke
        if keyText and #keyText > 0 then
            sepLabel = create("TextLabel", {
                LayoutOrder = 3,
                Size = UDim2.fromOffset(4, 18),
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = "·",
                TextColor3 = Theme.TextMuted,
                TextSize = 13,
                TextTransparency = 1,
                ZIndex = 122,
                Parent = toast,
            })

            capFrame = create("Frame", {
                LayoutOrder = 4,
                Size = UDim2.fromOffset(keyCapW, 19),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 1,
                ZIndex = 122,
                Parent = toast,
            })
            addCorner(capFrame, 5)
            capStroke = addStroke(capFrame, Color3.fromRGB(255, 255, 255), 1, 1)

            capText = create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                FontFace = Theme.FontMedium,
                Text = keyText,
                TextColor3 = Color3.fromRGB(185, 193, 204),
                TextSize = 11,
                TextTransparency = 1,
                ZIndex = 123,
                Parent = capFrame,
            })
        end

        tween(toastScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        tween(toast, 0.20, { BackgroundTransparency = 0.24 })
        tween(toastStroke, 0.20, { Transparency = 0.85 })
        tween(dotHalo, 0.20, { ImageTransparency = 0.58 })
        tween(dotCore, 0.18, { BackgroundTransparency = 0 })
        tween(msgLabel, 0.18, { TextTransparency = 0 })
        if sepLabel then tween(sepLabel, 0.18, { TextTransparency = 0 }) end
        if capFrame then
            tween(capFrame, 0.18, { BackgroundTransparency = 0.90 })
            tween(capStroke, 0.18, { Transparency = 0.78 })
            tween(capText, 0.18, { TextTransparency = 0 })
        end

        task.delay(duration, function()
            if not toast or not toast.Parent then return end
            tween(toastScale, 0.20, { Scale = 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(toast, 0.20, { BackgroundTransparency = 1 })
            tween(toastStroke, 0.18, { Transparency = 1 })
            tween(dotHalo, 0.18, { ImageTransparency = 1 })
            tween(dotCore, 0.18, { BackgroundTransparency = 1 })
            tween(msgLabel, 0.18, { TextTransparency = 1 })
            if sepLabel then tween(sepLabel, 0.18, { TextTransparency = 1 }) end
            if capFrame then
                tween(capFrame, 0.18, { BackgroundTransparency = 1 })
                tween(capStroke, 0.18, { Transparency = 1 })
                tween(capText, 0.18, { TextTransparency = 1 })
            end
            task.wait(0.22)
            if toast and toast.Parent then toast:Destroy() end
        end)
    end

    ----------------------------------------------------------------------------
    -- Root Wrapper (Shadow outside) + Main Liquid Glass Window
    ----------------------------------------------------------------------------
    local RootWrapper = create("Frame", {
        Name = "WindowRoot",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = windowSize,
        BackgroundTransparency = 1,
        Parent = ScreenGui,
    })

    addDropShadow(RootWrapper, 0.36, 56, 1)

    local MainFrame = create("Frame", {
        Name = "MainWindow",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = RootWrapper,
    })
    addCorner(MainFrame, 15)
    -- Crisp luminous 1px top-lit Liquid Glass outer border (rgba 0.26 top -> 0.16 bottom)
    addGlassRim(MainFrame, 0.72, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1.15)

    -- Smoked midnight-blue slate gradient with lighter bottom translucency so blur shines evenly
    local MainBgGradient = create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.WindowTop),
            ColorSequenceKeypoint.new(0.5, Theme.WindowMid),
            ColorSequenceKeypoint.new(1, Theme.WindowBottom),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, Theme.WindowTransparency),
            NumberSequenceKeypoint.new(0.55, math.min(0.95, Theme.WindowTransparency + 0.05)),
            NumberSequenceKeypoint.new(1, math.min(0.95, Theme.WindowTransparency + 0.10)),
        }),
        Parent = MainFrame,
    })

    -- Subtle frosted glass grain
    create("ImageLabel", {
        Name = "GlassGrain1",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = ASSETS.NoiseLight,
        ImageTransparency = 0.97,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(128, 128),
        ZIndex = 2,
        Parent = MainFrame,
    })
    create("ImageLabel", {
        Name = "GlassGrain2",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = ASSETS.NoiseGrain,
        ImageTransparency = 0.955,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(128, 128),
        ZIndex = 2,
        Parent = MainFrame,
    })

    -- Apple Liquid Glass top reflection sheen (rgba(255,255,255,0.08) -> 0.0)
    addGlassSheen(MainFrame, 150, 0.92, 2, 15)

    -- Specular 1px top catchlight
    local SpecularLine = create("Frame", {
        Name = "TopSpecular",
        Size = UDim2.new(1, -28, 0, 1),
        Position = UDim2.fromOffset(14, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.68,
        BorderSizePixel = 0,
        ZIndex = 8,
        Parent = MainFrame,
    })
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.15, 0),
            NumberSequenceKeypoint.new(0.85, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = SpecularLine,
    })

    local UIScale = create("UIScale", {
        Scale = 0.96,
        Parent = RootWrapper,
    })
    Window._targetScale = 1
    tween(UIScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    function Window:SetScale(newScale)
        local s = math.clamp(tonumber(newScale) or 1, 0.7, 1.3)
        Window._targetScale = s
        if Window.Visible then
            tween(UIScale, 0.14, { Scale = s })
        end
    end

    function Window:SetOpacity(opacityPct)
        local op = tonumber(opacityPct) or 78
        if op > 1 then op = op / 100 end
        op = math.clamp(op, 0.40, 0.98)
        local baseTrans = 1 - op
        MainBgGradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, baseTrans),
            NumberSequenceKeypoint.new(0.55, math.min(0.92, baseTrans + 0.05)),
            NumberSequenceKeypoint.new(1, math.min(0.92, baseTrans + 0.10)),
        })
    end

    ----------------------------------------------------------------------------
    -- Compact Top Header Bar (48px)
    ----------------------------------------------------------------------------
    local HeaderHeight = 48
    local SidebarWidth = 192

    local Header = create("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, HeaderHeight),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = MainFrame,
    })

    create("Frame", {
        Name = "HeaderDivider",
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = Theme.DividerTransparency,
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = Header,
    })

    -- Brand Area (Real Neon Blue S ImageLogo + Title)
    local BrandFrame = create("Frame", {
        Name = "Brand",
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(0, SidebarWidth - 14, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = Header,
    })

    local LogoBox = create("Frame", {
        Name = "LogoBox",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = Color3.fromRGB(9, 13, 24),
        BackgroundTransparency = 0.04,
        ClipsDescendants = true,
        ZIndex = 6,
        Parent = BrandFrame,
    })
    addCorner(LogoBox, 9)
    addStroke(LogoBox, Theme.Accent, 0.45, 1)

    create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(44, 44),
        BackgroundTransparency = 1,
        Image = ASSETS.RadialGlow,
        ImageColor3 = Theme.Accent,
        ImageTransparency = 0.58,
        ZIndex = 6,
        Parent = LogoBox,
    })

    local defaultLogoAsset = "rbxthumb://type=Asset&id=92819816460079&w=150&h=150"
    local resolvedLogoImg = (options.LogoImage == false) and nil or (options.LogoImage or defaultLogoAsset)

    local LogoImg = create("ImageLabel", {
        Name = "LogoImage",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(25, 25),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Visible = false,
        ZIndex = 7,
        Parent = LogoBox,
    })

    local LogoFallbackText = create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        FontFace = Theme.FontBold,
        Text = options.LogoText or string.sub(titleText, 1, 1):upper(),
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 18,
        ZIndex = 7,
        Parent = LogoBox,
    })
    create("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new(Color3.fromRGB(140, 215, 255), Theme.Accent),
        Parent = LogoFallbackText,
    })

    if resolvedLogoImg and #tostring(resolvedLogoImg) > 0 then
        LogoImg.Image = resolveIconAsset(resolvedLogoImg)
        LogoImg.Visible = true
        LogoFallbackText.Visible = false
    elseif type(options.LogoUrl) == "string" and #options.LogoUrl > 0 then
        loadCustomImageFromUrl(options.LogoUrl, configFolder .. "/assets", "logo.png", function(assetId)
            if LogoImg and LogoImg.Parent then
                LogoImg.Image = assetId
                LogoImg.Visible = true
                LogoFallbackText.Visible = false
            end
        end)
    end

    create("TextLabel", {
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 40, 0.5, 0),
        Size = UDim2.new(1, -44, 0, 24),
        BackgroundTransparency = 1,
        FontFace = Theme.FontBold,
        Text = titleText,
        TextColor3 = Theme.TextTitle,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = BrandFrame,
    })

    ----------------------------------------------------------------------------
    -- Header Controls (Unified Profile+Save Pill, Search, Framed Stop All, Chrome)
    ----------------------------------------------------------------------------
    local HeaderControls = create("Frame", {
        Name = "HeaderControls",
        Position = UDim2.fromOffset(SidebarWidth + 16, 0),
        Size = UDim2.new(1, -(SidebarWidth + 30), 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = Header,
    })

    -- Overlay Dropdown Menu (deep dark #0F172A backing so nothing bleeds through)
    local function openOverlayMenu(anchorObj, items, selectedLookup, onPick, multi, widthOverride, onClosed)
        if Window._activeDropdownAnchor == anchorObj then
            closeActiveDropdown()
            return false
        end
        closeActiveDropdown()
        Window._activeDropdownAnchor = anchorObj

        local absPos = anchorObj.AbsolutePosition
        local absSize = anchorObj.AbsoluteSize
        local overlayPos = OverlayLayer.AbsolutePosition
        local vpSize = OverlayLayer.AbsoluteSize
        local menuWidth = math.max(widthOverride or absSize.X, 140)
        local maxVisible = math.min(#items, 6)
        local itemH = 29
        local listH = maxVisible * (itemH + 2) + 12

        local relX = absPos.X - overlayPos.X
        local relY = absPos.Y - overlayPos.Y
        local posX = math.clamp(relX + absSize.X - menuWidth, 8, math.max(8, vpSize.X - menuWidth - 8))
        local posY = relY + absSize.Y + 6
        if posY + listH > vpSize.Y - 12 then
            posY = math.max(8, relY - listH - 6)
        end

        OverlayBlocker.Visible = true

        local menuWrap = create("Frame", {
            Name = "DropdownWrap",
            Position = UDim2.fromOffset(posX, posY - 5),
            Size = UDim2.fromOffset(menuWidth, listH),
            BackgroundTransparency = 1,
            ZIndex = 204,
            Parent = OverlayLayer,
        })
        addDropShadow(menuWrap, 0.28, 32, 204)

        local menu = create("Frame", {
            Name = "DropdownMenu",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(13, 20, 35), -- Rich deep #0D1423
            BackgroundTransparency = 0.05,
            ClipsDescendants = true,
            ZIndex = 205,
            Parent = menuWrap,
        })
        addCorner(menu, 10)
        addGlassRim(menu, 0.68, 0.80, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

        local scroll = create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.fromOffset(0, #items * (itemH + 2) + 12),
            ZIndex = 206,
            Parent = menu,
        })
        addPadding(scroll, 6, 6, 6, 6)
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2),
            Parent = scroll,
        })

        local rowRefs = {}
        local function refreshChecks()
            for _, r in ipairs(rowRefs) do
                local active = selectedLookup(r.value)
                r.label.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary
                r.bg.BackgroundTransparency = active and 0.80 or 1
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
                ZIndex = 207,
                Parent = scroll,
            })
            addCorner(row, 6)

            local lbl = create("TextLabel", {
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -30, 1, 0),
                BackgroundTransparency = 1,
                FontFace = Theme.FontMedium,
                Text = tostring(optVal),
                TextColor3 = Theme.TextSecondary,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 208,
                Parent = row,
            })

            local checkIcon = createIcon("check", 13, Theme.AccentBright, row, 208)
            checkIcon.AnchorPoint = Vector2.new(1, 0.5)
            checkIcon.Position = UDim2.new(1, -8, 0.5, 0)
            checkIcon.Visible = false

            table.insert(rowRefs, { value = optVal, bg = row, label = lbl, check = checkIcon })

            connect(row.MouseEnter, function()
                if not selectedLookup(optVal) then
                    tween(row, 0.10, { BackgroundTransparency = 0.90 })
                end
            end)
            connect(row.MouseLeave, function()
                if not selectedLookup(optVal) then
                    tween(row, 0.10, { BackgroundTransparency = 1 })
                end
            end)
            connect(row.MouseButton1Click, function()
                onPick(optVal)
                if multi then refreshChecks() else closeActiveDropdown() end
            end)
        end

        refreshChecks()
        tween(menuWrap, 0.16, { Position = UDim2.fromOffset(posX, posY) }, Enum.EasingStyle.Quint)

        Window._activeDropdownClose = function()
            if menuWrap and menuWrap.Parent then menuWrap:Destroy() end
            if onClosed then onClosed() end
        end
        return true
    end

    -- Config Save / Load API
    function Window:SaveConfig(profileName)
        profileName = profileName or Window.CurrentProfile
        local data = {}
        for flag, ctrl in pairs(Window.Controls) do
            if ctrl.Serialize then data[flag] = ctrl:Serialize() end
        end
        Window.MemoryProfiles[profileName] = data
        fsEnsureFolder(Window.ConfigFolder)
        local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
        if ok then
            fsWrite(Window.ConfigFolder .. "/" .. profileName .. ".json", encoded)
        end
        Window:Notify({ Text = "Saved profile: " .. profileName, Type = "success", Duration = 2.4 })
    end

    function Window:LoadConfig(profileName)
        profileName = profileName or Window.CurrentProfile
        Window.CurrentProfile = profileName
        local data = nil
        local raw = fsRead(Window.ConfigFolder .. "/" .. profileName .. ".json")
        if raw then
            local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
            if ok and type(decoded) == "table" then data = decoded end
        end
        if not data then data = Window.MemoryProfiles[profileName] end
        if type(data) == "table" then
            for flag, val in pairs(data) do
                local ctrl = Window.Controls[flag]
                if ctrl and ctrl.Deserialize then
                    pcall(function() ctrl:Deserialize(val) end)
                end
            end
        end
        Window:Notify({ Text = "Loaded profile: " .. profileName, Type = "info", Duration = 2.2 })
    end

    -- Unified Profile Selector + Save Pill (separated by thin 1px vertical divider)
    local ProfileValueLabel
    if showProfileBar then
        local ProfilePill = create("Frame", {
            Name = "ProfileSavePill",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(118, 30),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = Theme.SurfaceTransparency,
            ClipsDescendants = true,
            ZIndex = 6,
            Parent = HeaderControls,
        })
        addCorner(ProfilePill, 9)
        addGlassRim(ProfilePill, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

        local ProfileBtn = create("TextButton", {
            Size = UDim2.new(0, 84, 1, 0),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 7,
            Parent = ProfilePill,
        })

        ProfileValueLabel = create("TextLabel", {
            Position = UDim2.fromOffset(11, 0),
            Size = UDim2.new(1, -28, 1, 0),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = Window.CurrentProfile,
            TextColor3 = Theme.TextPrimary,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
            Parent = ProfileBtn,
        })

        local profChevron = createIcon("chevron-down", 12, Theme.TextSecondary, ProfileBtn, 7)
        profChevron.AnchorPoint = Vector2.new(1, 0.5)
        profChevron.Position = UDim2.new(1, -8, 0.5, 0)

        connect(ProfileBtn.MouseEnter, function() tween(ProfileBtn, 0.12, { BackgroundTransparency = 0.92 }) end)
        connect(ProfileBtn.MouseLeave, function() tween(ProfileBtn, 0.12, { BackgroundTransparency = 1 }) end)
        connect(ProfileBtn.MouseButton1Click, function()
            local opened = openOverlayMenu(
                ProfilePill,
                Window.Profiles,
                function(v) return v == Window.CurrentProfile end,
                function(picked)
                    ProfileValueLabel.Text = picked
                    Window:LoadConfig(picked)
                end,
                false,
                140,
                function() tween(profChevron, 0.16, { Rotation = 0 }) end
            )
            if opened then
                tween(profChevron, 0.16, { Rotation = 180 })
            end
        end)

        -- Crisp 1px vertical separator inside pill
        create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 84, 0.5, 0),
            Size = UDim2.fromOffset(1, 16),
            BackgroundColor3 = Theme.Border,
            BackgroundTransparency = 0.80,
            BorderSizePixel = 0,
            ZIndex = 7,
            Parent = ProfilePill,
        })

        local SaveBtn = create("TextButton", {
            Position = UDim2.fromOffset(85, 0),
            Size = UDim2.new(0, 33, 1, 0),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 7,
            Parent = ProfilePill,
        })
        local saveIcon, setSaveColor = createIcon("save", 14, Theme.TextSecondary, SaveBtn, 7)
        saveIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        saveIcon.Position = UDim2.fromScale(0.5, 0.5)

        connect(SaveBtn.MouseEnter, function()
            tween(SaveBtn, 0.12, { BackgroundTransparency = 0.92 })
            setSaveColor(Theme.TextPrimary, true)
        end)
        connect(SaveBtn.MouseLeave, function()
            tween(SaveBtn, 0.12, { BackgroundTransparency = 1 })
            setSaveColor(Theme.TextSecondary, true)
        end)
        connect(SaveBtn.MouseButton1Click, function()
            Window:SaveConfig(Window.CurrentProfile)
        end)
    end

    -- Right Controls Group (Search, Framed Stop all, 45° Pin, Minus, Close)
    local RightGroup = create("Frame", {
        Name = "RightGroup",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(460, 30),
        BackgroundTransparency = 1,
        ZIndex = 6,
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

    -- Search Box ("Search features..." + crisp Ctrl K badge)
    local SearchInput
    if showSearch then
        local SearchBox = create("Frame", {
            Name = "SearchBox",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(214, 30),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = Theme.SurfaceTransparency,
            ZIndex = 6,
            Parent = RightGroup,
        })
        addCorner(SearchBox, 9)
        local searchStroke = addGlassRim(SearchBox, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

        local searchIcon = createIcon("search", 14, Theme.TextMuted, SearchBox, 7)
        searchIcon.AnchorPoint = Vector2.new(0, 0.5)
        searchIcon.Position = UDim2.new(0, 10, 0.5, 0)

        SearchInput = create("TextBox", {
            Position = UDim2.fromOffset(30, 0),
            Size = UDim2.new(1, -80, 1, 0),
            BackgroundTransparency = 1,
            FontFace = Theme.FontRegular,
            PlaceholderText = "Search features...",
            PlaceholderColor3 = Theme.TextMuted,
            Text = "",
            TextColor3 = Theme.TextPrimary,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ZIndex = 7,
            Parent = SearchBox,
        })

        local CtrlKBadge = create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(42, 19),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.92,
            ZIndex = 7,
            Parent = SearchBox,
        })
        addCorner(CtrlKBadge, 5)
        addStroke(CtrlKBadge, Theme.Border, 0.80, 1)
        create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontMedium,
            Text = "Ctrl K",
            TextColor3 = Theme.KeycapText,
            TextSize = 11,
            ZIndex = 7,
            Parent = CtrlKBadge,
        })

        connect(SearchInput.Focused, function()
            tween(searchStroke, 0.14, { Color = Theme.Accent })
        end)
        connect(SearchInput.FocusLost, function()
            tween(searchStroke, 0.14, { Color = Color3.fromRGB(255, 255, 255) })
        end)
    end

    -- Framed "Stop all" Glass Pill (10px corner, crisp 1px luminous border)
    if showStopAll then
        local StopBtn = create("TextButton", {
            Name = "StopAllPill",
            LayoutOrder = 2,
            Size = UDim2.fromOffset(92, 30),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.91,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 6,
            Parent = RightGroup,
        })
        addCorner(StopBtn, 10)
        local stopStroke = addGlassRim(StopBtn, 0.74, 0.82, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

        local pwrIcon = createIcon("power", 14, Theme.TextPrimary, StopBtn, 7)
        pwrIcon.AnchorPoint = Vector2.new(0, 0.5)
        pwrIcon.Position = UDim2.new(0, 11, 0.5, 0)

        create("TextLabel", {
            Position = UDim2.fromOffset(30, 0),
            Size = UDim2.new(1, -36, 1, 0),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = "Stop all",
            TextColor3 = Theme.TextPrimary,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7,
            Parent = StopBtn,
        })

        connect(StopBtn.MouseEnter, function()
            tween(StopBtn, 0.12, { BackgroundTransparency = 0.85 })
            tween(stopStroke, 0.12, { Color = Theme.WindowBorderTop })
        end)
        connect(StopBtn.MouseLeave, function()
            tween(StopBtn, 0.12, { BackgroundTransparency = 0.91 })
            tween(stopStroke, 0.12, { Color = Color3.fromRGB(255, 255, 255) })
        end)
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

    -- Window Chrome Buttons: Harmonized 45° Tilted Pin, Minimize, Close
    local function makeChromeBtn(iconName, iconSize, order, baseRotation, onClick)
        local btn = create("TextButton", {
            LayoutOrder = order,
            Size = UDim2.fromOffset(26, 26),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 6,
            Parent = RightGroup,
        })
        addCorner(btn, 7)
        local ico, setIcoColor = createIcon(iconName, iconSize, Theme.KeycapText, btn, 7, baseRotation)
        ico.AnchorPoint = Vector2.new(0.5, 0.5)
        ico.Position = UDim2.fromScale(0.5, 0.5)

        connect(btn.MouseEnter, function()
            tween(btn, 0.12, { BackgroundTransparency = 0.90 })
            setIcoColor(iconName == "x" and Theme.Danger or Color3.fromRGB(255, 255, 255), true)
        end)
        connect(btn.MouseLeave, function()
            tween(btn, 0.12, { BackgroundTransparency = 1 })
            setIcoColor(iconName == "pin" and Window.Pinned and Theme.AccentBright or Theme.KeycapText, true)
        end)
        connect(btn.MouseButton1Click, function()
            onClick(setIcoColor, ico)
        end)
        return btn, setIcoColor
    end

    makeChromeBtn("pin", 15, 3, 45, function(setIcoColor, ico)
        Window.Pinned = not Window.Pinned
        ico.Image = resolveIconAsset(Window.Pinned and "pin-off" or "pin")
        setIcoColor(Window.Pinned and Theme.AccentBright or Theme.KeycapText, true)
        Window:Notify({
            Text = Window.Pinned and "Window position pinned" or "Window position unpinned",
            Type = "info",
            Duration = 1.8,
        })
    end)

    local BodyContainer
    makeChromeBtn("minus", 15, 4, 0, function()
        closeActiveDropdown()
        Window.Minimized = not Window.Minimized
        BlurCtrl:SetActive(not Window.Minimized and Window.Visible)
        if Window.Minimized then
            BodyContainer.Visible = false
            tween(RootWrapper, 0.22, { Size = UDim2.fromOffset(windowSize.X.Offset, HeaderHeight) }, Enum.EasingStyle.Quint)
        else
            tween(RootWrapper, 0.22, { Size = windowSize }, Enum.EasingStyle.Quint)
            task.delay(0.10, function()
                if not Window.Minimized and BodyContainer then
                    BodyContainer.Visible = true
                end
            end)
        end
    end)

    makeChromeBtn("x", 15, 5, 0, function()
        Window:Destroy()
    end)

    ----------------------------------------------------------------------------
    -- Silky-Smooth Exponential Lerp Dragging via Header (Mouse + Touch)
    ----------------------------------------------------------------------------
    do
        local dragging = false
        local dragStart, startPos
        local targetPos = RootWrapper.Position
        local lerping = false

        connect(Header.InputBegan, function(input)
            if Window.Pinned then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                closeActiveDropdown()
                dragging = true
                dragStart = input.Position
                startPos = RootWrapper.Position
                targetPos = startPos
                lerping = true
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
                targetPos = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
                lerping = true
            end
        end)

        connect(RunService.RenderStepped, function(dt)
            if not lerping then return end
            local cur = RootWrapper.Position
            local alpha = 1 - math.exp(-dt * 24)
            local nx = cur.X.Offset + (targetPos.X.Offset - cur.X.Offset) * alpha
            local ny = cur.Y.Offset + (targetPos.Y.Offset - cur.Y.Offset) * alpha
            if not dragging and math.abs(targetPos.X.Offset - nx) < 0.25 and math.abs(targetPos.Y.Offset - ny) < 0.25 then
                RootWrapper.Position = targetPos
                lerping = false
            else
                RootWrapper.Position = UDim2.new(targetPos.X.Scale, nx, targetPos.Y.Scale, ny)
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- Body Container (Left Sidebar + Right Content Area)
    ----------------------------------------------------------------------------
    BodyContainer = create("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, HeaderHeight),
        Size = UDim2.new(1, 0, 1, -HeaderHeight),
        BackgroundTransparency = 1,
        ZIndex = 4,
        Parent = MainFrame,
    })

    -- Left Sidebar
    local Sidebar = create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, SidebarWidth, 1, 0),
        BackgroundColor3 = Color3.fromRGB(9, 14, 24),
        BackgroundTransparency = 0.68,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = BodyContainer,
    })

    create("Frame", {
        Name = "SidebarDivider",
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = Theme.DividerTransparency,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = Sidebar,
    })

    local userCardSpace = showUserCard and 76 or 12

    local TabListScroll = create("ScrollingFrame", {
        Name = "TabList",
        Size = UDim2.new(1, -1, 1, -userCardSpace),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 5,
        Parent = Sidebar,
    })
    -- Generous horizontal margin so the active tab floats cleanly inside the sidebar
    addPadding(TabListScroll, 12, 12, 10, 12)
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = TabListScroll,
    })

    -- Bottom User Profile Card (with safe long-username truncation)
    if showUserCard then
        local UserCard = create("Frame", {
            Name = "UserCard",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -12),
            Size = UDim2.new(1, -24, 0, 52),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.92,
            ClipsDescendants = true,
            ZIndex = 5,
            Parent = Sidebar,
        })
        addCorner(UserCard, 10)
        addGlassRim(UserCard, 0.78, 0.86, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

        local AvatarBg = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = Color3.fromRGB(28, 38, 56),
            ClipsDescendants = true,
            ZIndex = 6,
            Parent = UserCard,
        })
        addCorner(AvatarBg, 8)
        addStroke(AvatarBg, Theme.Border, 0.76, 1)

        local AvatarImg = create("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 6,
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
            Position = UDim2.fromOffset(48, 8),
            Size = UDim2.new(1, -56, 0, 16),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = displayName,
            TextColor3 = Theme.TextPrimary,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 6,
            Parent = UserCard,
        })

        local RolePill = create("Frame", {
            Position = UDim2.fromOffset(48, 27),
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = isPremium and Theme.Accent or Theme.SurfaceBg,
            BackgroundTransparency = isPremium and 0.80 or 0.90,
            ZIndex = 6,
            Parent = UserCard,
        })
        addCorner(RolePill, 99)
        local RoleStroke = addStroke(RolePill, isPremium and Theme.AccentBright or Theme.Border, isPremium and 0.45 or 0.78, 1)
        addPadding(RolePill, 0, 8, 0, 8)

        local RoleLabel = create("TextLabel", {
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = userRole,
            TextColor3 = isPremium and Color3.fromRGB(165, 212, 255) or Theme.TextSecondary,
            TextSize = 10,
            ZIndex = 6,
            Parent = RolePill,
        })

        Window._rolePill = RolePill
        Window._roleStroke = RoleStroke
        Window._roleLabel = RoleLabel
    end

    ----------------------------------------------------------------------------
    -- Right Content Area (Greeting + Clipped Bento Pages + Balanced 32px Footer)
    ----------------------------------------------------------------------------
    local FooterHeight = 32
    local ContentArea = create("Frame", {
        Name = "ContentArea",
        Position = UDim2.fromOffset(SidebarWidth, 0),
        Size = UDim2.new(1, -SidebarWidth, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 4,
        Parent = BodyContainer,
    })

    local PageHeaderLabel = create("TextLabel", {
        Name = "PageGreeting",
        Position = UDim2.fromOffset(20, 11),
        Size = UDim2.new(1, -40, 0, 26),
        BackgroundTransparency = 1,
        FontFace = Theme.FontBold,
        Text = options.Greeting or ("Welcome back, " .. displayName),
        TextColor3 = Theme.TextTitle,
        TextSize = 21,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
        Parent = ContentArea,
    })

    -- Strictly clipped container ending cleanly right above FooterBar
    local PagesContainer = create("Frame", {
        Name = "PagesContainer",
        Position = UDim2.fromOffset(0, 42),
        Size = UDim2.new(1, 0, 1, -(42 + FooterHeight)),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 4,
        Parent = ContentArea,
    })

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
            ClipsDescendants = true,
            ZIndex = 4,
            Parent = PagesContainer,
        })
        addPadding(scroll, 4, 20, 8, 20)

        local cols = create("Frame", {
            Name = "Columns",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 4,
            Parent = scroll,
        })

        local leftCol = create("Frame", {
            Name = "LeftColumn",
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(0.5, -6, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 4,
            Parent = cols,
        })
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 11),
            Parent = leftCol,
        })

        local rightCol = create("Frame", {
            Name = "RightColumn",
            Position = UDim2.new(0.5, 6, 0, 0),
            Size = UDim2.new(0.5, -6, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 4,
            Parent = cols,
        })
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 11),
            Parent = rightCol,
        })

        local function syncCanvas()
            local h = math.max(leftCol.AbsoluteSize.Y, rightCol.AbsoluteSize.Y)
            scroll.CanvasSize = UDim2.fromOffset(0, h + 16)
        end

        connect(leftCol:GetPropertyChangedSignal("AbsoluteSize"), syncCanvas)
        connect(rightCol:GetPropertyChangedSignal("AbsoluteSize"), syncCanvas)

        return scroll, leftCol, rightCol, syncCanvas
    end

    local SearchPage, SearchLeft, SearchRight, SyncSearchCanvas = createBentoPage("SearchResults")
    local SearchEmptyLabel = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 120),
        BackgroundTransparency = 1,
        FontFace = Theme.FontMedium,
        Text = "No matching features found.",
        TextColor3 = Theme.TextMuted,
        TextSize = 14,
        Visible = false,
        ZIndex = 5,
        Parent = SearchPage,
    })

    -- Dedicated Footer Bar completely below the cards (never overlaps)
    local FooterBar = create("Frame", {
        Name = "FooterBar",
        Position = UDim2.new(0, 0, 1, -FooterHeight),
        Size = UDim2.new(1, 0, 0, FooterHeight),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = ContentArea,
    })

    local FooterLabel = create("TextLabel", {
        Name = "StatusFooter",
        Position = UDim2.fromOffset(20, 0),
        Size = UDim2.new(1, -40, 1, 0),
        BackgroundTransparency = 1,
        FontFace = Theme.FontRegular,
        RichText = true,
        Text = "0 ms  ·  60 FPS  ·  [" .. keyCodeToLabel(toggleKey) .. "] Hide",
        TextColor3 = Theme.TextMuted,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = FooterBar,
    })

    -- Live Ping, FPS & Conditional Key Countdown (hidden for Premium, live for non-Premium)
    do
        local frameCount = 0
        local lastTick = os.clock()
        local currentFps = 60
        local lastPingMs = 0
        local lastKeyText = ""
        local lastKeyMinuteBucket = -1
        local lastKeySecond = -1

        local function buildKeySegment(force)
            if Window.IsPremium or not Window.KeyExpiresAt then
                lastKeyText = ""
                return ""
            end
            local nowSec = os.time()
            local remaining = math.max(0, math.floor(Window.KeyExpiresAt - nowSec))

            if remaining >= 3600 then
                local bucket = math.floor(remaining / 60)
                if force or bucket ~= lastKeyMinuteBucket then
                    lastKeyMinuteBucket = bucket
                    local hrs = math.floor(remaining / 3600)
                    local mins = math.floor((remaining % 3600) / 60)
                    lastKeyText = string.format("  ·  Key: %dh %02dm left", hrs, mins)
                end
            else
                if force or remaining ~= lastKeySecond then
                    lastKeySecond = remaining
                    if remaining <= 0 then
                        lastKeyText = '  ·  <font color="#F59E0B">Key: Expired</font>'
                    else
                        local mins = math.floor(remaining / 60)
                        local secs = remaining % 60
                        local formatted = string.format("Key: %dm %02ds left", mins, secs)
                        if remaining < 900 then
                            lastKeyText = '  ·  <font color="#F59E0B">' .. formatted .. "</font>"
                        else
                            lastKeyText = "  ·  " .. formatted
                        end
                    end
                end
            end
            return lastKeyText
        end

        local function refreshFooter(forceKey)
            local base = string.format(
                "%d ms  ·  %d FPS  ·  [%s] Hide",
                lastPingMs,
                currentFps,
                keyCodeToLabel(Window.ToggleKey)
            )
            FooterLabel.Text = base .. buildKeySegment(forceKey)
        end

        function Window:SetPremium(state, roleName)
            Window.IsPremium = state == true
            local labelText = roleName or (Window.IsPremium and "Premium" or "Free")
            if Window._roleLabel then
                Window._roleLabel.Text = labelText
                Window._roleLabel.TextColor3 = Window.IsPremium and Color3.fromRGB(165, 212, 255) or Theme.TextSecondary
            end
            if Window._rolePill then
                Window._rolePill.BackgroundColor3 = Window.IsPremium and Theme.Accent or Theme.SurfaceBg
                Window._rolePill.BackgroundTransparency = Window.IsPremium and 0.80 or 0.90
            end
            if Window._roleStroke then
                Window._roleStroke.Color = Window.IsPremium and Theme.AccentBright or Theme.Border
                Window._roleStroke.Transparency = Window.IsPremium and 0.45 or 0.78
            end
            refreshFooter(true)
        end

        function Window:SetKeyTimeRemaining(seconds)
            if type(seconds) == "number" then
                Window.KeyExpiresAt = os.time() + math.max(0, math.floor(seconds))
            else
                Window.KeyExpiresAt = nil
            end
            refreshFooter(true)
        end

        function Window:SetKeyExpiresAt(timestamp)
            Window.KeyExpiresAt = type(timestamp) == "number" and timestamp or nil
            refreshFooter(true)
        end

        refreshFooter(true)

        connect(RunService.RenderStepped, function()
            frameCount = frameCount + 1
            local now = os.clock()
            local elapsed = now - lastTick
            if elapsed >= 0.5 then
                currentFps = math.floor(frameCount / elapsed + 0.5)
                frameCount = 0
                lastTick = now

                pcall(function()
                    local net = Stats:FindFirstChild("Network")
                    local srv = net and net:FindFirstChild("ServerStatsItem")
                    local dataPing = srv and srv:FindFirstChild("Data Ping")
                    if dataPing then
                        lastPingMs = math.floor(dataPing:GetValue() + 0.5)
                    end
                end)

                refreshFooter(false)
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
                    for _, item in ipairs(sec.Items) do item.Row.Visible = true end
                end
                if Window.ActiveTab then
                    Window.ActiveTab.Page.Visible = true
                    PageHeaderLabel.Text = Window.ActiveTab.HeaderText
                end
            end
            return
        end

        isSearching = true
        for _, tab in ipairs(Window.Tabs) do tab.Page.Visible = false end
        SearchPage.Visible = true
        PageHeaderLabel.Text = 'Search results for "' .. query .. '"'

        local matchCount = 0
        for _, sec in ipairs(allSections) do
            local secMatches = sec.Title:lower():find(trimmed, 1, true) ~= nil
            local anyItem = false
            for _, item in ipairs(sec.Items) do
                local itemMatch = secMatches or (item.Name:lower():find(trimmed, 1, true) ~= nil)
                item.Row.Visible = itemMatch
                if itemMatch then anyItem = true end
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
    -- Global Input Handling & Visibility
    ----------------------------------------------------------------------------
    function Window:SetVisible(state)
        closeActiveDropdown()
        Window.Visible = state
        BlurCtrl:SetActive(state and not Window.Minimized)
        if state then
            RootWrapper.Visible = true
            local targetS = Window._targetScale or 1
            UIScale.Scale = targetS * 0.96
            tween(UIScale, 0.22, { Scale = targetS }, Enum.EasingStyle.Quint)
        else
            local targetS = Window._targetScale or 1
            tween(UIScale, 0.14, { Scale = targetS * 0.96 }, Enum.EasingStyle.Quad)
            task.delay(0.14, function()
                if not Window.Visible and RootWrapper then
                    RootWrapper.Visible = false
                end
            end)
        end
    end

    function Window:SetToggleKey(newKey)
        local kc = normalizeKeyCode(newKey)
        if kc then Window.ToggleKey = kc end
    end

    connect(UserInputService.InputBegan, function(input, gameProcessed)
        if Window.Destroyed or Window._listeningKeybind then return end

        if SearchInput and input.KeyCode == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            if not Window.Visible then Window:SetVisible(true) end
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

    function Window:Destroy()
        if Window.Destroyed then return end
        Window.Destroyed = true
        closeActiveDropdown()
        BlurCtrl:Destroy()
        for _, conn in ipairs(Window.Connections) do
            pcall(function() conn:Disconnect() end)
        end
        Window.Connections = {}
        if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
    end

    ----------------------------------------------------------------------------
    -- Tab API (Floating Pill Active State + Readable Secondary Labels)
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
            tween(tab.Button, 0.16, { BackgroundTransparency = active and 0.88 or 1 })
            tween(tab.Stroke, 0.16, { Transparency = active and 0.56 or 1 })
            tween(tab.Indicator, 0.18, {
                BackgroundTransparency = active and 0 or 1,
                Size = UDim2.fromOffset(3, active and 18 or 6),
            })
            tween(tab.IndicatorGlow, 0.18, { ImageTransparency = active and 0.60 or 1 })
            tween(tab.Label, 0.16, { TextColor3 = active and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary })
            tab.SetIconColor(active and Color3.fromRGB(255, 255, 255) or Theme.KeycapText, true)
        end

        Window.ActiveTab = targetTab
        PageHeaderLabel.Text = targetTab.HeaderText
    end

    function Window:AddTab(tabOpts)
        tabOpts = type(tabOpts) == "string" and { Name = tabOpts } or (tabOpts or {})
        local tabName = tabOpts.Name or ("Tab " .. tostring(#Window.Tabs + 1))
        local tabIcon = tabOpts.Icon or "layers"
        local headerText = tabOpts.Header or tabOpts.Greeting or (#Window.Tabs == 0 and (options.Greeting or ("Welcome back, " .. displayName)) or tabName)

        local tabBtn = create("TextButton", {
            Name = "Tab_" .. tabName,
            LayoutOrder = #Window.Tabs + 1,
            Size = UDim2.new(1, 0, 0, 35),
            BackgroundColor3 = Color3.fromRGB(165, 205, 255),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            ClipsDescendants = true,
            Text = "",
            ZIndex = 5,
            Parent = TabListScroll,
        })
        addCorner(tabBtn, 9)
        -- Subtle azure-tinted glass border echoing the left blue accent bar
        local tabStroke = addStroke(tabBtn, Color3.fromRGB(96, 165, 250), 1, 1)
        create("UIGradient", {
            Rotation = 0,
            Color = ColorSequence.new(Color3.fromRGB(96, 165, 250), Color3.fromRGB(186, 215, 255)),
            Parent = tabStroke,
        })

        -- Soft interior blue glow behind indicator
        local indGlow = create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, -10, 0.5, 0),
            Size = UDim2.fromOffset(42, 42),
            BackgroundTransparency = 1,
            Image = ASSETS.RadialGlow,
            ImageColor3 = Theme.Accent,
            ImageTransparency = 1,
            ZIndex = 5,
            Parent = tabBtn,
        })

        -- Blue vertical accent bar tucked neatly INSIDE the left edge of the floating pill
        local indicator = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 5, 0.5, 0),
            Size = UDim2.fromOffset(3, 6),
            BackgroundColor3 = Theme.AccentBright,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 6,
            Parent = tabBtn,
        })
        addCorner(indicator, 99)

        local icoImg, setIconColor = createIcon(tabIcon, 16, Theme.KeycapText, tabBtn, 6)
        icoImg.AnchorPoint = Vector2.new(0, 0.5)
        icoImg.Position = UDim2.new(0, 15, 0.5, 0)

        local tabLabel = create("TextLabel", {
            Position = UDim2.fromOffset(40, 0),
            Size = UDim2.new(1, -46, 1, 0),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = tabName,
            TextColor3 = Theme.TextSecondary,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 6,
            Parent = tabBtn,
        })

        local page, leftCol, rightCol, syncCanvas = createBentoPage("Page_" .. tabName)

        local Tab = {
            Name = tabName,
            HeaderText = headerText,
            Button = tabBtn,
            Stroke = tabStroke,
            Indicator = indicator,
            IndicatorGlow = indGlow,
            Label = tabLabel,
            SetIconColor = setIconColor,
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
                setIconColor(Theme.TextPrimary, true)
            end
        end)
        connect(tabBtn.MouseLeave, function()
            if Window.ActiveTab ~= Tab then
                tween(tabBtn, 0.14, { BackgroundTransparency = 1 })
                setIconColor(Theme.KeycapText, true)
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
        -- Section Card API (Smoked Liquid Glass Bento Card + Top Reflection)
        ------------------------------------------------------------------------
        function Tab:AddSection(secOpts)
            secOpts = type(secOpts) == "string" and { Title = secOpts } or (secOpts or {})
            local secTitle = secOpts.Title or secOpts.Name or "SECTION"
            local side = (secOpts.Side or "Auto"):lower()

            local targetCol, orderNum
            if side == "left" then
                Tab.LeftCount = Tab.LeftCount + 1
                targetCol, orderNum = Tab.LeftColumn, Tab.LeftCount
            elseif side == "right" then
                Tab.RightCount = Tab.RightCount + 1
                targetCol, orderNum = Tab.RightColumn, Tab.RightCount
            else
                if Tab.LeftCount <= Tab.RightCount then
                    Tab.LeftCount = Tab.LeftCount + 1
                    targetCol, orderNum = Tab.LeftColumn, Tab.LeftCount
                else
                    Tab.RightCount = Tab.RightCount + 1
                    targetCol, orderNum = Tab.RightColumn, Tab.RightCount
                end
            end

            local Card = create("Frame", {
                Name = "Section_" .. secTitle,
                LayoutOrder = orderNum,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.CardBg,
                BackgroundTransparency = Theme.CardTransparency,
                ClipsDescendants = true,
                ZIndex = 4,
                Parent = targetCol,
            })
            addCorner(Card, 12)
            -- Luminous top-lit Liquid Glass rim (brighter top -> soft bottom so cards float)
            addGlassRim(Card, 0.68, 0.86, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

            -- 4% frosted white veil across the card to lift it above the dark window
            local CardVeil = create("Frame", {
                Name = "FrostedVeil",
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0.96,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = Card,
            })
            addCorner(CardVeil, 12)

            -- Apple Liquid Glass top reflection sheen inside the card
            local CardSheen = create("Frame", {
                Name = "CardSheen",
                Size = UDim2.new(1, 0, 0, 44),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = Card,
            })
            create("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.915),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = CardSheen,
            })

            -- Crisp 1px top specular catchlight on each floating card
            local CardTopSpec = create("Frame", {
                Name = "CardTopSpecular",
                Size = UDim2.new(1, -20, 0, 1),
                Position = UDim2.fromOffset(10, 0),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0.78,
                BorderSizePixel = 0,
                ZIndex = 5,
                Parent = Card,
            })
            create("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.2, 0),
                    NumberSequenceKeypoint.new(0.8, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = CardTopSpec,
            })

            local CardContent = create("Frame", {
                Name = "Content",
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                ZIndex = 5,
                Parent = Card,
            })
            addPadding(CardContent, 12, 15, 12, 15)

            create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 7),
                Parent = CardContent,
            })

            create("TextLabel", {
                Name = "SectionTitle",
                LayoutOrder = 0,
                Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = secTitle:upper(),
                TextColor3 = Theme.TextSection,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5,
                Parent = CardContent,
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

            -- Helper for clickable Keycap Badge (crisp rgba 0.08 fill + 0.20 border)
            local function attachKeycap(parentRow, initialKey, onTrigger, onChanged)
                local currentKey = normalizeKeyCode(initialKey)
                local bindEntry = { Key = currentKey, Callback = onTrigger }
                table.insert(Window.Keybinds, bindEntry)

                local cap = create("TextButton", {
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(math.max(20, #keyCodeToLabel(currentKey) * 7 + 10), 19),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = 0.92,
                    AutoButtonColor = false,
                    FontFace = Theme.FontMedium,
                    Text = keyCodeToLabel(currentKey),
                    TextColor3 = Theme.KeycapText,
                    TextSize = 11,
                    ZIndex = 6,
                    Parent = parentRow,
                })
                addCorner(cap, 5)
                local capStroke = addStroke(cap, Theme.Border, 0.80, 1)

                local function setKey(newKc, fromUser)
                    currentKey = newKc
                    bindEntry.Key = newKc
                    local txt = keyCodeToLabel(newKc)
                    cap.Text = txt
                    cap.Size = UDim2.fromOffset(math.max(20, #txt * 7 + 10), 19)
                    if fromUser then safeCallback(onChanged, newKc) end
                end

                connect(cap.MouseButton1Click, function()
                    if Window._listeningKeybind then return end
                    Window._listeningKeybind = true
                    cap.Text = "..."
                    cap.TextColor3 = Theme.AccentBright
                    tween(capStroke, 0.12, { Color = Theme.Accent, Transparency = 0.25 })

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
                            cap.TextColor3 = Theme.KeycapText
                            tween(capStroke, 0.12, { Color = Theme.Border, Transparency = 0.80 })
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
            -- Component 1: Refined Toggle (38x20, clean gradient, tight glow)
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
                    ZIndex = 5,
                    Parent = CardContent,
                })

                local leftMeta = create("Frame", {
                    Size = UDim2.new(1, -48, 1, 0),
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    ZIndex = 5,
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
                    FontFace = Theme.FontSemiBold,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 5,
                    Parent = leftMeta,
                })

                -- Sleek 38x20 switch container with subtle, tight ON glow
                local switchWrap = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(38, 20),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = row,
                })

                local switchGlow = create("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(46, 26),
                    BackgroundTransparency = 1,
                    Image = ASSETS.RadialGlow,
                    ImageColor3 = Theme.Accent,
                    ImageTransparency = value and 0.80 or 1,
                    ZIndex = 4,
                    Parent = switchWrap,
                })

                local switchBtn = create("TextButton", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = value and Color3.fromRGB(255, 255, 255) or Theme.ToggleOffBg,
                    BackgroundTransparency = value and 0 or 0.30,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 6,
                    Parent = switchWrap,
                })
                addCorner(switchBtn, 99)

                local switchGrad = create("UIGradient", {
                    Rotation = 0,
                    Color = ColorSequence.new(Theme.AccentDeep, Theme.Accent),
                    Enabled = value,
                    Parent = switchBtn,
                })

                local switchStroke = addStroke(switchBtn, value and Theme.AccentBright or Theme.Border, value and 0.45 or 0.78, 1)

                -- Perfectly circular 15x15 white knob with subtle depth ring
                local knob = create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = value and UDim2.new(1, -17.5, 0.5, 0) or UDim2.new(0, 2.5, 0.5, 0),
                    Size = UDim2.fromOffset(15, 15),
                    BackgroundColor3 = value and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                    Parent = switchBtn,
                })
                create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = knob })
                addCorner(knob, 99)
                addStroke(knob, Color3.fromRGB(0, 0, 0), 0.86, 1)

                local keyHandle = nil
                local ToggleHandle = {}

                function ToggleHandle:Set(newVal, silent)
                    newVal = newVal == true
                    if value == newVal then return end
                    value = newVal
                    Window.Flags[flag] = value

                    switchGrad.Enabled = value
                    tween(switchBtn, 0.16, {
                        BackgroundColor3 = value and Color3.fromRGB(255, 255, 255) or Theme.ToggleOffBg,
                        BackgroundTransparency = value and 0 or 0.30,
                    })
                    tween(switchGlow, 0.18, { ImageTransparency = value and 0.80 or 1 })
                    tween(switchStroke, 0.16, {
                        Color = value and Theme.AccentBright or Theme.Border,
                        Transparency = value and 0.45 or 0.78,
                    })
                    tween(knob, 0.18, {
                        Position = value and UDim2.new(1, -17.5, 0.5, 0) or UDim2.new(0, 2.5, 0.5, 0),
                        BackgroundColor3 = value and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
                    }, Enum.EasingStyle.Quint)

                    if not silent then safeCallback(opts.Callback, value) end
                end

                function ToggleHandle:Get() return value end

                function ToggleHandle:Serialize()
                    return {
                        Value = value,
                        Key = keyHandle and keyHandle.Get() and keyHandle.Get().Name or nil,
                    }
                end

                function ToggleHandle:Deserialize(data)
                    if type(data) == "table" then
                        if data.Value ~= nil then ToggleHandle:Set(data.Value) end
                        if keyHandle and data.Key then keyHandle.Set(normalizeKeyCode(data.Key)) end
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
                                Duration = 2.6,
                            })
                        end
                    end, opts.OnKeyChanged)
                end

                if opts.Badge then
                    local badgeIcon = createIcon(opts.Badge == true and "crown" or tostring(opts.Badge), 13, Theme.TextSection, leftMeta, 6)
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
            -- Component 2: Balanced Slider (Wider Track + Soft #E2E8F0 Knob + Subtle Reset)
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
                    ZIndex = 5,
                    Parent = CardContent,
                })

                create("TextLabel", {
                    Size = UDim2.new(0, 100, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = row,
                })

                -- Subtle smaller rotate-ccw Reset button (brightens smoothly on hover)
                local resetBtn = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(14, 14),
                    BackgroundTransparency = 1,
                    Text = "",
                    ZIndex = 6,
                    Parent = row,
                })
                local resetIco = createIcon("rotate-ccw", 11, Theme.TextMuted, resetBtn, 6)
                resetIco.AnchorPoint = Vector2.new(0.5, 0.5)
                resetIco.Position = UDim2.fromScale(0.5, 0.5)
                resetIco.ImageTransparency = 0.28

                connect(resetBtn.MouseEnter, function()
                    tween(resetIco, 0.12, { ImageColor3 = Theme.TextPrimary, ImageTransparency = 0 })
                end)
                connect(resetBtn.MouseLeave, function()
                    tween(resetIco, 0.12, { ImageColor3 = Theme.TextMuted, ImageTransparency = 0.28 })
                end)

                -- Fixed-width strictly right-aligned value label flush 6px left of reset icon
                local valueLabel = create("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -20, 0.5, 0),
                    Size = UDim2.fromOffset(44, 20),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = formatNumber(value, decimals) .. suffix,
                    TextColor3 = Theme.TextValue,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    ZIndex = 5,
                    Parent = row,
                })

                -- Wider central slider track
                local trackHit = create("TextButton", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 102, 0.5, 0),
                    Size = UDim2.new(1, -170, 0, 20),
                    BackgroundTransparency = 1,
                    Text = "",
                    ZIndex = 6,
                    Parent = row,
                })

                local trackBg = create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.new(1, 0, 0, 4),
                    BackgroundColor3 = Theme.SliderTrack,
                    BackgroundTransparency = 0.28,
                    BorderSizePixel = 0,
                    ZIndex = 5,
                    Parent = trackHit,
                })
                addCorner(trackBg, 99)

                local initPct = (maxVal > minVal) and ((value - minVal) / (maxVal - minVal)) or 0
                local trackFill = create("Frame", {
                    Size = UDim2.new(initPct, 0, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0,
                    ZIndex = 6,
                    Parent = trackBg,
                })
                addCorner(trackFill, 99)
                create("UIGradient", {
                    Color = ColorSequence.new(Theme.AccentDeep, Theme.AccentBright),
                    Parent = trackFill,
                })

                -- Soft ice-gray #E2E8F0 circular thumb with subtle halo
                local thumb = create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(initPct, 0, 0.5, 0),
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundColor3 = Theme.SliderKnob,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                    Parent = trackBg,
                })
                create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = thumb })
                addCorner(thumb, 99)
                addStroke(thumb, Color3.fromRGB(255, 255, 255), 0.35, 1)

                local thumbGlow = create("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(20, 20),
                    BackgroundTransparency = 1,
                    Image = ASSETS.RadialGlow,
                    ImageColor3 = Theme.AccentBright,
                    ImageTransparency = 0.76,
                    ZIndex = 6,
                    Parent = thumb,
                })

                local SliderHandle = {}

                function SliderHandle:Set(newVal, silent)
                    local clamped = math.clamp(roundNumber(tonumber(newVal) or minVal, decimals), minVal, maxVal)
                    value = clamped
                    Window.Flags[flag] = value
                    local pct = (maxVal > minVal) and ((value - minVal) / (maxVal - minVal)) or 0
                    trackFill.Size = UDim2.new(pct, 0, 1, 0)
                    thumb.Position = UDim2.new(pct, 0, 0.5, 0)
                    valueLabel.Text = formatNumber(value, decimals) .. suffix
                    if not silent then safeCallback(opts.Callback, value) end
                end

                function SliderHandle:Get() return value end
                function SliderHandle:Reset() SliderHandle:Set(defaultVal) end
                function SliderHandle:Serialize() return value end
                function SliderHandle:Deserialize(v)
                    if type(v) == "number" then SliderHandle:Set(v) end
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
                        tween(thumb, 0.10, { Size = UDim2.fromOffset(14, 14) })
                        tween(thumbGlow, 0.10, { ImageTransparency = 0.55 })
                        updateFromX(input.Position.X)
                        input.Changed:Connect(function()
                            if input.UserInputState == Enum.UserInputState.End then
                                sliding = false
                                tween(thumb, 0.10, { Size = UDim2.fromOffset(12, 12) })
                                tween(thumbGlow, 0.10, { ImageTransparency = 0.76 })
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
                    resetIco.Rotation = 0
                    tween(resetIco, 0.30, { Rotation = -360 }, Enum.EasingStyle.Quint)
                    SliderHandle:Reset()
                end)

                Window.Flags[flag] = value
                Window.Controls[flag] = SliderHandle
                registerRow(name, row)
                return SliderHandle
            end

            --------------------------------------------------------------------
            -- Component 3: Compact Auto-Sized Dropdown (flush-right with toggles)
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
                        for _, v in ipairs(opts.Default) do selected[v] = true end
                    end
                else
                    selected = opts.Default ~= nil and opts.Default or items[1] or "None"
                end

                local function formatSelected()
                    if not multi then return tostring(selected or "None") end
                    local list = {}
                    for _, item in ipairs(items) do
                        if selected[item] then table.insert(list, tostring(item)) end
                    end
                    if #list == 0 then return "None" end
                    if #list <= 2 then return table.concat(list, ", ") end
                    return tostring(#list) .. " selected"
                end

                local row = create("Frame", {
                    Name = "Dropdown_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 27),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = CardContent,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -140, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = row,
                })

                -- Compact auto-sized pill flush to the right edge
                local trigger = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(0, 25),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = Theme.SurfaceTransparency,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 6,
                    Parent = row,
                })
                addCorner(trigger, 7)
                local trigStroke = addGlassRim(trigger, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
                addPadding(trigger, 0, 8, 0, 10)
                create("UISizeConstraint", {
                    MinSize = Vector2.new(58, 25),
                    MaxSize = Vector2.new(152, 25),
                    Parent = trigger,
                })
                create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 6),
                    Parent = trigger,
                })

                local valLbl = create("TextLabel", {
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(0, 20),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = formatSelected(),
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 6,
                    Parent = trigger,
                })
                create("UISizeConstraint", { MaxSize = Vector2.new(116, 20), Parent = valLbl })

                -- Fixed 12x12 wrapper so chevron rotates cleanly around center inside UIListLayout
                local chevWrap = create("Frame", {
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundTransparency = 1,
                    ZIndex = 6,
                    Parent = trigger,
                })
                local chev = createIcon("chevron-down", 12, Theme.TextMuted, chevWrap, 6)
                chev.AnchorPoint = Vector2.new(0.5, 0.5)
                chev.Position = UDim2.fromScale(0.5, 0.5)

                connect(trigger.MouseEnter, function()
                    tween(trigger, 0.12, { BackgroundTransparency = Theme.SurfaceHoverTransparency })
                    tween(trigStroke, 0.12, { Color = Theme.WindowBorderTop })
                end)
                connect(trigger.MouseLeave, function()
                    tween(trigger, 0.12, { BackgroundTransparency = Theme.SurfaceTransparency })
                    tween(trigStroke, 0.12, { Color = Color3.fromRGB(255, 255, 255) })
                end)

                local DropdownHandle = {}

                function DropdownHandle:Set(newVal, silent)
                    if multi then
                        selected = {}
                        if type(newVal) == "table" then
                            for k, v in pairs(newVal) do
                                if type(k) == "number" then selected[v] = true
                                elseif v == true then selected[k] = true end
                            end
                        end
                    else
                        selected = newVal
                    end
                    Window.Flags[flag] = selected
                    valLbl.Text = formatSelected()
                    if not silent then safeCallback(opts.Callback, selected) end
                end

                function DropdownHandle:Get() return selected end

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

                function DropdownHandle:Deserialize(v) DropdownHandle:Set(v) end

                connect(trigger.MouseButton1Click, function()
                    local opened = openOverlayMenu(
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
                        math.max(trigger.AbsoluteSize.X + 24, 144),
                        function() tween(chev, 0.16, { Rotation = 0 }) end
                    )
                    if opened then
                        tween(chev, 0.16, { Rotation = 180 })
                    end
                end)

                Window.Flags[flag] = selected
                Window.Controls[flag] = DropdownHandle
                registerRow(name, row)
                return DropdownHandle
            end

            --------------------------------------------------------------------
            -- Component 4: Button (Separate TextLabel so UIGradient never tints text)
            --------------------------------------------------------------------
            function Section:AddButton(opts)
                opts = opts or {}
                local name = opts.Name or "Button"
                local accentStyle = opts.Primary == true

                local btn = create("TextButton", {
                    Name = "Button_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundColor3 = accentStyle and Color3.fromRGB(255, 255, 255) or Theme.SurfaceBg,
                    BackgroundTransparency = accentStyle and 0.06 or Theme.SurfaceTransparency,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 6,
                    Parent = CardContent,
                })
                addCorner(btn, 8)
                if accentStyle then
                    create("UIGradient", {
                        Color = ColorSequence.new(Theme.AccentDeep, Theme.Accent),
                        Parent = btn,
                    })
                    addStroke(btn, Theme.AccentBright, 0.42, 1)
                else
                    addGlassRim(btn, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
                end

                local btnLabel = create("TextLabel", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = name,
                    TextColor3 = Color3.fromRGB(255, 255, 255),
                    TextTransparency = 0,
                    TextSize = 13,
                    ZIndex = 8,
                    Parent = btn,
                })

                connect(btn.MouseEnter, function()
                    tween(btn, 0.12, { BackgroundTransparency = accentStyle and 0 or Theme.SurfaceHoverTransparency })
                end)
                connect(btn.MouseLeave, function()
                    tween(btn, 0.12, { BackgroundTransparency = accentStyle and 0.06 or Theme.SurfaceTransparency })
                end)
                connect(btn.MouseButton1Click, function()
                    safeCallback(opts.Callback)
                end)

                registerRow(name, btn)
                return {
                    SetText = function(_, t) btnLabel.Text = tostring(t) end,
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
                    Size = UDim2.new(1, 0, 0, 27),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = CardContent,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -132, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = row,
                })

                local boxWrap = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(124, 25),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = Theme.SurfaceTransparency,
                    ZIndex = 6,
                    Parent = row,
                })
                addCorner(boxWrap, 7)
                local boxStroke = addGlassRim(boxWrap, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

                local box = create("TextBox", {
                    Position = UDim2.fromOffset(9, 0),
                    Size = UDim2.new(1, -18, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontRegular,
                    PlaceholderText = opts.Placeholder or "Type here...",
                    PlaceholderColor3 = Theme.TextMuted,
                    Text = value,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                    ZIndex = 6,
                    Parent = boxWrap,
                })

                local InputHandle = {}
                function InputHandle:Set(newText, silent)
                    value = tostring(newText or "")
                    box.Text = value
                    Window.Flags[flag] = value
                    if not silent then safeCallback(opts.Callback, value) end
                end
                function InputHandle:Get() return value end
                function InputHandle:Serialize() return value end
                function InputHandle:Deserialize(v) InputHandle:Set(v) end

                connect(box.Focused, function()
                    tween(boxStroke, 0.14, { Color = Theme.Accent })
                end)
                connect(box.FocusLost, function(enterPressed)
                    tween(boxStroke, 0.14, { Color = Color3.fromRGB(255, 255, 255) })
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
                    ZIndex = 5,
                    Parent = CardContent,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -66, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 5,
                    Parent = row,
                })

                local holder = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(60, 22),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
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
                    FontFace = Theme.FontRegular,
                    Text = tostring(text or ""),
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 13,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 5,
                    Parent = CardContent,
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

--------------------------------------------------------------------------------
-- Key Loader Modal (2-Column Split Liquid Glass + Subtle Snow + Smooth Transitions)
--------------------------------------------------------------------------------
function GlassUI:CreateKeyLoader(options)
    options = options or {}
    local Theme = mergeTheme(options.Theme)

    local titleText       = options.Title or "SynoraHub"
    local subtitleText    = options.Subtitle or "Enter your access key to continue"
    local footerPrefix    = options.FooterText or "Secure loader"
    local toggleKey       = normalizeKeyCode(options.ToggleKey) or Enum.KeyCode.Insert
    local loaderSize      = options.Size or UDim2.fromOffset(640, 320)
    local configFolder    = options.ConfigFolder or "SynoraHub_Configs"
    local saveKeyFile     = options.SaveKeyFile or "saved_key.txt"
    local rememberDefault = options.RememberDefault ~= false
    local autoVerify      = options.AutoVerify ~= false
    local getKeyUrl       = options.GetKeyUrl or "https://synorahub.example/get-key"
    local discordUrl      = options.DiscordUrl or "https://discord.gg/synorahub"
    local useBlur         = options.Blur ~= false
    local blurSize        = options.BlurSize or 10
    local useSnow         = options.Snow ~= false
    local snowCount       = math.clamp(options.SnowCount or 30, 10, 60)
    local guiName         = "GlassUI_KeyLoader_" .. titleText:gsub("%s+", "_")

    local function evaluateKey(rawKey)
        if type(options.Verify) == "function" then
            local ok, res, extra = pcall(options.Verify, rawKey)
            if ok then
                return res == true, extra
            else
                warn("[GlassUI KeyLoader Verify Error] " .. tostring(res))
                return false, "Verification error"
            end
        elseif type(options.ValidKeys) == "table" then
            for _, k in ipairs(options.ValidKeys) do
                if k == rawKey then
                    return true, {}
                end
            end
            return false, "Invalid access key"
        end
        return true, {}
    end

    -- Silent auto-verify: if a valid remembered key exists on disk, open the hub directly without showing the loader
    local keyFilePath = configFolder .. "/" .. saveKeyFile
    local savedKey = fsRead(keyFilePath)
    local savedKeyExpiredMsg = nil
    if savedKey then
        savedKey = savedKey:gsub("^%s+", ""):gsub("%s+$", "")
    end
    if autoVerify and savedKey and #savedKey > 0 then
        local valid, infoOrErr = evaluateKey(savedKey)
        if valid then
            safeCallback(options.OnSuccess, savedKey, type(infoOrErr) == "table" and infoOrErr or {})
            return {
                AutoVerified = true,
                Destroyed = true,
                Visible = false,
                Close = function() end,
                SetVisible = function() end,
                Notify = function() end,
            }
        else
            fsDelete(keyFilePath)
            savedKey = nil
            savedKeyExpiredMsg = type(infoOrErr) == "string" and ("Saved key invalid: " .. infoOrErr) or "Saved key expired"
        end
    end

    local guiParent = getGuiParent()
    local existing = guiParent:FindFirstChild(guiName)
    if existing then pcall(function() existing:Destroy() end) end

    local ScreenGui = create("ScreenGui", {
        Name = guiName,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    })
    protectGui(ScreenGui)
    ScreenGui.Parent = guiParent

    local BlurCtrl = createBlurController(useBlur, blurSize)
    local fireToast = createToastHost(ScreenGui, Theme)

    local Loader = {
        ScreenGui = ScreenGui,
        Visible = true,
        Destroyed = false,
        Verifying = false,
        Remember = rememberDefault,
        Connections = {},
    }

    local function connect(signal, fn)
        local c = signal:Connect(fn)
        table.insert(Loader.Connections, c)
        return c
    end

    function Loader:Notify(opts)
        if Loader.Destroyed then return end
        fireToast(opts)
    end

    -- Root Wrapper (Outer ambient drop shadow + smooth drag)
    local RootWrapper = create("Frame", {
        Name = "KeyLoaderRoot",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = loaderSize,
        BackgroundTransparency = 1,
        Parent = ScreenGui,
    })

    addDropShadow(RootWrapper, 0.34, 54, 1)

    local MainFrame = create("Frame", {
        Name = "KeyLoaderWindow",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0,
        ClipsDescendants = true, -- Strictly clips snow particles inside the rounded modal
        ZIndex = 2,
        Parent = RootWrapper,
    })
    addCorner(MainFrame, 18)
    addGlassRim(MainFrame, 0.72, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1.15)

    -- Liquid Glass smoked dark slate gradient (#141923 -> #111827)
    create("UIGradient", {
        Rotation = 100,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 27, 40)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(17, 24, 39)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 21, 34)),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.18),
            NumberSequenceKeypoint.new(0.6, 0.21),
            NumberSequenceKeypoint.new(1, 0.24),
        }),
        Parent = MainFrame,
    })

    -- Subtle frosted glass grain
    create("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = ASSETS.NoiseLight,
        ImageTransparency = 0.97,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(128, 128),
        ZIndex = 2,
        Parent = MainFrame,
    })

    -- Apple Liquid Glass top reflection sheen + 1px specular catchlight
    addGlassSheen(MainFrame, 110, 0.925, 2, 18)
    local SpecularLine = create("Frame", {
        Size = UDim2.new(1, -36, 0, 1),
        Position = UDim2.fromOffset(18, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.68,
        BorderSizePixel = 0,
        ZIndex = 8,
        Parent = MainFrame,
    })
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.18, 0),
            NumberSequenceKeypoint.new(0.82, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = SpecularLine,
    })

    ----------------------------------------------------------------------------
    -- Subtle Animated Snow Layer (behind logo & form, clipped inside MainFrame)
    ----------------------------------------------------------------------------
    if useSnow then
        local SnowLayer = create("Frame", {
            Name = "SnowLayer",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 3,
            Parent = MainFrame,
        })

        local modalW = loaderSize.X.Offset
        local modalH = loaderSize.Y.Offset
        local particles = {}
        local snowColors = {
            Color3.fromRGB(255, 255, 255),
            Color3.fromRGB(224, 242, 254), -- #E0F2FE pale ice blue
        }

        for i = 1, snowCount do
            local sz = math.random(2, 5)
            local px = math.random() * modalW
            local py = math.random() * modalH
            local dot = create("Frame", {
                Name = "Flake",
                Size = UDim2.fromOffset(sz, sz),
                Position = UDim2.fromOffset(px, py),
                BackgroundColor3 = snowColors[(i % 2) + 1],
                BackgroundTransparency = 0.35 + math.random() * 0.45, -- 0.35 .. 0.80 depth
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = SnowLayer,
            })
            addCorner(dot, 99)

            table.insert(particles, {
                Frame = dot,
                X = px,
                Y = py,
                Speed = 12 + math.random() * 24,
                DriftAmp = 6 + math.random() * 14,
                DriftFreq = 0.7 + math.random() * 1.1,
                Phase = math.random() * math.pi * 2,
                Age = math.random() * 10,
            })
        end

        connect(RunService.RenderStepped, function(dt)
            if Loader.Destroyed or not Loader.Visible then return end
            for _, p in ipairs(particles) do
                p.Age = p.Age + dt
                p.Y = p.Y + p.Speed * dt
                if p.Y > modalH + 8 then
                    p.Y = -8
                    p.X = math.random() * modalW
                end
                local drawX = p.X + math.sin(p.Age * p.DriftFreq + p.Phase) * p.DriftAmp
                p.Frame.Position = UDim2.fromOffset(drawX, p.Y)
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- Smooth Dragging on the Modal (Mouse + Touch, Exponential Lerp)
    ----------------------------------------------------------------------------
    do
        local dragging = false
        local dragStart, startPos
        local targetPos = RootWrapper.Position
        local lerping = false

        connect(MainFrame.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = RootWrapper.Position
                targetPos = startPos
                lerping = true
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
                targetPos = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
                lerping = true
            end
        end)

        connect(RunService.RenderStepped, function(dt)
            if not lerping or Loader.Destroyed then return end
            local cur = RootWrapper.Position
            local alpha = 1 - math.exp(-dt * 24)
            local nx = cur.X.Offset + (targetPos.X.Offset - cur.X.Offset) * alpha
            local ny = cur.Y.Offset + (targetPos.Y.Offset - cur.Y.Offset) * alpha
            if not dragging and math.abs(targetPos.X.Offset - nx) < 0.25 and math.abs(targetPos.Y.Offset - ny) < 0.25 then
                RootWrapper.Position = targetPos
                lerping = false
            else
                RootWrapper.Position = UDim2.new(targetPos.X.Scale, nx, targetPos.Y.Scale, ny)
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- 2-Column Split Layout (42% Left Branding | 1px Divider | 58% Right Form)
    ----------------------------------------------------------------------------
    local LeftPane = create("Frame", {
        Name = "BrandingPane",
        Size = UDim2.new(0.42, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(8, 12, 20),
        BackgroundTransparency = 0.70,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = MainFrame,
    })

    -- Thin 1px vertical split divider
    create("Frame", {
        Name = "SplitDivider",
        Position = UDim2.new(0.42, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = MainFrame,
    })

    -- Left Column Branding Content
    local LogoCard = create("Frame", {
        Name = "LogoCard",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 48),
        Size = UDim2.fromOffset(96, 96),
        BackgroundColor3 = Color3.fromRGB(8, 11, 19),
        BackgroundTransparency = 0.04,
        ClipsDescendants = true,
        ZIndex = 5,
        Parent = LeftPane,
    })
    addCorner(LogoCard, 20)
    addGlassRim(LogoCard, 0.74, 0.88, Color3.fromRGB(165, 205, 255), Color3.fromRGB(80, 100, 130), 1)

    create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(118, 118),
        BackgroundTransparency = 1,
        Image = ASSETS.RadialGlow,
        ImageColor3 = Theme.Accent,
        ImageTransparency = 0.56,
        ZIndex = 5,
        Parent = LogoCard,
    })

    local defaultLogoAsset = "rbxthumb://type=Asset&id=92819816460079&w=150&h=150"
    local logoSrc = (options.LogoImage == false) and nil or (options.LogoImage or defaultLogoAsset)

    if logoSrc and #tostring(logoSrc) > 0 then
        create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(74, 74),
            BackgroundTransparency = 1,
            Image = resolveIconAsset(logoSrc),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 6,
            Parent = LogoCard,
        })
    else
        local fb = create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = options.LogoText or string.sub(titleText, 1, 1):upper(),
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 52,
            ZIndex = 6,
            Parent = LogoCard,
        })
        create("UIGradient", {
            Rotation = 45,
            Color = ColorSequence.new(Color3.fromRGB(140, 215, 255), Theme.Accent),
            Parent = fb,
        })
    end

    create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 158),
        Size = UDim2.new(1, -24, 0, 28),
        BackgroundTransparency = 1,
        FontFace = Theme.FontBold,
        Text = titleText,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 23,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
        Parent = LeftPane,
    })

    create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 189),
        Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1,
        FontFace = Theme.FontMedium,
        Text = subtitleText,
        TextColor3 = Color3.fromRGB(148, 163, 184),
        TextSize = 12,
        TextWrapped = true,
        ZIndex = 5,
        Parent = LeftPane,
    })

    create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -18),
        Size = UDim2.new(1, -20, 0, 18),
        BackgroundTransparency = 1,
        FontFace = Theme.FontMedium,
        Text = footerPrefix .. "  ·  [" .. keyCodeToLabel(toggleKey) .. "] Hide",
        TextColor3 = Color3.fromRGB(100, 116, 139), -- #64748B
        TextSize = 11,
        ZIndex = 5,
        Parent = LeftPane,
    })

    ----------------------------------------------------------------------------
    -- Right Column (58%) — Key Form
    ----------------------------------------------------------------------------
    local RightPane = create("Frame", {
        Name = "FormPane",
        Position = UDim2.new(0.42, 1, 0, 0),
        Size = UDim2.new(0.58, -1, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = MainFrame,
    })

    -- Minimalist top-right close button (×)
    local CloseBtn = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 14),
        Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = Theme.SurfaceBg,
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 7,
        Parent = RightPane,
    })
    addCorner(CloseBtn, 7)
    local closeIco, setCloseColor = createIcon("x", 15, Color3.fromRGB(148, 163, 184), CloseBtn, 7)
    closeIco.AnchorPoint = Vector2.new(0.5, 0.5)
    closeIco.Position = UDim2.fromScale(0.5, 0.5)

    connect(CloseBtn.MouseEnter, function()
        tween(CloseBtn, 0.12, { BackgroundTransparency = 0.90 })
        setCloseColor(Color3.fromRGB(255, 255, 255), true)
    end)
    connect(CloseBtn.MouseLeave, function()
        tween(CloseBtn, 0.12, { BackgroundTransparency = 1 })
        setCloseColor(Color3.fromRGB(148, 163, 184), true)
    end)

    -- Form Stack Container
    local FormBox = create("Frame", {
        Name = "FormStack",
        Position = UDim2.fromOffset(28, 52),
        Size = UDim2.new(1, -56, 1, -72),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = RightPane,
    })

    -- Label: Access key
    create("TextLabel", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        FontFace = Theme.FontSemiBold,
        Text = "Access key",
        TextColor3 = Color3.fromRGB(203, 213, 225), -- #CBD5E1
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = FormBox,
    })

    -- Key TextBox Field (40px height, key-round icon left, divider + clipboard button right)
    local InputShell = create("Frame", {
        Name = "KeyInputShell",
        Position = UDim2.fromOffset(0, 26),
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Color3.fromRGB(22, 30, 44),
        BackgroundTransparency = 0.44,
        ZIndex = 6,
        Parent = FormBox,
    })
    addCorner(InputShell, 10)
    local inputStroke = addStroke(InputShell, Color3.fromRGB(255, 255, 255), 0.80, 1)

    local keyIco, setKeyIcoColor = createIcon("key-round", 15, Color3.fromRGB(148, 163, 184), InputShell, 7)
    keyIco.AnchorPoint = Vector2.new(0, 0.5)
    keyIco.Position = UDim2.new(0, 13, 0.5, 0)

    local KeyInput = create("TextBox", {
        Position = UDim2.fromOffset(36, 0),
        Size = UDim2.new(1, -82, 1, 0),
        BackgroundTransparency = 1,
        FontFace = Theme.FontMedium,
        PlaceholderText = "Enter your key...",
        PlaceholderColor3 = Color3.fromRGB(134, 148, 170),
        Text = "",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 7,
        Parent = InputShell,
    })

    -- Vertical divider before clipboard paste button
    create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -40, 0.5, 0),
        Size = UDim2.fromOffset(1, 22),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.84,
        BorderSizePixel = 0,
        ZIndex = 7,
        Parent = InputShell,
    })

    local PasteBtn = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -4, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = Theme.SurfaceBg,
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 7,
        Parent = InputShell,
    })
    addCorner(PasteBtn, 7)
    local clipIco, setClipColor = createIcon("clipboard", 15, Color3.fromRGB(168, 180, 198), PasteBtn, 7)
    clipIco.AnchorPoint = Vector2.new(0.5, 0.5)
    clipIco.Position = UDim2.fromScale(0.5, 0.5)

    connect(PasteBtn.MouseEnter, function()
        tween(PasteBtn, 0.12, { BackgroundTransparency = 0.90 })
        setClipColor(Color3.fromRGB(255, 255, 255), true)
    end)
    connect(PasteBtn.MouseLeave, function()
        tween(PasteBtn, 0.12, { BackgroundTransparency = 1 })
        setClipColor(Color3.fromRGB(168, 180, 198), true)
    end)
    connect(PasteBtn.MouseButton1Click, function()
        local pasted = readFromClipboard()
        if pasted and #pasted > 0 then
            KeyInput.Text = pasted:gsub("^%s+", ""):gsub("%s+$", "")
            Loader:Notify({ Text = "Key pasted from clipboard", Type = "info", Duration = 2 })
        else
            KeyInput:CaptureFocus()
            Loader:Notify({ Text = "Press Ctrl+V to paste your key", Type = "info", Duration = 2.2 })
        end
    end)

    connect(KeyInput.Focused, function()
        tween(inputStroke, 0.14, { Color = Theme.Accent, Transparency = 0.20 })
        setKeyIcoColor(Theme.AccentBright, true)
    end)
    connect(KeyInput.FocusLost, function()
        tween(inputStroke, 0.14, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.80 })
        setKeyIcoColor(Color3.fromRGB(148, 163, 184), true)
    end)

    -- Pre-fill remembered key if AutoVerify is disabled and a saved key exists
    if savedKey and #savedKey > 0 then
        KeyInput.Text = savedKey
    end
    if savedKeyExpiredMsg then
        task.delay(0.25, function()
            Loader:Notify({ Text = savedKeyExpiredMsg, Type = "warning", Duration = 3 })
        end)
    end

    -- Remember key Toggle Row (reusing exact 36x20 hub switch style)
    local RememberRow = create("Frame", {
        Position = UDim2.fromOffset(0, 78),
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = FormBox,
    })

    local remSwitchWrap = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(36, 20),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = RememberRow,
    })
    local remGlow = create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(44, 26),
        BackgroundTransparency = 1,
        Image = ASSETS.RadialGlow,
        ImageColor3 = Theme.Accent,
        ImageTransparency = Loader.Remember and 0.72 or 1,
        ZIndex = 5,
        Parent = remSwitchWrap,
    })
    local remBtn = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Loader.Remember and Color3.fromRGB(255, 255, 255) or Theme.ToggleOffBg,
        BackgroundTransparency = Loader.Remember and 0 or 0.30,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 7,
        Parent = remSwitchWrap,
    })
    addCorner(remBtn, 99)
    local remGrad = create("UIGradient", {
        Color = ColorSequence.new(Theme.AccentDeep, Theme.Accent),
        Enabled = Loader.Remember,
        Parent = remBtn,
    })
    local remStroke = addStroke(remBtn, Loader.Remember and Theme.AccentBright or Theme.Border, Loader.Remember and 0.45 or 0.78, 1)

    local remKnob = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = Loader.Remember and UDim2.new(1, -17.5, 0.5, 0) or UDim2.new(0, 2.5, 0.5, 0),
        Size = UDim2.fromOffset(15, 15),
        BackgroundColor3 = Loader.Remember and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
        BorderSizePixel = 0,
        ZIndex = 8,
        Parent = remBtn,
    })
    create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = remKnob })
    addCorner(remKnob, 99)

    local remTextBtn = create("TextButton", {
        Position = UDim2.fromOffset(46, 0),
        Size = UDim2.new(1, -46, 1, 0),
        BackgroundTransparency = 1,
        FontFace = Theme.FontSemiBold,
        Text = "Remember key",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = RememberRow,
    })

    local function toggleRemember()
        Loader.Remember = not Loader.Remember
        remGrad.Enabled = Loader.Remember
        tween(remBtn, 0.16, {
            BackgroundColor3 = Loader.Remember and Color3.fromRGB(255, 255, 255) or Theme.ToggleOffBg,
            BackgroundTransparency = Loader.Remember and 0 or 0.30,
        })
        tween(remGlow, 0.18, { ImageTransparency = Loader.Remember and 0.72 or 1 })
        tween(remStroke, 0.16, {
            Color = Loader.Remember and Theme.AccentBright or Theme.Border,
            Transparency = Loader.Remember and 0.45 or 0.78,
        })
        tween(remKnob, 0.18, {
            Position = Loader.Remember and UDim2.new(1, -17.5, 0.5, 0) or UDim2.new(0, 2.5, 0.5, 0),
            BackgroundColor3 = Loader.Remember and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
        }, Enum.EasingStyle.Quint)
    end
    connect(remBtn.MouseButton1Click, toggleRemember)
    connect(remTextBtn.MouseButton1Click, toggleRemember)

    -- Primary CTA Button: Verify key → (40px height, electric blue gradient, white label + arrow)
    local VerifyBtn = create("TextButton", {
        Name = "VerifyButton",
        Position = UDim2.fromOffset(0, 118),
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.02,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 6,
        Parent = FormBox,
    })
    addCorner(VerifyBtn, 10)
    create("UIGradient", {
        Color = ColorSequence.new(Theme.AccentDeep, Theme.Accent),
        Parent = VerifyBtn,
    })
    addStroke(VerifyBtn, Theme.AccentBright, 0.40, 1)

    local verifyInner = create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 7,
        Parent = VerifyBtn,
    })
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7),
        Parent = verifyInner,
    })

    local verifyLbl = create("TextLabel", {
        LayoutOrder = 1,
        Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        FontFace = Theme.FontBold,
        Text = "Verify key",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 14,
        ZIndex = 8,
        Parent = verifyInner,
    })

    local verifyIcoWrap = create("Frame", {
        LayoutOrder = 2,
        Size = UDim2.fromOffset(15, 15),
        BackgroundTransparency = 1,
        ZIndex = 8,
        Parent = verifyInner,
    })
    local verifyIco = createIcon("arrow-right", 15, Color3.fromRGB(255, 255, 255), verifyIcoWrap, 8)
    verifyIco.AnchorPoint = Vector2.new(0.5, 0.5)
    verifyIco.Position = UDim2.fromScale(0.5, 0.5)

    connect(VerifyBtn.MouseEnter, function()
        if not Loader.Verifying then
            tween(VerifyBtn, 0.12, { BackgroundTransparency = 0 })
        end
    end)
    connect(VerifyBtn.MouseLeave, function()
        tween(VerifyBtn, 0.12, { BackgroundTransparency = 0.02 })
    end)

    -- 2 Secondary Buttons (50% / 50%, 10px gap, 38px height): Get key ↗ | Discord
    local SecondaryRow = create("Frame", {
        Position = UDim2.fromOffset(0, 170),
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = FormBox,
    })

    local function makeSecondaryBtn(posXScale, posXOff, text, iconName, iconFirst, onClick)
        local btn = create("TextButton", {
            Position = UDim2.new(posXScale, posXOff, 0, 0),
            Size = UDim2.new(0.5, -5, 1, 0),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.92,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 6,
            Parent = SecondaryRow,
        })
        addCorner(btn, 10)
        local st = addGlassRim(btn, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

        local inner = create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 7,
            Parent = btn,
        })
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = inner,
        })

        local lbl = create("TextLabel", {
            LayoutOrder = iconFirst and 2 or 1,
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = text,
            TextColor3 = Theme.TextPrimary,
            TextSize = 13,
            ZIndex = 8,
            Parent = inner,
        })

        local ico = createIcon(iconName, iconFirst and 15 or 14, Color3.fromRGB(241, 245, 249), inner, 8)
        ico.LayoutOrder = iconFirst and 1 or 2

        connect(btn.MouseEnter, function()
            tween(btn, 0.12, { BackgroundTransparency = 0.86 })
            tween(st, 0.12, { Color = Theme.WindowBorderTop })
        end)
        connect(btn.MouseLeave, function()
            tween(btn, 0.12, { BackgroundTransparency = 0.92 })
            tween(st, 0.12, { Color = Color3.fromRGB(255, 255, 255) })
        end)
        connect(btn.MouseButton1Click, onClick)
        return btn, lbl
    end

    makeSecondaryBtn(0, 0, "Get key", "arrow-up-right", false, function()
        if type(options.OnGetKey) == "function" then
            safeCallback(options.OnGetKey, getKeyUrl)
        else
            copyToClipboard(getKeyUrl)
        end
        Loader:Notify({ Text = "Key link copied to clipboard", Type = "info", Duration = 2.6 })
    end)

    makeSecondaryBtn(0.5, 5, "Discord", "discord", true, function()
        if type(options.OnDiscord) == "function" then
            safeCallback(options.OnDiscord, discordUrl)
        else
            copyToClipboard(discordUrl)
        end
        Loader:Notify({ Text = "Discord link copied to clipboard", Type = "info", Duration = 2.6 })
    end)

    ----------------------------------------------------------------------------
    -- Visibility, Open/Close Animations & Horizontal Shake on Error
    ----------------------------------------------------------------------------
    local UIScale = create("UIScale", {
        Scale = 0.94,
        Parent = RootWrapper,
    })
    tween(UIScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    function Loader:SetVisible(state)
        if Loader.Destroyed then return end
        Loader.Visible = state
        BlurCtrl:SetActive(state)
        if state then
            RootWrapper.Visible = true
            UIScale.Scale = 0.94
            tween(UIScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Quint)
        else
            tween(UIScale, 0.16, { Scale = 0.94 }, Enum.EasingStyle.Quad)
            task.delay(0.16, function()
                if not Loader.Visible and RootWrapper then
                    RootWrapper.Visible = false
                end
            end)
        end
    end

    function Loader:Close(keepBlurForHub)
        if Loader.Destroyed then return end
        Loader.Destroyed = true
        for _, c in ipairs(Loader.Connections) do
            pcall(function() c:Disconnect() end)
        end
        Loader.Connections = {}
        if not keepBlurForHub then
            BlurCtrl:Destroy()
        end
        tween(UIScale, 0.20, { Scale = 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.21, function()
            if ScreenGui and ScreenGui.Parent then
                ScreenGui:Destroy()
            end
        end)
    end

    connect(CloseBtn.MouseButton1Click, function()
        Loader:Close(false)
    end)

    -- [Insert] key hides/shows the key loader just like the main hub
    connect(UserInputService.InputBegan, function(input)
        if Loader.Destroyed or UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == toggleKey then
            Loader:SetVisible(not Loader.Visible)
        end
    end)

    local function shakeInputError(errMsg)
        tween(inputStroke, 0.12, { Color = Theme.Danger, Transparency = 0.10 })
        setKeyIcoColor(Theme.Danger, true)
        Loader:Notify({ Text = errMsg or "Invalid access key", Type = "error", Duration = 2.8 })

        task.spawn(function()
            local offsets = { -8, 8, -6, 5, -2, 0 }
            for _, dx in ipairs(offsets) do
                if not InputShell or not InputShell.Parent then break end
                tween(InputShell, 0.045, { Position = UDim2.fromOffset(dx, 26) }, Enum.EasingStyle.Quad)
                task.wait(0.048)
            end
            task.wait(0.8)
            if InputShell and InputShell.Parent and not KeyInput:IsFocused() then
                tween(inputStroke, 0.20, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.80 })
                setKeyIcoColor(Color3.fromRGB(148, 163, 184), true)
            end
        end)
    end

    local spinConn = nil
    local function setLoadingState(loading)
        Loader.Verifying = loading
        if loading then
            verifyLbl.Text = "Verifying..."
            verifyIco.Image = resolveIconAsset("loader-2")
            verifyIco.Rotation = 0
            if spinConn then spinConn:Disconnect() end
            spinConn = RunService.RenderStepped:Connect(function(dt)
                if not verifyIco or not verifyIco.Parent then
                    if spinConn then spinConn:Disconnect() end
                    return
                end
                verifyIco.Rotation = (verifyIco.Rotation + dt * 360) % 360
            end)
            table.insert(Loader.Connections, spinConn)
        else
            if spinConn then spinConn:Disconnect(); spinConn = nil end
            verifyLbl.Text = "Verify key"
            verifyIco.Image = resolveIconAsset("arrow-right")
            verifyIco.Rotation = 0
        end
    end

    local function runVerification()
        if Loader.Verifying or Loader.Destroyed then return end
        local rawKey = (KeyInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if #rawKey == 0 then
            shakeInputError("Please enter an access key")
            return
        end

        setLoadingState(true)
        task.spawn(function()
            if type(options.Verify) ~= "function" then
                task.wait(0.35)
            end
            local valid, infoOrErr = evaluateKey(rawKey)

            if Loader.Destroyed then return end

            if valid then
                if Loader.Remember then
                    fsEnsureFolder(configFolder)
                    fsWrite(keyFilePath, rawKey)
                else
                    fsDelete(keyFilePath)
                end

                setLoadingState(false)
                Loader:Close(true)
                task.delay(0.22, function()
                    safeCallback(options.OnSuccess, rawKey, type(infoOrErr) == "table" and infoOrErr or {})
                end)
            else
                setLoadingState(false)
                shakeInputError(type(infoOrErr) == "string" and infoOrErr or "Invalid access key")
            end
        end)
    end

    connect(VerifyBtn.MouseButton1Click, runVerification)
    connect(KeyInput.FocusLost, function(enterPressed)
        if enterPressed then
            runVerification()
        end
    end)

    return Loader
end

return GlassUI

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
    Version = "5.1.0",
    Windows = {},
}

local function getGlobalRegistry()
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if type(env._GlassUI_ActiveWindows) ~= "table" then
        env._GlassUI_ActiveWindows = {}
    end
    return env._GlassUI_ActiveWindows
end

--------------------------------------------------------------------------------
-- Verified Lucide Vector Icons (Official Roblox Lucide Pack)
--------------------------------------------------------------------------------
local LucideIcons = {
    ["activity"]       = "rbxassetid://10709752035",
    ["alert-triangle"] = "rbxassetid://10709753149",
    ["arrow-right"]    = "rbxassetid://10709768347",
    ["arrow-up-down"]  = "rbxassetid://10709768538",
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
    ["dices"]          = "rbxassetid://10723343321",
    ["eye"]            = "rbxassetid://10723346959",
    ["feather"]        = "rbxassetid://10723354671",
    ["filter"]         = "rbxassetid://10723375128",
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
    ["maximize-2"]     = "rbxassetid://10734886496",
    ["minimize-2"]     = "rbxassetid://10734895530",
    ["minus"]          = "rbxassetid://10734896206",
    ["moon"]           = "rbxassetid://10734897102",
    ["move"]           = "rbxassetid://10734900011",
    ["navigation"]     = "rbxassetid://10734906744",
    ["package"]        = "rbxassetid://10734909540",
    ["palette"]        = "rbxassetid://10734910430",
    ["pause"]          = "rbxassetid://10734919336",
    ["pin"]            = "rbxassetid://120978111007514",
    ["pin-off"]        = "rbxassetid://127696372451750",
    ["play"]           = "rbxassetid://10734923549",
    ["plus"]           = "rbxassetid://10734924532",
    ["power"]          = "rbxassetid://10734930466",
    ["refresh-cw"]     = "rbxassetid://10734933222",
    ["rocket"]         = "rbxassetid://10734934585",
    ["rotate-ccw"]     = "rbxassetid://10734940376",
    ["rotate-cw"]      = "rbxassetid://10734940654",
    ["save"]           = "rbxassetid://10734941499",
    ["search"]         = "rbxassetid://10734943674",
    ["settings"]       = "rbxassetid://10734950309",
    ["shield"]         = "rbxassetid://10734951847",
    ["shuffle"]        = "rbxassetid://10734953451",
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

GlassUI.AccentPresets = {
    ["Liquid Blue"] = {
        Accent             = Color3.fromRGB(59, 130, 246),
        AccentDeep         = Color3.fromRGB(37, 99, 235),
        AccentBright       = Color3.fromRGB(96, 165, 250),
        WindowTop          = Color3.fromRGB(22, 33, 52),
        WindowMid          = Color3.fromRGB(17, 26, 43),
        WindowBottom       = Color3.fromRGB(14, 22, 38),
        SidebarBg          = Color3.fromRGB(9, 14, 24),
        CardBg             = Color3.fromRGB(22, 32, 52),
        WindowBorderTop    = Color3.fromRGB(226, 238, 255),
        WindowBorderBottom = Color3.fromRGB(148, 163, 184),
    },
    ["Amethyst"] = {
        Accent             = Color3.fromRGB(139, 92, 246),
        AccentDeep         = Color3.fromRGB(109, 40, 217),
        AccentBright       = Color3.fromRGB(167, 139, 250),
        WindowTop          = Color3.fromRGB(34, 24, 54),
        WindowMid          = Color3.fromRGB(25, 18, 42),
        WindowBottom       = Color3.fromRGB(20, 14, 34),
        SidebarBg          = Color3.fromRGB(15, 10, 26),
        CardBg             = Color3.fromRGB(36, 26, 58),
        WindowBorderTop    = Color3.fromRGB(237, 233, 254),
        WindowBorderBottom = Color3.fromRGB(167, 139, 250),
    },
    ["Emerald"] = {
        Accent             = Color3.fromRGB(16, 185, 129),
        AccentDeep         = Color3.fromRGB(5, 150, 105),
        AccentBright       = Color3.fromRGB(52, 211, 153),
        WindowTop          = Color3.fromRGB(17, 40, 36),
        WindowMid          = Color3.fromRGB(13, 31, 28),
        WindowBottom       = Color3.fromRGB(10, 24, 22),
        SidebarBg          = Color3.fromRGB(8, 19, 17),
        CardBg             = Color3.fromRGB(19, 44, 40),
        WindowBorderTop    = Color3.fromRGB(209, 250, 229),
        WindowBorderBottom = Color3.fromRGB(110, 231, 183),
    },
    ["Crimson"] = {
        Accent             = Color3.fromRGB(239, 68, 68),
        AccentDeep         = Color3.fromRGB(220, 38, 38),
        AccentBright       = Color3.fromRGB(248, 113, 113),
        WindowTop          = Color3.fromRGB(46, 22, 30),
        WindowMid          = Color3.fromRGB(35, 17, 24),
        WindowBottom       = Color3.fromRGB(27, 13, 19),
        SidebarBg          = Color3.fromRGB(21, 10, 15),
        CardBg             = Color3.fromRGB(49, 24, 33),
        WindowBorderTop    = Color3.fromRGB(255, 228, 230),
        WindowBorderBottom = Color3.fromRGB(253, 164, 175),
    },
    ["Ice White"] = {
        Accent             = Color3.fromRGB(203, 213, 225),
        AccentDeep         = Color3.fromRGB(148, 163, 184),
        AccentBright       = Color3.fromRGB(248, 250, 252),
        WindowTop          = Color3.fromRGB(34, 39, 48),
        WindowMid          = Color3.fromRGB(26, 30, 38),
        WindowBottom       = Color3.fromRGB(21, 25, 32),
        SidebarBg          = Color3.fromRGB(16, 19, 25),
        CardBg             = Color3.fromRGB(37, 43, 53),
        WindowBorderTop    = Color3.fromRGB(248, 250, 252),
        WindowBorderBottom = Color3.fromRGB(148, 163, 184),
    },
    ["Sunset Amber"] = {
        Accent             = Color3.fromRGB(245, 158, 11),
        AccentDeep         = Color3.fromRGB(217, 119, 6),
        AccentBright       = Color3.fromRGB(251, 191, 36),
        WindowTop          = Color3.fromRGB(45, 32, 20),
        WindowMid          = Color3.fromRGB(35, 24, 15),
        WindowBottom       = Color3.fromRGB(27, 18, 11),
        SidebarBg          = Color3.fromRGB(21, 14, 9),
        CardBg             = Color3.fromRGB(49, 35, 22),
        WindowBorderTop    = Color3.fromRGB(254, 243, 199),
        WindowBorderBottom = Color3.fromRGB(252, 211, 77),
    },
}

GlassUI.SoundAssets = {
    click  = "rbxassetid://6895079853",
    toggle = "rbxassetid://6042053626",
    tab    = "rbxassetid://6895079853",
    notify = "rbxassetid://4590657391",
}

-- Pure-Lua Base64 Encoder / Decoder for Share Codes (works on all executors)
local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function b64Encode(data)
    data = tostring(data or "")
    local out = {}
    local len = #data
    local i = 1
    while i <= len do
        local a = string.byte(data, i) or 0
        local b = string.byte(data, i + 1)
        local c = string.byte(data, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local c1 = math.floor(n / 262144) % 64 + 1
        local c2 = math.floor(n / 4096) % 64 + 1
        local c3 = math.floor(n / 64) % 64 + 1
        local c4 = n % 64 + 1
        out[#out + 1] = B64_CHARS:sub(c1, c1)
        out[#out + 1] = B64_CHARS:sub(c2, c2)
        out[#out + 1] = b and B64_CHARS:sub(c3, c3) or "="
        out[#out + 1] = c and B64_CHARS:sub(c4, c4) or "="
        i = i + 3
    end
    return table.concat(out)
end

local B64_MAP = {}
for idx = 1, #B64_CHARS do
    B64_MAP[B64_CHARS:sub(idx, idx)] = idx - 1
end

local function b64Decode(data)
    data = tostring(data or ""):gsub("[^%w%+/=]", "")
    local out = {}
    local len = #data
    local i = 1
    while i <= len do
        local c1 = B64_MAP[data:sub(i, i)]
        local c2 = B64_MAP[data:sub(i + 1, i + 1)]
        local s3 = data:sub(i + 2, i + 2)
        local s4 = data:sub(i + 3, i + 3)
        if not c1 or not c2 then break end
        local c3 = B64_MAP[s3] or 0
        local c4 = B64_MAP[s4] or 0
        local n = c1 * 262144 + c2 * 4096 + c3 * 64 + c4
        out[#out + 1] = string.char(math.floor(n / 65536) % 256)
        if s3 ~= "=" and s3 ~= "" then
            out[#out + 1] = string.char(math.floor(n / 256) % 256)
        end
        if s4 ~= "=" and s4 ~= "" then
            out[#out + 1] = string.char(n % 256)
        end
        i = i + 4
    end
    return table.concat(out)
end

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

local function makeMonoFont(weight)
    local ok, fontObj = pcall(function()
        return Font.new("rbxasset://fonts/families/RobotoMono.json", weight, Enum.FontStyle.Normal)
    end)
    if ok and fontObj then return fontObj end
    return Font.fromEnum(Enum.Font.Code)
end

local Fonts = {
    Regular  = makeFont(Enum.FontWeight.Medium, Enum.Font.GothamMedium),
    Medium   = makeFont(Enum.FontWeight.Medium, Enum.Font.GothamMedium),
    SemiBold = makeFont(Enum.FontWeight.SemiBold, Enum.Font.GothamSemibold),
    Bold     = makeFont(Enum.FontWeight.Bold, Enum.Font.GothamBold),
    Mono     = makeMonoFont(Enum.FontWeight.Medium),
    MonoBold = makeMonoFont(Enum.FontWeight.Bold),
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
    SidebarBg          = Color3.fromRGB(9, 14, 24),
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
    FontMono     = Fonts.Mono,
    FontMonoBold = Fonts.MonoBold,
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

local function openExternalUrl(url)
    url = tostring(url or "")
    if #url == 0 then return false, false end
    local copied = copyToClipboard(url)
    local opened = false

    -- Use executor's documented URL opener if available (most executors restrict browser launch for security)
    local openFn = (type(openurl) == "function" and openurl)
        or (type(open_url) == "function" and open_url)
        or (type(OpenUrl) == "function" and OpenUrl)
    if openFn then
        local ok = pcall(openFn, url)
        if ok then opened = true end
    end

    if not opened then
        local okGui, guiService = pcall(function() return game:GetService("GuiService") end)
        if okGui and guiService and type(guiService.OpenBrowserWindow) == "function" then
            local ok = pcall(function() guiService:OpenBrowserWindow(url) end)
            if ok then opened = true end
        end
    end

    return copied, opened
end

function GlassUI:CopyToClipboard(text)
    return copyToClipboard(text)
end

function GlassUI:OpenUrl(url)
    return openExternalUrl(url)
end

function GlassUI:OpenDiscord(inviteUrl)
    return openExternalUrl(inviteUrl)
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
    local perGameConfig   = options.PerGameConfig ~= false
    local autoLoadConfig  = options.AutoLoad == true
    local floatingBtnMode = options.FloatingButton -- nil / "Auto" / true / false
    if floatingBtnMode == nil then floatingBtnMode = "Auto" end
    local minimizeStyle   = (tostring(options.MinimizeStyle or "Pill"):lower() == "icon") and "Icon" or "Pill"

    local placeIdStr = "Universal"
    pcall(function()
        if game.PlaceId and game.PlaceId > 0 then
            placeIdStr = tostring(game.PlaceId)
        end
    end)
    local activeConfigDir = perGameConfig and (configFolder .. "/" .. placeIdStr) or configFolder

    -- Cleanly unload any previous live Window of the same name (loops, connections, AFK screen, blur, GUI)
    local registry = getGlobalRegistry()
    if registry[guiName] and type(registry[guiName].Unload) == "function" then
        pcall(function() registry[guiName]:Unload() end)
        registry[guiName] = nil
    end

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
        MaidTasks = {},
        Loops = {},
        Visible = true,
        Minimized = false,
        MinimizeStyle = minimizeStyle,
        Pinned = false,
        Destroyed = false,
        CurrentProfile = defaultProfile,
        Profiles = {},
        MemoryProfiles = {},
        ConfigFolder = configFolder,
        ConfigDir = activeConfigDir,
        PlaceId = placeIdStr,
        ToggleKey = toggleKey,
        IsPremium = isPremium,
        KeyExpiresAt = keyExpiresAt,
        AfkEnabled = false,
        _activeDropdownClose = nil,
        _listeningKeybind = false,
    }
    registry[guiName] = Window

    local function connect(signal, fn)
        local conn = signal:Connect(fn)
        table.insert(Window.Connections, conn)
        return conn
    end

    -- Maid / Lifecycle Helpers
    function Window:GiveConnection(conn)
        if conn then
            table.insert(Window.Connections, conn)
        end
        return conn
    end
    Window.AddConnection = Window.GiveConnection

    function Window:GiveTask(taskObj)
        if taskObj ~= nil then
            table.insert(Window.MaidTasks, taskObj)
        end
        return taskObj
    end

    -- Global Flag Registry (Hub.Flags.MyFlag.Value, :Get(), :Set(...), :OnChanged(fn))
    local function registerFlag(flagName, handle)
        if not flagName or #tostring(flagName) == 0 then return end
        handle.Flag = flagName
        handle._listeners = handle._listeners or {}
        if not handle.OnChanged then
            function handle:OnChanged(fn)
                if type(fn) == "function" then
                    table.insert(self._listeners, fn)
                end
                return self
            end
        end
        function handle:_emit(val)
            self.Value = val
            for _, fn in ipairs(self._listeners) do
                safeCallback(fn, val)
            end
        end
        Window.Flags[flagName] = handle
        Window.Controls[flagName] = handle
    end

    function Window:GetFlag(flagName)
        local f = Window.Flags[flagName]
        return f and f.Value or nil
    end

    function Window:OpenUrl(url, customLabel)
        local _, opened = openExternalUrl(url)
        local label = customLabel or "Link"
        Window:Notify({
            Text = opened and (label .. " opened & copied to clipboard") or (label .. " copied to clipboard"),
            Type = "info",
            Duration = 2.6,
        })
        return opened
    end

    function Window:OpenDiscord(inviteUrl)
        return Window:OpenUrl(inviteUrl, "Discord link")
    end

    ----------------------------------------------------------------------------
    -- Optional Subtle UI Micro-Sounds (Hub:SetSoundsEnabled / SetSoundVolume)
    ----------------------------------------------------------------------------
    Window.SoundsEnabled = options.Sounds ~= false
    Window.SoundVolume = math.clamp(tonumber(options.SoundVolume) or 0.16, 0, 1)

    local function playUiSound(kind)
        if Window.Destroyed or not Window.SoundsEnabled or Window.SoundVolume <= 0 then return end
        local soundId = GlassUI.SoundAssets[kind] or GlassUI.SoundAssets.click
        if not soundId then return end
        pcall(function()
            local s = Instance.new("Sound")
            s.SoundId = soundId
            s.Volume = Window.SoundVolume * (kind == "notify" and 0.85 or 1)
            s.PlaybackSpeed = (kind == "toggle" and 1.12) or (kind == "tab" and 1.05) or 1.0
            s.Parent = ScreenGui
            s:Play()
            s.Ended:Connect(function()
                if s and s.Parent then s:Destroy() end
            end)
            task.delay(2, function()
                if s and s.Parent then s:Destroy() end
            end)
        end)
    end

    function Window:SetSoundsEnabled(state)
        Window.SoundsEnabled = state == true
    end

    function Window:SetSoundVolume(vol)
        local v = tonumber(vol) or 0.16
        if v > 1 then v = v / 100 end
        Window.SoundVolume = math.clamp(v, 0, 1)
    end

    ----------------------------------------------------------------------------
    -- Dynamic Live Accent Themes & Presets (Hub:SetAccent / Hub:SetThemePreset)
    ----------------------------------------------------------------------------
    Window._accentBinders = {}
    Window.AccentPreset = "Liquid Blue"

    local function bindAccent(fn)
        if type(fn) == "function" then
            table.insert(Window._accentBinders, fn)
        end
    end

    local function deriveAccentTriplet(baseColor)
        local h, s, v = Color3.toHSV(baseColor)
        local deep = Color3.fromHSV(h, math.clamp(s * 1.08, 0, 1), math.clamp(v * 0.82, 0.08, 1))
        local bright = Color3.fromHSV(h, math.clamp(s * 0.72, 0, 1), math.clamp(v * 1.15, 0.15, 1))
        return baseColor, deep, bright
    end

    function Window:SetAccent(colorOrPreset, silent)
        local appliedName = "Custom"
        if type(colorOrPreset) == "string" then
            local preset = GlassUI.AccentPresets[colorOrPreset]
            if not preset then
                for k, v in pairs(GlassUI.AccentPresets) do
                    if k:lower() == colorOrPreset:lower() then
                        preset = v
                        appliedName = k
                        break
                    end
                end
            else
                appliedName = colorOrPreset
            end
            if not preset then return false end
            Theme.Accent             = preset.Accent
            Theme.AccentDeep         = preset.AccentDeep
            Theme.AccentBright       = preset.AccentBright
            Theme.WindowTop          = preset.WindowTop or Theme.WindowTop
            Theme.WindowMid          = preset.WindowMid or Theme.WindowMid
            Theme.WindowBottom       = preset.WindowBottom or Theme.WindowBottom
            Theme.SidebarBg          = preset.SidebarBg or Theme.SidebarBg
            Theme.CardBg             = preset.CardBg or Theme.CardBg
            Theme.WindowBorderTop    = preset.WindowBorderTop or Theme.WindowBorderTop
            Theme.WindowBorderBottom = preset.WindowBorderBottom or Theme.WindowBorderBottom
            Window.AccentPreset = appliedName
        elseif typeof(colorOrPreset) == "Color3" then
            local acc, deep, bright = deriveAccentTriplet(colorOrPreset)
            local h, s = Color3.toHSV(colorOrPreset)
            local glassSat = math.clamp(s * 0.48, 0.08, 0.55)
            Theme.Accent             = acc
            Theme.AccentDeep         = deep
            Theme.AccentBright       = bright
            Theme.WindowTop          = Color3.fromHSV(h, glassSat, 0.19)
            Theme.WindowMid          = Color3.fromHSV(h, glassSat, 0.15)
            Theme.WindowBottom       = Color3.fromHSV(h, glassSat, 0.12)
            Theme.SidebarBg          = Color3.fromHSV(h, glassSat, 0.09)
            Theme.CardBg             = Color3.fromHSV(h, glassSat, 0.21)
            Theme.WindowBorderTop    = Color3.fromHSV(h, math.clamp(s * 0.16, 0, 0.22), 0.98)
            Theme.WindowBorderBottom = Color3.fromHSV(h, math.clamp(s * 0.35, 0, 0.45), 0.72)
            Window.AccentPreset = "Custom"
        else
            return false
        end

        for _, binder in ipairs(Window._accentBinders) do
            pcall(binder, Theme)
        end
        if Window._refreshHudOverlays then
            Window:_refreshHudOverlays()
        end
        if not silent then
            Window:Notify({
                Text = "Theme accent: " .. Window.AccentPreset,
                Type = "info",
                Color = Theme.AccentBright,
                Duration = 2,
            })
        end
        return true
    end
    Window.SetThemePreset = Window.SetAccent

    function Window:GetAccentPresets()
        return { "Liquid Blue", "Amethyst", "Emerald", "Crimson", "Ice White", "Sunset Amber" }
    end

    if options.Accent or options.AccentPreset then
        Window:SetAccent(options.Accent or options.AccentPreset, true)
    end

    -- Managed Loops (Hub:BindLoop(flag, delayOrFlag, fn))
    function Window:BindLoop(flagName, delayOrFlag, loopFn, loopOpts)
        loopOpts = loopOpts or {}
        if type(delayOrFlag) == "function" and loopFn == nil then
            loopFn = delayOrFlag
            delayOrFlag = 0.1
        end

        local loopState = {
            Flag = flagName,
            Delay = delayOrFlag,
            Fn = loopFn,
            Token = 0,
            Running = false,
            OnStart = loopOpts.OnStart,
            OnStop = loopOpts.OnStop,
            ErrorHandler = loopOpts.ErrorHandler,
        }
        table.insert(Window.Loops, loopState)

        local function resolveDelay()
            local d = loopState.Delay
            if type(d) == "string" then
                local f = Window.Flags[d]
                d = f and tonumber(f.Value) or 0.1
            elseif type(d) == "function" then
                local ok, res = pcall(d)
                d = ok and tonumber(res) or 0.1
            end
            return tonumber(d) or 0
        end

        local function stopLoop()
            if not loopState.Running then return end
            loopState.Running = false
            loopState.Token = loopState.Token + 1
            if loopState.OnStop then safeCallback(loopState.OnStop) end
        end

        local function startLoop()
            if Window.Destroyed or loopState.Running then return end
            loopState.Running = true
            loopState.Token = loopState.Token + 1
            local myToken = loopState.Token
            if loopState.OnStart then safeCallback(loopState.OnStart) end

            task.spawn(function()
                local lastStep = os.clock()
                while not Window.Destroyed and loopState.Running and loopState.Token == myToken do
                    local flagObj = Window.Flags[flagName]
                    if flagObj and not flagObj.Value then
                        break
                    end
                    local now = os.clock()
                    local dt = now - lastStep
                    lastStep = now

                    local ok, err = pcall(loopState.Fn, dt, stopLoop)
                    if not ok then
                        if loopState.ErrorHandler then
                            safeCallback(loopState.ErrorHandler, err)
                        else
                            warn("[GlassUI ManagedLoop '" .. tostring(flagName) .. "'] " .. tostring(err))
                        end
                    end

                    if Window.Destroyed or not loopState.Running or loopState.Token ~= myToken then
                        break
                    end
                    local waitTime = resolveDelay()
                    if waitTime <= 0 then
                        RunService.Heartbeat:Wait()
                    else
                        task.wait(waitTime)
                    end
                end
                if loopState.Token == myToken and loopState.Running then
                    loopState.Running = false
                    if loopState.OnStop then safeCallback(loopState.OnStop) end
                end
            end)
        end

        loopState.Stop = stopLoop
        loopState.Start = startLoop

        local function attachToFlag(flagObj)
            flagObj:OnChanged(function(state)
                if state then startLoop() else stopLoop() end
            end)
            if flagObj.Value == true then
                startLoop()
            end
        end

        local existingFlag = Window.Flags[flagName]
        if existingFlag then
            attachToFlag(existingFlag)
        else
            task.defer(function()
                if not Window.Destroyed and Window.Flags[flagName] then
                    attachToFlag(Window.Flags[flagName])
                end
            end)
        end

        return loopState
    end

    -- Initialize per-game profile list
    local profileSet = {}
    for _, name in ipairs(initialProfiles) do
        if not profileSet[name] then
            profileSet[name] = true
            table.insert(Window.Profiles, name)
        end
    end
    fsEnsureFolder(configFolder)
    if perGameConfig then
        fsEnsureFolder(activeConfigDir)
    end
    for _, diskName in ipairs(fsListJson(activeConfigDir)) do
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
    -- Hover Tooltip Host (~0.4s delay, clamped frosted glass pill)
    ----------------------------------------------------------------------------
    local TooltipFrame = create("Frame", {
        Name = "GlassTooltip",
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = Color3.fromRGB(13, 19, 32),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 240,
        Parent = OverlayLayer,
    })
    addCorner(TooltipFrame, 8)
    local TooltipStroke = addStroke(TooltipFrame, Color3.fromRGB(255, 255, 255), 1, 1)
    addPadding(TooltipFrame, 6, 10, 6, 10)
    local TooltipScale = create("UIScale", { Scale = 0.94, Parent = TooltipFrame })
    local TooltipLabel = create("TextLabel", {
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        FontFace = Theme.FontMedium,
        Text = "",
        TextColor3 = Color3.fromRGB(226, 232, 240),
        TextSize = 11,
        TextTransparency = 1,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 241,
        Parent = TooltipFrame,
    })
    create("UISizeConstraint", { MaxSize = Vector2.new(236, 140), Parent = TooltipLabel })

    local tooltipToken = 0
    local function hideTooltip()
        tooltipToken = tooltipToken + 1
        if TooltipFrame.Visible then
            tween(TooltipFrame, 0.10, { BackgroundTransparency = 1 })
            tween(TooltipStroke, 0.10, { Transparency = 1 })
            tween(TooltipLabel, 0.10, { TextTransparency = 1 })
            tween(TooltipScale, 0.10, { Scale = 0.94 })
            local tok = tooltipToken
            task.delay(0.11, function()
                if tooltipToken == tok and TooltipFrame then
                    TooltipFrame.Visible = false
                end
            end)
        end
    end

    local function attachTooltip(targetObj, tooltipText)
        if not targetObj or type(tooltipText) ~= "string" or #tooltipText == 0 then return end
        connect(targetObj.MouseEnter, function()
            tooltipToken = tooltipToken + 1
            local myToken = tooltipToken
            task.delay(0.40, function()
                if Window.Destroyed or tooltipToken ~= myToken or not targetObj.Parent then return end
                if Window._activeDropdownAnchor then return end
                TooltipLabel.Text = tooltipText
                TooltipFrame.Visible = true
                task.defer(function()
                    if tooltipToken ~= myToken or not TooltipFrame.Parent then return end
                    local vp = OverlayLayer.AbsoluteSize
                    local ovPos = OverlayLayer.AbsolutePosition
                    local absPos = targetObj.AbsolutePosition
                    local absSize = targetObj.AbsoluteSize
                    local tipSz = TooltipFrame.AbsoluteSize
                    local relX = (absPos.X - ovPos.X) + (absSize.X * 0.5) - (tipSz.X * 0.5)
                    local relY = (absPos.Y - ovPos.Y) - tipSz.Y - 8
                    if relY < 8 then
                        relY = (absPos.Y - ovPos.Y) + absSize.Y + 8
                    end
                    local cx = math.clamp(relX, 10, math.max(10, vp.X - tipSz.X - 10))
                    local cy = math.clamp(relY, 8, math.max(8, vp.Y - tipSz.Y - 8))
                    TooltipFrame.Position = UDim2.fromOffset(cx, cy)
                    TooltipScale.Scale = 0.94
                    tween(TooltipScale, 0.14, { Scale = 1 }, Enum.EasingStyle.Quint)
                    tween(TooltipFrame, 0.14, { BackgroundTransparency = 0.08 })
                    tween(TooltipStroke, 0.14, { Transparency = 0.76 })
                    tween(TooltipLabel, 0.14, { TextTransparency = 0 })
                end)
            end)
        end)
        connect(targetObj.MouseLeave, hideTooltip)
        connect(targetObj.InputBegan, function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then hideTooltip() end
        end)
    end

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

        local dotColor = Theme.AccentBright
        if kind == "success" then dotColor = Theme.Success
        elseif kind == "warning" then dotColor = Theme.Warning
        elseif kind == "error" or kind == "danger" then dotColor = Theme.Danger
        elseif opts.Color then dotColor = opts.Color end

        if not opts.Silent then
            playUiSound("notify")
        end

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
    local MainCorner = addCorner(MainFrame, 15)
    -- Crisp luminous 1px top-lit Liquid Glass outer border (dynamically tinted by active theme)
    local _, MainRimGrad = addGlassRim(MainFrame, 0.72, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1.15)

    -- Smoked Liquid Glass gradient (tints live when user changes Accent theme)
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

    bindAccent(function(t)
        if MainBgGradient and MainBgGradient.Parent then
            MainBgGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, t.WindowTop),
                ColorSequenceKeypoint.new(0.5, t.WindowMid),
                ColorSequenceKeypoint.new(1, t.WindowBottom),
            })
        end
        if MainRimGrad and MainRimGrad.Parent then
            MainRimGrad.Color = ColorSequence.new(t.WindowBorderTop, t.WindowBorderBottom)
        end
    end)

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

    local HeaderDivider = create("Frame", {
        Name = "HeaderDivider",
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = Theme.DividerTransparency,
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = Header,
    })

    -- Brand Area (Real Neon Blue S ImageLogo + Title + Minimized Activity Dot)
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
    local LogoCorner = addCorner(LogoBox, 9)
    -- Neutral frosted border so the neon blue S emblem stays harmonious with every theme (Crimson, Emerald, etc.)
    addStroke(LogoBox, Color3.fromRGB(255, 255, 255), 0.82, 1)

    create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(44, 44),
        BackgroundTransparency = 1,
        Image = ASSETS.RadialGlow,
        ImageColor3 = Color3.fromRGB(59, 130, 246),
        ImageTransparency = 0.62,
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

    local BrandTextRow = create("Frame", {
        Name = "BrandTextRow",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 40, 0.5, 0),
        Size = UDim2.new(1, -44, 0, 24),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = BrandFrame,
    })
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = BrandTextRow,
    })

    local TitleLabel = create("TextLabel", {
        Name = "Title",
        LayoutOrder = 1,
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        FontFace = Theme.FontBold,
        Text = titleText,
        TextColor3 = Theme.TextTitle,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = BrandTextRow,
    })
    local TitleMaxConstraint = create("UISizeConstraint", {
        MaxSize = Vector2.new(134, 24),
        Parent = TitleLabel,
    })

    -- Blue glowing activity dot shown beside the title when minimized into compact pill
    local PillActWrap = create("Frame", {
        Name = "PillActivityDot",
        LayoutOrder = 2,
        Size = UDim2.fromOffset(10, 10),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 6,
        Parent = BrandTextRow,
    })
    local PillActHalo = create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1,
        Image = ASSETS.RadialGlow,
        ImageColor3 = Theme.AccentBright,
        ImageTransparency = 0.52,
        ZIndex = 6,
        Parent = PillActWrap,
    })
    local PillActCore = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(6, 6),
        BackgroundColor3 = Theme.AccentBright,
        BorderSizePixel = 0,
        ZIndex = 7,
        Parent = PillActWrap,
    })
    create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = PillActCore })
    addCorner(PillActCore, 99)
    bindAccent(function(t)
        if PillActHalo and PillActHalo.Parent then PillActHalo.ImageColor3 = t.AccentBright end
        if PillActCore and PillActCore.Parent then PillActCore.BackgroundColor3 = t.AccentBright end
    end)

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

    -- Overlay Dropdown Menu (supports Searchable = true + deep opaque #0D1423 backing)
    local function openOverlayMenu(anchorObj, items, selectedLookup, onPick, multi, widthOverride, onClosed, searchable)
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
        local menuWidth = math.max(widthOverride or absSize.X, searchable and 172 or 140)
        local maxVisible = math.min(math.max(#items, 1), 6)
        local itemH = 29
        local searchBarH = searchable and 36 or 0
        local listH = searchBarH + maxVisible * (itemH + 2) + 12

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
            BackgroundColor3 = Color3.fromRGB(13, 20, 35),
            BackgroundTransparency = 0.04,
            ClipsDescendants = true,
            ZIndex = 205,
            Parent = menuWrap,
        })
        addCorner(menu, 10)
        addGlassRim(menu, 0.68, 0.80, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

        local filterBox
        if searchable then
            local sWrap = create("Frame", {
                Position = UDim2.fromOffset(6, 6),
                Size = UDim2.new(1, -12, 0, 26),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0.93,
                ZIndex = 206,
                Parent = menu,
            })
            addCorner(sWrap, 6)
            addStroke(sWrap, Theme.Border, 0.82, 1)

            local sIco = createIcon("search", 12, Theme.TextMuted, sWrap, 207)
            sIco.AnchorPoint = Vector2.new(0, 0.5)
            sIco.Position = UDim2.new(0, 8, 0.5, 0)

            filterBox = create("TextBox", {
                Position = UDim2.fromOffset(25, 0),
                Size = UDim2.new(1, -30, 1, 0),
                BackgroundTransparency = 1,
                FontFace = Theme.FontRegular,
                PlaceholderText = "Search...",
                PlaceholderColor3 = Theme.TextMuted,
                Text = "",
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                ZIndex = 207,
                Parent = sWrap,
            })
        end

        local scroll = create("ScrollingFrame", {
            Position = UDim2.fromOffset(0, searchBarH),
            Size = UDim2.new(1, 0, 1, -searchBarH),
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

            table.insert(rowRefs, { value = optVal, lower = tostring(optVal):lower(), bg = row, label = lbl, check = checkIcon })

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

        if filterBox then
            connect(filterBox:GetPropertyChangedSignal("Text"), function()
                local q = filterBox.Text:gsub("^%s+", ""):gsub("%s+$", ""):lower()
                local visibleCount = 0
                for _, r in ipairs(rowRefs) do
                    local match = (q == "") or (r.lower:find(q, 1, true) ~= nil)
                    r.bg.Visible = match
                    if match then visibleCount = visibleCount + 1 end
                end
                scroll.CanvasSize = UDim2.fromOffset(0, visibleCount * (itemH + 2) + 12)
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

    -- Floating Liquid Glass Popover Host (for Toggle ⚙ Sub-Settings)
    local function openOverlayPopover(anchorObj, title, buildContentFn, widthOverride, onClosed)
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
        local popWidth = widthOverride or 236

        OverlayBlocker.Visible = true

        local relX = absPos.X - overlayPos.X
        local relY = absPos.Y - overlayPos.Y
        local posX = math.clamp(relX + absSize.X - popWidth, 8, math.max(8, vpSize.X - popWidth - 8))
        local posY = relY + absSize.Y + 6

        local popWrap = create("Frame", {
            Name = "PopoverWrap",
            Position = UDim2.fromOffset(posX, posY - 5),
            Size = UDim2.fromOffset(popWidth, 40),
            BackgroundTransparency = 1,
            ZIndex = 204,
            Parent = OverlayLayer,
        })
        local popShadow = addDropShadow(popWrap, 0.28, 30, 204)

        local pop = create("Frame", {
            Name = "PopoverCard",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Color3.fromRGB(13, 20, 35),
            BackgroundTransparency = 0.04,
            ClipsDescendants = true,
            ZIndex = 205,
            Parent = popWrap,
        })
        addCorner(pop, 11)
        addGlassRim(pop, 0.68, 0.80, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
        addPadding(pop, 10, 12, 12, 12)

        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 7),
            Parent = pop,
        })

        create("TextLabel", {
            LayoutOrder = 0,
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = tostring(title or "SETTINGS"):upper(),
            TextColor3 = Theme.TextSection,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 206,
            Parent = pop,
        })

        buildContentFn(pop)

        local function syncPopSize()
            local h = math.max(44, math.ceil(pop.AbsoluteSize.Y))
            popWrap.Size = UDim2.fromOffset(popWidth, h)
            popShadow.Size = UDim2.new(1, 60, 1, 60)
            local clampedY = posY
            if clampedY + h > vpSize.Y - 12 then
                clampedY = math.max(8, relY - h - 6)
            end
            popWrap.Position = UDim2.fromOffset(posX, clampedY)
        end
        connect(pop:GetPropertyChangedSignal("AbsoluteSize"), syncPopSize)
        task.defer(syncPopSize)

        tween(popWrap, 0.16, { Position = UDim2.fromOffset(posX, posY) }, Enum.EasingStyle.Quint)

        Window._activeDropdownClose = function()
            if popWrap and popWrap.Parent then popWrap:Destroy() end
            if onClosed then onClosed() end
        end
        return true
    end

    ----------------------------------------------------------------------------
    -- Shared Color Picker Popover Controller (HSV Square + Hue + Alpha + HEX + Rainbow)
    ----------------------------------------------------------------------------
    local function colorToHex(c)
        return string.format(
            "#%02X%02X%02X",
            math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
            math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
            math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
        )
    end

    local function hexToColor(str)
        if type(str) ~= "string" then return nil end
        local clean = str:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^#", "")
        if #clean == 3 then
            local r, g, b = clean:sub(1, 1), clean:sub(2, 2), clean:sub(3, 3)
            clean = r .. r .. g .. g .. b .. b
        end
        local rHex, gHex, bHex = clean:match("^([0-9a-fA-F][0-9a-fA-F])([0-9a-fA-F][0-9a-fA-F])([0-9a-fA-F][0-9a-fA-F])$")
        if rHex and gHex and bHex then
            return Color3.fromRGB(tonumber(rHex, 16), tonumber(gHex, 16), tonumber(bHex, 16))
        end
        return nil
    end

    local rainbowPickers = {}
    connect(RunService.RenderStepped, function(dt)
        if Window.Destroyed or #rainbowPickers == 0 then return end
        for i = #rainbowPickers, 1, -1 do
            local rp = rainbowPickers[i]
            if rp._stepRainbow then
                rp._stepRainbow(dt)
            end
        end
    end)

    local function createColorPickerController(cpOpts, titleLabel, flagName, anchorBtn, swatchFill, swatchStroke)
        local defColor = typeof(cpOpts.Default) == "Color3" and cpOpts.Default or Theme.Accent
        local defTrans = tonumber(cpOpts.Transparency)
        if defTrans == nil and cpOpts.Alpha ~= nil then
            defTrans = 1 - math.clamp(tonumber(cpOpts.Alpha) or 1, 0, 1)
        end
        defTrans = math.clamp(defTrans or 0, 0, 1)
        local showAlpha = cpOpts.ShowAlpha ~= false

        local curH, curS, curV = Color3.toHSV(defColor)
        local curColor = defColor
        local curTrans = defTrans
        local rainbowOn = cpOpts.Rainbow == true

        local ColorHandle = {
            Value = curColor,
            Transparency = curTrans,
            Alpha = 1 - curTrans,
            Rainbow = rainbowOn,
        }

        local activePopupSync = nil

        local function applySwatchVisual()
            if swatchFill and swatchFill.Parent then
                swatchFill.BackgroundColor3 = curColor
                swatchFill.BackgroundTransparency = math.clamp(curTrans * 0.72, 0, 0.78)
            end
            if swatchStroke and swatchStroke.Parent then
                swatchStroke.Color = rainbowOn and curColor or Color3.fromRGB(255, 255, 255)
                swatchStroke.Transparency = rainbowOn and 0.20 or 0.62
            end
            if activePopupSync then
                pcall(activePopupSync)
            end
        end

        local function syncRainbowList()
            local idx = table.find(rainbowPickers, ColorHandle)
            if rainbowOn and not idx then
                table.insert(rainbowPickers, ColorHandle)
            elseif not rainbowOn and idx then
                table.remove(rainbowPickers, idx)
            end
        end

        function ColorHandle:Set(newColor, newTrans, newRainbow, silent)
            if typeof(newColor) == "Color3" then
                curColor = newColor
                curH, curS, curV = Color3.toHSV(newColor)
            end
            if newTrans ~= nil then
                curTrans = math.clamp(tonumber(newTrans) or 0, 0, 1)
            end
            if newRainbow ~= nil then
                rainbowOn = newRainbow == true
                syncRainbowList()
            end
            ColorHandle.Value = curColor
            ColorHandle.Transparency = curTrans
            ColorHandle.Alpha = 1 - curTrans
            ColorHandle.Rainbow = rainbowOn
            applySwatchVisual()
            if not silent then
                safeCallback(cpOpts.Callback, curColor, curTrans)
            end
            ColorHandle:_emit(curColor)
        end

        function ColorHandle:SetRainbow(state)
            ColorHandle:Set(nil, nil, state == true)
        end

        function ColorHandle:Get()
            return curColor, curTrans
        end

        function ColorHandle:Serialize()
            return {
                R = math.floor(curColor.R * 255 + 0.5),
                G = math.floor(curColor.G * 255 + 0.5),
                B = math.floor(curColor.B * 255 + 0.5),
                Transparency = curTrans,
                Rainbow = rainbowOn,
            }
        end

        function ColorHandle:Deserialize(data)
            if type(data) == "table" and data.R ~= nil then
                local c = Color3.fromRGB(tonumber(data.R) or 59, tonumber(data.G) or 130, tonumber(data.B) or 246)
                ColorHandle:Set(c, data.Transparency, data.Rainbow == true)
            elseif typeof(data) == "Color3" then
                ColorHandle:Set(data)
            end
        end

        ColorHandle._stepRainbow = function(dt)
            if not rainbowOn then return end
            curH = (curH + dt * (cpOpts.RainbowSpeed or 0.18)) % 1
            curColor = Color3.fromHSV(curH, math.max(curS, 0.72), math.max(curV, 0.85))
            ColorHandle.Value = curColor
            applySwatchVisual()
            safeCallback(cpOpts.Callback, curColor, curTrans)
        end

        syncRainbowList()
        applySwatchVisual()

        connect(anchorBtn.MouseButton1Click, function()
            local popConns = {}
            local function trackPopConn(sig, fn)
                local c = sig:Connect(fn)
                table.insert(popConns, c)
                return c
            end

            openOverlayPopover(anchorBtn, titleLabel or "Color Picker", function(popParent)
                -- 1. HSV Saturation / Value Square (196x116)
                local svBox = create("TextButton", {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 114),
                    BackgroundColor3 = Color3.fromHSV(curH, 1, 1),
                    AutoButtonColor = false,
                    ClipsDescendants = true,
                    Text = "",
                    ZIndex = 207,
                    Parent = popParent,
                })
                addCorner(svBox, 8)
                addStroke(svBox, Theme.Border, 0.76, 1)

                local satOverlay = create("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0,
                    ZIndex = 208,
                    Parent = svBox,
                })
                create("UIGradient", {
                    Rotation = 0,
                    Transparency = NumberSequence.new(0, 1),
                    Parent = satOverlay,
                })

                local valOverlay = create("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    ZIndex = 209,
                    Parent = svBox,
                })
                create("UIGradient", {
                    Rotation = 90,
                    Transparency = NumberSequence.new(1, 0),
                    Parent = valOverlay,
                })

                local svCursor = create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(curS, 1 - curV),
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundColor3 = curColor,
                    ZIndex = 210,
                    Parent = svBox,
                })
                create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = svCursor })
                addCorner(svCursor, 99)
                addStroke(svCursor, Color3.fromRGB(255, 255, 255), 0, 1.8)

                -- 2. Full-Spectrum Hue Slider Bar
                local hueBar = create("TextButton", {
                    LayoutOrder = 2,
                    Size = UDim2.new(1, 0, 0, 12),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 207,
                    Parent = popParent,
                })
                addCorner(hueBar, 99)
                create("UIGradient", {
                    Rotation = 0,
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
                        ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
                        ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
                        ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
                        ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
                        ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
                        ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
                    }),
                    Parent = hueBar,
                })
                addStroke(hueBar, Theme.Border, 0.78, 1)

                local hueKnob = create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(curH, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    ZIndex = 209,
                    Parent = hueBar,
                })
                create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = hueKnob })
                addCorner(hueKnob, 99)
                addStroke(hueKnob, Color3.fromRGB(15, 23, 42), 0.35, 1.2)

                -- 3. Optional Opacity / Transparency Slider Bar
                local alphaBar, alphaGrad, alphaKnob, alphaPctLbl
                if showAlpha then
                    local alphaRow = create("Frame", {
                        LayoutOrder = 3,
                        Size = UDim2.new(1, 0, 0, 14),
                        BackgroundTransparency = 1,
                        ZIndex = 207,
                        Parent = popParent,
                    })

                    alphaBar = create("TextButton", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 0, 0.5, 0),
                        Size = UDim2.new(1, -38, 0, 11),
                        BackgroundColor3 = Color3.fromRGB(24, 32, 48),
                        AutoButtonColor = false,
                        ClipsDescendants = false,
                        Text = "",
                        ZIndex = 207,
                        Parent = alphaRow,
                    })
                    addCorner(alphaBar, 99)
                    addStroke(alphaBar, Theme.Border, 0.78, 1)

                    local alphaFill = create("Frame", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        BorderSizePixel = 0,
                        ZIndex = 208,
                        Parent = alphaBar,
                    })
                    addCorner(alphaFill, 99)
                    alphaGrad = create("UIGradient", {
                        Rotation = 0,
                        Color = ColorSequence.new(curColor, curColor),
                        Transparency = NumberSequence.new(1, 0),
                        Parent = alphaFill,
                    })

                    alphaKnob = create("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(1 - curTrans, 0.5),
                        Size = UDim2.fromOffset(13, 13),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        ZIndex = 209,
                        Parent = alphaBar,
                    })
                    create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = alphaKnob })
                    addCorner(alphaKnob, 99)
                    addStroke(alphaKnob, Color3.fromRGB(15, 23, 42), 0.35, 1.2)

                    alphaPctLbl = create("TextLabel", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, 0, 0.5, 0),
                        Size = UDim2.fromOffset(34, 14),
                        BackgroundTransparency = 1,
                        FontFace = Theme.FontSemiBold,
                        Text = tostring(math.floor((1 - curTrans) * 100 + 0.5)) .. "%",
                        TextColor3 = Theme.TextValue,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        ZIndex = 208,
                        Parent = alphaRow,
                    })
                end

                -- 4. Bottom Row: Preview Swatch + #HEX Input + Rainbow Toggle Pill
                local bottomRow = create("Frame", {
                    LayoutOrder = 4,
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    ZIndex = 207,
                    Parent = popParent,
                })

                local previewDot = create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.fromOffset(22, 22),
                    BackgroundColor3 = curColor,
                    BackgroundTransparency = math.clamp(curTrans * 0.72, 0, 0.78),
                    ZIndex = 208,
                    Parent = bottomRow,
                })
                addCorner(previewDot, 6)
                addStroke(previewDot, Theme.Border, 0.65, 1)

                local hexShell = create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 28, 0.5, 0),
                    Size = UDim2.new(1, -104, 0, 24),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = 0.88,
                    ZIndex = 208,
                    Parent = bottomRow,
                })
                addCorner(hexShell, 6)
                local hexStroke = addStroke(hexShell, Theme.Border, 0.78, 1)

                local hexInput = create("TextBox", {
                    Position = UDim2.fromOffset(7, 0),
                    Size = UDim2.new(1, -14, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = colorToHex(curColor),
                    PlaceholderText = "#3B82F6",
                    PlaceholderColor3 = Theme.TextMuted,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                    ZIndex = 209,
                    Parent = hexShell,
                })

                local rbBtn = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(70, 24),
                    BackgroundColor3 = rainbowOn and Theme.Accent or Theme.SurfaceBg,
                    BackgroundTransparency = rainbowOn and 0.76 or 0.90,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 208,
                    Parent = bottomRow,
                })
                addCorner(rbBtn, 6)
                local rbStroke = addStroke(rbBtn, rainbowOn and Theme.AccentBright or Theme.Border, rainbowOn and 0.38 or 0.78, 1)
                local rbLbl = create("TextLabel", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = "Rainbow",
                    TextColor3 = rainbowOn and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary,
                    TextSize = 11,
                    ZIndex = 209,
                    Parent = rbBtn,
                })

                local function syncPopupUI()
                    if not svBox or not svBox.Parent then return end
                    svBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
                    svCursor.Position = UDim2.fromScale(curS, 1 - curV)
                    svCursor.BackgroundColor3 = curColor
                    hueKnob.Position = UDim2.fromScale(curH, 0.5)
                    previewDot.BackgroundColor3 = curColor
                    previewDot.BackgroundTransparency = math.clamp(curTrans * 0.72, 0, 0.78)
                    if not hexInput:IsFocused() then
                        hexInput.Text = colorToHex(curColor)
                    end
                    if alphaGrad and alphaKnob and alphaPctLbl then
                        alphaGrad.Color = ColorSequence.new(curColor, curColor)
                        alphaKnob.Position = UDim2.fromScale(1 - curTrans, 0.5)
                        alphaPctLbl.Text = tostring(math.floor((1 - curTrans) * 100 + 0.5)) .. "%"
                    end
                    rbBtn.BackgroundColor3 = rainbowOn and Theme.Accent or Theme.SurfaceBg
                    rbBtn.BackgroundTransparency = rainbowOn and 0.76 or 0.90
                    rbStroke.Color = rainbowOn and Theme.AccentBright or Theme.Border
                    rbStroke.Transparency = rainbowOn and 0.38 or 0.78
                    rbLbl.TextColor3 = rainbowOn and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary
                end
                activePopupSync = syncPopupUI

                local dragMode = nil
                local function applyPointer(pos)
                    if dragMode == "sv" then
                        local w = math.max(svBox.AbsoluteSize.X, 1)
                        local h = math.max(svBox.AbsoluteSize.Y, 1)
                        curS = math.clamp((pos.X - svBox.AbsolutePosition.X) / w, 0, 1)
                        curV = math.clamp(1 - (pos.Y - svBox.AbsolutePosition.Y) / h, 0, 1)
                        curColor = Color3.fromHSV(curH, curS, curV)
                        ColorHandle:Set(curColor, curTrans, false)
                    elseif dragMode == "hue" then
                        local w = math.max(hueBar.AbsoluteSize.X, 1)
                        curH = math.clamp((pos.X - hueBar.AbsolutePosition.X) / w, 0, 0.999)
                        curColor = Color3.fromHSV(curH, curS, curV)
                        ColorHandle:Set(curColor, curTrans, false)
                    elseif dragMode == "alpha" and alphaBar then
                        local w = math.max(alphaBar.AbsoluteSize.X, 1)
                        local opacity = math.clamp((pos.X - alphaBar.AbsolutePosition.X) / w, 0, 1)
                        ColorHandle:Set(nil, 1 - opacity)
                    end
                end

                local function bindDrag(target, mode)
                    trackPopConn(target.InputBegan, function(inp)
                        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                            dragMode = mode
                            applyPointer(inp.Position)
                            inp.Changed:Connect(function()
                                if inp.UserInputState == Enum.UserInputState.End and dragMode == mode then
                                    dragMode = nil
                                end
                            end)
                        end
                    end)
                end

                bindDrag(svBox, "sv")
                bindDrag(hueBar, "hue")
                if alphaBar then bindDrag(alphaBar, "alpha") end

                trackPopConn(UserInputService.InputChanged, function(inp)
                    if dragMode and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                        applyPointer(inp.Position)
                    end
                end)

                trackPopConn(hexInput.Focused, function()
                    tween(hexStroke, 0.12, { Color = Theme.Accent, Transparency = 0.20 })
                end)
                trackPopConn(hexInput.FocusLost, function()
                    tween(hexStroke, 0.12, { Color = Theme.Border, Transparency = 0.78 })
                    local parsed = hexToColor(hexInput.Text)
                    if parsed then
                        ColorHandle:Set(parsed, curTrans, false)
                    else
                        hexInput.Text = colorToHex(curColor)
                    end
                end)

                trackPopConn(rbBtn.MouseButton1Click, function()
                    ColorHandle:SetRainbow(not rainbowOn)
                end)
            end, 224, function()
                activePopupSync = nil
                for _, c in ipairs(popConns) do pcall(function() c:Disconnect() end) end
                popConns = {}
            end)
        end)

        registerFlag(flagName, ColorHandle)
        return ColorHandle
    end

    -- Per-Game ConfigManager Save / Load / AutoLoad + Share Code Export/Import
    local ProfileValueLabel -- forward declared for LoadConfig label sync
    local function collectConfigTable()
        local data = {
            _AccentPreset = Window.AccentPreset,
            _AccentColor = {
                R = math.floor(Theme.Accent.R * 255 + 0.5),
                G = math.floor(Theme.Accent.G * 255 + 0.5),
                B = math.floor(Theme.Accent.B * 255 + 0.5),
            },
        }
        for flag, ctrl in pairs(Window.Controls) do
            if ctrl.Serialize then data[flag] = ctrl:Serialize() end
        end
        if Window._exportHudState then
            data._HudState = Window._exportHudState()
        end
        return data
    end

    local function applyConfigTable(data)
        if type(data) ~= "table" then return end
        if type(data._AccentPreset) == "string" and data._AccentPreset ~= "Custom" and GlassUI.AccentPresets[data._AccentPreset] then
            Window:SetAccent(data._AccentPreset, true)
        elseif type(data._AccentColor) == "table" and data._AccentColor.R ~= nil then
            Window:SetAccent(Color3.fromRGB(tonumber(data._AccentColor.R) or 59, tonumber(data._AccentColor.G) or 130, tonumber(data._AccentColor.B) or 246), true)
        end
        for flag, val in pairs(data) do
            if tostring(flag):sub(1, 1) ~= "_" then
                local ctrl = Window.Controls[flag]
                if ctrl and ctrl.Deserialize then
                    pcall(function() ctrl:Deserialize(val) end)
                end
            end
        end
        if type(data._HudState) == "table" and Window._importHudState then
            Window._importHudState(data._HudState)
        end
    end

    function Window:SaveConfig(profileName, silent)
        profileName = profileName or Window.CurrentProfile
        Window.CurrentProfile = profileName
        local data = collectConfigTable()
        Window.MemoryProfiles[profileName] = data
        fsEnsureFolder(Window.ConfigFolder)
        fsEnsureFolder(Window.ConfigDir)
        local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
        if ok then
            fsWrite(Window.ConfigDir .. "/" .. profileName .. ".json", encoded)
            fsWrite(Window.ConfigDir .. "/_autoload.txt", profileName)
        end
        if not table.find(Window.Profiles, profileName) then
            table.insert(Window.Profiles, profileName)
        end
        if ProfileValueLabel then ProfileValueLabel.Text = profileName end
        if not silent then
            Window:Notify({ Text = "Saved profile: " .. profileName, Type = "success", Duration = 2.4 })
        end
    end

    function Window:LoadConfig(profileName, silent)
        profileName = profileName or Window.CurrentProfile
        Window.CurrentProfile = profileName
        if ProfileValueLabel then ProfileValueLabel.Text = profileName end
        local data = nil
        local raw = fsRead(Window.ConfigDir .. "/" .. profileName .. ".json")
        if raw then
            local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
            if ok and type(decoded) == "table" then data = decoded end
        end
        if not data then data = Window.MemoryProfiles[profileName] end
        if type(data) == "table" then
            applyConfigTable(data)
            fsEnsureFolder(Window.ConfigDir)
            fsWrite(Window.ConfigDir .. "/_autoload.txt", profileName)
        end
        if not silent then
            Window:Notify({ Text = "Loaded profile: " .. profileName, Type = "info", Duration = 2.2 })
        end
    end

    function Window:ExportConfig(copyToClip)
        local data = collectConfigTable()
        local ok, json = pcall(HttpService.JSONEncode, HttpService, data)
        if not ok or type(json) ~= "string" then
            Window:Notify({ Text = "Failed to export profile", Type = "error", Duration = 2.4 })
            return nil
        end
        local shareCode = "SYNORA1:" .. b64Encode(json)
        if copyToClip ~= false then
            copyToClipboard(shareCode)
            Window:Notify({ Text = "Share code copied to clipboard!", Type = "success", Duration = 2.6 })
        end
        return shareCode
    end

    function Window:ImportConfig(codeOrJson, silent)
        local raw = tostring(codeOrJson or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if #raw == 0 then
            if not silent then Window:Notify({ Text = "Empty share code", Type = "error", Duration = 2.2 }) end
            return false
        end
        local jsonStr = raw
        if raw:sub(1, 8) == "SYNORA1:" then
            jsonStr = b64Decode(raw:sub(9))
        elseif raw:sub(1, 1) ~= "{" then
            -- Also tolerate raw base64 without prefix
            local decodedAttempt = b64Decode(raw)
            if decodedAttempt:sub(1, 1) == "{" then
                jsonStr = decodedAttempt
            end
        end
        local ok, parsed = pcall(HttpService.JSONDecode, HttpService, jsonStr)
        if not ok or type(parsed) ~= "table" then
            if not silent then Window:Notify({ Text = "Invalid share code format", Type = "error", Duration = 2.6 }) end
            return false
        end
        applyConfigTable(parsed)
        if not silent then
            Window:Notify({ Text = "Profile imported successfully!", Type = "success", Duration = 2.6 })
        end
        return true
    end

    function Window:OpenImportDialog()
        if Window.Destroyed then return end
        closeActiveDropdown()

        local backdrop = create("TextButton", {
            Name = "ImportShareBackdrop",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(4, 7, 14),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 260,
            Parent = ScreenGui,
        })
        local wrap = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(396, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 261,
            Parent = backdrop,
        })
        local sc = create("UIScale", { Scale = 0.92, Parent = wrap })
        local card = create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Color3.fromRGB(15, 22, 36),
            BackgroundTransparency = 0.06,
            ClipsDescendants = true,
            ZIndex = 262,
            Parent = wrap,
        })
        addCorner(card, 16)
        addGlassRim(card, 0.62, 0.82, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1.15)
        addPadding(card, 20, 22, 20, 22)
        create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12), Parent = card })

        create("TextLabel", {
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = "Import Profile Share Code",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 263,
            Parent = card,
        })

        local inShell = create("Frame", {
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = Color3.fromRGB(20, 28, 44),
            BackgroundTransparency = 0.35,
            ZIndex = 263,
            Parent = card,
        })
        addCorner(inShell, 9)
        local inStroke = addStroke(inShell, Theme.Border, 0.78, 1)

        local codeBox = create("TextBox", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -48, 1, 0),
            BackgroundTransparency = 1,
            FontFace = Theme.FontMedium,
            PlaceholderText = "Paste SYNORA1:... share code",
            PlaceholderColor3 = Theme.TextMuted,
            Text = "",
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ZIndex = 264,
            Parent = inShell,
        })

        local pasteBtn = create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -4, 0.5, 0),
            Size = UDim2.fromOffset(30, 30),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 264,
            Parent = inShell,
        })
        addCorner(pasteBtn, 7)
        local pIco = createIcon("clipboard", 14, Theme.TextSecondary, pasteBtn, 265)
        pIco.AnchorPoint = Vector2.new(0.5, 0.5)
        pIco.Position = UDim2.fromScale(0.5, 0.5)
        connect(pasteBtn.MouseButton1Click, function()
            local clip = readFromClipboard()
            if clip and #clip > 0 then
                codeBox.Text = clip
            else
                codeBox:CaptureFocus()
            end
        end)
        connect(codeBox.Focused, function() tween(inStroke, 0.12, { Color = Theme.Accent, Transparency = 0.2 }) end)
        connect(codeBox.FocusLost, function() tween(inStroke, 0.12, { Color = Theme.Border, Transparency = 0.78 }) end)

        local rowBtns = create("Frame", {
            LayoutOrder = 3,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1,
            ZIndex = 263,
            Parent = card,
        })

        local function closeImp()
            tween(backdrop, 0.15, { BackgroundTransparency = 1 })
            tween(sc, 0.15, { Scale = 0.92 })
            task.delay(0.16, function() if backdrop and backdrop.Parent then backdrop:Destroy() end end)
        end

        local cBtn = create("TextButton", {
            Size = UDim2.new(0.5, -5, 1, 0),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.90,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 264,
            Parent = rowBtns,
        })
        addCorner(cBtn, 9)
        addGlassRim(cBtn, 0.74, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
        create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = "Cancel",
            TextColor3 = Theme.TextPrimary,
            TextSize = 13,
            ZIndex = 265,
            Parent = cBtn,
        })
        connect(cBtn.MouseButton1Click, closeImp)

        local okBtn = create("TextButton", {
            Position = UDim2.new(0.5, 5, 0, 0),
            Size = UDim2.new(0.5, -5, 1, 0),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.04,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 264,
            Parent = rowBtns,
        })
        addCorner(okBtn, 9)
        create("UIGradient", { Color = ColorSequence.new(Theme.AccentDeep, Theme.Accent), Parent = okBtn })
        addStroke(okBtn, Theme.AccentBright, 0.38, 1)
        create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = "Import",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 13,
            ZIndex = 265,
            Parent = okBtn,
        })
        connect(okBtn.MouseButton1Click, function()
            if Window:ImportConfig(codeBox.Text) then
                closeImp()
            end
        end)

        connect(backdrop.MouseButton1Click, closeImp)
        tween(backdrop, 0.18, { BackgroundTransparency = 0.44 })
        tween(sc, 0.22, { Scale = 1 }, Enum.EasingStyle.Quint)
    end

    function Window:CreateProfile(profileName)
        if type(profileName) ~= "string" or #profileName == 0 then return end
        if not table.find(Window.Profiles, profileName) then
            table.insert(Window.Profiles, profileName)
        end
        Window:SaveConfig(profileName)
    end

    function Window:DeleteProfile(profileName)
        if type(profileName) ~= "string" or #profileName == 0 then return end
        Window.MemoryProfiles[profileName] = nil
        fsDelete(Window.ConfigDir .. "/" .. profileName .. ".json")
        local idx = table.find(Window.Profiles, profileName)
        if idx and #Window.Profiles > 1 then
            table.remove(Window.Profiles, idx)
        end
        Window:Notify({ Text = "Deleted profile: " .. profileName, Type = "warning", Duration = 2.2 })
    end

    function Window:AutoLoadConfig()
        local last = fsRead(Window.ConfigDir .. "/_autoload.txt")
        if last then
            last = last:gsub("^%s+", ""):gsub("%s+$", "")
            if #last > 0 and fsRead(Window.ConfigDir .. "/" .. last .. ".json") then
                Window:LoadConfig(last, true)
                return true
            end
        end
        return false
    end

    if autoLoadConfig then
        task.defer(function()
            task.wait(0.05)
            if not Window.Destroyed then
                Window:AutoLoadConfig()
            end
        end)
    end

    -- Unified Profile Selector + Save Pill (separated by thin 1px vertical divider)
    local ProfilePill = nil
    if showProfileBar then
        ProfilePill = create("Frame", {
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
    local SearchBox = nil
    local SearchInput
    if showSearch then
        SearchBox = create("Frame", {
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
    local StopBtn = nil
    if showStopAll then
        StopBtn = create("TextButton", {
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
                if not tog.IgnoreStopAll and tog:Get() then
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
        return btn, setIcoColor, ico
    end

    local PinBtn = makeChromeBtn("pin", 15, 3, 45, function(setIcoColor, ico)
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
    local PillWidth, PillHeight = 248, 42
    local syncDragTargetPos -- forward declared so minimize/restore clamping syncs drag state

    -- Helper: keeps RootWrapper cleanly inside the viewport whenever expanding or shrinking
    local function clampWindowPosition(targetW, targetH, basePos)
        local vp = ScreenGui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then
            return basePos or RootWrapper.Position
        end
        local s = Window._targetScale or 1
        local halfW = (targetW * s) * 0.5
        local halfH = (targetH * s) * 0.5
        local margin = 12
        local p = basePos or RootWrapper.Position
        local cx = p.X.Scale * vp.X + p.X.Offset
        local cy = p.Y.Scale * vp.Y + p.Y.Offset
        local clampedX = math.clamp(cx, halfW + margin, math.max(halfW + margin, vp.X - halfW - margin))
        local clampedY = math.clamp(cy, halfH + margin, math.max(halfH + margin, vp.Y - halfH - margin))
        return UDim2.new(0.5, clampedX - vp.X * 0.5, 0.5, clampedY - vp.Y * 0.5)
    end

    -- Bonus Ultra-Compact 44x44 Floating Icon Button (used when MinimizeStyle == "Icon")
    local MiniIconWrap = create("Frame", {
        Name = "MiniIconButton",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 42, 0.5, 0),
        Size = UDim2.fromOffset(44, 44),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 160,
        Parent = ScreenGui,
    })
    addDropShadow(MiniIconWrap, 0.34, 18, 159)
    local MiniIconScale = create("UIScale", { Scale = 1, Parent = MiniIconWrap })

    local MiniIconBtn = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(11, 17, 29),
        BackgroundTransparency = 0.08,
        AutoButtonColor = false,
        ClipsDescendants = true,
        Text = "",
        ZIndex = 161,
        Parent = MiniIconWrap,
    })
    addCorner(MiniIconBtn, 13)
    addGlassRim(MiniIconBtn, 0.45, 0.78, Theme.AccentBright, Theme.WindowBorderBottom, 1.25)

    create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(54, 54),
        BackgroundTransparency = 1,
        Image = ASSETS.RadialGlow,
        ImageColor3 = Theme.Accent,
        ImageTransparency = 0.56,
        ZIndex = 161,
        Parent = MiniIconBtn,
    })

    if resolvedLogoImg and #tostring(resolvedLogoImg) > 0 then
        create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(26, 26),
            BackgroundTransparency = 1,
            Image = resolveIconAsset(resolvedLogoImg),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 162,
            Parent = MiniIconBtn,
        })
    else
        create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = options.LogoText or string.sub(titleText, 1, 1):upper(),
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 20,
            ZIndex = 162,
            Parent = MiniIconBtn,
        })
    end

    local MiniIconActDot = create("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -5, 0, 5),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = Theme.AccentBright,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 163,
        Parent = MiniIconBtn,
    })
    addCorner(MiniIconActDot, 99)

    connect(MiniIconBtn.MouseEnter, function()
        tween(MiniIconScale, 0.14, { Scale = 1.07 }, Enum.EasingStyle.Quint)
    end)
    connect(MiniIconBtn.MouseLeave, function()
        tween(MiniIconScale, 0.14, { Scale = 1 }, Enum.EasingStyle.Quint)
    end)

    -- Draggable 44x44 Mini Icon (single click restores full hub)
    do
        local mDrag, mStart, mOrigin, mMoved = false, nil, nil, false
        connect(MiniIconBtn.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                mDrag = true
                mMoved = false
                mStart = input.Position
                mOrigin = MiniIconWrap.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        mDrag = false
                        if not mMoved and Window.Minimized then
                            Window:SetMinimized(false)
                        end
                    end
                end)
            end
        end)
        connect(UserInputService.InputChanged, function(input)
            if not mDrag then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - mStart
                if delta.Magnitude > 6 then mMoved = true end
                local vp = ScreenGui.AbsoluteSize
                local nx = mOrigin.X.Scale * vp.X + mOrigin.X.Offset + delta.X
                local ny = mOrigin.Y.Scale * vp.Y + mOrigin.Y.Offset + delta.Y
                nx = math.clamp(nx, 28, math.max(28, vp.X - 28))
                ny = math.clamp(ny, 28, math.max(28, vp.Y - 28))
                MiniIconWrap.Position = UDim2.new(0, nx, 0, ny)
            end
        end)
    end

    local function hasAnyActiveToggle()
        for _, tab in ipairs(Window.Tabs) do
            if (tab._activeToggleCount or 0) > 0 then return true end
        end
        for _, tog in ipairs(Window.Toggles) do
            if tog:Get() then return true end
        end
        return false
    end

    function Window:_refreshGlobalActivity()
        local active = hasAnyActiveToggle()
        PillActWrap.Visible = active and Window.Minimized and (Window.MinimizeStyle == "Pill")
        MiniIconActDot.Visible = active
        if Window._refreshHudOverlays then
            Window._refreshHudOverlays()
        end
    end

    local MinBtn, _, MinIcon
    local function setSecondaryHeaderVisible(vis)
        HeaderDivider.Visible = vis
        if ProfilePill then ProfilePill.Visible = vis end
        if SearchBox then SearchBox.Visible = vis end
        if StopBtn then StopBtn.Visible = vis end
        if PinBtn then PinBtn.Visible = vis end
    end

    local function applyFullHeaderLayout()
        setSecondaryHeaderVisible(true)
        Header.Size = UDim2.new(1, 0, 0, HeaderHeight)
        BrandFrame.Position = UDim2.fromOffset(14, 0)
        BrandFrame.Size = UDim2.new(0, SidebarWidth - 14, 1, 0)
        LogoBox.Size = UDim2.fromOffset(32, 32)
        LogoCorner.CornerRadius = UDim.new(0, 9)
        LogoImg.Size = UDim2.fromOffset(25, 25)
        BrandTextRow.Position = UDim2.new(0, 40, 0.5, 0)
        BrandTextRow.Size = UDim2.new(1, -44, 0, 24)
        TitleLabel.TextSize = 17
        TitleMaxConstraint.MaxSize = Vector2.new(134, 24)
        HeaderControls.Position = UDim2.fromOffset(SidebarWidth + 16, 0)
        HeaderControls.Size = UDim2.new(1, -(SidebarWidth + 30), 1, 0)
        RightGroup.Size = UDim2.fromOffset(460, 30)
        if MinIcon then MinIcon.Image = resolveIconAsset("minus") end
    end

    local function applyPillHeaderLayout()
        setSecondaryHeaderVisible(false)
        Header.Size = UDim2.new(1, 0, 0, PillHeight)
        BrandFrame.Position = UDim2.fromOffset(10, 0)
        BrandFrame.Size = UDim2.new(1, -76, 1, 0)
        LogoBox.Size = UDim2.fromOffset(26, 26)
        LogoCorner.CornerRadius = UDim.new(0, 8)
        LogoImg.Size = UDim2.fromOffset(20, 20)
        BrandTextRow.Position = UDim2.new(0, 34, 0.5, 0)
        BrandTextRow.Size = UDim2.new(1, -38, 0, 22)
        TitleLabel.TextSize = 14
        TitleMaxConstraint.MaxSize = Vector2.new(118, 22)
        HeaderControls.Position = UDim2.fromOffset(0, 0)
        HeaderControls.Size = UDim2.new(1, -8, 1, 0)
        RightGroup.Size = UDim2.fromOffset(62, 30)
        if MinIcon then MinIcon.Image = resolveIconAsset("maximize-2") end
    end

    function Window:SetMinimized(state)
        if Window.Destroyed then return end
        state = state == true
        closeActiveDropdown()
        Window.Minimized = state
        BlurCtrl:SetActive(not state and Window.Visible)

        if state then
            if BodyContainer then BodyContainer.Visible = false end
            if Window.MinimizeStyle == "Icon" then
                -- Ultra-compact 44x44 floating icon mode
                local vp = ScreenGui.AbsoluteSize
                local p = RootWrapper.Position
                local curX = math.clamp(p.X.Scale * vp.X + p.X.Offset, 32, math.max(32, vp.X - 32))
                local curY = math.clamp(p.Y.Scale * vp.Y + p.Y.Offset, 32, math.max(32, vp.Y - 32))
                MiniIconWrap.Position = UDim2.new(0, curX, 0, curY)
                MiniIconWrap.Visible = Window.Visible
                MiniIconScale.Scale = 0.72
                tween(MiniIconScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                local targetS = Window._targetScale or 1
                tween(UIScale, 0.16, { Scale = targetS * 0.90 }, Enum.EasingStyle.Quad)
                task.delay(0.16, function()
                    if Window.Minimized and Window.MinimizeStyle == "Icon" and RootWrapper then
                        RootWrapper.Visible = false
                    end
                end)
            else
                -- Compact floating pill mode (~248x42)
                MiniIconWrap.Visible = false
                RootWrapper.Visible = Window.Visible
                applyPillHeaderLayout()
                local clampedPillPos = clampWindowPosition(PillWidth, PillHeight)
                if syncDragTargetPos then syncDragTargetPos(clampedPillPos) end
                tween(MainCorner, 0.22, { CornerRadius = UDim.new(0, 13) }, Enum.EasingStyle.Quint)
                tween(RootWrapper, 0.24, {
                    Size = UDim2.fromOffset(PillWidth, PillHeight),
                    Position = clampedPillPos,
                }, Enum.EasingStyle.Quint)
            end
        else
            -- Smoothly restore full hub and clamp inside viewport so it never clips off-screen
            MiniIconWrap.Visible = false
            applyFullHeaderLayout()
            local clampedFullPos = clampWindowPosition(windowSize.X.Offset, windowSize.Y.Offset)
            if syncDragTargetPos then syncDragTargetPos(clampedFullPos) end
            RootWrapper.Visible = Window.Visible
            local targetS = Window._targetScale or 1
            if UIScale.Scale < targetS * 0.98 then
                tween(UIScale, 0.22, { Scale = targetS }, Enum.EasingStyle.Quint)
            end
            tween(MainCorner, 0.22, { CornerRadius = UDim.new(0, 15) }, Enum.EasingStyle.Quint)
            tween(RootWrapper, 0.24, {
                Size = windowSize,
                Position = clampedFullPos,
            }, Enum.EasingStyle.Quint)
            task.delay(0.10, function()
                if not Window.Minimized and BodyContainer then
                    BodyContainer.Visible = true
                end
            end)
        end
        Window:_refreshGlobalActivity()
    end

    function Window:SetMinimizeStyle(style)
        local normalized = (tostring(style or "Pill"):lower() == "icon") and "Icon" or "Pill"
        Window.MinimizeStyle = normalized
        if Window.Minimized then
            Window:SetMinimized(true)
        end
    end

    MinBtn, _, MinIcon = makeChromeBtn("minus", 15, 4, 0, function()
        Window:SetMinimized(not Window.Minimized)
    end)

    makeChromeBtn("x", 15, 5, 0, function()
        Window:Destroy()
    end)

    ----------------------------------------------------------------------------
    -- Silky-Smooth Exponential Lerp Dragging via Header (Mouse + Touch + Pill Double-Click)
    ----------------------------------------------------------------------------
    do
        local dragging = false
        local dragStart, startPos
        local targetPos = RootWrapper.Position
        local lerping = false
        local movedDuringDrag = false
        local lastPillTapTime = 0

        syncDragTargetPos = function(newPos)
            targetPos = newPos
            lerping = false
        end

        connect(Header.InputBegan, function(input)
            if Window.Pinned then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                closeActiveDropdown()
                dragging = true
                movedDuringDrag = false
                dragStart = input.Position
                startPos = RootWrapper.Position
                targetPos = startPos
                lerping = true
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        if not movedDuringDrag and Window.Minimized and Window.MinimizeStyle == "Pill" then
                            local now = os.clock()
                            if (now - lastPillTapTime) <= 0.34 then
                                lastPillTapTime = 0
                                Window:SetMinimized(false)
                            else
                                lastPillTapTime = now
                            end
                        end
                    end
                end)
            end
        end)

        connect(UserInputService.InputChanged, function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - dragStart
                if delta.Magnitude > 5 then
                    movedDuringDrag = true
                end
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
        BackgroundColor3 = Theme.SidebarBg,
        BackgroundTransparency = 0.66,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = BodyContainer,
    })
    bindAccent(function(t)
        if Sidebar and Sidebar.Parent then Sidebar.BackgroundColor3 = t.SidebarBg end
    end)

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
        bindAccent(function(t)
            if Window.IsPremium and RolePill and RolePill.Parent then
                RolePill.BackgroundColor3 = t.Accent
                RoleStroke.Color = t.AccentBright
                RoleLabel.TextColor3 = t.AccentBright
            end
        end)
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
        addPadding(scroll, 4, 20, 10, 20)

        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 12),
            Parent = scroll,
        })

        -- Full-width container (for 3D Skin Changer & full-width showcase widgets)
        local fullStack = create("Frame", {
            Name = "FullWidthStack",
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 4,
            Parent = scroll,
        })
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 12),
            Parent = fullStack,
        })

        local cols = create("Frame", {
            Name = "Columns",
            LayoutOrder = 2,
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
            local colH = math.max(leftCol.AbsoluteSize.Y, rightCol.AbsoluteSize.Y)
            local fullH = fullStack.Visible and fullStack.AbsoluteSize.Y or 0
            local gap = (colH > 0 and fullH > 0) and 12 or 0
            scroll.CanvasSize = UDim2.fromOffset(0, fullH + gap + colH + 18)
        end

        connect(fullStack:GetPropertyChangedSignal("AbsoluteSize"), syncCanvas)
        connect(leftCol:GetPropertyChangedSignal("AbsoluteSize"), syncCanvas)
        connect(rightCol:GetPropertyChangedSignal("AbsoluteSize"), syncCanvas)

        return scroll, leftCol, rightCol, syncCanvas, fullStack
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

                Window._liveFps = currentFps
                Window._livePing = lastPingMs
                refreshFooter(false)
                if Window._refreshWatermark then
                    Window._refreshWatermark()
                end
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- In-Game HUD Overlays (Always Visible Even When Hub Is Hidden With [Insert])
    --   1. Floating Liquid Glass Watermark  (Hub:SetWatermark(enabled, fnOrOpts))
    --   2. Live Active Keybinds / Features  (Hub:SetKeybindList(enabled, opts))
    ----------------------------------------------------------------------------
    Window._liveFps = Window._liveFps or 60
    Window._livePing = Window._livePing or 0
    Window.WatermarkEnabled = false
    Window.KeybindListEnabled = false

    local function attachClampedHudDrag(dragSurface, targetFrame, canDragFn, onDragEndFn)
        local dragging = false
        local dragStart, startPos
        connect(dragSurface.InputBegan, function(input)
            if canDragFn and not canDragFn() then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = targetFrame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        if dragging and onDragEndFn then
                            onDragEndFn(targetFrame.Position)
                        end
                        dragging = false
                    end
                end)
            end
        end)
        connect(UserInputService.InputChanged, function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - dragStart
                local vp = ScreenGui.AbsoluteSize
                local sz = targetFrame.AbsoluteSize
                local ap = targetFrame.AnchorPoint
                local rawX = startPos.X.Scale * vp.X + startPos.X.Offset + delta.X
                local rawY = startPos.Y.Scale * vp.Y + startPos.Y.Offset + delta.Y
                local minX = sz.X * ap.X + 8
                local maxX = math.max(minX, vp.X - sz.X * (1 - ap.X) - 8)
                local minY = sz.Y * ap.Y + 8
                local maxY = math.max(minY, vp.Y - sz.Y * (1 - ap.Y) - 8)
                targetFrame.Position = UDim2.fromOffset(math.clamp(rawX, minX, maxX), math.clamp(rawY, minY, maxY))
            end
        end)
    end

    local function countActiveToggles()
        local n = 0
        for _, tog in ipairs(Window.Toggles) do
            if tog:Get() then n = n + 1 end
        end
        return n
    end

    -- 1. Floating Liquid Glass Watermark Pill
    local WatermarkPill = nil
    local WatermarkInfoLbl = nil
    local WatermarkDotCore = nil
    local WatermarkDotHalo = nil
    local WatermarkScale = nil
    local WatermarkOpts = {}
    local WatermarkCustomText = nil

    local function ensureWatermarkUI()
        if WatermarkPill and WatermarkPill.Parent then return end

        WatermarkPill = create("Frame", {
            Name = "GlassWatermark",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = WatermarkOpts.Position or UDim2.new(0.5, 0, 0, 14),
            Size = UDim2.fromOffset(0, 34),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.CardBg,
            BackgroundTransparency = 0.20,
            Visible = false,
            ZIndex = 140,
            Parent = ScreenGui,
        })
        addCorner(WatermarkPill, 10)
        local _, wmRimGrad = addGlassRim(WatermarkPill, 0.64, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1.1)
        bindAccent(function(t)
            if WatermarkPill and WatermarkPill.Parent then WatermarkPill.BackgroundColor3 = t.CardBg end
            if wmRimGrad and wmRimGrad.Parent then wmRimGrad.Color = ColorSequence.new(t.WindowBorderTop, t.WindowBorderBottom) end
        end)
        addPadding(WatermarkPill, 0, 12, 0, 8)
        WatermarkScale = create("UIScale", { Scale = 0.94, Parent = WatermarkPill })

        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = WatermarkPill,
        })

        -- Mini Logo S Badge (neutral frosted rim so S emblem matches every theme)
        local wmLogo = create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(21, 21),
            BackgroundColor3 = Color3.fromRGB(8, 12, 22),
            BackgroundTransparency = 0.04,
            ClipsDescendants = true,
            ZIndex = 141,
            Parent = WatermarkPill,
        })
        addCorner(wmLogo, 6)
        addStroke(wmLogo, Color3.fromRGB(255, 255, 255), 0.82, 1)
        if resolvedLogoImg and #tostring(resolvedLogoImg) > 0 then
            create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(15, 15),
                BackgroundTransparency = 1,
                Image = resolveIconAsset(resolvedLogoImg),
                ScaleType = Enum.ScaleType.Fit,
                ZIndex = 142,
                Parent = wmLogo,
            })
        else
            create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                FontFace = Theme.FontBold,
                Text = options.LogoText or string.sub(titleText, 1, 1):upper(),
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextSize = 12,
                ZIndex = 142,
                Parent = wmLogo,
            })
        end

        create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = titleText,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 13,
            ZIndex = 141,
            Parent = WatermarkPill,
        })

        create("Frame", {
            LayoutOrder = 3,
            Size = UDim2.fromOffset(1, 14),
            BackgroundColor3 = Theme.Border,
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            ZIndex = 141,
            Parent = WatermarkPill,
        })

        local dotW = create("Frame", {
            LayoutOrder = 4,
            Size = UDim2.fromOffset(8, 8),
            BackgroundTransparency = 1,
            ZIndex = 141,
            Parent = WatermarkPill,
        })
        WatermarkDotHalo = create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1,
            Image = ASSETS.RadialGlow,
            ImageColor3 = Theme.AccentBright,
            ImageTransparency = 0.55,
            ZIndex = 141,
            Parent = dotW,
        })
        WatermarkDotCore = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Theme.AccentBright,
            BorderSizePixel = 0,
            ZIndex = 142,
            Parent = dotW,
        })
        create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = WatermarkDotCore })
        addCorner(WatermarkDotCore, 99)

        WatermarkInfoLbl = create("TextLabel", {
            LayoutOrder = 5,
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            RichText = true,
            Text = "60 FPS  ·  0 ms  ·  0 active",
            TextColor3 = Theme.TextSecondary,
            TextSize = 12,
            ZIndex = 141,
            Parent = WatermarkPill,
        })

        attachClampedHudDrag(WatermarkPill, WatermarkPill)
    end

    function Window:_refreshWatermark()
        if not Window.WatermarkEnabled or not WatermarkInfoLbl or not WatermarkInfoLbl.Parent then return end
        local activeCount = countActiveToggles()
        local fps = Window._liveFps or 60
        local ping = Window._livePing or 0

        if WatermarkDotCore and WatermarkDotHalo then
            local dotCol = activeCount > 0 and Theme.AccentBright or Theme.TextMuted
            WatermarkDotCore.BackgroundColor3 = dotCol
            WatermarkDotHalo.ImageColor3 = dotCol
            WatermarkDotHalo.ImageTransparency = activeCount > 0 and 0.52 or 0.85
        end

        if type(WatermarkOpts.Format) == "function" then
            local ok, res = pcall(WatermarkOpts.Format, {
                Title = titleText,
                FPS = fps,
                Ping = ping,
                ActiveCount = activeCount,
                Time = os.date("%H:%M:%S"),
            })
            if ok and res ~= nil then
                WatermarkInfoLbl.Text = tostring(res)
                return
            end
        end

        if WatermarkCustomText and #WatermarkCustomText > 0 then
            WatermarkInfoLbl.Text = WatermarkCustomText
            return
        end

        local segs = {}
        if WatermarkOpts.ShowFps ~= false then
            table.insert(segs, string.format('<font color="#F1F5F9">%d FPS</font>', fps))
        end
        if WatermarkOpts.ShowPing ~= false then
            table.insert(segs, string.format('<font color="#CBD5E1">%d ms</font>', ping))
        end
        if WatermarkOpts.ShowActive ~= false then
            local actCol = activeCount > 0 and colorToHex(Theme.AccentBright) or "#94A3B8"
            local suffix = activeCount == 1 and "actif" or "actifs"
            table.insert(segs, string.format('<font color="%s">%d %s</font>', actCol, activeCount, suffix))
        end
        WatermarkInfoLbl.Text = table.concat(segs, '  <font color="#475569">·</font>  ')
    end

    function Window:SetWatermark(enabled, fnOrOpts)
        if Window.Destroyed then return end
        enabled = enabled == true
        Window.WatermarkEnabled = enabled
        if type(fnOrOpts) == "function" then
            WatermarkOpts.Format = fnOrOpts
        elseif type(fnOrOpts) == "table" then
            for k, v in pairs(fnOrOpts) do WatermarkOpts[k] = v end
        elseif type(fnOrOpts) == "string" then
            WatermarkCustomText = fnOrOpts
        end

        if enabled then
            ensureWatermarkUI()
            if WatermarkOpts.Position then
                WatermarkPill.Position = WatermarkOpts.Position
                WatermarkOpts.Position = nil
            end
            WatermarkPill.Visible = true
            WatermarkScale.Scale = 0.94
            tween(WatermarkScale, 0.20, { Scale = 1 }, Enum.EasingStyle.Quint)
            Window:_refreshWatermark()
        elseif WatermarkPill and WatermarkPill.Parent then
            tween(WatermarkScale, 0.14, { Scale = 0.92 }, Enum.EasingStyle.Quad)
            task.delay(0.15, function()
                if not Window.WatermarkEnabled and WatermarkPill and WatermarkPill.Parent then
                    WatermarkPill.Visible = false
                end
            end)
        end
    end

    function Window:SetWatermarkText(text)
        WatermarkCustomText = text and tostring(text) or nil
        Window:_refreshWatermark()
    end

    -- 2. Floating Compact Active Features / Keybinds HUD (Aligned, Click-to-Toggle, Auto-Hide, Lockable)
    local KeybindCard = nil
    local KeybindCardScale = nil
    local KeybindListBody = nil
    local KeybindCountLbl = nil
    local KeybindTitleLbl = nil
    local KeybindLockIco = nil
    local KeybindOpts = {
        Title = nil, -- Defaults to "ACTIVE FEATURES" (or "ACTIVE KEYBINDS" when OnlyKeybinds = true)
        OnlyKeybinds = false,
        HideWhenEmpty = true,
        Locked = false,
    }

    local function shortenFeatureName(rawName, customShort)
        if type(customShort) == "string" and #customShort > 0 then
            return customShort
        end
        local trimmed = tostring(rawName or "Feature"):gsub("%s*%b()%s*$", "")
        trimmed = trimmed:gsub("^%s+", ""):gsub("%s+$", "")
        return #trimmed > 0 and trimmed or tostring(rawName or "Feature")
    end

    local function ensureKeybindListUI()
        if KeybindCard and KeybindCard.Parent then return end

        KeybindCard = create("Frame", {
            Name = "GlassKeybindList",
            AnchorPoint = Vector2.new(1, 0),
            Position = KeybindOpts.Position or UDim2.new(1, -18, 0, 124),
            Size = UDim2.fromOffset(212, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.CardBg,
            BackgroundTransparency = 0.20,
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 140,
            Parent = ScreenGui,
        })
        addCorner(KeybindCard, 11)
        local _, kbRimGrad = addGlassRim(KeybindCard, 0.64, 0.85, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
        KeybindCardScale = create("UIScale", { Scale = 0.94, Parent = KeybindCard })

        local specLine = create("Frame", {
            Size = UDim2.new(1, -20, 0, 1),
            Position = UDim2.fromOffset(10, 0),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.78,
            BorderSizePixel = 0,
            ZIndex = 143,
            Parent = KeybindCard,
        })
        create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.2, 0),
                NumberSequenceKeypoint.new(0.8, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = specLine,
        })

        -- Transparent Header (eliminates protruding square corners behind the 11px UICorner!)
        local kbHead = create("Frame", {
            Size = UDim2.new(1, 0, 0, 29),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 141,
            Parent = KeybindCard,
        })

        local kbIco, setKbIcoColor = createIcon("activity", 12, Theme.AccentBright, kbHead, 142)
        kbIco.AnchorPoint = Vector2.new(0, 0.5)
        kbIco.Position = UDim2.new(0, 10, 0.5, 0)

        KeybindTitleLbl = create("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 26, 0.5, 0),
            Size = UDim2.new(1, -76, 0, 16),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = tostring(KeybindOpts.Title or (KeybindOpts.OnlyKeybinds and "ACTIVE KEYBINDS" or "ACTIVE FEATURES")):upper(),
            TextColor3 = Theme.TextSection,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 142,
            Parent = kbHead,
        })

        -- Discreet Lock/Unlock Position Button
        local lockBtn = create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -34, 0.5, 0),
            Size = UDim2.fromOffset(18, 18),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 142,
            Parent = kbHead,
        })
        addCorner(lockBtn, 5)
        local lIco, setLockColor = createIcon(KeybindOpts.Locked and "lock" or "unlock", 10, KeybindOpts.Locked and Theme.AccentBright or Theme.TextMuted, lockBtn, 143)
        lIco.AnchorPoint = Vector2.new(0.5, 0.5)
        lIco.Position = UDim2.fromScale(0.5, 0.5)
        KeybindLockIco = lIco
        attachTooltip(lockBtn, "Lock / unlock HUD position")
        connect(lockBtn.MouseEnter, function() tween(lockBtn, 0.10, { BackgroundTransparency = 0.88 }) end)
        connect(lockBtn.MouseLeave, function() tween(lockBtn, 0.10, { BackgroundTransparency = 1 }) end)
        connect(lockBtn.MouseButton1Click, function()
            playUiSound("click")
            Window:SetKeybindListLocked(not KeybindOpts.Locked)
            setLockColor(KeybindOpts.Locked and Theme.AccentBright or Theme.TextMuted, true)
        end)

        -- Slim Count Pill (18px tall)
        local cntBadge = create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -9, 0.5, 0),
            Size = UDim2.fromOffset(20, 17),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.82,
            ZIndex = 142,
            Parent = kbHead,
        })
        addCorner(cntBadge, 99)
        local cntStroke = addStroke(cntBadge, Theme.AccentBright, 0.52, 1)
        KeybindCountLbl = create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = "0",
            TextColor3 = Theme.AccentBright,
            TextSize = 10,
            ZIndex = 143,
            Parent = cntBadge,
        })

        bindAccent(function(t)
            if KeybindCard and KeybindCard.Parent then KeybindCard.BackgroundColor3 = t.CardBg end
            if kbRimGrad and kbRimGrad.Parent then kbRimGrad.Color = ColorSequence.new(t.WindowBorderTop, t.WindowBorderBottom) end
            setKbIcoColor(t.AccentBright, false)
            if cntBadge and cntBadge.Parent then cntBadge.BackgroundColor3 = t.Accent end
            if cntStroke and cntStroke.Parent then cntStroke.Color = t.AccentBright end
            if KeybindCountLbl and KeybindCountLbl.Parent then KeybindCountLbl.TextColor3 = t.AccentBright end
        end)

        create("Frame", {
            Position = UDim2.fromOffset(0, 29),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Theme.Border,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            ZIndex = 142,
            Parent = KeybindCard,
        })

        KeybindListBody = create("Frame", {
            Position = UDim2.fromOffset(0, 30),
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 141,
            Parent = KeybindCard,
        })
        addPadding(KeybindListBody, 6, 8, 8, 8)
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 3),
            Parent = KeybindListBody,
        })

        local canDragKb = function() return not KeybindOpts.Locked end
        attachClampedHudDrag(kbHead, KeybindCard, canDragKb)
    end

    function Window:_refreshKeybindList()
        if not Window.KeybindListEnabled or not KeybindCard or not KeybindCard.Parent then return end
        if Window.AfkEnabled then
            KeybindCard.Visible = false
            return
        end

        local activeItems = {}
        for _, tog in ipairs(Window.Toggles) do
            if tog:Get() and not tog.HideFromKeybindList then
                local kc = tog.GetKey and tog.GetKey() or nil
                if (not KeybindOpts.OnlyKeybinds) or (kc ~= nil) then
                    table.insert(activeItems, {
                        Toggle = tog,
                        FullName = tog.Name or tog.Flag or "Feature",
                        ShortName = shortenFeatureName(tog.Name or tog.Flag or "Feature", tog.ShortName),
                        KeyLabel = kc and keyCodeToLabel(kc) or nil,
                        Protected = tog.IgnoreStopAll == true,
                    })
                end
            end
        end

        table.sort(activeItems, function(a, b)
            local ha = a.KeyLabel ~= nil
            local hb = b.KeyLabel ~= nil
            if ha ~= hb then return ha end
            return a.ShortName:lower() < b.ShortName:lower()
        end)

        KeybindCountLbl.Text = tostring(#activeItems)

        if KeybindOpts.HideWhenEmpty and #activeItems == 0 then
            if KeybindCard.Visible then
                tween(KeybindCardScale, 0.14, { Scale = 0.94 }, Enum.EasingStyle.Quad)
                task.delay(0.15, function()
                    if KeybindCard and KeybindCard.Parent and tonumber(KeybindCountLbl.Text) == 0 and KeybindOpts.HideWhenEmpty then
                        KeybindCard.Visible = false
                    end
                end)
            end
            return
        end

        if not KeybindCard.Visible then
            KeybindCard.Visible = true
            KeybindCardScale.Scale = 0.94
            tween(KeybindCardScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Quint)
        end

        for _, ch in ipairs(KeybindListBody:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end

        if #activeItems == 0 then
            create("TextLabel", {
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                FontFace = Theme.FontMedium,
                Text = "No active features",
                TextColor3 = Theme.TextMuted,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 142,
                Parent = KeybindListBody,
            })
            return
        end

        for idx, item in ipairs(activeItems) do
            -- Clickable row: 1 click turns OFF the feature immediately without reopening SynoraHub
            local r = create("TextButton", {
                LayoutOrder = idx,
                Size = UDim2.new(1, 0, 0, 23),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 142,
                Parent = KeybindListBody,
            })
            addCorner(r, 6)

            connect(r.MouseEnter, function() tween(r, 0.10, { BackgroundTransparency = 0.94 }) end)
            connect(r.MouseLeave, function() tween(r, 0.10, { BackgroundTransparency = 1 }) end)
            connect(r.MouseButton1Click, function()
                playUiSound("toggle")
                item.Toggle:Set(false)
                Window:Notify({ Text = item.ShortName .. " off", Type = "warning", Duration = 1.8 })
            end)

            if item.FullName ~= item.ShortName or item.Protected then
                local tip = item.FullName .. (item.Protected and " · Protected from Stop all" or "") .. " (Click to disable)"
                attachTooltip(r, tip)
            else
                attachTooltip(r, "Click to disable " .. item.ShortName)
            end

            -- Left: Uniform 6x6 emerald status dot -> all feature names align on the exact same vertical column!
            local dot = create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 5, 0.5, 0),
                Size = UDim2.fromOffset(6, 6),
                BackgroundColor3 = Theme.Success,
                BorderSizePixel = 0,
                ZIndex = 143,
                Parent = r,
            })
            create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = dot })
            addCorner(dot, 99)

            local rightPad = 6
            -- Right: Compact frosted keycap badge (19x19 style) OR discreet shield icon for protected toggles (zero redundant ON text)
            if item.KeyLabel then
                local kW = math.max(19, #item.KeyLabel * 6 + 9)
                local cap = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -4, 0.5, 0),
                    Size = UDim2.fromOffset(kW, 19),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 0.90,
                    ZIndex = 142,
                    Parent = r,
                })
                addCorner(cap, 5)
                addStroke(cap, Theme.Border, 0.78, 1)
                create("TextLabel", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontMedium,
                    Text = item.KeyLabel,
                    TextColor3 = Color3.fromRGB(185, 193, 204),
                    TextSize = 10,
                    ZIndex = 143,
                    Parent = cap,
                })
                rightPad = kW + 10
            elseif item.Protected then
                local shIco = createIcon("shield", 11, Theme.TextMuted, r, 143)
                shIco.AnchorPoint = Vector2.new(1, 0.5)
                shIco.Position = UDim2.new(1, -6, 0.5, 0)
                rightPad = 22
            end

            create("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 17, 0.5, 0),
                Size = UDim2.new(1, -(17 + rightPad), 1, 0),
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = item.ShortName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 142,
                Parent = r,
            })
        end
    end

    function Window:SetKeybindListMode(mode)
        local onlyKb = (tostring(mode or ""):lower():find("keybind") ~= nil)
        KeybindOpts.OnlyKeybinds = onlyKb
        if KeybindTitleLbl and not KeybindOpts.Title then
            KeybindTitleLbl.Text = onlyKb and "ACTIVE KEYBINDS" or "ACTIVE FEATURES"
        end
        Window:_refreshKeybindList()
    end

    function Window:SetKeybindListLocked(locked)
        KeybindOpts.Locked = locked == true
        if KeybindLockIco and KeybindLockIco.Parent then
            KeybindLockIco.Image = resolveIconAsset(KeybindOpts.Locked and "lock" or "unlock")
        end
        Window:Notify({
            Text = KeybindOpts.Locked and "HUD position locked" or "HUD position unlocked",
            Type = "info",
            Duration = 1.6,
        })
    end

    function Window:SetKeybindList(enabled, kbOpts)
        if Window.Destroyed then return end
        enabled = enabled == true
        Window.KeybindListEnabled = enabled
        if type(kbOpts) == "table" then
            for k, v in pairs(kbOpts) do KeybindOpts[k] = v end
        end

        if enabled then
            ensureKeybindListUI()
            if KeybindTitleLbl then
                KeybindTitleLbl.Text = tostring(KeybindOpts.Title or (KeybindOpts.OnlyKeybinds and "ACTIVE KEYBINDS" or "ACTIVE FEATURES")):upper()
            end
            if KeybindOpts.Position then
                KeybindCard.Position = KeybindOpts.Position
                KeybindOpts.Position = nil
            end
            Window:_refreshKeybindList()
        elseif KeybindCard and KeybindCard.Parent then
            tween(KeybindCardScale, 0.14, { Scale = 0.92 }, Enum.EasingStyle.Quad)
            task.delay(0.15, function()
                if not Window.KeybindListEnabled and KeybindCard and KeybindCard.Parent then
                    KeybindCard.Visible = false
                end
            end)
        end
    end

    function Window:_exportHudState()
        local out = {
            KeybindLocked = KeybindOpts.Locked,
            KeybindOnly = KeybindOpts.OnlyKeybinds,
        }
        if KeybindCard and KeybindCard.Parent then
            out.KeybindPos = {
                XS = KeybindCard.Position.X.Scale, XO = KeybindCard.Position.X.Offset,
                YS = KeybindCard.Position.Y.Scale, YO = KeybindCard.Position.Y.Offset,
            }
        end
        if WatermarkPill and WatermarkPill.Parent then
            out.WatermarkPos = {
                XS = WatermarkPill.Position.X.Scale, XO = WatermarkPill.Position.X.Offset,
                YS = WatermarkPill.Position.Y.Scale, YO = WatermarkPill.Position.Y.Offset,
            }
        end
        return out
    end

    function Window:_importHudState(st)
        if type(st) ~= "table" then return end
        if st.KeybindLocked ~= nil then
            KeybindOpts.Locked = st.KeybindLocked == true
            if KeybindLockIco and KeybindLockIco.Parent then
                KeybindLockIco.Image = resolveIconAsset(KeybindOpts.Locked and "lock" or "unlock")
            end
        end
        if st.KeybindOnly ~= nil then
            KeybindOpts.OnlyKeybinds = st.KeybindOnly == true
            if KeybindTitleLbl and not KeybindOpts.Title then
                KeybindTitleLbl.Text = KeybindOpts.OnlyKeybinds and "ACTIVE KEYBINDS" or "ACTIVE FEATURES"
            end
        end
        if type(st.KeybindPos) == "table" and st.KeybindPos.XO ~= nil then
            local pos = UDim2.new(st.KeybindPos.XS or 0, st.KeybindPos.XO or 0, st.KeybindPos.YS or 0, st.KeybindPos.YO or 0)
            if KeybindCard and KeybindCard.Parent then KeybindCard.Position = pos else KeybindOpts.Position = pos end
        end
        if type(st.WatermarkPos) == "table" and st.WatermarkPos.XO ~= nil then
            local pos = UDim2.new(st.WatermarkPos.XS or 0, st.WatermarkPos.XO or 0, st.WatermarkPos.YS or 0, st.WatermarkPos.YO or 0)
            if WatermarkPill and WatermarkPill.Parent then WatermarkPill.Position = pos else WatermarkOpts.Position = pos end
        end
        Window:_refreshHudOverlays()
    end

    function Window:_refreshHudOverlays()
        if Window.WatermarkEnabled then Window:_refreshWatermark() end
        if Window.KeybindListEnabled then Window:_refreshKeybindList() end
    end

    if options.Watermark then
        task.defer(function()
            if not Window.Destroyed then
                local wmArg = (type(options.Watermark) == "table" or type(options.Watermark) == "function") and options.Watermark or nil
                Window:SetWatermark(true, wmArg)
            end
        end)
    end
    if options.KeybindList then
        task.defer(function()
            if not Window.Destroyed then
                Window:SetKeybindList(true, type(options.KeybindList) == "table" and options.KeybindList or nil)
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
            local secMatches = (sec.Title:lower():find(trimmed, 1, true) ~= nil)
                or (sec.TabName and sec.TabName:lower():find(trimmed, 1, true) ~= nil)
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
    -- Draggable Mobile / Touch Floating Toggle Button (Logo S)
    ----------------------------------------------------------------------------
    local FloatingBtnWrap = nil
    local isTouchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local alwaysShowFloating = (floatingBtnMode == "Always") or (floatingBtnMode == "Auto" and isTouchOnly)
    local function shouldUseFloatingBtn()
        if floatingBtnMode == false then return false end
        if floatingBtnMode == true or floatingBtnMode == "Always" then return true end
        return isTouchOnly
    end

    if shouldUseFloatingBtn() then
        FloatingBtnWrap = create("Frame", {
            Name = "FloatingToggle",
            Position = UDim2.new(0, 18, 0.5, -24),
            Size = UDim2.fromOffset(48, 48),
            BackgroundTransparency = 1,
            Visible = alwaysShowFloating,
            ZIndex = 150,
            Parent = ScreenGui,
        })
        addDropShadow(FloatingBtnWrap, 0.35, 18, 149)

        local fBtn = create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(12, 18, 30),
            BackgroundTransparency = 0.08,
            AutoButtonColor = false,
            ClipsDescendants = true,
            Text = "",
            ZIndex = 151,
            Parent = FloatingBtnWrap,
        })
        addCorner(fBtn, 14)
        addGlassRim(fBtn, 0.55, 0.80, Theme.AccentBright, Theme.WindowBorderBottom, 1.2)

        create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(58, 58),
            BackgroundTransparency = 1,
            Image = ASSETS.RadialGlow,
            ImageColor3 = Theme.Accent,
            ImageTransparency = 0.58,
            ZIndex = 151,
            Parent = fBtn,
        })

        local fLogoSrc = (options.LogoImage == false) and nil or (options.LogoImage or "rbxthumb://type=Asset&id=92819816460079&w=150&h=150")
        if fLogoSrc then
            create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(30, 30),
                BackgroundTransparency = 1,
                Image = resolveIconAsset(fLogoSrc),
                ScaleType = Enum.ScaleType.Fit,
                ZIndex = 152,
                Parent = fBtn,
            })
        else
            create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                FontFace = Theme.FontBold,
                Text = string.sub(titleText, 1, 1):upper(),
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextSize = 22,
                ZIndex = 152,
                Parent = fBtn,
            })
        end

        local fDrag, fStart, fOrigin, fMoved = false, nil, nil, false
        connect(fBtn.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                fDrag = true
                fMoved = false
                fStart = input.Position
                fOrigin = FloatingBtnWrap.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        fDrag = false
                        if not fMoved then
                            Window:SetVisible(not Window.Visible)
                        end
                    end
                end)
            end
        end)
        connect(UserInputService.InputChanged, function(input)
            if not fDrag then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - fStart
                if delta.Magnitude > 6 then fMoved = true end
                FloatingBtnWrap.Position = UDim2.new(
                    fOrigin.X.Scale, fOrigin.X.Offset + delta.X,
                    fOrigin.Y.Scale, fOrigin.Y.Offset + delta.Y
                )
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- Native AFK / Eco Mode Overlay (True OLED Black, FPS Cap 15, Live NET Tile, [Esc] Resume)
    ----------------------------------------------------------------------------
    local AfkOverlay = nil
    local AfkLoopToken = 0
    local AfkEscConn = nil
    local AfkSnowConn = nil
    local AfkSavedVisibility = nil
    local AfkOriginalFpsCap = nil

    local function applyFpsCap(cap)
        if type(setfpscap) == "function" then
            pcall(setfpscap, cap)
        end
    end

    local function restoreFpsCap()
        if AfkOriginalFpsCap ~= nil then
            applyFpsCap(AfkOriginalFpsCap)
            AfkOriginalFpsCap = nil
        end
    end

    function Window:SetAfkScreen(enabled, statsFn, afkOpts)
        if Window.Destroyed then return end
        enabled = enabled == true
        afkOpts = type(afkOpts) == "table" and afkOpts or {}
        Window.AfkEnabled = enabled
        AfkLoopToken = AfkLoopToken + 1
        local myToken = AfkLoopToken

        pcall(function()
            RunService:Set3dRenderingEnabled(not enabled)
        end)

        if not enabled then
            restoreFpsCap()
            if AfkEscConn then pcall(function() AfkEscConn:Disconnect() end); AfkEscConn = nil end
            if AfkSnowConn then pcall(function() AfkSnowConn:Disconnect() end); AfkSnowConn = nil end

            -- Restore main window & floating HUD visibility cleanly
            if AfkSavedVisibility then
                if RootWrapper then RootWrapper.Visible = AfkSavedVisibility.Root end
                if WatermarkPill then WatermarkPill.Visible = AfkSavedVisibility.Watermark end
                if KeybindCard then KeybindCard.Visible = AfkSavedVisibility.Keybind end
                if MiniIconWrap then MiniIconWrap.Visible = AfkSavedVisibility.MiniIcon end
                if FloatingBtnWrap then FloatingBtnWrap.Visible = AfkSavedVisibility.Floating end
                AfkSavedVisibility = nil
            end
            BlurCtrl:SetActive(Window.Visible and not Window.Minimized)
            Window:_refreshHudOverlays()

            if AfkOverlay and AfkOverlay.Parent then
                local ov = AfkOverlay
                AfkOverlay = nil
                tween(ov, 0.18, { BackgroundTransparency = 1 })
                task.delay(0.20, function()
                    if ov and ov.Parent then ov:Destroy() end
                end)
            end
            return
        end

        -- Save & throttle FPS cap for real GPU / battery savings
        if AfkOriginalFpsCap == nil then
            if type(getfpscap) == "function" then
                local ok, cur = pcall(getfpscap)
                AfkOriginalFpsCap = (ok and type(cur) == "number" and cur >= 0) and cur or 60
            else
                AfkOriginalFpsCap = 0 -- 0 = uncapped default on most executors
            end
        end
        applyFpsCap(afkOpts.FpsCap or 15)

        -- Temporarily hide Hub + floating HUD overlays so zero ghost elements appear behind OLED black
        AfkSavedVisibility = {
            Root      = RootWrapper and RootWrapper.Visible or false,
            Watermark = WatermarkPill and WatermarkPill.Visible or false,
            Keybind   = KeybindCard and KeybindCard.Visible or false,
            MiniIcon  = MiniIconWrap and MiniIconWrap.Visible or false,
            Floating  = FloatingBtnWrap and FloatingBtnWrap.Visible or false,
        }
        closeActiveDropdown()
        BlurCtrl:SetActive(false)
        if RootWrapper then RootWrapper.Visible = false end
        if WatermarkPill then WatermarkPill.Visible = false end
        if KeybindCard then KeybindCard.Visible = false end
        if MiniIconWrap then MiniIconWrap.Visible = false end
        if FloatingBtnWrap then FloatingBtnWrap.Visible = false end

        if AfkOverlay and AfkOverlay.Parent then AfkOverlay:Destroy() end
        if AfkEscConn then pcall(function() AfkEscConn:Disconnect() end); AfkEscConn = nil end
        if AfkSnowConn then pcall(function() AfkSnowConn:Disconnect() end); AfkSnowConn = nil end

        -- True deep OLED black full-screen backdrop (#06080E, BackgroundTransparency = 0)
        AfkOverlay = create("Frame", {
            Name = "AfkEcoScreen",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(6, 8, 14),
            BackgroundTransparency = 1,
            Active = true,
            ClipsDescendants = true,
            ZIndex = 300,
            Parent = ScreenGui,
        })
        tween(AfkOverlay, 0.24, { BackgroundTransparency = 0 })

        -- Ultra-subtle slow ambient snow particles (minimal GPU cost)
        local snowLayer = create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 300,
            Parent = AfkOverlay,
        })
        local flakes = {}
        local vpSz = ScreenGui.AbsoluteSize
        local sw, sh = math.max(vpSz.X, 1280), math.max(vpSz.Y, 720)
        for i = 1, 16 do
            local sz = math.random(2, 4)
            local px, py = math.random() * sw, math.random() * sh
            local dot = create("Frame", {
                Size = UDim2.fromOffset(sz, sz),
                Position = UDim2.fromOffset(px, py),
                BackgroundColor3 = Color3.fromRGB(224, 242, 254),
                BackgroundTransparency = 0.65 + math.random() * 0.25,
                BorderSizePixel = 0,
                ZIndex = 300,
                Parent = snowLayer,
            })
            addCorner(dot, 99)
            table.insert(flakes, { F = dot, X = px, Y = py, Spd = 6 + math.random() * 10, Ph = math.random() * 6.28, Age = 0 })
        end
        AfkSnowConn = RunService.RenderStepped:Connect(function(dt)
            if not AfkOverlay or not AfkOverlay.Parent then return end
            for _, f in ipairs(flakes) do
                f.Age = f.Age + dt
                f.Y = f.Y + f.Spd * dt
                if f.Y > sh + 8 then f.Y = -8; f.X = math.random() * sw end
                f.F.Position = UDim2.fromOffset(f.X + math.sin(f.Age * 0.5 + f.Ph) * 10, f.Y)
            end
        end)

        -- Softly contrasted central card with ultra-thin neutral border (0.88 transparency)
        local centerCard = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(448, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Color3.fromRGB(12, 16, 26),
            BackgroundTransparency = 0.14,
            ZIndex = 301,
            Parent = AfkOverlay,
        })
        addCorner(centerCard, 18)
        addStroke(centerCard, Color3.fromRGB(255, 255, 255), 0.88, 1)
        addPadding(centerCard, 26, 28, 22, 28)

        create("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 11),
            Parent = centerCard,
        })

        -- Logo Box with neutral translucent white rim (no red/blue clash on Crimson or other themes)
        local afkLogo = create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(52, 52),
            BackgroundColor3 = Color3.fromRGB(8, 11, 18),
            ZIndex = 302,
            Parent = centerCard,
        })
        addCorner(afkLogo, 14)
        addStroke(afkLogo, Color3.fromRGB(255, 255, 255), 0.86, 1)
        create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(36, 36),
            BackgroundTransparency = 1,
            Image = resolveIconAsset(options.LogoImage or "rbxthumb://type=Asset&id=92819816460079&w=150&h=150"),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 303,
            Parent = afkLogo,
        })

        -- Title row with discreet pulsing accent dot
        local titleRow = create("Frame", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 24),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            ZIndex = 302,
            Parent = centerCard,
        })
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = titleRow,
        })
        local pulseDot = create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(7, 7),
            BackgroundColor3 = Theme.AccentBright,
            BorderSizePixel = 0,
            ZIndex = 303,
            Parent = titleRow,
        })
        create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = pulseDot })
        addCorner(pulseDot, 99)
        create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 24),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = titleText .. "  ·  AFK Eco Mode",
            TextColor3 = Color3.fromRGB(241, 245, 249),
            TextSize = 18,
            ZIndex = 302,
            Parent = titleRow,
        })

        -- Pure white fixed-width RobotoMono session timer (never jitters!)
        local timerLbl = create("TextLabel", {
            LayoutOrder = 3,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1,
            FontFace = Theme.FontMonoBold,
            Text = "00:00:00",
            TextColor3 = Color3.fromRGB(248, 250, 252), -- #F8FAFC pure white
            TextSize = 30,
            ZIndex = 302,
            Parent = centerCard,
        })

        create("TextLabel", {
            LayoutOrder = 4,
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            FontFace = Theme.FontMedium,
            Text = "3D rendering paused · FPS capped at " .. tostring(afkOpts.FpsCap or 15),
            TextColor3 = Theme.TextMuted,
            TextSize = 11,
            ZIndex = 302,
            Parent = centerCard,
        })

        -- Live Stats Tiles Row (supports custom 3-tile array + automatic live NET health tile)
        local statsRow = create("Frame", {
            LayoutOrder = 5,
            Size = UDim2.new(1, 0, 0, 56),
            BackgroundTransparency = 1,
            ZIndex = 302,
            Parent = centerCard,
        })
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = statsRow,
        })

        local function renderStats(tbl, liveInfo)
            for _, ch in ipairs(statsRow:GetChildren()) do
                if ch:IsA("Frame") then ch:Destroy() end
            end
            local list = {}
            if type(tbl) == "table" and #tbl > 0 then
                for _, item in ipairs(tbl) do
                    table.insert(list, {
                        Label = tostring(item.Label or item[1] or ""),
                        Value = tostring(item.Value or item[2] or ""),
                        DotColor = item.DotColor,
                    })
                end
            elseif type(tbl) == "table" then
                for k, v in pairs(tbl) do
                    table.insert(list, { Label = tostring(k), Value = tostring(v) })
                end
            end
            if #list == 0 then
                table.insert(list, { Label = "Active", Value = tostring(countActiveToggles()) .. " features" })
                table.insert(list, { Label = "Status", Value = countActiveToggles() > 0 and "Running" or "Idle" })
                table.insert(list, { Label = "Net", Value = liveInfo.NetText })
            end

            local count = math.min(#list, 4)
            local tileScale = 1 / count
            local tilePad = math.floor((count - 1) * 8 / count)
            for i = 1, count do
                local item = list[i]
                local tile = create("Frame", {
                    LayoutOrder = i,
                    Size = UDim2.new(tileScale, -tilePad, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 0.96,
                    ZIndex = 303,
                    Parent = statsRow,
                })
                addCorner(tile, 9)
                addStroke(tile, Color3.fromRGB(255, 255, 255), 0.89, 1)

                create("TextLabel", {
                    Position = UDim2.fromOffset(6, 7),
                    Size = UDim2.new(1, -12, 0, 14),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = item.Label:upper(),
                    TextColor3 = Theme.TextMuted,
                    TextSize = 10,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 304,
                    Parent = tile,
                })

                -- Auto status dot on Status tile (green when farming/active, amber when idle/paused)
                local dotCol = item.DotColor
                if not dotCol and item.Label:lower() == "status" then
                    local lv = item.Value:lower()
                    if lv:find("farm") or lv:find("act") or lv:find("run") or lv:find("on") then
                        dotCol = Theme.Success
                    else
                        dotCol = Theme.Warning
                    end
                end

                local valWrap = create("Frame", {
                    Position = UDim2.fromOffset(6, 24),
                    Size = UDim2.new(1, -12, 0, 22),
                    BackgroundTransparency = 1,
                    ZIndex = 304,
                    Parent = tile,
                })
                create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 6),
                    Parent = valWrap,
                })
                if dotCol then
                    local sd = create("Frame", {
                        LayoutOrder = 1,
                        Size = UDim2.fromOffset(6, 6),
                        BackgroundColor3 = dotCol,
                        BorderSizePixel = 0,
                        ZIndex = 305,
                        Parent = valWrap,
                    })
                    create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = sd })
                    addCorner(sd, 99)
                end
                create("TextLabel", {
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(0, 22),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontBold,
                    Text = item.Value,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 304,
                    Parent = valWrap,
                })
            end
        end

        -- Soft Frosted Dark Glass "Return to Game" Button (with ▶ icon, tints toward Theme.Accent on hover)
        local retBtn = create("TextButton", {
            LayoutOrder = 6,
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = Color3.fromRGB(24, 30, 44),
            BackgroundTransparency = 0.28,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 303,
            Parent = centerCard,
        })
        addCorner(retBtn, 10)
        local retStroke = addStroke(retBtn, Color3.fromRGB(255, 255, 255), 0.82, 1)

        local retInner = create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 304,
            Parent = retBtn,
        })
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = retInner,
        })
        local playIco, setPlayIcoCol = createIcon("play", 13, Color3.fromRGB(226, 232, 240), retInner, 305)
        playIco.LayoutOrder = 1
        create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = "Return to Game",
            TextColor3 = Color3.fromRGB(248, 250, 252),
            TextSize = 13,
            ZIndex = 305,
            Parent = retInner,
        })

        connect(retBtn.MouseEnter, function()
            tween(retBtn, 0.14, { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.72 })
            tween(retStroke, 0.14, { Color = Theme.AccentBright, Transparency = 0.42 })
            setPlayIcoCol(Color3.fromRGB(255, 255, 255), true)
        end)
        connect(retBtn.MouseLeave, function()
            tween(retBtn, 0.14, { BackgroundColor3 = Color3.fromRGB(24, 30, 44), BackgroundTransparency = 0.28 })
            tween(retStroke, 0.14, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.82 })
            setPlayIcoCol(Color3.fromRGB(226, 232, 240), true)
        end)
        connect(retBtn.MouseButton1Click, function()
            playUiSound("click")
            Window:SetAfkScreen(false)
        end)

        -- Discreet Footer Row: "Press [Esc] or click to resume" + subtle "Stop all" link
        local afkFoot = create("Frame", {
            LayoutOrder = 7,
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            ZIndex = 303,
            Parent = centerCard,
        })
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 10),
            Parent = afkFoot,
        })
        create("TextLabel", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontRegular,
            Text = "Press [Esc] or click to resume",
            TextColor3 = Color3.fromRGB(100, 116, 139),
            TextSize = 11,
            ZIndex = 303,
            Parent = afkFoot,
        })
        create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(4, 16),
            BackgroundTransparency = 1,
            FontFace = Theme.FontRegular,
            Text = "·",
            TextColor3 = Color3.fromRGB(71, 85, 105),
            TextSize = 11,
            ZIndex = 303,
            Parent = afkFoot,
        })
        local stopLink = create("TextButton", {
            LayoutOrder = 3,
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = "Stop all",
            TextColor3 = Color3.fromRGB(148, 163, 184),
            TextSize = 11,
            ZIndex = 304,
            Parent = afkFoot,
        })
        connect(stopLink.MouseEnter, function() tween(stopLink, 0.12, { TextColor3 = Theme.Danger }) end)
        connect(stopLink.MouseLeave, function() tween(stopLink, 0.12, { TextColor3 = Color3.fromRGB(148, 163, 184) }) end)
        connect(stopLink.MouseButton1Click, function()
            playUiSound("click")
            local stopped = 0
            for _, tog in ipairs(Window.Toggles) do
                if not tog.IgnoreStopAll and tog:Get() then
                    tog:Set(false)
                    stopped = stopped + 1
                end
            end
            stopLink.Text = stopped > 0 and ("Stopped (" .. tostring(stopped) .. ")") or "None active"
        end)

        -- [Esc] shortcut exits AFK Eco Mode immediately
        AfkEscConn = UserInputService.InputBegan:Connect(function(inp)
            if inp.KeyCode == Enum.KeyCode.Escape and Window.AfkEnabled then
                Window:SetAfkScreen(false)
            end
        end)

        local startClock = os.time()
        local pulseFlip = false
        task.spawn(function()
            while not Window.Destroyed and Window.AfkEnabled and AfkLoopToken == myToken do
                local elapsed = math.max(0, os.time() - startClock)
                local h = math.floor(elapsed / 3600)
                local m = math.floor((elapsed % 3600) / 60)
                local s = elapsed % 60
                if timerLbl and timerLbl.Parent then
                    timerLbl.Text = string.format("%02d:%02d:%02d", h, m, s)
                end
                if pulseDot and pulseDot.Parent then
                    pulseFlip = not pulseFlip
                    tween(pulseDot, 0.85, { BackgroundTransparency = pulseFlip and 0.55 or 0 })
                end
                local liveInfo = {
                    Ping = Window._livePing or 0,
                    FPS = Window._liveFps or 15,
                    NetText = string.format("%d ms · %d FPS", Window._livePing or 0, Window._liveFps or 15),
                }
                local res = nil
                if type(statsFn) == "function" then
                    local ok, out = pcall(statsFn, elapsed, liveInfo)
                    if ok and type(out) == "table" then res = out end
                elseif type(statsFn) == "table" then
                    res = statsFn
                end
                if statsRow and statsRow.Parent then
                    renderStats(res, liveInfo)
                end
                task.wait(1)
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- Centered Liquid Glass Confirmation Dialog (Hub:Dialog(...))
    ----------------------------------------------------------------------------
    local activeDialogClose = nil
    function Window:Dialog(dlgOpts)
        if Window.Destroyed then return nil end
        dlgOpts = dlgOpts or {}
        if activeDialogClose then activeDialogClose() end
        closeActiveDropdown()

        local dlgTitle   = dlgOpts.Title or "Confirm action"
        local dlgText    = dlgOpts.Text or dlgOpts.Description or "Are you sure you want to continue?"
        local isDanger   = dlgOpts.Danger == true or (tostring(dlgOpts.Type or ""):lower() == "danger")
        local iconName   = dlgOpts.Icon or (isDanger and "alert-triangle" or "info")
        local confirmTxt = dlgOpts.ConfirmText or (isDanger and "Confirm" or "Continue")
        local cancelTxt  = dlgOpts.CancelText or "Cancel"
        local showCancel = dlgOpts.ShowCancel ~= false

        local accentCol  = isDanger and Theme.Danger or Theme.Accent
        local accentDeep = isDanger and Color3.fromRGB(220, 38, 38) or Theme.AccentDeep
        local accentRim  = isDanger and Color3.fromRGB(252, 165, 165) or Theme.AccentBright

        local backdrop = create("TextButton", {
            Name = "GlassDialogBackdrop",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(4, 7, 14),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 260,
            Parent = ScreenGui,
        })

        local modalWrap = create("Frame", {
            Name = "DialogWrap",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(364, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 261,
            Parent = backdrop,
        })
        local modalScale = create("UIScale", { Scale = 0.92, Parent = modalWrap })

        local modal = create("Frame", {
            Name = "DialogCard",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Color3.fromRGB(15, 22, 36),
            BackgroundTransparency = 0.06,
            ClipsDescendants = true,
            ZIndex = 262,
            Parent = modalWrap,
        })
        addCorner(modal, 16)
        addGlassRim(modal, 0.62, 0.82, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1.15)
        addPadding(modal, 20, 22, 20, 22)

        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 12),
            Parent = modal,
        })

        -- Header row: Icon Badge + Bold Title
        local headRow = create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1,
            ZIndex = 263,
            Parent = modal,
        })

        local iconBadge = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = accentCol,
            BackgroundTransparency = 0.84,
            ZIndex = 263,
            Parent = headRow,
        })
        addCorner(iconBadge, 10)
        addStroke(iconBadge, accentCol, 0.55, 1)
        local dIco = createIcon(iconName, 17, accentRim, iconBadge, 264)
        dIco.AnchorPoint = Vector2.new(0.5, 0.5)
        dIco.Position = UDim2.fromScale(0.5, 0.5)

        create("TextLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 44, 0.5, 0),
            Size = UDim2.new(1, -44, 0, 24),
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = dlgTitle,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 17,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 263,
            Parent = headRow,
        })

        -- Body description
        create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            FontFace = Theme.FontRegular,
            Text = dlgText,
            TextColor3 = Theme.TextSecondary,
            TextSize = 13,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 263,
            Parent = modal,
        })

        -- Action buttons row
        local btnRow = create("Frame", {
            LayoutOrder = 3,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1,
            ZIndex = 263,
            Parent = modal,
        })

        local closed = false
        local escConn = nil
        local function closeDialog()
            if closed then return end
            closed = true
            if activeDialogClose == closeDialog then activeDialogClose = nil end
            if escConn then pcall(function() escConn:Disconnect() end); escConn = nil end
            tween(backdrop, 0.16, { BackgroundTransparency = 1 })
            tween(modalScale, 0.16, { Scale = 0.92 }, Enum.EasingStyle.Quad)
            task.delay(0.18, function()
                if backdrop and backdrop.Parent then backdrop:Destroy() end
            end)
        end
        activeDialogClose = closeDialog

        if showCancel then
            local cancelBtn = create("TextButton", {
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.new(0.5, -5, 1, 0),
                BackgroundColor3 = Theme.SurfaceBg,
                BackgroundTransparency = 0.90,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 264,
                Parent = btnRow,
            })
            addCorner(cancelBtn, 9)
            addGlassRim(cancelBtn, 0.74, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
            create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = cancelTxt,
                TextColor3 = Theme.TextPrimary,
                TextSize = 13,
                ZIndex = 265,
                Parent = cancelBtn,
            })
            connect(cancelBtn.MouseEnter, function() tween(cancelBtn, 0.12, { BackgroundTransparency = 0.84 }) end)
            connect(cancelBtn.MouseLeave, function() tween(cancelBtn, 0.12, { BackgroundTransparency = 0.90 }) end)
            connect(cancelBtn.MouseButton1Click, function()
                closeDialog()
                safeCallback(dlgOpts.OnCancel)
            end)
        end

        local confirmBtn = create("TextButton", {
            Position = showCancel and UDim2.new(0.5, 5, 0, 0) or UDim2.fromScale(0, 0),
            Size = showCancel and UDim2.new(0.5, -5, 1, 0) or UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.04,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 264,
            Parent = btnRow,
        })
        addCorner(confirmBtn, 9)
        create("UIGradient", {
            Color = ColorSequence.new(accentDeep, accentCol),
            Parent = confirmBtn,
        })
        addStroke(confirmBtn, accentRim, 0.38, 1)
        create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = confirmTxt,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 13,
            ZIndex = 265,
            Parent = confirmBtn,
        })
        connect(confirmBtn.MouseEnter, function() tween(confirmBtn, 0.12, { BackgroundTransparency = 0 }) end)
        connect(confirmBtn.MouseLeave, function() tween(confirmBtn, 0.12, { BackgroundTransparency = 0.04 }) end)
        connect(confirmBtn.MouseButton1Click, function()
            closeDialog()
            safeCallback(dlgOpts.OnConfirm)
        end)

        connect(backdrop.MouseButton1Click, function()
            if showCancel then
                closeDialog()
                safeCallback(dlgOpts.OnCancel)
            end
        end)

        escConn = UserInputService.InputBegan:Connect(function(inp)
            if inp.KeyCode == Enum.KeyCode.Escape and showCancel then
                closeDialog()
                safeCallback(dlgOpts.OnCancel)
            end
        end)
        table.insert(Window.Connections, escConn)

        tween(backdrop, 0.18, { BackgroundTransparency = 0.44 })
        tween(modalScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Quint)

        return { Close = closeDialog }
    end

    ----------------------------------------------------------------------------
    -- Global Input Handling & Visibility
    ----------------------------------------------------------------------------
    function Window:SetVisible(state)
        closeActiveDropdown()
        Window.Visible = state
        BlurCtrl:SetActive(state and not Window.Minimized)
        if FloatingBtnWrap then
            FloatingBtnWrap.Visible = alwaysShowFloating or (not state)
        end
        if Window.Minimized and Window.MinimizeStyle == "Icon" then
            RootWrapper.Visible = false
            MiniIconWrap.Visible = state
            return
        end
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

    function Window:Unload()
        if Window.Destroyed then return end
        Window.Destroyed = true
        closeActiveDropdown()

        -- Stop all managed loops cleanly
        for _, lp in ipairs(Window.Loops) do
            pcall(function() lp.Stop() end)
        end
        Window.Loops = {}

        -- Always restore 3D rendering & FPS cap if AFK Eco mode was active
        if Window.AfkEnabled then
            Window.AfkEnabled = false
            pcall(function() RunService:Set3dRenderingEnabled(true) end)
            restoreFpsCap()
            if AfkEscConn then pcall(function() AfkEscConn:Disconnect() end); AfkEscConn = nil end
            if AfkSnowConn then pcall(function() AfkSnowConn:Disconnect() end); AfkSnowConn = nil end
        end

        BlurCtrl:Destroy()

        -- Disconnect all internal & user Maid connections
        for _, conn in ipairs(Window.Connections) do
            pcall(function() conn:Disconnect() end)
        end
        Window.Connections = {}

        -- Run all custom Maid tasks
        for _, taskObj in ipairs(Window.MaidTasks) do
            pcall(function()
                if type(taskObj) == "function" then
                    taskObj()
                elseif typeof(taskObj) == "RBXScriptConnection" then
                    taskObj:Disconnect()
                elseif typeof(taskObj) == "Instance" then
                    taskObj:Destroy()
                elseif type(taskObj) == "table" then
                    if type(taskObj.Destroy) == "function" then taskObj:Destroy()
                    elseif type(taskObj.Disconnect) == "function" then taskObj:Disconnect() end
                end
            end)
        end
        Window.MaidTasks = {}

        if registry[guiName] == Window then
            registry[guiName] = nil
        end
        if type(options.OnUnload) == "function" then
            safeCallback(options.OnUnload)
        end
        if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
    end
    Window.Destroy = Window.Unload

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

    -- Sidebar Category Separator / Header (Hub:AddSidebarCategory("GENERAL"))
    local sidebarOrder = 0
    local lastSidebarCategory = nil
    function Window:AddSidebarCategory(catTitle)
        catTitle = tostring(catTitle or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if #catTitle == 0 then return nil end
        sidebarOrder = sidebarOrder + 1
        lastSidebarCategory = catTitle

        local topGap = sidebarOrder == 1 and 0 or 7
        local catRow = create("Frame", {
            Name = "SidebarCategory_" .. catTitle,
            LayoutOrder = sidebarOrder,
            Size = UDim2.new(1, 0, 0, 18 + topGap),
            BackgroundTransparency = 1,
            ZIndex = 5,
            Parent = TabListScroll,
        })

        local lbl = create("TextLabel", {
            Position = UDim2.fromOffset(8, topGap),
            Size = UDim2.new(1, -16, 0, 16),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = catTitle:upper(),
            TextColor3 = Color3.fromRGB(100, 116, 139),
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
            Parent = catRow,
        })
        return catRow, lbl
    end
    Window.AddTabCategory = Window.AddSidebarCategory

    function Window:AddTab(tabOpts)
        tabOpts = type(tabOpts) == "string" and { Name = tabOpts } or (tabOpts or {})
        local tabName = tabOpts.Name or ("Tab " .. tostring(#Window.Tabs + 1))
        local tabIcon = tabOpts.Icon or "layers"
        local headerText = tabOpts.Header or tabOpts.Greeting or (#Window.Tabs == 0 and (options.Greeting or ("Welcome back, " .. displayName)) or tabName)

        if type(tabOpts.Category) == "string" and #tabOpts.Category > 0 and tabOpts.Category ~= lastSidebarCategory then
            Window:AddSidebarCategory(tabOpts.Category)
        end

        sidebarOrder = sidebarOrder + 1
        local tabBtn = create("TextButton", {
            Name = "Tab_" .. tabName,
            LayoutOrder = sidebarOrder,
            Size = UDim2.new(1, 0, 0, 35),
            BackgroundColor3 = Theme.AccentBright,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            ClipsDescendants = true,
            Text = "",
            ZIndex = 5,
            Parent = TabListScroll,
        })
        addCorner(tabBtn, 9)
        local tabStroke = addStroke(tabBtn, Theme.AccentBright, 1, 1)
        local tabStrokeGrad = create("UIGradient", {
            Rotation = 0,
            Color = ColorSequence.new(Theme.AccentBright, Color3.fromRGB(220, 232, 255)),
            Parent = tabStroke,
        })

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
            Size = UDim2.new(1, -60, 1, 0),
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

        -- Auto sidebar activity dot (glows blue whenever >= 1 toggle in this tab is ON)
        local actWrap = create("Frame", {
            Name = "ActivityDot",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(10, 10),
            BackgroundTransparency = 1,
            ZIndex = 6,
            Parent = tabBtn,
        })
        local actHalo = create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            Image = ASSETS.RadialGlow,
            ImageColor3 = Theme.AccentBright,
            ImageTransparency = 1,
            ZIndex = 6,
            Parent = actWrap,
        })
        local actCore = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Theme.AccentBright,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 7,
            Parent = actWrap,
        })
        create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = actCore })
        addCorner(actCore, 99)

        bindAccent(function(t)
            if tabBtn and tabBtn.Parent then tabBtn.BackgroundColor3 = t.AccentBright end
            if tabStroke and tabStroke.Parent then tabStroke.Color = t.AccentBright end
            if tabStrokeGrad and tabStrokeGrad.Parent then
                tabStrokeGrad.Color = ColorSequence.new(t.AccentBright, Color3.fromRGB(220, 232, 255))
            end
            if indGlow and indGlow.Parent then indGlow.ImageColor3 = t.Accent end
            if indicator and indicator.Parent then indicator.BackgroundColor3 = t.AccentBright end
            if actHalo and actHalo.Parent then actHalo.ImageColor3 = t.AccentBright end
            if actCore and actCore.Parent then actCore.BackgroundColor3 = t.AccentBright end
        end)

        local page, leftCol, rightCol, syncCanvas, fullStack = createBentoPage("Page_" .. tabName)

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
            FullStack = fullStack,
            LeftColumn = leftCol,
            RightColumn = rightCol,
            LeftCount = 0,
            RightCount = 0,
            Sections = {},
            _activeToggleCount = 0,
        }

        function Tab:_adjustActiveToggles(delta)
            Tab._activeToggleCount = math.max(0, Tab._activeToggleCount + delta)
            local hasActive = Tab._activeToggleCount > 0
            tween(actCore, 0.18, { BackgroundTransparency = hasActive and 0 or 1 })
            tween(actHalo, 0.18, { ImageTransparency = hasActive and 0.58 or 1 })
            if Window._refreshGlobalActivity then
                Window:_refreshGlobalActivity()
            end
        end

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
            playUiSound("tab")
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
            if side == "full" then
                fullStack.Visible = true
                targetCol, orderNum = fullStack, #fullStack:GetChildren() + 1
            elseif side == "left" then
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
            -- Luminous top-lit Liquid Glass rim (brighter top -> soft bottom so cards float & follow theme tint)
            local _, CardRimGrad = addGlassRim(Card, 0.68, 0.86, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
            bindAccent(function(t)
                if Card and Card.Parent then Card.BackgroundColor3 = t.CardBg end
                if CardRimGrad and CardRimGrad.Parent then
                    CardRimGrad.Color = ColorSequence.new(t.WindowBorderTop, t.WindowBorderBottom)
                end
            end)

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

            -- Apple Liquid Glass top reflection sheen inside the card (rounded 12px so corners never protrude!)
            local CardSheen = create("Frame", {
                Name = "CardSheen",
                Size = UDim2.new(1, 0, 0, 44),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = Card,
            })
            addCorner(CardSheen, 12)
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
            addPadding(CardContent, 12, 13, 12, 13)

            create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 7),
                Parent = CardContent,
            })

            local SectionHeaderRow = create("Frame", {
                Name = "SectionHeader",
                LayoutOrder = 0,
                Size = UDim2.new(1, 0, 0, 18),
                BackgroundTransparency = 1,
                ZIndex = 5,
                Parent = CardContent,
            })

            local SectionTitleGroup = create("Frame", {
                Size = UDim2.new(1, -86, 1, 0),
                BackgroundTransparency = 1,
                ZIndex = 5,
                Parent = SectionHeaderRow,
            })
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 6),
                Parent = SectionTitleGroup,
            })

            local SectionLiveDot = create("Frame", {
                Name = "LiveDot",
                LayoutOrder = 1,
                Size = UDim2.fromOffset(6, 6),
                BackgroundColor3 = Theme.Success,
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 6,
                Parent = SectionTitleGroup,
            })
            create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = SectionLiveDot })
            addCorner(SectionLiveDot, 99)

            create("TextLabel", {
                Name = "SectionTitle",
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 16),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = secTitle:upper(),
                TextColor3 = Theme.TextSection,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5,
                Parent = SectionTitleGroup,
            })

            local SectionHeaderActions = create("Frame", {
                Name = "HeaderActions",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(84, 20),
                BackgroundTransparency = 1,
                ZIndex = 6,
                Parent = SectionHeaderRow,
            })
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
                Parent = SectionHeaderActions,
            })

            local Section = {
                Title = secTitle,
                TabName = tabName,
                Card = Card,
                OriginColumn = targetCol,
                OriginOrder = orderNum,
                Items = {},
            }
            table.insert(Tab.Sections, Section)
            table.insert(allSections, Section)

            local function registerRow(name, row, tooltipText)
                table.insert(Section.Items, { Name = name, Row = row })
                if tooltipText then
                    attachTooltip(row, tooltipText)
                end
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
            -- Component 1: Enriched Toggle (Keybind + IgnoreStopAll + ⚙ Popover + Sidebar Dot)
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

                bindAccent(function(t)
                    if switchGrad and switchGrad.Parent then
                        switchGrad.Color = ColorSequence.new(t.AccentDeep, t.Accent)
                    end
                    if switchGlow and switchGlow.Parent then
                        switchGlow.ImageColor3 = t.Accent
                    end
                    if switchStroke and switchStroke.Parent and value then
                        switchStroke.Color = t.AccentBright
                    end
                end)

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
                local ToggleHandle = {
                    Name = name,
                    ShortName = opts.ShortName,
                    Value = value,
                    IgnoreStopAll = opts.IgnoreStopAll == true,
                    HideFromKeybindList = opts.HideFromKeybindList == true,
                    GetKey = function()
                        return keyHandle and keyHandle.Get() or nil
                    end,
                }

                if value then
                    Tab:_adjustActiveToggles(1)
                end

                function ToggleHandle:Set(newVal, silent)
                    newVal = newVal == true
                    if value == newVal then return end
                    value = newVal
                    ToggleHandle.Value = value
                    Tab:_adjustActiveToggles(value and 1 or -1)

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
                    ToggleHandle:_emit(value)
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

                -- Optional ⚙ Sub-Settings Mini-Popover builder (registers persistent Flags immediately!)
                local subDefs = {}
                local gearBtn = nil

                local function ensureGearButton()
                    if gearBtn then return end
                    leftMeta.Size = UDim2.new(1, -72, 1, 0)

                    gearBtn = create("TextButton", {
                        Name = "SubSettingsGear",
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -44, 0.5, 0),
                        Size = UDim2.fromOffset(20, 20),
                        BackgroundColor3 = Theme.SurfaceBg,
                        BackgroundTransparency = 1,
                        AutoButtonColor = false,
                        Text = "",
                        ZIndex = 6,
                        Parent = row,
                    })
                    addCorner(gearBtn, 5)
                    local gIco, setGColor = createIcon("settings", 13, Theme.TextMuted, gearBtn, 6)
                    gIco.AnchorPoint = Vector2.new(0.5, 0.5)
                    gIco.Position = UDim2.fromScale(0.5, 0.5)

                    connect(gearBtn.MouseEnter, function()
                        tween(gearBtn, 0.12, { BackgroundTransparency = 0.90 })
                        setGColor(Theme.TextPrimary, true)
                    end)
                    connect(gearBtn.MouseLeave, function()
                        tween(gearBtn, 0.12, { BackgroundTransparency = 1 })
                        setGColor(Theme.TextMuted, true)
                    end)

                    connect(gearBtn.MouseButton1Click, function()
                        local opened = openOverlayPopover(gearBtn, name .. " Settings", function(popParent)
                            for idx, def in ipairs(subDefs) do
                                if def.Kind == "toggle" then
                                    local r = create("Frame", {
                                        LayoutOrder = idx,
                                        Size = UDim2.new(1, 0, 0, 24),
                                        BackgroundTransparency = 1,
                                        ZIndex = 206,
                                        Parent = popParent,
                                    })
                                    create("TextLabel", {
                                        Size = UDim2.new(1, -42, 1, 0),
                                        BackgroundTransparency = 1,
                                        FontFace = Theme.FontSemiBold,
                                        Text = def.Opts.Name or "Option",
                                        TextColor3 = Theme.TextPrimary,
                                        TextSize = 12,
                                        TextXAlignment = Enum.TextXAlignment.Left,
                                        TextTruncate = Enum.TextTruncate.AtEnd,
                                        ZIndex = 206,
                                        Parent = r,
                                    })
                                    local v = def.Handle.Value == true
                                    local sb = create("TextButton", {
                                        AnchorPoint = Vector2.new(1, 0.5),
                                        Position = UDim2.new(1, 0, 0.5, 0),
                                        Size = UDim2.fromOffset(34, 18),
                                        BackgroundColor3 = v and Theme.Accent or Theme.ToggleOffBg,
                                        BackgroundTransparency = v and 0 or 0.30,
                                        AutoButtonColor = false,
                                        Text = "",
                                        ZIndex = 207,
                                        Parent = r,
                                    })
                                    addCorner(sb, 99)
                                    local sk = create("Frame", {
                                        AnchorPoint = Vector2.new(0, 0.5),
                                        Position = v and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                                        Size = UDim2.fromOffset(13, 13),
                                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                                        BorderSizePixel = 0,
                                        ZIndex = 208,
                                        Parent = sb,
                                    })
                                    addCorner(sk, 99)
                                    connect(sb.MouseButton1Click, function()
                                        local nv = not def.Handle.Value
                                        def.Handle:Set(nv)
                                        tween(sb, 0.14, { BackgroundColor3 = nv and Theme.Accent or Theme.ToggleOffBg, BackgroundTransparency = nv and 0 or 0.30 })
                                        tween(sk, 0.14, { Position = nv and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
                                    end)
                                elseif def.Kind == "slider" then
                                    local o = def.Opts
                                    local mn, mx = o.Min or 0, o.Max or 100
                                    local dec = o.Decimals or (o.Increment and o.Increment < 1 and 1 or 0)
                                    local suf = o.Suffix or ""
                                    local r = create("Frame", {
                                        LayoutOrder = idx,
                                        Size = UDim2.new(1, 0, 0, 36),
                                        BackgroundTransparency = 1,
                                        ZIndex = 206,
                                        Parent = popParent,
                                    })
                                    create("TextLabel", {
                                        Size = UDim2.new(1, -56, 0, 16),
                                        BackgroundTransparency = 1,
                                        FontFace = Theme.FontSemiBold,
                                        Text = o.Name or "Slider",
                                        TextColor3 = Theme.TextPrimary,
                                        TextSize = 12,
                                        TextXAlignment = Enum.TextXAlignment.Left,
                                        ZIndex = 206,
                                        Parent = r,
                                    })
                                    local function fmtSub(num)
                                        if o.SpecialValues and o.SpecialValues[num] ~= nil then
                                            return tostring(o.SpecialValues[num])
                                        end
                                        return formatNumber(num, dec) .. suf
                                    end
                                    local vl = create("TextLabel", {
                                        AnchorPoint = Vector2.new(1, 0),
                                        Position = UDim2.new(1, 0, 0, 0),
                                        Size = UDim2.fromOffset(54, 16),
                                        BackgroundTransparency = 1,
                                        FontFace = Theme.FontSemiBold,
                                        Text = fmtSub(def.Handle.Value),
                                        TextColor3 = Theme.TextValue,
                                        TextSize = 12,
                                        TextXAlignment = Enum.TextXAlignment.Right,
                                        ZIndex = 206,
                                        Parent = r,
                                    })
                                    local th = create("TextButton", {
                                        Position = UDim2.fromOffset(0, 18),
                                        Size = UDim2.new(1, 0, 0, 16),
                                        BackgroundTransparency = 1,
                                        Text = "",
                                        ZIndex = 207,
                                        Parent = r,
                                    })
                                    local tb = create("Frame", {
                                        AnchorPoint = Vector2.new(0, 0.5),
                                        Position = UDim2.fromScale(0, 0.5),
                                        Size = UDim2.new(1, 0, 0, 4),
                                        BackgroundColor3 = Theme.SliderTrack,
                                        BackgroundTransparency = 0.25,
                                        BorderSizePixel = 0,
                                        ZIndex = 207,
                                        Parent = th,
                                    })
                                    addCorner(tb, 99)
                                    local p0 = (mx > mn) and ((def.Handle.Value - mn) / (mx - mn)) or 0
                                    local tf = create("Frame", {
                                        Size = UDim2.new(p0, 0, 1, 0),
                                        BackgroundColor3 = Theme.Accent,
                                        BorderSizePixel = 0,
                                        ZIndex = 208,
                                        Parent = tb,
                                    })
                                    addCorner(tf, 99)
                                    local tm = create("Frame", {
                                        AnchorPoint = Vector2.new(0.5, 0.5),
                                        Position = UDim2.new(p0, 0, 0.5, 0),
                                        Size = UDim2.fromOffset(10, 10),
                                        BackgroundColor3 = Theme.SliderKnob,
                                        BorderSizePixel = 0,
                                        ZIndex = 209,
                                        Parent = tb,
                                    })
                                    addCorner(tm, 99)

                                    local draggingSub = false
                                    local function setSubX(x)
                                        local rel = math.clamp((x - tb.AbsolutePosition.X) / math.max(1, tb.AbsoluteSize.X), 0, 1)
                                        local raw = mn + (mx - mn) * rel
                                        if o.Increment and o.Increment > 0 then
                                            raw = math.floor(raw / o.Increment + 0.5) * o.Increment
                                        end
                                        def.Handle:Set(raw)
                                        local np = (mx > mn) and ((def.Handle.Value - mn) / (mx - mn)) or 0
                                        tf.Size = UDim2.new(np, 0, 1, 0)
                                        tm.Position = UDim2.new(np, 0, 0.5, 0)
                                        vl.Text = fmtSub(def.Handle.Value)
                                    end
                                    connect(th.InputBegan, function(inp)
                                        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                                            draggingSub = true
                                            setSubX(inp.Position.X)
                                            inp.Changed:Connect(function()
                                                if inp.UserInputState == Enum.UserInputState.End then draggingSub = false end
                                            end)
                                        end
                                    end)
                                    connect(UserInputService.InputChanged, function(inp)
                                        if draggingSub and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                                            setSubX(inp.Position.X)
                                        end
                                    end)
                                elseif def.Kind == "dropdown" then
                                    local o = def.Opts
                                    local list = o.Options or o.Items or {}
                                    local r = create("Frame", {
                                        LayoutOrder = idx,
                                        Size = UDim2.new(1, 0, 0, 26),
                                        BackgroundTransparency = 1,
                                        ZIndex = 206,
                                        Parent = popParent,
                                    })
                                    create("TextLabel", {
                                        Size = UDim2.new(0.5, -4, 1, 0),
                                        BackgroundTransparency = 1,
                                        FontFace = Theme.FontSemiBold,
                                        Text = o.Name or "Mode",
                                        TextColor3 = Theme.TextPrimary,
                                        TextSize = 12,
                                        TextXAlignment = Enum.TextXAlignment.Left,
                                        TextTruncate = Enum.TextTruncate.AtEnd,
                                        ZIndex = 206,
                                        Parent = r,
                                    })
                                    local cycBtn = create("TextButton", {
                                        AnchorPoint = Vector2.new(1, 0.5),
                                        Position = UDim2.new(1, 0, 0.5, 0),
                                        Size = UDim2.new(0.5, 0, 0, 22),
                                        BackgroundColor3 = Theme.SurfaceBg,
                                        BackgroundTransparency = 0.91,
                                        AutoButtonColor = false,
                                        FontFace = Theme.FontSemiBold,
                                        Text = tostring(def.Handle.Value or "None"),
                                        TextColor3 = Theme.TextPrimary,
                                        TextSize = 11,
                                        TextTruncate = Enum.TextTruncate.AtEnd,
                                        ZIndex = 207,
                                        Parent = r,
                                    })
                                    addCorner(cycBtn, 6)
                                    addStroke(cycBtn, Theme.Border, 0.80, 1)
                                    connect(cycBtn.MouseButton1Click, function()
                                        if #list == 0 then return end
                                        local curIdx = table.find(list, def.Handle.Value) or 0
                                        local nxt = list[(curIdx % #list) + 1]
                                        def.Handle:Set(nxt)
                                        cycBtn.Text = tostring(nxt)
                                    end)
                                elseif def.Kind == "label" then
                                    create("TextLabel", {
                                        LayoutOrder = idx,
                                        Size = UDim2.new(1, 0, 0, 0),
                                        AutomaticSize = Enum.AutomaticSize.Y,
                                        BackgroundTransparency = 1,
                                        FontFace = Theme.FontRegular,
                                        Text = tostring(def.Text or ""),
                                        TextColor3 = Theme.TextMuted,
                                        TextSize = 11,
                                        TextWrapped = true,
                                        TextXAlignment = Enum.TextXAlignment.Left,
                                        ZIndex = 206,
                                        Parent = popParent,
                                    })
                                end
                            end
                        end, 238, function()
                            tween(gIco, 0.18, { Rotation = 0 })
                        end)
                        if opened then
                            tween(gIco, 0.18, { Rotation = 60 })
                        end
                    end)
                end

                local SubBuilder = {}
                function SubBuilder:AddToggle(subOpts)
                    subOpts = subOpts or {}
                    ensureGearButton()
                    local sf = subOpts.Flag or (flag .. "_" .. (subOpts.Name or "SubToggle"))
                    local h = { Value = subOpts.Default == true }
                    function h:Get() return self.Value end
                    function h:Set(nv, silent)
                        nv = nv == true
                        if self.Value == nv then return end
                        self.Value = nv
                        if not silent then safeCallback(subOpts.Callback, nv) end
                        self:_emit(nv)
                    end
                    function h:Serialize() return self.Value end
                    function h:Deserialize(v) if type(v) == "boolean" then self:Set(v) end end
                    registerFlag(sf, h)
                    table.insert(subDefs, { Kind = "toggle", Opts = subOpts, Handle = h })
                    return h
                end

                function SubBuilder:AddSlider(subOpts)
                    subOpts = subOpts or {}
                    ensureGearButton()
                    local sf = subOpts.Flag or (flag .. "_" .. (subOpts.Name or "SubSlider"))
                    local mn, mx = subOpts.Min or 0, subOpts.Max or 100
                    local dec = subOpts.Decimals or (subOpts.Increment and subOpts.Increment < 1 and 1 or 0)
                    local defVal = math.clamp(roundNumber(subOpts.Default ~= nil and subOpts.Default or mn, dec), mn, mx)
                    local h = { Value = defVal }
                    function h:Get() return self.Value end
                    function h:Set(nv, silent)
                        local c = math.clamp(roundNumber(tonumber(nv) or mn, dec), mn, mx)
                        self.Value = c
                        if not silent then safeCallback(subOpts.Callback, c) end
                        self:_emit(c)
                    end
                    function h:Reset() self:Set(defVal) end
                    function h:Serialize() return self.Value end
                    function h:Deserialize(v) if type(v) == "number" then self:Set(v) end end
                    registerFlag(sf, h)
                    table.insert(subDefs, { Kind = "slider", Opts = subOpts, Handle = h })
                    return h
                end

                function SubBuilder:AddDropdown(subOpts)
                    subOpts = subOpts or {}
                    ensureGearButton()
                    local sf = subOpts.Flag or (flag .. "_" .. (subOpts.Name or "SubDropdown"))
                    local list = subOpts.Options or subOpts.Items or {}
                    local h = { Value = subOpts.Default ~= nil and subOpts.Default or list[1] or "None" }
                    function h:Get() return self.Value end
                    function h:Set(nv, silent)
                        self.Value = nv
                        if not silent then safeCallback(subOpts.Callback, nv) end
                        self:_emit(nv)
                    end
                    function h:SetValues(nl) subOpts.Options = nl or {} end
                    h.SetOptions = h.SetValues
                    function h:Serialize() return self.Value end
                    function h:Deserialize(v) self:Set(v) end
                    registerFlag(sf, h)
                    table.insert(subDefs, { Kind = "dropdown", Opts = subOpts, Handle = h })
                    return h
                end

                function SubBuilder:AddLabel(txt)
                    ensureGearButton()
                    table.insert(subDefs, { Kind = "label", Text = txt })
                end

                function ToggleHandle:AddSettings(builderFn)
                    ensureGearButton()
                    if type(builderFn) == "function" then
                        safeCallback(builderFn, SubBuilder)
                    end
                    return SubBuilder
                end
                ToggleHandle.AddPopover = ToggleHandle.AddSettings

                local initSettingsFn = opts.Settings or opts.Popover
                if type(initSettingsFn) == "function" then
                    ToggleHandle:AddSettings(initSettingsFn)
                end

                -- Optional inline Color Picker circle tucked left of the toggle switch (ideal for ESP/Visuals)
                local inlineColorHandle = nil
                local function attachInlineColorPicker(cpSpec)
                    if inlineColorHandle then return inlineColorHandle end
                    local cpOpts = typeof(cpSpec) == "Color3" and { Default = cpSpec } or (type(cpSpec) == "table" and cpSpec or {})
                    local cpFlag = cpOpts.Flag or (flag .. "_Color")
                    local rightOffset = gearBtn and -68 or -44
                    leftMeta.Size = UDim2.new(1, gearBtn and -94 or -70, 1, 0)

                    local swBtn = create("TextButton", {
                        Name = "InlineColorSwatch",
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, rightOffset, 0.5, 0),
                        Size = UDim2.fromOffset(18, 18),
                        BackgroundColor3 = typeof(cpOpts.Default) == "Color3" and cpOpts.Default or Theme.Accent,
                        BackgroundTransparency = 0,
                        AutoButtonColor = false,
                        Text = "",
                        ZIndex = 6,
                        Parent = row,
                    })
                    create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = swBtn })
                    addCorner(swBtn, 99)
                    local swStroke = addStroke(swBtn, Color3.fromRGB(255, 255, 255), 0.55, 1.2)

                    inlineColorHandle = createColorPickerController(cpOpts, name .. " Color", cpFlag, swBtn, swBtn, swStroke)
                    ToggleHandle.ColorPicker = inlineColorHandle
                    return inlineColorHandle
                end

                function ToggleHandle:AddColorPicker(cpSpec)
                    return attachInlineColorPicker(cpSpec)
                end

                if opts.ColorPicker ~= nil then
                    attachInlineColorPicker(opts.ColorPicker)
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
                    end, function(newKey)
                        if Window._refreshHudOverlays then Window:_refreshHudOverlays() end
                        safeCallback(opts.OnKeyChanged, newKey)
                    end)
                end

                if opts.Badge then
                    local badgeIcon = createIcon(opts.Badge == true and "crown" or tostring(opts.Badge), 13, Theme.TextSection, leftMeta, 6)
                    badgeIcon.LayoutOrder = 3
                end

                connect(switchBtn.MouseButton1Click, function()
                    playUiSound("toggle")
                    ToggleHandle:Set(not value)
                end)

                registerFlag(flag, ToggleHandle)
                table.insert(Window.Toggles, ToggleHandle)
                if Window._refreshHudOverlays then Window:_refreshHudOverlays() end
                registerRow(name, row, opts.Tooltip)
                return ToggleHandle
            end

            --------------------------------------------------------------------
            -- Component 1b: Managed Loop Toggle (Section:AddLoopToggle)
            --------------------------------------------------------------------
            function Section:AddLoopToggle(opts)
                opts = opts or {}
                local loopFn = opts.Loop or opts.OnStep or opts.Action
                local delaySpec = opts.Delay ~= nil and opts.Delay or (opts.Interval ~= nil and opts.Interval or 0.1)
                local tog = Section:AddToggle(opts)
                if type(loopFn) == "function" then
                    tog.Loop = Window:BindLoop(tog.Flag, delaySpec, loopFn, {
                        OnStart = opts.OnStart,
                        OnStop = opts.OnStop,
                        ErrorHandler = opts.ErrorHandler,
                    })
                end
                return tog
            end

            --------------------------------------------------------------------
            -- Component 2: Smart Slider (SpecialValues + Click-to-Type Keyboard Input + Reset)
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
                local specialValues = opts.SpecialValues
                local value = roundNumber(defaultVal, decimals)

                local function formatDisplay(num)
                    if type(specialValues) == "table" and specialValues[num] ~= nil then
                        return tostring(specialValues[num])
                    end
                    return formatNumber(num, decimals) .. suffix
                end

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

                -- Clickable TextBox value for exact keyboard entry (flush 6px left of ↺)
                local valueBox = create("TextBox", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -20, 0.5, 0),
                    Size = UDim2.fromOffset(48, 20),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = formatDisplay(value),
                    TextColor3 = Theme.TextValue,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    ClearTextOnFocus = false,
                    ZIndex = 6,
                    Parent = row,
                })
                addCorner(valueBox, 4)
                local valStroke = addStroke(valueBox, Theme.Accent, 1, 1)

                local trackHit = create("TextButton", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 102, 0.5, 0),
                    Size = UDim2.new(1, -174, 0, 20),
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
                local trackFillGrad = create("UIGradient", {
                    Color = ColorSequence.new(Theme.AccentDeep, Theme.AccentBright),
                    Parent = trackFill,
                })
                bindAccent(function(t)
                    if trackFillGrad and trackFillGrad.Parent then
                        trackFillGrad.Color = ColorSequence.new(t.AccentDeep, t.AccentBright)
                    end
                end)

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

                local SliderHandle = { Value = value }

                function SliderHandle:Set(newVal, silent)
                    local clamped = math.clamp(roundNumber(tonumber(newVal) or minVal, decimals), minVal, maxVal)
                    value = clamped
                    SliderHandle.Value = value
                    local pct = (maxVal > minVal) and ((value - minVal) / (maxVal - minVal)) or 0
                    trackFill.Size = UDim2.new(pct, 0, 1, 0)
                    thumb.Position = UDim2.new(pct, 0, 0.5, 0)
                    valueBox.Text = formatDisplay(value)
                    if not silent then safeCallback(opts.Callback, value) end
                    SliderHandle:_emit(value)
                end

                function SliderHandle:Get() return value end
                function SliderHandle:Reset() SliderHandle:Set(defaultVal) end
                function SliderHandle:Serialize() return value end
                function SliderHandle:Deserialize(v)
                    if type(v) == "number" then SliderHandle:Set(v) end
                end

                connect(valueBox.Focused, function()
                    valueBox.Text = formatNumber(value, decimals)
                    tween(valueBox, 0.12, { BackgroundTransparency = 0.90 })
                    tween(valStroke, 0.12, { Transparency = 0.35 })
                end)
                connect(valueBox.FocusLost, function()
                    tween(valueBox, 0.12, { BackgroundTransparency = 1 })
                    tween(valStroke, 0.12, { Transparency = 1 })
                    local parsed = tonumber(valueBox.Text)
                    if parsed then
                        SliderHandle:Set(parsed)
                    else
                        valueBox.Text = formatDisplay(value)
                    end
                end)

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

                registerFlag(flag, SliderHandle)
                registerRow(name, row, opts.Tooltip)
                return SliderHandle
            end

            --------------------------------------------------------------------
            -- Component 3: Advanced Dropdown (OnRefresh ↻, Searchable, Multi, :SetValues)
            --------------------------------------------------------------------
            function Section:AddDropdown(opts)
                opts = opts or {}
                local name = opts.Name or "Dropdown"
                local flag = opts.Flag or (secTitle .. "_" .. name)
                local items = opts.Options or opts.Items or opts.Values or {}
                local multi = opts.Multi == true
                local searchable = opts.Searchable == true
                local hasRefresh = type(opts.OnRefresh) == "function"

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
                    Size = UDim2.new(1, hasRefresh and -166 or -140, 1, 0),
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

                local rightOffset = hasRefresh and -26 or 0

                -- Compact auto-sized pill
                local trigger = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, rightOffset, 0.5, 0),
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
                    MaxSize = Vector2.new(hasRefresh and 132 or 152, 25),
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
                create("UISizeConstraint", { MaxSize = Vector2.new(hasRefresh and 96 or 116, 20), Parent = valLbl })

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

                local DropdownHandle = { Value = selected }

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
                    DropdownHandle.Value = selected
                    valLbl.Text = formatSelected()
                    if not silent then safeCallback(opts.Callback, selected) end
                    DropdownHandle:_emit(selected)
                end

                function DropdownHandle:Get() return selected end

                function DropdownHandle:SetValues(newList)
                    items = newList or {}
                    if not multi then
                        if not table.find(items, selected) then
                            selected = items[1] or "None"
                            DropdownHandle.Value = selected
                        end
                    end
                    valLbl.Text = formatSelected()
                end
                DropdownHandle.SetOptions = DropdownHandle.SetValues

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

                -- Optional inline ↻ Refresh button glued to the right of the dropdown
                if hasRefresh then
                    local refBtn = create("TextButton", {
                        Name = "RefreshBtn",
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, 0, 0.5, 0),
                        Size = UDim2.fromOffset(22, 25),
                        BackgroundColor3 = Theme.SurfaceBg,
                        BackgroundTransparency = Theme.SurfaceTransparency,
                        AutoButtonColor = false,
                        Text = "",
                        ZIndex = 6,
                        Parent = row,
                    })
                    addCorner(refBtn, 6)
                    local refStroke = addGlassRim(refBtn, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
                    local refIco, setRefColor = createIcon("refresh-cw", 12, Theme.TextSecondary, refBtn, 7)
                    refIco.AnchorPoint = Vector2.new(0.5, 0.5)
                    refIco.Position = UDim2.fromScale(0.5, 0.5)

                    connect(refBtn.MouseEnter, function()
                        tween(refBtn, 0.12, { BackgroundTransparency = Theme.SurfaceHoverTransparency })
                        tween(refStroke, 0.12, { Color = Theme.WindowBorderTop })
                        setRefColor(Color3.fromRGB(255, 255, 255), true)
                    end)
                    connect(refBtn.MouseLeave, function()
                        tween(refBtn, 0.12, { BackgroundTransparency = Theme.SurfaceTransparency })
                        tween(refStroke, 0.12, { Color = Color3.fromRGB(255, 255, 255) })
                        setRefColor(Theme.TextSecondary, true)
                    end)
                    connect(refBtn.MouseButton1Click, function()
                        refIco.Rotation = 0
                        tween(refIco, 0.36, { Rotation = 360 }, Enum.EasingStyle.Quint)
                        local ok, newValues = pcall(opts.OnRefresh, DropdownHandle)
                        if ok and type(newValues) == "table" then
                            DropdownHandle:SetValues(newValues)
                        elseif not ok then
                            warn("[GlassUI Dropdown OnRefresh Error] " .. tostring(newValues))
                        end
                    end)
                end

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
                                DropdownHandle.Value = selected
                                valLbl.Text = formatSelected()
                                safeCallback(opts.Callback, selected)
                                DropdownHandle:_emit(selected)
                            else
                                DropdownHandle:Set(picked)
                            end
                        end,
                        multi,
                        math.max(trigger.AbsoluteSize.X + 28, searchable and 176 or 144),
                        function() tween(chev, 0.16, { Rotation = 0 }) end,
                        searchable
                    )
                    if opened then
                        tween(chev, 0.16, { Rotation = 180 })
                    end
                end)

                registerFlag(flag, DropdownHandle)
                registerRow(name, row, opts.Tooltip)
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
                    local pGrad = create("UIGradient", {
                        Color = ColorSequence.new(Theme.AccentDeep, Theme.Accent),
                        Parent = btn,
                    })
                    local pStroke = addStroke(btn, Theme.AccentBright, 0.42, 1)
                    bindAccent(function(t)
                        if pGrad and pGrad.Parent then pGrad.Color = ColorSequence.new(t.AccentDeep, t.Accent) end
                        if pStroke and pStroke.Parent then pStroke.Color = t.AccentBright end
                    end)
                else
                    addGlassRim(btn, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
                end

                local btnInner = create("Frame", {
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
                    Padding = UDim.new(0, 7),
                    Parent = btnInner,
                })

                if opts.Icon then
                    local bIco = createIcon(opts.Icon, opts.IconSize or 15, opts.IconColor or Color3.fromRGB(255, 255, 255), btnInner, 8)
                    bIco.LayoutOrder = opts.IconRight and 2 or 1
                end

                local btnLabel = create("TextLabel", {
                    LayoutOrder = opts.IconRight and 1 or 2,
                    Size = UDim2.fromOffset(0, 20),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = name,
                    TextColor3 = Color3.fromRGB(255, 255, 255),
                    TextTransparency = 0,
                    TextSize = 13,
                    ZIndex = 8,
                    Parent = btnInner,
                })

                connect(btn.MouseEnter, function()
                    tween(btn, 0.12, { BackgroundTransparency = accentStyle and 0 or Theme.SurfaceHoverTransparency })
                end)
                connect(btn.MouseLeave, function()
                    tween(btn, 0.12, { BackgroundTransparency = accentStyle and 0.06 or Theme.SurfaceTransparency })
                end)
                connect(btn.MouseButton1Click, function()
                    playUiSound("click")
                    safeCallback(opts.Callback)
                end)

                registerRow(name, btn, opts.Tooltip)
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

                local InputHandle = { Value = value }
                function InputHandle:Set(newText, silent)
                    value = tostring(newText or "")
                    InputHandle.Value = value
                    box.Text = value
                    if not silent then safeCallback(opts.Callback, value) end
                    InputHandle:_emit(value)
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
                    InputHandle.Value = value
                    safeCallback(opts.Callback, value, enterPressed)
                    InputHandle:_emit(value)
                end)

                registerFlag(flag, InputHandle)
                registerRow(name, row, opts.Tooltip)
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

                local KeyHandle
                local kb = attachKeycap(holder, opts.Default or Enum.KeyCode.RightShift, function()
                    safeCallback(opts.Callback, KeyHandle.Value)
                end, function(newKey)
                    KeyHandle.Value = newKey
                    safeCallback(opts.OnChanged, newKey)
                    KeyHandle:_emit(newKey)
                end)

                KeyHandle = {
                    Value = kb.Get(),
                    Get = kb.Get,
                    Set = function(self, kc)
                        local norm = normalizeKeyCode(kc)
                        kb.Set(norm)
                        self.Value = norm
                        self:_emit(norm)
                    end,
                    Serialize = function()
                        local k = kb.Get()
                        return k and k.Name or nil
                    end,
                    Deserialize = function(self, v)
                        local norm = normalizeKeyCode(v)
                        kb.Set(norm)
                        self.Value = norm
                    end,
                }

                registerFlag(flag, KeyHandle)
                registerRow(name, row)
                return KeyHandle
            end

            --------------------------------------------------------------------
            -- Component 7: Live Stat Grid (:AddStatGrid) — 2 to 4 frosted tiles
            --------------------------------------------------------------------
            function Section:AddStatGrid(opts)
                opts = opts or {}
                local items = opts.Items or opts
                if type(items) ~= "table" then items = {} end
                local cols = math.clamp(opts.Columns or math.min(math.max(#items, 2), 4), 2, 4)

                local gridWrap = create("Frame", {
                    Name = "StatGrid",
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = CardContent,
                })

                local cellPad = 6
                local cellW = 1 / cols
                local cellOffset = math.floor((cols - 1) * cellPad / cols)

                create("UIGridLayout", {
                    CellSize = UDim2.new(cellW, -cellOffset, 0, 48),
                    CellPadding = UDim2.fromOffset(cellPad, cellPad),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = gridWrap,
                })

                local tilesById = {}
                local tilesByIdx = {}
                local searchKeys = {}

                for idx, item in ipairs(items) do
                    local id = item.Id or item.Key or item.Label or idx
                    local labelTxt = tostring(item.Label or id)
                    local valTxt = tostring(item.Value ~= nil and item.Value or "0")
                    table.insert(searchKeys, labelTxt)

                    local tile = create("Frame", {
                        Name = "StatTile_" .. tostring(id),
                        LayoutOrder = idx,
                        BackgroundColor3 = Color3.fromRGB(14, 21, 35),
                        BackgroundTransparency = 0.42,
                        ZIndex = 5,
                        Parent = gridWrap,
                    })
                    addCorner(tile, 8)
                    addStroke(tile, Theme.Border, 0.85, 1)

                    create("TextLabel", {
                        Position = UDim2.fromOffset(8, 6),
                        Size = UDim2.new(1, -16, 0, 13),
                        BackgroundTransparency = 1,
                        FontFace = Theme.FontSemiBold,
                        Text = labelTxt:upper(),
                        TextColor3 = Theme.TextMuted,
                        TextSize = 9,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 6,
                        Parent = tile,
                    })

                    local valLbl = create("TextLabel", {
                        Position = UDim2.fromOffset(8, 21),
                        Size = UDim2.new(1, -16, 0, 20),
                        BackgroundTransparency = 1,
                        FontFace = Theme.FontBold,
                        Text = valTxt,
                        TextColor3 = item.Color or Theme.TextValue,
                        TextSize = 14,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 6,
                        Parent = tile,
                    })

                    local tileHandle = { Value = valTxt }
                    function tileHandle:Set(newVal, newColor)
                        self.Value = tostring(newVal)
                        valLbl.Text = self.Value
                        if newColor then valLbl.TextColor3 = newColor end
                    end
                    function tileHandle:Get() return self.Value end

                    tilesById[id] = tileHandle
                    tilesById[labelTxt] = tileHandle
                    tilesByIdx[idx] = tileHandle
                end

                local GridHandle = { Tiles = tilesById }
                function GridHandle:Set(keyOrIdx, newVal, newColor)
                    local t = tilesById[keyOrIdx] or tilesByIdx[keyOrIdx]
                    if t then t:Set(newVal, newColor) end
                end
                function GridHandle:Get(keyOrIdx)
                    local t = tilesById[keyOrIdx] or tilesByIdx[keyOrIdx]
                    return t and t:Get() or nil
                end
                function GridHandle:SetAll(map)
                    if type(map) ~= "table" then return end
                    for k, v in pairs(map) do
                        GridHandle:Set(k, v)
                    end
                end

                registerRow(table.concat(searchKeys, " "), gridWrap)
                return GridHandle
            end

            --------------------------------------------------------------------
            -- Component 8: Colored Status Badge (:AddStatusBadge)
            --------------------------------------------------------------------
            function Section:AddStatusBadge(opts)
                opts = opts or {}
                local labelTxt = opts.Label or opts.Name or "Status"
                local statusTxt = opts.Status or opts.Text or "Idle"
                local stateName = (opts.State or opts.Type or "idle"):lower()

                local stateColors = {
                    active  = Theme.Success,
                    running = Theme.Success,
                    online  = Theme.Success,
                    success = Theme.Success,
                    pause   = Theme.Warning,
                    paused  = Theme.Warning,
                    warning = Theme.Warning,
                    alert   = Theme.Warning,
                    alerte  = Theme.Warning,
                    error   = Theme.Danger,
                    stopped = Theme.Danger,
                    danger  = Theme.Danger,
                    info    = Theme.AccentBright,
                    idle    = Theme.TextMuted,
                }

                local row = create("Frame", {
                    Name = "StatusBadge_" .. labelTxt,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = CardContent,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -110, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = labelTxt,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = row,
                })

                local initCol = stateColors[stateName] or Theme.TextMuted

                local pill = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(0, 22),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = initCol,
                    BackgroundTransparency = 0.84,
                    ZIndex = 6,
                    Parent = row,
                })
                addCorner(pill, 99)
                local pillStroke = addStroke(pill, initCol, 0.52, 1)
                addPadding(pill, 0, 10, 0, 8)
                create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 6),
                    Parent = pill,
                })

                local dot = create("Frame", {
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(6, 6),
                    BackgroundColor3 = initCol,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                    Parent = pill,
                })
                create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = dot })
                addCorner(dot, 99)

                local pillLbl = create("TextLabel", {
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(0, 16),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = tostring(statusTxt),
                    TextColor3 = initCol,
                    TextSize = 11,
                    ZIndex = 7,
                    Parent = pill,
                })

                local BadgeHandle = { Status = statusTxt, State = stateName }
                function BadgeHandle:Set(newText, newState)
                    self.Status = tostring(newText or self.Status)
                    pillLbl.Text = self.Status
                    if newState then
                        local col = (typeof(newState) == "Color3") and newState or (stateColors[tostring(newState):lower()] or Theme.TextMuted)
                        self.State = newState
                        tween(pill, 0.16, { BackgroundColor3 = col })
                        tween(pillStroke, 0.16, { Color = col })
                        tween(dot, 0.16, { BackgroundColor3 = col })
                        tween(pillLbl, 0.16, { TextColor3 = col })
                    end
                end
                function BadgeHandle:Get() return self.Status, self.State end

                registerRow(labelTxt .. " " .. tostring(statusTxt), row)
                return BadgeHandle
            end

            --------------------------------------------------------------------
            -- Component 9: Label / Info Row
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

            --------------------------------------------------------------------
            -- Component 10: Liquid Glass Color Picker (:AddColorPicker)
            --------------------------------------------------------------------
            function Section:AddColorPicker(opts)
                opts = opts or {}
                local name = opts.Name or "Color"
                local flag = opts.Flag or (secTitle .. "_" .. name)

                local row = create("Frame", {
                    Name = "ColorPicker_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = CardContent,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -46, 1, 0),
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

                local swatchShell = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(34, 19),
                    BackgroundColor3 = Color3.fromRGB(22, 30, 44),
                    BackgroundTransparency = 0.25,
                    AutoButtonColor = false,
                    ClipsDescendants = true,
                    Text = "",
                    ZIndex = 6,
                    Parent = row,
                })
                addCorner(swatchShell, 6)
                local swStroke = addStroke(swatchShell, Color3.fromRGB(255, 255, 255), 0.62, 1)

                local swatchFill = create("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = typeof(opts.Default) == "Color3" and opts.Default or Theme.Accent,
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    ZIndex = 6,
                    Parent = swatchShell,
                })
                addCorner(swatchFill, 6)

                local ColorHandle = createColorPickerController(opts, name, flag, swatchShell, swatchFill, swStroke)
                registerRow(name, row, opts.Tooltip)
                return ColorHandle
            end

            --------------------------------------------------------------------
            -- Component 11: Auto-Updating Player Selector (:AddPlayerDropdown)
            --------------------------------------------------------------------
            function Section:AddPlayerDropdown(opts)
                opts = opts or {}
                local name = opts.Name or "Target player"
                local flag = opts.Flag or (secTitle .. "_" .. name)
                local excludeLocal = opts.ExcludeLocalPlayer ~= false
                local multi = opts.Multi == true
                local searchable = opts.Searchable ~= false
                local showDisplay = opts.ShowDisplayName ~= false
                local clearOnLeave = opts.ClearOnLeave ~= false

                local selectedMap = {}   -- userName -> true (multi)
                local selectedName = nil -- string (single)

                local function getPlayerList()
                    local list = {}
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if (not excludeLocal) or (plr ~= LocalPlayer) then
                            table.insert(list, plr)
                        end
                    end
                    table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
                    return list
                end

                local function findPlayerByName(uname)
                    if not uname then return nil end
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr.Name == uname then return plr end
                    end
                    return nil
                end

                local function getHeadshotUrl(userId)
                    return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId or 1) .. "&w=60&h=60"
                end

                local row = create("Frame", {
                    Name = "PlayerDropdown_" .. name,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 27),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = CardContent,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -142, 1, 0),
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

                local triggerBtn = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(136, 24),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = Theme.SurfaceTransparency,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 6,
                    Parent = row,
                })
                addCorner(triggerBtn, 7)
                local trigStroke = addGlassRim(triggerBtn, 0.74, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

                local miniAvatar = create("ImageLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 5, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundColor3 = Color3.fromRGB(28, 38, 56),
                    BackgroundTransparency = 0,
                    ScaleType = Enum.ScaleType.Crop,
                    Visible = false,
                    ZIndex = 7,
                    Parent = triggerBtn,
                })
                addCorner(miniAvatar, 99)

                local valLbl = create("TextLabel", {
                    Position = UDim2.fromOffset(8, 0),
                    Size = UDim2.new(1, -28, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = "Select player...",
                    TextColor3 = Theme.TextMuted,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 7,
                    Parent = triggerBtn,
                })

                local chev = createIcon("chevron-down", 12, Theme.TextSecondary, triggerBtn, 7)
                chev.AnchorPoint = Vector2.new(1, 0.5)
                chev.Position = UDim2.new(1, -7, 0.5, 0)

                local PlayerHandle = { Value = multi and {} or nil }

                local function resolveValue()
                    if multi then
                        local arr = {}
                        for _, plr in ipairs(getPlayerList()) do
                            if selectedMap[plr.Name] then table.insert(arr, plr) end
                        end
                        return arr
                    else
                        return findPlayerByName(selectedName)
                    end
                end

                local function syncTriggerVisual()
                    if multi then
                        local picked = resolveValue()
                        PlayerHandle.Value = picked
                        miniAvatar.Visible = false
                        valLbl.Position = UDim2.fromOffset(8, 0)
                        valLbl.Size = UDim2.new(1, -28, 1, 0)
                        if #picked == 0 then
                            valLbl.Text = "Select players..."
                            valLbl.TextColor3 = Theme.TextMuted
                        elseif #picked == 1 then
                            miniAvatar.Image = getHeadshotUrl(picked[1].UserId)
                            miniAvatar.Visible = true
                            valLbl.Position = UDim2.fromOffset(25, 0)
                            valLbl.Size = UDim2.new(1, -44, 1, 0)
                            valLbl.Text = showDisplay and picked[1].DisplayName or picked[1].Name
                            valLbl.TextColor3 = Theme.TextPrimary
                        else
                            valLbl.Text = tostring(#picked) .. " players"
                            valLbl.TextColor3 = Theme.TextPrimary
                        end
                    else
                        local plr = findPlayerByName(selectedName)
                        PlayerHandle.Value = plr
                        if plr then
                            miniAvatar.Image = getHeadshotUrl(plr.UserId)
                            miniAvatar.Visible = true
                            valLbl.Position = UDim2.fromOffset(25, 0)
                            valLbl.Size = UDim2.new(1, -44, 1, 0)
                            valLbl.Text = showDisplay and plr.DisplayName or plr.Name
                            valLbl.TextColor3 = Theme.TextPrimary
                        else
                            miniAvatar.Visible = false
                            valLbl.Position = UDim2.fromOffset(8, 0)
                            valLbl.Size = UDim2.new(1, -28, 1, 0)
                            valLbl.Text = "Select player..."
                            valLbl.TextColor3 = Theme.TextMuted
                        end
                    end
                end

                local activePopupRebuild = nil

                function PlayerHandle:Set(val, silent)
                    if multi then
                        selectedMap = {}
                        if type(val) == "table" then
                            for _, item in ipairs(val) do
                                local uname = typeof(item) == "Instance" and item.Name or tostring(item)
                                selectedMap[uname] = true
                            end
                        end
                    else
                        if val == nil then
                            selectedName = nil
                        else
                            selectedName = typeof(val) == "Instance" and val.Name or tostring(val)
                        end
                    end
                    syncTriggerVisual()
                    if activePopupRebuild then pcall(activePopupRebuild) end
                    if not silent then safeCallback(opts.Callback, PlayerHandle.Value) end
                    PlayerHandle:_emit(PlayerHandle.Value)
                end

                function PlayerHandle:Get() return PlayerHandle.Value end
                function PlayerHandle:GetName()
                    if multi then
                        local names = {}
                        for _, p in ipairs(PlayerHandle.Value) do table.insert(names, p.Name) end
                        return names
                    end
                    return selectedName
                end
                function PlayerHandle:Refresh()
                    syncTriggerVisual()
                    if activePopupRebuild then pcall(activePopupRebuild) end
                end
                function PlayerHandle:Serialize()
                    return PlayerHandle:GetName()
                end
                function PlayerHandle:Deserialize(v)
                    PlayerHandle:Set(v)
                end

                -- Auto-update when players join or leave the server
                connect(Players.PlayerAdded, function()
                    if activePopupRebuild then pcall(activePopupRebuild) end
                end)
                connect(Players.PlayerRemoving, function(leavingPlr)
                    local changed = false
                    if multi then
                        if clearOnLeave and selectedMap[leavingPlr.Name] then
                            selectedMap[leavingPlr.Name] = nil
                            changed = true
                        end
                    else
                        if clearOnLeave and selectedName == leavingPlr.Name then
                            selectedName = nil
                            changed = true
                        end
                    end
                    syncTriggerVisual()
                    if changed then
                        safeCallback(opts.Callback, PlayerHandle.Value)
                        PlayerHandle:_emit(PlayerHandle.Value)
                    end
                    if activePopupRebuild then pcall(activePopupRebuild) end
                end)

                connect(triggerBtn.MouseEnter, function()
                    tween(triggerBtn, 0.12, { BackgroundTransparency = Theme.SurfaceHoverTransparency })
                    tween(trigStroke, 0.12, { Color = Theme.WindowBorderTop })
                end)
                connect(triggerBtn.MouseLeave, function()
                    tween(triggerBtn, 0.12, { BackgroundTransparency = Theme.SurfaceTransparency })
                    tween(trigStroke, 0.12, { Color = Color3.fromRGB(255, 255, 255) })
                end)

                connect(triggerBtn.MouseButton1Click, function()
                    local opened = openOverlayPopover(triggerBtn, name, function(popParent)
                        local filterQuery = ""
                        if searchable then
                            local sWrap = create("Frame", {
                                LayoutOrder = 1,
                                Size = UDim2.new(1, 0, 0, 26),
                                BackgroundColor3 = Theme.SurfaceBg,
                                BackgroundTransparency = 0.88,
                                ZIndex = 207,
                                Parent = popParent,
                            })
                            addCorner(sWrap, 7)
                            addStroke(sWrap, Theme.Border, 0.78, 1)
                            local sIco = createIcon("search", 12, Theme.TextMuted, sWrap, 208)
                            sIco.AnchorPoint = Vector2.new(0, 0.5)
                            sIco.Position = UDim2.new(0, 8, 0.5, 0)
                            local sBox = create("TextBox", {
                                Position = UDim2.fromOffset(25, 0),
                                Size = UDim2.new(1, -30, 1, 0),
                                BackgroundTransparency = 1,
                                FontFace = Theme.FontRegular,
                                PlaceholderText = "Search players...",
                                PlaceholderColor3 = Theme.TextMuted,
                                Text = "",
                                TextColor3 = Theme.TextPrimary,
                                TextSize = 12,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                ClearTextOnFocus = false,
                                ZIndex = 208,
                                Parent = sWrap,
                            })
                            connect(sBox:GetPropertyChangedSignal("Text"), function()
                                filterQuery = sBox.Text:gsub("^%s+", ""):gsub("%s+$", ""):lower()
                                if activePopupRebuild then activePopupRebuild() end
                            end)
                        end

                        local listScroll = create("ScrollingFrame", {
                            LayoutOrder = 2,
                            Size = UDim2.new(1, 0, 0, 168),
                            BackgroundTransparency = 1,
                            BorderSizePixel = 0,
                            ScrollBarThickness = 2,
                            ScrollBarImageColor3 = Theme.Accent,
                            CanvasSize = UDim2.fromOffset(0, 0),
                            ClipsDescendants = true,
                            ZIndex = 207,
                            Parent = popParent,
                        })
                        local listLayout = create("UIListLayout", {
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Padding = UDim.new(0, 3),
                            Parent = listScroll,
                        })

                        local function rebuildRows()
                            if not listScroll or not listScroll.Parent then return end
                            for _, ch in ipairs(listScroll:GetChildren()) do
                                if ch:IsA("GuiObject") then ch:Destroy() end
                            end
                            local players = getPlayerList()
                            local count = 0
                            for idx, plr in ipairs(players) do
                                local match = (filterQuery == "")
                                    or plr.Name:lower():find(filterQuery, 1, true)
                                    or plr.DisplayName:lower():find(filterQuery, 1, true)
                                if match then
                                    count = count + 1
                                    local isSel = multi and (selectedMap[plr.Name] == true) or (selectedName == plr.Name)
                                    local pRow = create("TextButton", {
                                        LayoutOrder = idx,
                                        Size = UDim2.new(1, -4, 0, 32),
                                        BackgroundColor3 = Theme.Accent,
                                        BackgroundTransparency = isSel and 0.80 or 1,
                                        AutoButtonColor = false,
                                        Text = "",
                                        ZIndex = 208,
                                        Parent = listScroll,
                                    })
                                    addCorner(pRow, 7)

                                    local av = create("ImageLabel", {
                                        AnchorPoint = Vector2.new(0, 0.5),
                                        Position = UDim2.new(0, 6, 0.5, 0),
                                        Size = UDim2.fromOffset(22, 22),
                                        BackgroundColor3 = Color3.fromRGB(28, 38, 56),
                                        Image = getHeadshotUrl(plr.UserId),
                                        ScaleType = Enum.ScaleType.Crop,
                                        ZIndex = 209,
                                        Parent = pRow,
                                    })
                                    addCorner(av, 99)
                                    addStroke(av, Theme.Border, 0.72, 1)

                                    create("TextLabel", {
                                        Position = UDim2.fromOffset(34, 3),
                                        Size = UDim2.new(1, -56, 0, 14),
                                        BackgroundTransparency = 1,
                                        FontFace = Theme.FontSemiBold,
                                        Text = plr.DisplayName,
                                        TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Theme.TextPrimary,
                                        TextSize = 12,
                                        TextXAlignment = Enum.TextXAlignment.Left,
                                        TextTruncate = Enum.TextTruncate.AtEnd,
                                        ZIndex = 209,
                                        Parent = pRow,
                                    })
                                    create("TextLabel", {
                                        Position = UDim2.fromOffset(34, 16),
                                        Size = UDim2.new(1, -56, 0, 12),
                                        BackgroundTransparency = 1,
                                        FontFace = Theme.FontRegular,
                                        Text = "@" .. plr.Name,
                                        TextColor3 = Theme.TextMuted,
                                        TextSize = 10,
                                        TextXAlignment = Enum.TextXAlignment.Left,
                                        TextTruncate = Enum.TextTruncate.AtEnd,
                                        ZIndex = 209,
                                        Parent = pRow,
                                    })

                                    local ck = createIcon("check", 13, Theme.AccentBright, pRow, 209)
                                    ck.AnchorPoint = Vector2.new(1, 0.5)
                                    ck.Position = UDim2.new(1, -8, 0.5, 0)
                                    ck.Visible = isSel

                                    connect(pRow.MouseEnter, function()
                                        if not isSel then tween(pRow, 0.10, { BackgroundTransparency = 0.90 }) end
                                    end)
                                    connect(pRow.MouseLeave, function()
                                        if not isSel then tween(pRow, 0.10, { BackgroundTransparency = 1 }) end
                                    end)
                                    connect(pRow.MouseButton1Click, function()
                                        if multi then
                                            selectedMap[plr.Name] = not selectedMap[plr.Name] or nil
                                            syncTriggerVisual()
                                            safeCallback(opts.Callback, PlayerHandle.Value)
                                            PlayerHandle:_emit(PlayerHandle.Value)
                                            rebuildRows()
                                        else
                                            PlayerHandle:Set(plr)
                                            closeActiveDropdown()
                                        end
                                    end)
                                end
                            end

                            if count == 0 then
                                create("TextLabel", {
                                    Size = UDim2.new(1, 0, 0, 28),
                                    BackgroundTransparency = 1,
                                    FontFace = Theme.FontMedium,
                                    Text = "No players found",
                                    TextColor3 = Theme.TextMuted,
                                    TextSize = 12,
                                    ZIndex = 208,
                                    Parent = listScroll,
                                })
                            end
                            local contentH = math.max(32, listLayout.AbsoluteContentSize.Y + 4)
                            listScroll.Size = UDim2.new(1, 0, 0, math.min(182, contentH))
                            listScroll.CanvasSize = UDim2.fromOffset(0, contentH)
                        end

                        activePopupRebuild = rebuildRows
                        rebuildRows()
                    end, 228, function()
                        activePopupRebuild = nil
                        tween(chev, 0.16, { Rotation = 0 })
                    end)
                    if opened then
                        tween(chev, 0.16, { Rotation = 180 })
                    end
                end)

                if opts.Default ~= nil then
                    PlayerHandle:Set(opts.Default, true)
                else
                    syncTriggerVisual()
                end

                registerFlag(flag, PlayerHandle)
                registerRow(name, row, opts.Tooltip)
                return PlayerHandle
            end

            --------------------------------------------------------------------
            -- Component 12: Luminous Progress Bar (:AddProgressBar)
            --------------------------------------------------------------------
            function Section:AddProgressBar(opts)
                opts = opts or {}
                local labelTxt = opts.Name or opts.Label or "Progress"
                local minVal = tonumber(opts.Min) or 0
                local maxVal = tonumber(opts.Max) or 100
                local curVal = math.clamp(tonumber(opts.Value) or minVal, minVal, maxVal)
                local suffix = opts.Suffix ~= nil and opts.Suffix or "%"
                local customRight = opts.RightText or opts.ValueText
                local barColStart = typeof(opts.Color) == "Color3" and opts.Color or Theme.AccentDeep
                local barColEnd = typeof(opts.ColorEnd) == "Color3" and opts.ColorEnd
                    or (typeof(opts.Color) == "Color3" and opts.Color or Theme.AccentBright)

                local row = create("Frame", {
                    Name = "ProgressBar_" .. labelTxt,
                    LayoutOrder = #Section.Items + 1,
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = CardContent,
                })

                local leftLbl = create("TextLabel", {
                    Position = UDim2.fromOffset(0, 0),
                    Size = UDim2.new(0.65, 0, 0, 16),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = labelTxt,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = row,
                })

                local rightLbl = create("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0.45, 0, 0, 16),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = "",
                    TextColor3 = Theme.TextValue,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = row,
                })

                local track = create("Frame", {
                    Position = UDim2.fromOffset(0, 21),
                    Size = UDim2.new(1, 0, 0, opts.Height or 7),
                    BackgroundColor3 = Theme.SliderTrack,
                    BackgroundTransparency = 0.25,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    ZIndex = 5,
                    Parent = row,
                })
                addCorner(track, 99)
                addStroke(track, Theme.Border, 0.84, 1)

                local fill = create("Frame", {
                    Size = UDim2.fromScale(0, 1),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0,
                    ZIndex = 6,
                    Parent = track,
                })
                addCorner(fill, 99)
                local fillGrad = create("UIGradient", {
                    Rotation = 0,
                    Color = ColorSequence.new(barColStart, barColEnd),
                    Parent = fill,
                })
                if typeof(opts.Color) ~= "Color3" then
                    bindAccent(function(t)
                        if fillGrad and fillGrad.Parent then
                            fillGrad.Color = ColorSequence.new(t.AccentDeep, t.AccentBright)
                        end
                    end)
                end

                local ProgressHandle = { Value = curVal, Percent = 0 }

                local function applyProgress(val, rightOverride, newCol, instant)
                    curVal = math.clamp(tonumber(val) or minVal, minVal, maxVal)
                    local pct = (maxVal > minVal) and ((curVal - minVal) / (maxVal - minVal)) or 0
                    ProgressHandle.Value = curVal
                    ProgressHandle.Percent = pct

                    if typeof(newCol) == "Color3" then
                        fillGrad.Color = ColorSequence.new(newCol, newCol)
                    end
                    if rightOverride ~= nil then
                        customRight = rightOverride
                    end
                    if customRight ~= nil then
                        rightLbl.Text = tostring(customRight)
                    elseif suffix == "%" then
                        rightLbl.Text = tostring(math.floor(pct * 100 + 0.5)) .. "%"
                    else
                        rightLbl.Text = formatNumber(curVal, opts.Decimals or 0) .. suffix
                    end

                    if instant then
                        fill.Size = UDim2.fromScale(pct, 1)
                    else
                        tween(fill, 0.22, { Size = UDim2.fromScale(pct, 1) }, Enum.EasingStyle.Quint)
                    end
                end

                function ProgressHandle:Set(newVal, rightText, newColor)
                    applyProgress(newVal, rightText, newColor, false)
                end
                function ProgressHandle:SetLabel(newLbl)
                    leftLbl.Text = tostring(newLbl or "")
                end
                function ProgressHandle:SetRange(newMin, newMax)
                    minVal = tonumber(newMin) or minVal
                    maxVal = tonumber(newMax) or maxVal
                    applyProgress(curVal, nil, nil, false)
                end
                function ProgressHandle:Get()
                    return curVal, ProgressHandle.Percent
                end

                applyProgress(curVal, customRight, nil, true)
                registerRow(labelTxt, row, opts.Tooltip)
                return ProgressHandle
            end

            --------------------------------------------------------------------
            -- Component 13: Modern Live Activity Console (:AddLogViewer)
            --   • Actions promoted into Section Header + Pulsing Green Live Dot
            --   • Aligned monospace timestamps + fixed-width tinted level badges
            --   • RichText key-value highlights, hover + click-to-copy per line
            --   • Colored filter dots + alert counters, anti-spam dedup (×N)
            --   • Smart auto-scroll pause + floating "↓ New logs" pill + Ring Buffer
            --------------------------------------------------------------------
            local function buildLogViewerInto(parentContainer, lvOpts, orderIndex)
                lvOpts = lvOpts or {}
                local lvHeight = lvOpts.Height or 154
                local maxLines = math.clamp(lvOpts.MaxLines or 160, 20, 200)
                local showTime = lvOpts.ShowTimestamps ~= false
                local autoScrollEnabled = lvOpts.AutoScroll ~= false
                local filterable = lvOpts.Filterable ~= false

                local levelMeta = {
                    INFO    = { Tag = "INFO", Hex = "#38BDF8", Color = Color3.fromRGB(56, 189, 248) },
                    DROP    = { Tag = "DROP", Hex = "#34D399", Color = Color3.fromRGB(52, 211, 153) },
                    SUCCESS = { Tag = "OK",   Hex = "#34D399", Color = Color3.fromRGB(52, 211, 153) },
                    OK      = { Tag = "OK",   Hex = "#34D399", Color = Color3.fromRGB(52, 211, 153) },
                    WARN    = { Tag = "WARN", Hex = "#FBBF24", Color = Color3.fromRGB(251, 191, 36) },
                    WARNING = { Tag = "WARN", Hex = "#FBBF24", Color = Color3.fromRGB(251, 191, 36) },
                    ERR     = { Tag = "ERR",  Hex = "#F87171", Color = Color3.fromRGB(248, 113, 113) },
                    ERROR   = { Tag = "ERR",  Hex = "#F87171", Color = Color3.fromRGB(248, 113, 113) },
                    SYSTEM  = { Tag = "SYS",  Hex = "#A78BFA", Color = Color3.fromRGB(167, 139, 250) },
                }

                local function escapeRich(s)
                    return tostring(s or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
                end

                local function formatHighlightedMsg(rawText, normLvl)
                    local s = escapeRich(rawText)
                    -- Highlight (+250 XP) / (+120 coins) in soft emerald
                    s = s:gsub("(%b())", function(par)
                        if par:find("%+") then
                            return '<font color="#34D399"><b>' .. par .. '</b></font>'
                        end
                        return par
                    end)
                    -- Highlight percentages (e.g. 78%) in warm amber
                    s = s:gsub("(%d+%%)", '<font color="#FBBF24"><b>%1</b></font>')
                    -- Highlight #numbers (e.g. #12) in soft sky blue
                    s = s:gsub("(#%d+)", '<font color="#7DD3FC">%1</font>')
                    -- On DROP logs, gently highlight named item right after Obtained/Dropped/Hatched
                    if normLvl == "DROP" then
                        s = s:gsub("^(Obtained )([^<%(]+)", '%1<font color="#6EE7B7"><b>%2</b></font>')
                        s = s:gsub("^(Dropped )([^<%(]+)", '%1<font color="#6EE7B7"><b>%2</b></font>')
                        s = s:gsub("^(Hatched )([^<%(]+)", '%1<font color="#6EE7B7"><b>%2</b></font>')
                    end
                    return s
                end

                -- Activate pulsing green Live dot in the Section Header row
                SectionLiveDot.Visible = true
                task.spawn(function()
                    local dim = false
                    while not Window.Destroyed and SectionLiveDot and SectionLiveDot.Parent do
                        dim = not dim
                        tween(SectionLiveDot, 0.9, { BackgroundTransparency = dim and 0.58 or 0 })
                        task.wait(0.95)
                    end
                end)

                -- Clean recessed dark console surface (NO heavy box-in-a-box outer border, NO protruding corners!)
                local shell = create("Frame", {
                    Name = "LogViewer",
                    LayoutOrder = orderIndex,
                    Size = UDim2.new(1, 0, 0, lvHeight),
                    BackgroundColor3 = Color3.fromRGB(8, 12, 22),
                    BackgroundTransparency = 0.44,
                    ClipsDescendants = true,
                    ZIndex = 5,
                    Parent = parentContainer,
                })
                addCorner(shell, 9)

                local activeFilter = "ALL"
                local filterBtns = {}
                local levelCounts = { INFO = 0, DROP = 0, WARN = 0, ERR = 0 }
                local entries = {} -- { Row, TimeLbl, BadgeLbl, MsgLbl, CountPill, CountLbl, Count, Level, RawMsg, Plain }
                local EmptyStateLbl = nil
                local scrollPaused = not autoScrollEnabled
                local userScrolledUp = false
                local pendingUnseen = 0

                -- Transparent Filter Bar at top of recessed area + thin hairline divider
                local filterBarH = filterable and 26 or 0
                local filterBar
                if filterable then
                    filterBar = create("Frame", {
                        Size = UDim2.new(1, 0, 0, filterBarH),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        ZIndex = 6,
                        Parent = shell,
                    })
                    create("Frame", {
                        Position = UDim2.new(0, 8, 1, -1),
                        Size = UDim2.new(1, -16, 0, 1),
                        BackgroundColor3 = Theme.Border,
                        BackgroundTransparency = 0.90,
                        BorderSizePixel = 0,
                        ZIndex = 7,
                        Parent = filterBar,
                    })

                    local leftBar = create("Frame", {
                        Position = UDim2.fromOffset(6, 0),
                        Size = UDim2.new(1, -12, 1, 0),
                        BackgroundTransparency = 1,
                        ZIndex = 7,
                        Parent = filterBar,
                    })
                    create("UIListLayout", {
                        FillDirection = Enum.FillDirection.Horizontal,
                        VerticalAlignment = Enum.VerticalAlignment.Center,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 4),
                        Parent = leftBar,
                    })

                    local tabs = {
                        { Key = "ALL",  Text = "All",  Col = nil },
                        { Key = "INFO", Text = "Info", Col = Color3.fromRGB(56, 189, 248) },
                        { Key = "DROP", Text = "Drop", Col = Color3.fromRGB(52, 211, 153) },
                        { Key = "WARN", Text = "Warn", Col = Color3.fromRGB(251, 191, 36) },
                        { Key = "ERR",  Text = "Err",  Col = Color3.fromRGB(248, 113, 113) },
                    }

                    local function syncFilterPills()
                        for _, fb in ipairs(filterBtns) do
                            local act = (fb.Key == activeFilter)
                            tween(fb.Btn, 0.12, { BackgroundTransparency = act and 0.85 or 1 })
                            fb.Lbl.TextColor3 = act and Color3.fromRGB(255, 255, 255) or Theme.TextMuted
                        end
                    end

                    local function applyLogFilter()
                        local visibleAny = false
                        for _, e in ipairs(entries) do
                            local show = (activeFilter == "ALL") or (e.Level == activeFilter)
                            e.Row.Visible = show
                            if show then visibleAny = true end
                        end
                        if EmptyStateLbl then EmptyStateLbl.Visible = not visibleAny end
                    end

                    for idx, t in ipairs(tabs) do
                        local b = create("TextButton", {
                            LayoutOrder = idx,
                            Size = UDim2.fromOffset(0, 19),
                            AutomaticSize = Enum.AutomaticSize.X,
                            BackgroundColor3 = t.Col or Theme.AccentBright,
                            BackgroundTransparency = 1,
                            AutoButtonColor = false,
                            Text = "",
                            ZIndex = 7,
                            Parent = leftBar,
                        })
                        addCorner(b, 5)
                        addPadding(b, 0, 6, 0, 6)
                        create("UIListLayout", {
                            FillDirection = Enum.FillDirection.Horizontal,
                            VerticalAlignment = Enum.VerticalAlignment.Center,
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Padding = UDim.new(0, 4),
                            Parent = b,
                        })
                        if t.Col then
                            local d = create("Frame", {
                                LayoutOrder = 1,
                                Size = UDim2.fromOffset(5, 5),
                                BackgroundColor3 = t.Col,
                                BorderSizePixel = 0,
                                ZIndex = 8,
                                Parent = b,
                            })
                            create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = d })
                            addCorner(d, 99)
                        end
                        local l = create("TextLabel", {
                            LayoutOrder = 2,
                            Size = UDim2.fromOffset(0, 18),
                            AutomaticSize = Enum.AutomaticSize.X,
                            BackgroundTransparency = 1,
                            FontFace = Theme.FontSemiBold,
                            Text = t.Text,
                            TextColor3 = Theme.TextMuted,
                            TextSize = 10,
                            ZIndex = 8,
                            Parent = b,
                        })
                        local cLbl = create("TextLabel", {
                            LayoutOrder = 3,
                            Size = UDim2.fromOffset(0, 16),
                            AutomaticSize = Enum.AutomaticSize.X,
                            BackgroundTransparency = 1,
                            FontFace = Theme.FontBold,
                            Text = "",
                            TextColor3 = t.Col or Theme.TextMuted,
                            TextSize = 9,
                            Visible = false,
                            ZIndex = 8,
                            Parent = b,
                        })
                        table.insert(filterBtns, { Key = t.Key, Btn = b, Lbl = l, CountLbl = cLbl })
                        connect(b.MouseButton1Click, function()
                            playUiSound("click")
                            activeFilter = t.Key
                            syncFilterPills()
                            applyLogFilter()
                        end)
                    end
                    syncFilterPills()
                end

                local function refreshFilterCounters()
                    for _, fb in ipairs(filterBtns) do
                        if fb.Key ~= "ALL" and fb.CountLbl then
                            local cnt = levelCounts[fb.Key] or 0
                            if cnt > 0 and (fb.Key == "WARN" or fb.Key == "ERR" or fb.Key == "DROP") then
                                fb.CountLbl.Text = tostring(cnt)
                                fb.CountLbl.Visible = true
                            else
                                fb.CountLbl.Visible = false
                            end
                        end
                    end
                end

                local feed = create("ScrollingFrame", {
                    Position = UDim2.fromOffset(0, filterBarH),
                    Size = UDim2.new(1, 0, 1, -filterBarH),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarThickness = 2,
                    ScrollBarImageColor3 = Theme.Accent,
                    ScrollBarImageTransparency = 0.40,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    ClipsDescendants = true,
                    ZIndex = 6,
                    Parent = shell,
                })
                addPadding(feed, 5, 6, 8, 6)
                local feedLayout = create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 2),
                    Parent = feed,
                })

                -- Clean Empty State ("No activity yet")
                EmptyStateLbl = create("TextLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, filterBarH * 0.5),
                    Size = UDim2.new(1, -24, 0, 20),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontMedium,
                    Text = "No activity yet",
                    TextColor3 = Color3.fromRGB(100, 116, 139),
                    TextSize = 11,
                    Visible = true,
                    ZIndex = 7,
                    Parent = shell,
                })

                -- Floating "↓ New logs" pill shown when auto-scroll is paused & new logs arrive
                local NewLogsPill = create("TextButton", {
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = UDim2.new(0.5, 0, 1, -6),
                    Size = UDim2.fromOffset(0, 21),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Theme.AccentDeep,
                    BackgroundTransparency = 0.14,
                    AutoButtonColor = false,
                    Text = "",
                    Visible = false,
                    ZIndex = 9,
                    Parent = shell,
                })
                addCorner(NewLogsPill, 99)
                addStroke(NewLogsPill, Theme.AccentBright, 0.40, 1)
                addPadding(NewLogsPill, 0, 9, 0, 9)
                local newLogsLbl = create("TextLabel", {
                    Size = UDim2.fromOffset(0, 21),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = "↓ New logs",
                    TextColor3 = Color3.fromRGB(255, 255, 255),
                    TextSize = 10,
                    ZIndex = 10,
                    Parent = NewLogsPill,
                })

                local pauseIcoRef, setPauseIcoColor
                local function syncPauseVisual()
                    if pauseIcoRef and pauseIcoRef.Parent then
                        local paused = scrollPaused or userScrolledUp
                        pauseIcoRef.Image = resolveIconAsset(paused and "play" or "pause")
                        setPauseIcoColor(paused and Theme.Warning or Theme.TextMuted, true)
                    end
                end

                local function scrollToBottom()
                    local h = feedLayout.AbsoluteContentSize.Y + 14
                    feed.CanvasSize = UDim2.fromOffset(0, h)
                    feed.CanvasPosition = Vector2.new(0, math.max(0, h - feed.AbsoluteSize.Y))
                    userScrolledUp = false
                    pendingUnseen = 0
                    NewLogsPill.Visible = false
                    syncPauseVisual()
                end

                connect(NewLogsPill.MouseButton1Click, function()
                    playUiSound("click")
                    scrollPaused = false
                    scrollToBottom()
                end)

                connect(feed:GetPropertyChangedSignal("CanvasPosition"), function()
                    local maxY = math.max(0, feed.CanvasSize.Y.Offset - feed.AbsoluteSize.Y)
                    if maxY > 12 then
                        if feed.CanvasPosition.Y < maxY - 18 then
                            userScrolledUp = true
                        else
                            userScrolledUp = false
                            pendingUnseen = 0
                            NewLogsPill.Visible = false
                        end
                        syncPauseVisual()
                    end
                end)

                local function syncFeedCanvas(isNewEntry)
                    local h = feedLayout.AbsoluteContentSize.Y + 14
                    feed.CanvasSize = UDim2.fromOffset(0, h)
                    if isNewEntry then
                        if not scrollPaused and not userScrolledUp then
                            feed.CanvasPosition = Vector2.new(0, math.max(0, h - feed.AbsoluteSize.Y))
                        else
                            pendingUnseen = pendingUnseen + 1
                            newLogsLbl.Text = pendingUnseen > 1 and ("↓ " .. tostring(pendingUnseen) .. " new logs") or "↓ New logs"
                            NewLogsPill.Visible = true
                        end
                    end
                end
                connect(feedLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
                    syncFeedCanvas(false)
                end)

                -- Promote Pause / Copy (with 1.5s ✓) / Clear buttons right onto the Section Header row!
                local function makeHeaderLogBtn(iconName, order, tipText, onClick)
                    local b = create("TextButton", {
                        LayoutOrder = order,
                        Size = UDim2.fromOffset(20, 20),
                        BackgroundColor3 = Theme.SurfaceBg,
                        BackgroundTransparency = 1,
                        AutoButtonColor = false,
                        Text = "",
                        ZIndex = 7,
                        Parent = SectionHeaderActions,
                    })
                    addCorner(b, 5)
                    local ic, setIc = createIcon(iconName, 11, Theme.TextMuted, b, 8)
                    ic.AnchorPoint = Vector2.new(0.5, 0.5)
                    ic.Position = UDim2.fromScale(0.5, 0.5)
                    attachTooltip(b, tipText)
                    connect(b.MouseEnter, function()
                        tween(b, 0.10, { BackgroundTransparency = 0.88 })
                        setIc(Color3.fromRGB(255, 255, 255), true)
                    end)
                    connect(b.MouseLeave, function()
                        tween(b, 0.10, { BackgroundTransparency = 1 })
                        setIc(Theme.TextMuted, true)
                    end)
                    connect(b.MouseButton1Click, function() onClick(ic, setIc) end)
                    return b, ic, setIc
                end

                local LogHandle = {}
                local lineCounter = 0

                function LogHandle:Log(message, level, customColor)
                    local rawMsg = tostring(message or "")
                    local rawLvl = tostring(level or "INFO"):upper()
                    local normLvl = rawLvl
                    if normLvl == "WARNING" then normLvl = "WARN"
                    elseif normLvl == "ERROR" then normLvl = "ERR"
                    elseif normLvl == "SUCCESS" or normLvl == "OK" then normLvl = "DROP" end

                    local meta = levelMeta[rawLvl] or levelMeta[normLvl] or levelMeta.INFO
                    local badgeCol = typeof(customColor) == "Color3" and customColor or meta.Color
                    local ts = os.date("%H:%M:%S")
                    local plainLine = showTime and string.format("%s %s %s", ts, meta.Tag, rawMsg) or string.format("%s %s", meta.Tag, rawMsg)

                    -- Anti-spam dedup: merge consecutive identical (Level, Message) into a ×N pill!
                    local last = entries[#entries]
                    if last and last.Level == normLvl and last.RawMsg == rawMsg then
                        last.Count = last.Count + 1
                        last.Plain = plainLine .. " (x" .. tostring(last.Count) .. ")"
                        if last.TimeLbl then last.TimeLbl.Text = ts end
                        last.CountLbl.Text = "×" .. tostring(last.Count)
                        last.CountPill.Visible = true
                        levelCounts[normLvl] = (levelCounts[normLvl] or 0) + 1
                        refreshFilterCounters()
                        task.defer(function() syncFeedCanvas(true) end)
                        return
                    end

                    levelCounts[normLvl] = (levelCounts[normLvl] or 0) + 1
                    refreshFilterCounters()
                    EmptyStateLbl.Visible = false

                    lineCounter = lineCounter + 1
                    local rowBtn = create("TextButton", {
                        LayoutOrder = lineCounter,
                        Size = UDim2.new(1, -2, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        BackgroundTransparency = 1,
                        AutoButtonColor = false,
                        Text = "",
                        Visible = (activeFilter == "ALL") or (normLvl == activeFilter),
                        ZIndex = 7,
                        Parent = feed,
                    })
                    addCorner(rowBtn, 5)
                    addPadding(rowBtn, 3, 4, 3, 4)

                    local xCursor = 0
                    local timeLbl = nil
                    if showTime then
                        timeLbl = create("TextLabel", {
                            Position = UDim2.fromOffset(0, 1),
                            Size = UDim2.fromOffset(48, 15),
                            BackgroundTransparency = 1,
                            FontFace = Theme.FontMono,
                            Text = ts,
                            TextColor3 = Color3.fromRGB(100, 116, 139),
                            TextSize = 10,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            ZIndex = 8,
                            Parent = rowBtn,
                        })
                        xCursor = 52
                    end

                    -- Fixed-width 42px tinted level micro-badge (all messages align on the exact same vertical column!)
                    local badgePill = create("Frame", {
                        Position = UDim2.fromOffset(xCursor, 0),
                        Size = UDim2.fromOffset(42, 16),
                        BackgroundColor3 = badgeCol,
                        BackgroundTransparency = 0.86,
                        ZIndex = 8,
                        Parent = rowBtn,
                    })
                    addCorner(badgePill, 4)
                    create("TextLabel", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        FontFace = Theme.FontBold,
                        Text = meta.Tag,
                        TextColor3 = badgeCol,
                        TextSize = 9,
                        ZIndex = 9,
                        Parent = badgePill,
                    })

                    local msgX = xCursor + 48
                    local msgLbl = create("TextLabel", {
                        Position = UDim2.fromOffset(msgX, 0),
                        Size = UDim2.new(1, -(msgX + 30), 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        FontFace = Theme.FontMedium,
                        RichText = true,
                        Text = formatHighlightedMsg(rawMsg, normLvl),
                        TextColor3 = Color3.fromRGB(226, 232, 240),
                        TextSize = 11,
                        TextWrapped = true,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        ZIndex = 8,
                        Parent = rowBtn,
                    })

                    -- Anti-spam dedup count pill (×14) on far right
                    local cntPill = create("Frame", {
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, 0, 0, 0),
                        Size = UDim2.fromOffset(0, 16),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundColor3 = badgeCol,
                        BackgroundTransparency = 0.82,
                        Visible = false,
                        ZIndex = 8,
                        Parent = rowBtn,
                    })
                    addCorner(cntPill, 99)
                    addPadding(cntPill, 0, 5, 0, 5)
                    local cntLbl = create("TextLabel", {
                        Size = UDim2.fromOffset(0, 16),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        FontFace = Theme.FontBold,
                        Text = "×2",
                        TextColor3 = badgeCol,
                        TextSize = 9,
                        ZIndex = 9,
                        Parent = cntPill,
                    })

                    local entryObj = {
                        Row = rowBtn,
                        TimeLbl = timeLbl,
                        MsgLbl = msgLbl,
                        CountPill = cntPill,
                        CountLbl = cntLbl,
                        Count = 1,
                        Level = normLvl,
                        RawMsg = rawMsg,
                        Plain = plainLine,
                    }

                    -- Subtle hover veil + click copies this exact log line
                    connect(rowBtn.MouseEnter, function() tween(rowBtn, 0.08, { BackgroundTransparency = 0.95 }) end)
                    connect(rowBtn.MouseLeave, function() tween(rowBtn, 0.08, { BackgroundTransparency = 1 }) end)
                    connect(rowBtn.MouseButton1Click, function()
                        playUiSound("click")
                        copyToClipboard(entryObj.Plain)
                        Window:Notify({ Text = "Log line copied", Type = "info", Duration = 1.6 })
                    end)

                    table.insert(entries, entryObj)

                    -- Ring buffer cap (prevents FPS drop on long AFK farm sessions)
                    while #entries > maxLines do
                        local old = table.remove(entries, 1)
                        if old then
                            levelCounts[old.Level] = math.max(0, (levelCounts[old.Level] or 0) - old.Count)
                            if old.Row and old.Row.Parent then old.Row:Destroy() end
                        end
                    end
                    refreshFilterCounters()
                    task.defer(function() syncFeedCanvas(true) end)
                end

                LogHandle.Add = LogHandle.Log
                function LogHandle:Info(msg) LogHandle:Log(msg, "INFO") end
                function LogHandle:Drop(msg) LogHandle:Log(msg, "DROP") end
                function LogHandle:Success(msg) LogHandle:Log(msg, "OK", Theme.Success) end
                function LogHandle:Warn(msg) LogHandle:Log(msg, "WARN") end
                function LogHandle:Error(msg) LogHandle:Log(msg, "ERR") end

                function LogHandle:Clear()
                    for _, e in ipairs(entries) do
                        if e.Row and e.Row.Parent then e.Row:Destroy() end
                    end
                    entries = {}
                    levelCounts = { INFO = 0, DROP = 0, WARN = 0, ERR = 0 }
                    pendingUnseen = 0
                    NewLogsPill.Visible = false
                    EmptyStateLbl.Visible = true
                    refreshFilterCounters()
                    syncFeedCanvas(false)
                end

                function LogHandle:GetText()
                    local out = {}
                    for _, e in ipairs(entries) do
                        if e.Row.Visible then table.insert(out, e.Plain) end
                    end
                    return table.concat(out, "\n")
                end

                function LogHandle:Copy()
                    local txt = LogHandle:GetText()
                    copyToClipboard(txt)
                    Window:Notify({ Text = #entries > 0 and ("Copied " .. tostring(#entries) .. " log lines") or "No logs to copy", Type = "info", Duration = 2 })
                end

                -- Top-Right Section Header Controls: Pause/Resume Auto-scroll, Copy (1.5s ✓), Clear
                local _, pIco, setPIco = makeHeaderLogBtn(scrollPaused and "play" or "pause", 1, "Pause / resume auto-scroll", function()
                    playUiSound("click")
                    scrollPaused = not scrollPaused
                    if not scrollPaused then
                        scrollToBottom()
                    else
                        syncPauseVisual()
                    end
                end)
                pauseIcoRef, setPauseIcoColor = pIco, setPIco

                makeHeaderLogBtn("copy", 2, "Copy visible logs", function(ic, setIc)
                    playUiSound("click")
                    LogHandle:Copy()
                    ic.Image = resolveIconAsset("check")
                    setIc(Theme.Success, true)
                    task.delay(1.5, function()
                        if ic and ic.Parent then
                            ic.Image = resolveIconAsset("copy")
                            setIc(Theme.TextMuted, true)
                        end
                    end)
                end)

                makeHeaderLogBtn("trash-2", 3, "Clear logs", function()
                    playUiSound("click")
                    LogHandle:Clear()
                    Window:Notify({ Text = "Console cleared", Type = "info", Duration = 1.6 })
                end)

                LogHandle.Instance = shell
                return LogHandle
            end

            function Section:AddLogViewer(opts)
                local h = buildLogViewerInto(CardContent, opts, #Section.Items + 1)
                registerRow((opts and opts.Title) or "Logs Console", h.Instance)
                return h
            end
            Section.AddConsole = Section.AddLogViewer

            return Section
        end

        ------------------------------------------------------------------------
        -- Full-Width Live Activity Console (Tab:AddLogViewer)
        ------------------------------------------------------------------------
        function Tab:AddLogViewer(lvOpts)
            lvOpts = lvOpts or {}
            local lvOptsCopy = {}
            for k, v in pairs(lvOpts) do lvOptsCopy[k] = v end
            lvOptsCopy.Height = lvOptsCopy.Height or 230
            local card = Tab:AddSection({ Title = lvOpts.Title or "ACTIVITY CONSOLE", Side = "Full" })
            return card:AddLogViewer(lvOptsCopy)
        end
        Tab.AddConsole = Tab.AddLogViewer

        ------------------------------------------------------------------------
        -- 3D Skin Changer Showcase (Option B: Compact Top 3D Banner + Wide 4-Col Grid)
        ------------------------------------------------------------------------
        function Tab:AddSkinChanger(scOpts)
            scOpts = scOpts or {}
            fullStack.Visible = true

            local flag = scOpts.Flag or ("SkinChanger_" .. tabName)
            local categories = scOpts.Categories or { "All" }
            local rarities = scOpts.Rarities or {
                { Name = "Unique",    Color = Color3.fromRGB(249, 115, 22) },
                { Name = "Ancient",   Color = Color3.fromRGB(139, 92, 246) },
                { Name = "Godly",     Color = Color3.fromRGB(236, 72, 153) },
                { Name = "Vintage",   Color = Color3.fromRGB(234, 179, 8) },
                { Name = "Legendary", Color = Color3.fromRGB(239, 68, 68) },
                { Name = "Custom",    Color = Color3.fromRGB(56, 189, 248) },
            }
            local skinsData = scOpts.Skins or {}
            local colsCount = math.clamp(scOpts.Columns or 4, 2, 5)
            local viewHeight = scOpts.Height or 370
            local bannerH = scOpts.BannerHeight or 124
            local isRotating = scOpts.AutoRotate ~= false
            local autoEquipEnabled = scOpts.AutoEquip == true

            local rarityColorMap = {}
            local rarityRankMap = {}
            for idx, r in ipairs(rarities) do
                rarityColorMap[r.Name:lower()] = r.Color or Theme.AccentBright
                rarityRankMap[r.Name:lower()] = idx
            end

            local function getRarityColor(rarityName)
                if not rarityName then return Theme.AccentBright end
                return rarityColorMap[tostring(rarityName):lower()] or Theme.AccentBright
            end

            local function getRarityRank(rarityName)
                if not rarityName then return 999 end
                return rarityRankMap[tostring(rarityName):lower()] or 999
            end

            local function singularizeCategory(catName)
                local s = tostring(catName or "")
                local lower = s:lower()
                local irregular = {
                    knives      = "Knife",
                    wolves      = "Wolf",
                    staves      = "Staff",
                    elves       = "Elf",
                    leaves      = "Leaf",
                    gloves      = "Glove",
                    accessories = "Accessory",
                    effects     = "Effect",
                    radios      = "Radio",
                    pets        = "Pet",
                }
                if irregular[lower] then return irregular[lower] end
                if s:match("ies$") then
                    return s:gsub("ies$", "y")
                elseif s:match("ves$") then
                    return s:gsub("ves$", "fe")
                elseif s:match("s$") and not s:match("ss$") then
                    return s:gsub("s$", "")
                end
                return s
            end

            -- Helper: safely builds & centers any 3D Roblox model around (0, 0, 0)
            local function buildCentered3DModel(skin)
                local container = Instance.new("Model")
                container.Name = tostring(skin.Name or "SkinModel")

                local built = nil
                if type(skin.BuildModel) == "function" then
                    local ok, res = pcall(skin.BuildModel, skin)
                    if ok and typeof(res) == "Instance" then built = res end
                elseif typeof(skin.Model) == "Instance" then
                    local ok, cloned = pcall(function() return skin.Model:Clone() end)
                    if ok and cloned then built = cloned end
                elseif skin.MeshId then
                    local p = Instance.new("Part")
                    p.Size = Vector3.new(1, 1, 1)
                    p.Anchored = true
                    p.CanCollide = false
                    p.Color = skin.Color or Color3.fromRGB(240, 245, 255)
                    p.Material = skin.Material or Enum.Material.SmoothPlastic
                    local sm = Instance.new("SpecialMesh")
                    sm.MeshType = Enum.MeshType.FileMesh
                    sm.MeshId = resolveIconAsset(skin.MeshId)
                    if skin.TextureId then sm.TextureId = resolveIconAsset(skin.TextureId) end
                    sm.Scale = skin.Scale or Vector3.new(1, 1, 1)
                    sm.Parent = p
                    built = p
                end

                if not built then
                    local fallbackPart = Instance.new("Part")
                    fallbackPart.Size = Vector3.new(0.4, 3.2, 0.8)
                    fallbackPart.Anchored = true
                    fallbackPart.CanCollide = false
                    fallbackPart.Material = Enum.Material.Neon
                    fallbackPart.Color = getRarityColor(skin.Rarity)
                    built = fallbackPart
                end

                for _, desc in ipairs(built:GetDescendants()) do
                    if desc:IsA("LuaSourceContainer") or desc:IsA("Sound") or desc:IsA("BodyMover") or desc:IsA("Constraint") then
                        pcall(function() desc:Destroy() end)
                    elseif desc:IsA("BasePart") then
                        desc.Anchored = true
                        desc.CanCollide = false
                    end
                end
                if built:IsA("BasePart") then
                    built.Anchored = true
                    built.CanCollide = false
                end
                built.Parent = container

                local parts = {}
                for _, desc in ipairs(container:GetDescendants()) do
                    if desc:IsA("BasePart") then table.insert(parts, desc) end
                end

                local bboxCF, bboxSize
                local okBox = pcall(function()
                    bboxCF, bboxSize = container:GetBoundingBox()
                end)
                if not okBox or not bboxSize or bboxSize.Magnitude < 0.01 then
                    bboxCF = CFrame.new()
                    bboxSize = Vector3.new(2, 2, 2)
                end

                local centerOffset = bboxCF.Position
                local rotOffset = skin.RotationOffset or CFrame.new()
                for _, p in ipairs(parts) do
                    local rel = CFrame.new(-centerOffset) * p.CFrame
                    p.CFrame = rotOffset * rel
                end

                local radius = math.max(bboxSize.Magnitude * 0.5, 0.45)
                return container, radius
            end

            -- Option B Root Container (Top Compact 3D Banner + Full-Width Filter Bar + Wide 4-Col Grid)
            local Root = create("Frame", {
                Name = "SkinChangerBannerLayout",
                LayoutOrder = #fullStack:GetChildren() + 1,
                Size = UDim2.new(1, 0, 0, viewHeight),
                BackgroundTransparency = 1,
                ZIndex = 4,
                Parent = fullStack,
            })

            --------------------------------------------------------------------
            -- 1. TOP HORIZONTAL 3D BANNER (Left 40% Viewport | Right 60% Info & Actions)
            --------------------------------------------------------------------
            local BannerCard = create("Frame", {
                Name = "ShowcaseBanner",
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, 0, 0, bannerH),
                BackgroundColor3 = Theme.CardBg,
                BackgroundTransparency = 0.28,
                ClipsDescendants = true,
                ZIndex = 4,
                Parent = Root,
            })
            addCorner(BannerCard, 13)
            local _, bannerRimGrad = addGlassRim(BannerCard, 0.64, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
            bindAccent(function(t)
                if BannerCard and BannerCard.Parent then BannerCard.BackgroundColor3 = t.CardBg end
                if bannerRimGrad and bannerRimGrad.Parent then
                    bannerRimGrad.Color = ColorSequence.new(t.WindowBorderTop, t.WindowBorderBottom)
                end
            end)

            local BannerSpec = create("Frame", {
                Size = UDim2.new(1, -24, 0, 1),
                Position = UDim2.fromOffset(12, 0),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0.76,
                BorderSizePixel = 0,
                ZIndex = 8,
                Parent = BannerCard,
            })
            create("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.18, 0),
                    NumberSequenceKeypoint.new(0.82, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = BannerSpec,
            })

            -- Left ~40% of Banner: 3D Viewport Stage + Rarity Halo + Corner Controls
            local StageArea = create("Frame", {
                Name = "ViewportStage",
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.new(0.40, 0, 1, 0),
                BackgroundColor3 = Color3.fromRGB(9, 14, 24),
                BackgroundTransparency = 0.42,
                ClipsDescendants = true,
                ZIndex = 5,
                Parent = BannerCard,
            })
            addCorner(StageArea, 13)

            local StageGlow = create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(210, 140),
                BackgroundTransparency = 1,
                Image = ASSETS.RadialGlow,
                ImageColor3 = Theme.Accent,
                ImageTransparency = 0.68,
                ZIndex = 5,
                Parent = StageArea,
            })

            local MainViewport = create("ViewportFrame", {
                Name = "InspectorViewport3D",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Ambient = Color3.fromRGB(150, 170, 202),
                LightColor = Color3.fromRGB(255, 255, 255),
                LightDirection = Vector3.new(-1.2, -1.6, -0.8),
                ZIndex = 6,
                Parent = StageArea,
            })
            local MainWorld = create("WorldModel", { Name = "World", Parent = MainViewport })
            local MainCam = create("Camera", { FieldOfView = 34, Parent = MainViewport })
            MainViewport.CurrentCamera = MainCam

            -- Discreet top-right viewport controls (Pause/Play rotation + Reset camera)
            local StageControls = create("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -7, 0, 7),
                Size = UDim2.fromOffset(48, 22),
                BackgroundTransparency = 1,
                ZIndex = 8,
                Parent = StageArea,
            })
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 4),
                Parent = StageControls,
            })

            local function makeMiniStageBtn(iconName, order, onClick)
                local b = create("TextButton", {
                    LayoutOrder = order,
                    Size = UDim2.fromOffset(22, 22),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = 0.90,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 8,
                    Parent = StageControls,
                })
                addCorner(b, 6)
                addStroke(b, Theme.Border, 0.80, 1)
                local ic, setIc = createIcon(iconName, 11, Theme.KeycapText, b, 9)
                ic.AnchorPoint = Vector2.new(0.5, 0.5)
                ic.Position = UDim2.fromScale(0.5, 0.5)
                connect(b.MouseEnter, function()
                    tween(b, 0.12, { BackgroundTransparency = 0.82 })
                    setIc(Color3.fromRGB(255, 255, 255), true)
                end)
                connect(b.MouseLeave, function()
                    tween(b, 0.12, { BackgroundTransparency = 0.90 })
                    setIc(Theme.KeycapText, true)
                end)
                connect(b.MouseButton1Click, function() onClick(ic, setIc) end)
                return b, ic, setIc
            end

            local defaultYaw, defaultPitch = math.rad(25), math.rad(10)
            local orbitYaw, orbitPitch = defaultYaw, defaultPitch
            local targetYaw, targetPitch = defaultYaw, defaultPitch
            local baseCamDist = 4.6
            local zoomFactor, targetZoom = 1, 1
            local orbiting, lastOrbitPos = false, nil

            makeMiniStageBtn(isRotating and "pause" or "play", 1, function(ic)
                isRotating = not isRotating
                ic.Image = resolveIconAsset(isRotating and "pause" or "play")
            end)

            makeMiniStageBtn("rotate-ccw", 2, function(ic)
                ic.Rotation = 0
                tween(ic, 0.30, { Rotation = -360 }, Enum.EasingStyle.Quint)
                targetYaw = defaultYaw
                targetPitch = defaultPitch
                targetZoom = 1
            end)

            local OrbitHint = create("TextLabel", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 9, 1, -6),
                Size = UDim2.fromOffset(105, 13),
                BackgroundTransparency = 1,
                FontFace = Theme.FontMedium,
                Text = "Drag to rotate",
                TextColor3 = Color3.fromRGB(100, 116, 139),
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 8,
                Parent = StageArea,
            })

            -- Vertical 1px divider between 3D stage and info pane
            create("Frame", {
                Position = UDim2.new(0.40, 0, 0, 0),
                Size = UDim2.new(0, 1, 1, 0),
                BackgroundColor3 = Theme.Border,
                BackgroundTransparency = 0.88,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = BannerCard,
            })

            -- Right ~60% of Banner: Name + Rarity (Row 1), Actions (Row 2), Loadout + Auto-Equip (Row 3)
            local InspBody = create("Frame", {
                Name = "BannerInfoPane",
                Position = UDim2.new(0.40, 1, 0, 0),
                Size = UDim2.new(0.60, -1, 1, 0),
                BackgroundTransparency = 1,
                ZIndex = 5,
                Parent = BannerCard,
            })
            addPadding(InspBody, 11, 14, 10, 14)

            -- Row 1: Skin Name + Rarity Badge on the same top line
            local HeaderRow = create("Frame", {
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                ZIndex = 6,
                Parent = InspBody,
            })

            local InspRarityPill = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = 0.84,
                Visible = false,
                ZIndex = 6,
                Parent = HeaderRow,
            })
            addCorner(InspRarityPill, 99)
            local inspRarityStroke = addStroke(InspRarityPill, Theme.AccentBright, 0.48, 1)
            addPadding(InspRarityPill, 0, 9, 0, 9)
            local inspRarityLbl = create("TextLabel", {
                Size = UDim2.fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = "",
                TextColor3 = Theme.AccentBright,
                TextSize = 10,
                ZIndex = 7,
                Parent = InspRarityPill,
            })

            local InspNameLbl = create("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(1, -86, 1, 0),
                BackgroundTransparency = 1,
                FontFace = Theme.FontBold,
                Text = "Select a skin",
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextSize = 16,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 6,
                Parent = HeaderRow,
            })

            local function syncNameWidth()
                local pad = InspRarityPill.Visible and (math.ceil(InspRarityPill.AbsoluteSize.X) + 10) or 0
                InspNameLbl.Size = UDim2.new(1, -pad, 1, 0)
            end
            connect(InspRarityPill:GetPropertyChangedSignal("AbsoluteSize"), syncNameWidth)

            -- Row 2: Actions ([ Equip / Unequip ] [ ★ ] [ ↺ ] [ 🎲 ])
            local ActionRow = create("Frame", {
                Position = UDim2.fromOffset(0, 32),
                Size = UDim2.new(1, 0, 0, 31),
                BackgroundTransparency = 1,
                ZIndex = 6,
                Parent = InspBody,
            })

            local EquipBtn = create("TextButton", {
                Size = UDim2.new(1, -104, 1, 0),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0.04,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 7,
                Parent = ActionRow,
            })
            addCorner(EquipBtn, 8)
            local EquipGrad = create("UIGradient", {
                Color = ColorSequence.new(Theme.AccentDeep, Theme.Accent),
                Parent = EquipBtn,
            })
            local EquipStroke = addStroke(EquipBtn, Theme.AccentBright, 0.40, 1)
            local EquipLbl = create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                FontFace = Theme.FontBold,
                Text = "Equip",
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextSize = 13,
                ZIndex = 8,
                Parent = EquipBtn,
            })

            local function makeActionIconBtn(offsetFromRight, iconName, onClick)
                local b = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -offsetFromRight, 0, 0),
                    Size = UDim2.fromOffset(31, 31),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = 0.91,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 7,
                    Parent = ActionRow,
                })
                addCorner(b, 8)
                local st = addGlassRim(b, 0.74, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
                local ic, setIc = createIcon(iconName, 14, Theme.KeycapText, b, 8)
                ic.AnchorPoint = Vector2.new(0.5, 0.5)
                ic.Position = UDim2.fromScale(0.5, 0.5)
                connect(b.MouseEnter, function() tween(b, 0.12, { BackgroundTransparency = 0.84 }) end)
                connect(b.MouseLeave, function() tween(b, 0.12, { BackgroundTransparency = 0.91 }) end)
                connect(b.MouseButton1Click, function() onClick(ic, setIc) end)
                return b, ic, setIc, st
            end

            local FavBtn, FavIco, setFavColor
            local ResetSkinBtn, RandomSkinBtn

            -- Thin horizontal divider above loadout line
            create("Frame", {
                Position = UDim2.fromOffset(0, 71),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Border,
                BackgroundTransparency = 0.89,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = InspBody,
            })

            -- Row 3: Compact Loadout Recap ("Knife: ... · Gun: ...") + Auto-Equip toggle on ONE line
            local LoadoutFooter = create("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 0, 1, 0),
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                ZIndex = 6,
                Parent = InspBody,
            })

            local LoadoutSummaryLbl = create("TextLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(1, -108, 1, 0),
                BackgroundTransparency = 1,
                FontFace = Theme.FontMedium,
                RichText = true,
                Text = "Loadout: Default",
                TextColor3 = Theme.TextMuted,
                TextSize = 11,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 6,
                Parent = LoadoutFooter,
            })

            local AutoEqWrap = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(102, 20),
                BackgroundTransparency = 1,
                ZIndex = 6,
                Parent = LoadoutFooter,
            })
            create("TextLabel", {
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, -36, 1, 0),
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = "Auto-Equip",
                TextColor3 = Theme.TextSecondary,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 6,
                Parent = AutoEqWrap,
            })
            local aeBtn = create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(32, 17),
                BackgroundColor3 = autoEquipEnabled and Theme.Accent or Theme.ToggleOffBg,
                BackgroundTransparency = autoEquipEnabled and 0 or 0.30,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 7,
                Parent = AutoEqWrap,
            })
            addCorner(aeBtn, 99)
            local aeKnob = create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = autoEquipEnabled and UDim2.new(1, -14.5, 0.5, 0) or UDim2.new(0, 2.5, 0.5, 0),
                Size = UDim2.fromOffset(12, 12),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex = 8,
                Parent = aeBtn,
            })
            create("UIAspectRatioConstraint", { AspectRatio = 1, Parent = aeKnob })
            addCorner(aeKnob, 99)

            local function setAutoEquipVisual(st)
                autoEquipEnabled = st == true
                tween(aeBtn, 0.16, { BackgroundColor3 = autoEquipEnabled and Theme.Accent or Theme.ToggleOffBg, BackgroundTransparency = autoEquipEnabled and 0 or 0.30 })
                tween(aeKnob, 0.16, { Position = autoEquipEnabled and UDim2.new(1, -14.5, 0.5, 0) or UDim2.new(0, 2.5, 0.5, 0) })
            end

            connect(aeBtn.MouseButton1Click, function()
                setAutoEquipVisual(not autoEquipEnabled)
                Window:Notify({
                    Text = autoEquipEnabled and "Auto-Equip enabled" or "Auto-Equip disabled",
                    Type = "info",
                    Duration = 1.8,
                })
            end)

            --------------------------------------------------------------------
            -- 2. FULL-WIDTH MIDDLE FILTER BAR (Categories + Count + Search + Sort | Rarities)
            --------------------------------------------------------------------
            local toolbarY = bannerH + 6
            local TopBar = create("Frame", {
                Name = "TopBar",
                Position = UDim2.fromOffset(0, toolbarY),
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                ZIndex = 5,
                Parent = Root,
            })

            local CatHolder = create("Frame", {
                Size = UDim2.new(0, 260, 1, 0),
                BackgroundTransparency = 1,
                ZIndex = 5,
                Parent = TopBar,
            })
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 5),
                Parent = CatHolder,
            })

            local RightTools = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.new(1, -264, 1, 0),
                BackgroundTransparency = 1,
                ZIndex = 5,
                Parent = TopBar,
            })
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 7),
                Parent = RightTools,
            })

            local CountLbl = create("TextLabel", {
                LayoutOrder = 1,
                Size = UDim2.fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = Theme.FontMedium,
                Text = "0 skins",
                TextColor3 = Theme.TextMuted,
                TextSize = 11,
                ZIndex = 6,
                Parent = RightTools,
            })

            local SkinSearchBox = create("Frame", {
                LayoutOrder = 2,
                Size = UDim2.fromOffset(196, 26),
                BackgroundColor3 = Theme.SurfaceBg,
                BackgroundTransparency = Theme.SurfaceTransparency,
                ZIndex = 6,
                Parent = RightTools,
            })
            addCorner(SkinSearchBox, 7)
            local skinSearchStroke = addGlassRim(SkinSearchBox, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)

            local sIco = createIcon("search", 12, Theme.TextMuted, SkinSearchBox, 7)
            sIco.AnchorPoint = Vector2.new(0, 0.5)
            sIco.Position = UDim2.new(0, 9, 0.5, 0)

            local SkinSearchInput = create("TextBox", {
                Position = UDim2.fromOffset(26, 0),
                Size = UDim2.new(1, -30, 1, 0),
                BackgroundTransparency = 1,
                FontFace = Theme.FontRegular,
                PlaceholderText = "Search skins...",
                PlaceholderColor3 = Theme.TextMuted,
                Text = "",
                TextColor3 = Theme.TextPrimary,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                ZIndex = 7,
                Parent = SkinSearchBox,
            })
            connect(SkinSearchInput.Focused, function() tween(skinSearchStroke, 0.14, { Color = Theme.Accent }) end)
            connect(SkinSearchInput.FocusLost, function() tween(skinSearchStroke, 0.14, { Color = Color3.fromRGB(255, 255, 255) }) end)

            local SortBtn = create("TextButton", {
                LayoutOrder = 3,
                Size = UDim2.fromOffset(0, 26),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Theme.SurfaceBg,
                BackgroundTransparency = Theme.SurfaceTransparency,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 6,
                Parent = RightTools,
            })
            addCorner(SortBtn, 7)
            addGlassRim(SortBtn, 0.76, 0.84, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1)
            addPadding(SortBtn, 0, 9, 0, 9)
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 5),
                Parent = SortBtn,
            })
            local sortIco = createIcon("arrow-up-down", 11, Theme.TextSecondary, SortBtn, 7)
            sortIco.LayoutOrder = 1
            local sortLbl = create("TextLabel", {
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = "Sort",
                TextColor3 = Theme.TextSecondary,
                TextSize = 11,
                ZIndex = 7,
                Parent = SortBtn,
            })

            -- Full-width Rarity + ★ Favorites Filter Row (plenty of room for Legendary & more)
            local rarityY = toolbarY + 31
            local RarityScroll = create("ScrollingFrame", {
                Name = "Rarities",
                Position = UDim2.fromOffset(0, rarityY),
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.X,
                AutomaticCanvasSize = Enum.AutomaticSize.X,
                CanvasSize = UDim2.fromOffset(0, 0),
                ZIndex = 5,
                Parent = Root,
            })
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 6),
                Parent = RarityScroll,
            })

            --------------------------------------------------------------------
            -- 3. WIDE 4-COLUMN SCROLLABLE GRID (Zero dead right gap + 2 full rows visible)
            --------------------------------------------------------------------
            local gridY = rarityY + 28
            local GridScroll = create("ScrollingFrame", {
                Name = "SkinsGridScroll",
                Position = UDim2.fromOffset(0, gridY),
                Size = UDim2.new(1, 0, 1, -gridY),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = Theme.Accent,
                ScrollBarImageTransparency = 0.35,
                CanvasSize = UDim2.fromOffset(0, 0),
                ClipsDescendants = true,
                ZIndex = 5,
                Parent = Root,
            })
            addPadding(GridScroll, 2, 8, 18, 2)

            local gridPad = 8
            local cellWScale = 1 / colsCount
            local cellWOff = math.ceil(((colsCount - 1) * gridPad) / colsCount)
            local cardH = colsCount >= 4 and 84 or 94
            local GridLayout = create("UIGridLayout", {
                CellSize = UDim2.new(cellWScale, -cellWOff, 0, cardH),
                CellPadding = UDim2.fromOffset(gridPad, gridPad),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = GridScroll,
            })

            local function syncGridCanvas()
                GridScroll.CanvasSize = UDim2.fromOffset(0, GridLayout.AbsoluteContentSize.Y + 24)
            end
            connect(GridLayout:GetPropertyChangedSignal("AbsoluteContentSize"), syncGridCanvas)

            -- 3D Orbit & Zoom Connections
            connect(MainViewport.InputBegan, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    orbiting = true
                    lastOrbitPos = input.Position
                    tween(OrbitHint, 0.25, { TextTransparency = 1 })
                    input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then orbiting = false end
                    end)
                end
            end)
            connect(UserInputService.InputChanged, function(input)
                if orbiting and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    if lastOrbitPos then
                        local delta = input.Position - lastOrbitPos
                        targetYaw = targetYaw - delta.X * 0.013
                        targetPitch = math.clamp(targetPitch + delta.Y * 0.011, math.rad(-65), math.rad(65))
                    end
                    lastOrbitPos = input.Position
                end
            end)
            connect(MainViewport.InputChanged, function(input)
                if input.UserInputType == Enum.UserInputType.MouseWheel then
                    targetZoom = math.clamp(targetZoom - input.Position.Z * 0.12, 0.55, 1.85)
                end
            end)
            connect(RunService.RenderStepped, function(dt)
                if Window.Destroyed or not Window.Visible or not page.Visible then return end
                if isRotating and not orbiting then
                    targetYaw = targetYaw + dt * 0.52
                end
                local a = 1 - math.exp(-dt * 12)
                orbitYaw = orbitYaw + (targetYaw - orbitYaw) * a
                orbitPitch = orbitPitch + (targetPitch - orbitPitch) * a
                zoomFactor = zoomFactor + (targetZoom - zoomFactor) * a

                local dist = baseCamDist * zoomFactor
                local cf = CFrame.fromEulerAnglesYXZ(-orbitPitch, orbitYaw, 0) * CFrame.new(0, 0, dist)
                MainCam.CFrame = CFrame.lookAt(cf.Position, Vector3.zero)
            end)

            --------------------------------------------------------------------
            -- Skin Changer State, Loadout Per Category, Filtering & Sorting
            --------------------------------------------------------------------
            local activeCategory = categories[1] or "All"
            local activeFilter = "All"
            local sortModes = { "Default", "Rarity", "A–Z" }
            local sortIdx = 1
            local selectedSkin = nil
            local equippedByCat = {}
            local favMap = {}
            local catButtons = {}
            local filterButtons = {}
            local cardEntries = {}

            local SkinHandle = {
                Value = nil,
                Equipped = equippedByCat,
                Favorites = favMap,
            }

            local function getSkinById(sid)
                for _, sk in ipairs(skinsData) do
                    if (sk.Id or sk.Name) == sid then return sk end
                end
                return nil
            end

            local function isSkinEquipped(skin)
                if not skin then return false end
                local cat = tostring(skin.Category or "Default")
                local sid = skin.Id or skin.Name
                return equippedByCat[cat] == sid
            end

            local function refreshLoadoutSummary()
                local parts = {}
                for _, catName in ipairs(categories) do
                    if catName ~= "All" then
                        local eqId = equippedByCat[catName]
                        local sk = eqId and getSkinById(eqId) or nil
                        local shortCat = singularizeCategory(catName)
                        if sk then
                            table.insert(parts, string.format('<font color="#94A3B8">%s:</font> <font color="#F1F5F9">%s</font>', shortCat, tostring(sk.Name)))
                        else
                            table.insert(parts, string.format('<font color="#64748B">%s: Default</font>', shortCat))
                        end
                    end
                end
                if #parts == 0 then
                    local any = nil
                    for _, sid in pairs(equippedByCat) do any = getSkinById(sid); break end
                    LoadoutSummaryLbl.Text = any and ('<font color="#94A3B8">Active:</font> <font color="#F1F5F9">' .. tostring(any.Name) .. "</font>") or "Loadout: Default"
                else
                    LoadoutSummaryLbl.Text = table.concat(parts, "  ·  ")
                end
            end

            local function refreshInspectorButtons()
                local isEq = isSkinEquipped(selectedSkin)
                EquipLbl.Text = isEq and "Unequip" or "Equip"
                EquipGrad.Color = isEq
                    and ColorSequence.new(Color3.fromRGB(16, 185, 129), Color3.fromRGB(52, 211, 153))
                    or ColorSequence.new(Theme.AccentDeep, Theme.Accent)
                EquipStroke.Color = isEq and Theme.Success or Theme.AccentBright

                local isFav = selectedSkin and (favMap[selectedSkin.Id or selectedSkin.Name] == true)
                if setFavColor then
                    setFavColor(isFav and Color3.fromRGB(251, 191, 36) or Theme.KeycapText, true)
                end

                for _, entry in ipairs(cardEntries) do
                    local eq = isSkinEquipped(entry.Skin)
                    entry.EquippedBadge.Visible = eq
                    local fv = favMap[entry.Skin.Id or entry.Skin.Name] == true
                    entry.StarIco.ImageColor3 = fv and Color3.fromRGB(251, 191, 36) or Theme.TextMuted
                    entry.StarBtn.Visible = fv or entry.Hovered
                end
                refreshLoadoutSummary()
            end

            local function loadIntoInspector(skin)
                selectedSkin = skin
                local sid = skin.Id or skin.Name
                SkinHandle.Value = sid

                for _, ch in ipairs(MainWorld:GetChildren()) do ch:Destroy() end
                local mdl, radius = buildCentered3DModel(skin)
                mdl.Parent = MainWorld

                local fovRad = math.rad(MainCam.FieldOfView)
                baseCamDist = (radius / math.sin(fovRad * 0.5)) * ((skin.Zoom or 0.94) * 0.88)
                targetZoom = 1
                zoomFactor = 1.06

                InspNameLbl.Text = tostring(skin.Name or "Skin")
                local rCol = getRarityColor(skin.Rarity)
                tween(StageGlow, 0.25, { ImageColor3 = rCol })
                if skin.Rarity then
                    InspRarityPill.Visible = true
                    InspRarityPill.BackgroundColor3 = rCol
                    inspRarityStroke.Color = rCol
                    inspRarityLbl.Text = tostring(skin.Rarity)
                    inspRarityLbl.TextColor3 = rCol
                else
                    InspRarityPill.Visible = false
                end
                task.defer(syncNameWidth)

                for _, entry in ipairs(cardEntries) do
                    local isSel = (entry.Skin == skin)
                    tween(entry.Stroke, 0.14, {
                        Color = isSel and Theme.Accent or Color3.fromRGB(255, 255, 255),
                        Transparency = isSel and 0.05 or 0.82,
                        Thickness = isSel and 1.6 or 1,
                    })
                    tween(entry.Card, 0.14, {
                        BackgroundColor3 = isSel and Color3.fromRGB(22, 36, 62) or Color3.fromRGB(15, 23, 38),
                        BackgroundTransparency = isSel and 0.28 or 0.42,
                    })
                    entry.Label.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary
                end

                refreshInspectorButtons()
            end

            local function applyFiltersAndSort()
                local q = (SkinSearchInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
                local visibleList = {}

                for _, entry in ipairs(cardEntries) do
                    local sk = entry.Skin
                    local sid = sk.Id or sk.Name
                    local catOk = (activeCategory == "All") or (tostring(sk.Category or ""):lower() == activeCategory:lower())
                    local filOk = true
                    if activeFilter == "Favorites" then
                        filOk = (favMap[sid] == true)
                    elseif activeFilter ~= "All" then
                        filOk = (tostring(sk.Rarity or ""):lower() == activeFilter:lower())
                    end
                    local qOk = (q == "") or (tostring(sk.Name or ""):lower():find(q, 1, true) ~= nil)
                    local show = catOk and filOk and qOk
                    entry.Card.Visible = show
                    if show then
                        table.insert(visibleList, entry)
                    end
                end

                local mode = sortModes[sortIdx]
                table.sort(visibleList, function(a, b)
                    local fa = favMap[a.Skin.Id or a.Skin.Name] == true
                    local fb = favMap[b.Skin.Id or b.Skin.Name] == true
                    if fa ~= fb then return fa end
                    if mode == "Rarity" then
                        local ra, rb = getRarityRank(a.Skin.Rarity), getRarityRank(b.Skin.Rarity)
                        if ra ~= rb then return ra < rb end
                    elseif mode == "A–Z" then
                        return tostring(a.Skin.Name or ""):lower() < tostring(b.Skin.Name or ""):lower()
                    end
                    return a.OrigIndex < b.OrigIndex
                end)

                for i, entry in ipairs(visibleList) do
                    entry.Card.LayoutOrder = i
                end

                CountLbl.Text = tostring(#visibleList) .. (#visibleList == 1 and " skin" or " skins")
                task.defer(syncGridCanvas)
            end

            local function toggleFavorite(skin)
                if not skin then return end
                local sid = skin.Id or skin.Name
                favMap[sid] = not favMap[sid]
                refreshInspectorButtons()
                applyFiltersAndSort()
                safeCallback(scOpts.OnFavorite or scOpts.OnPin, skin, favMap[sid] == true)
            end

            local function applyLoadoutAll()
                for _, sid in pairs(equippedByCat) do
                    local sk = getSkinById(sid)
                    if sk then safeCallback(scOpts.OnEquip, sk, true) end
                end
            end

            if LocalPlayer then
                connect(LocalPlayer.CharacterAdded, function()
                    if autoEquipEnabled and not Window.Destroyed then
                        task.delay(0.4, function()
                            if autoEquipEnabled and not Window.Destroyed then
                                applyLoadoutAll()
                            end
                        end)
                    end
                end)
            end

            connect(EquipBtn.MouseButton1Click, function()
                if not selectedSkin then return end
                local cat = tostring(selectedSkin.Category or "Default")
                local sid = selectedSkin.Id or selectedSkin.Name
                if equippedByCat[cat] == sid then
                    equippedByCat[cat] = nil
                    refreshInspectorButtons()
                    safeCallback(scOpts.OnUnequip or scOpts.OnEquip, selectedSkin, false)
                    Window:Notify({ Text = "Unequipped: " .. tostring(selectedSkin.Name), Type = "warning", Duration = 2 })
                else
                    equippedByCat[cat] = sid
                    refreshInspectorButtons()
                    safeCallback(scOpts.OnEquip, selectedSkin, true)
                    Window:Notify({ Text = "Equipped: " .. tostring(selectedSkin.Name), Type = "success", Duration = 2 })
                end
            end)

            FavBtn, FavIco, setFavColor = makeActionIconBtn(68, "star", function()
                if selectedSkin then
                    toggleFavorite(selectedSkin)
                    local isF = favMap[selectedSkin.Id or selectedSkin.Name] == true
                    Window:Notify({ Text = selectedSkin.Name .. (isF and " added to favorites" or " removed from favorites"), Type = "info", Duration = 1.8 })
                end
            end)

            ResetSkinBtn = makeActionIconBtn(34, "rotate-ccw", function(ic)
                ic.Rotation = 0
                tween(ic, 0.30, { Rotation = -360 }, Enum.EasingStyle.Quint)
                local cat = selectedSkin and tostring(selectedSkin.Category or "Default") or activeCategory
                local prevId = equippedByCat[cat]
                equippedByCat[cat] = nil
                refreshInspectorButtons()
                safeCallback(scOpts.OnReset, cat, prevId and getSkinById(prevId) or nil)
                Window:Notify({ Text = "Reset " .. singularizeCategory(cat) .. " to default skin", Type = "info", Duration = 2 })
            end)

            RandomSkinBtn = makeActionIconBtn(0, "dices", function(ic)
                ic.Rotation = 0
                tween(ic, 0.28, { Rotation = 360 }, Enum.EasingStyle.Back)
                local pool = {}
                for _, entry in ipairs(cardEntries) do
                    if entry.Card.Visible then table.insert(pool, entry.Skin) end
                end
                if #pool == 0 then pool = skinsData end
                if #pool == 0 then return end
                local pick = pool[math.random(1, #pool)]
                local cat = tostring(pick.Category or "Default")
                equippedByCat[cat] = pick.Id or pick.Name
                loadIntoInspector(pick)
                safeCallback(scOpts.OnSelect, pick)
                safeCallback(scOpts.OnEquip, pick, true)
                Window:Notify({ Text = "Random equipped: " .. tostring(pick.Name), Type = "info", Duration = 2.2 })
            end)

            -- Build Skin Card Grid
            local function rebuildGrid()
                for _, ch in ipairs(GridScroll:GetChildren()) do
                    if ch:IsA("GuiObject") then ch:Destroy() end
                end
                cardEntries = {}

                for idx, skin in ipairs(skinsData) do
                    local sid = skin.Id or skin.Name or ("skin_" .. tostring(idx))
                    local rCol = getRarityColor(skin.Rarity)

                    local card = create("TextButton", {
                        Name = "SkinCard_" .. tostring(sid),
                        LayoutOrder = idx,
                        BackgroundColor3 = Color3.fromRGB(15, 23, 38),
                        BackgroundTransparency = 0.42,
                        AutoButtonColor = false,
                        ClipsDescendants = true,
                        Text = "",
                        ZIndex = 5,
                        Parent = GridScroll,
                    })
                    addCorner(card, 10)
                    local cStroke = addStroke(card, Color3.fromRGB(255, 255, 255), 0.82, 1)

                    create("ImageLabel", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.45),
                        Size = UDim2.fromScale(1.15, 1.15),
                        BackgroundTransparency = 1,
                        Image = ASSETS.RadialGlow,
                        ImageColor3 = rCol,
                        ImageTransparency = 0.84,
                        ZIndex = 5,
                        Parent = card,
                    })

                    local rLine = create("Frame", {
                        AnchorPoint = Vector2.new(0.5, 1),
                        Position = UDim2.new(0.5, 0, 1, 0),
                        Size = UDim2.new(1, -12, 0, 2),
                        BackgroundColor3 = rCol,
                        BackgroundTransparency = 0.28,
                        BorderSizePixel = 0,
                        ZIndex = 7,
                        Parent = card,
                    })
                    create("UIGradient", {
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 1),
                            NumberSequenceKeypoint.new(0.22, 0),
                            NumberSequenceKeypoint.new(0.78, 0),
                            NumberSequenceKeypoint.new(1, 1),
                        }),
                        Parent = rLine,
                    })

                    local rDot = create("Frame", {
                        Position = UDim2.fromOffset(7, 7),
                        Size = UDim2.fromOffset(5, 5),
                        BackgroundColor3 = rCol,
                        BorderSizePixel = 0,
                        ZIndex = 7,
                        Parent = card,
                    })
                    addCorner(rDot, 99)

                    local eqBadge = create("Frame", {
                        Position = UDim2.fromOffset(6, 5),
                        Size = UDim2.fromOffset(15, 15),
                        BackgroundColor3 = Theme.Success,
                        BackgroundTransparency = 0.14,
                        Visible = isSkinEquipped(skin),
                        ZIndex = 8,
                        Parent = card,
                    })
                    addCorner(eqBadge, 99)
                    local eqCheck = createIcon("check", 9, Color3.fromRGB(255, 255, 255), eqBadge, 9)
                    eqCheck.AnchorPoint = Vector2.new(0.5, 0.5)
                    eqCheck.Position = UDim2.fromScale(0.5, 0.5)

                    local starBtn = create("TextButton", {
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, -4, 0, 4),
                        Size = UDim2.fromOffset(19, 19),
                        BackgroundTransparency = 1,
                        Text = "",
                        Visible = (favMap[sid] == true),
                        ZIndex = 8,
                        Parent = card,
                    })
                    local starIco = createIcon("star", 11, favMap[sid] and Color3.fromRGB(251, 191, 36) or Theme.TextMuted, starBtn, 9)
                    starIco.AnchorPoint = Vector2.new(0.5, 0.5)
                    starIco.Position = UDim2.fromScale(0.5, 0.5)

                    connect(starBtn.MouseButton1Click, function()
                        toggleFavorite(skin)
                    end)

                    if skin.Thumbnail or skin.Image then
                        create("ImageLabel", {
                            AnchorPoint = Vector2.new(0.5, 0),
                            Position = UDim2.new(0.5, 0, 0, 5),
                            Size = UDim2.new(1, -14, 1, -26),
                            BackgroundTransparency = 1,
                            Image = resolveIconAsset(skin.Thumbnail or skin.Image),
                            ScaleType = Enum.ScaleType.Fit,
                            ZIndex = 6,
                            Parent = card,
                        })
                    else
                        local vp = create("ViewportFrame", {
                            Position = UDim2.fromOffset(4, 2),
                            Size = UDim2.new(1, -8, 1, -22),
                            BackgroundTransparency = 1,
                            Ambient = Color3.fromRGB(165, 182, 210),
                            LightColor = Color3.fromRGB(255, 255, 255),
                            LightDirection = Vector3.new(-1.1, -1.5, -0.9),
                            ZIndex = 6,
                            Parent = card,
                        })
                        local wm = create("WorldModel", { Parent = vp })
                        local cam = create("Camera", { FieldOfView = 34, Parent = vp })
                        vp.CurrentCamera = cam

                        local mdl, rad = buildCentered3DModel(skin)
                        mdl.Parent = wm
                        local d = (rad / math.sin(math.rad(17))) * (skin.ThumbZoom or ((skin.Zoom or 1) * 0.80))
                        local cf = CFrame.fromEulerAnglesYXZ(math.rad(-10), math.rad(28), 0) * CFrame.new(0, 0, d)
                        cam.CFrame = CFrame.lookAt(cf.Position, Vector3.zero)
                    end

                    local nameLbl = create("TextLabel", {
                        AnchorPoint = Vector2.new(0.5, 1),
                        Position = UDim2.new(0.5, 0, 1, -5),
                        Size = UDim2.new(1, -10, 0, 15),
                        BackgroundTransparency = 1,
                        FontFace = Theme.FontSemiBold,
                        Text = tostring(skin.Name or sid),
                        TextColor3 = Theme.TextSecondary,
                        TextSize = 11,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 7,
                        Parent = card,
                    })

                    local entry = {
                        OrigIndex = idx,
                        Skin = skin,
                        Card = card,
                        Stroke = cStroke,
                        Label = nameLbl,
                        EquippedBadge = eqBadge,
                        StarBtn = starBtn,
                        StarIco = starIco,
                        Hovered = false,
                    }
                    table.insert(cardEntries, entry)

                    connect(card.MouseEnter, function()
                        entry.Hovered = true
                        starBtn.Visible = true
                        if selectedSkin ~= skin then
                            tween(cStroke, 0.12, { Transparency = 0.56 })
                            tween(card, 0.12, { BackgroundTransparency = 0.34 })
                        end
                    end)
                    connect(card.MouseLeave, function()
                        entry.Hovered = false
                        starBtn.Visible = (favMap[sid] == true)
                        if selectedSkin ~= skin then
                            tween(cStroke, 0.12, { Transparency = 0.82 })
                            tween(card, 0.12, { BackgroundTransparency = 0.42 })
                        end
                    end)
                    connect(card.MouseButton1Click, function()
                        loadIntoInspector(skin)
                        safeCallback(scOpts.OnSelect, skin)
                        SkinHandle:_emit(sid)
                    end)
                end

                applyFiltersAndSort()
                if not selectedSkin and #skinsData > 0 then
                    loadIntoInspector(skinsData[1])
                else
                    refreshInspectorButtons()
                end
            end

            -- Build Category Pills
            local function refreshCatVisuals()
                for _, cb in ipairs(catButtons) do
                    local act = (cb.Name == activeCategory)
                    tween(cb.Btn, 0.14, { BackgroundTransparency = act and 0.87 or 1 })
                    tween(cb.Stroke, 0.14, { Transparency = act and 0.58 or 1 })
                    cb.Label.TextColor3 = act and Color3.fromRGB(255, 255, 255) or Theme.TextMuted
                end
            end

            for idx, catName in ipairs(categories) do
                local btn = create("TextButton", {
                    LayoutOrder = idx,
                    Size = UDim2.fromOffset(0, 26),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Color3.fromRGB(165, 205, 255),
                    BackgroundTransparency = 1,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 6,
                    Parent = CatHolder,
                })
                addCorner(btn, 7)
                local st = addStroke(btn, Theme.AccentBright, 1, 1)
                addPadding(btn, 0, 11, 0, 11)
                local lbl = create("TextLabel", {
                    Size = UDim2.fromOffset(0, 26),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = tostring(catName),
                    TextColor3 = Theme.TextMuted,
                    TextSize = 12,
                    ZIndex = 6,
                    Parent = btn,
                })
                table.insert(catButtons, { Name = catName, Btn = btn, Stroke = st, Label = lbl })
                connect(btn.MouseButton1Click, function()
                    activeCategory = catName
                    refreshCatVisuals()
                    applyFiltersAndSort()
                end)
            end
            refreshCatVisuals()

            -- Build Filter Pills: All | ★ Favorites | Full Rarities Row
            local filterDefs = {
                { Name = "All", Label = "All", Color = nil, Icon = nil },
                { Name = "Favorites", Label = "Favorites", Color = Color3.fromRGB(251, 191, 36), Icon = "star" },
            }
            for _, r in ipairs(rarities) do
                table.insert(filterDefs, { Name = r.Name, Label = r.Name, Color = r.Color, Icon = nil })
            end

            local function refreshFilterVisuals()
                for _, fb in ipairs(filterButtons) do
                    local act = (fb.Name == activeFilter)
                    tween(fb.Btn, 0.14, { BackgroundTransparency = act and 0.86 or 0.94 })
                    tween(fb.Stroke, 0.14, {
                        Color = act and (fb.Color or Theme.AccentBright) or Theme.Border,
                        Transparency = act and 0.44 or 0.84,
                    })
                    fb.Label.TextColor3 = act and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary
                end
            end

            for idx, fInfo in ipairs(filterDefs) do
                local btn = create("TextButton", {
                    LayoutOrder = idx,
                    Size = UDim2.fromOffset(0, 22),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = 0.94,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 6,
                    Parent = RarityScroll,
                })
                addCorner(btn, 6)
                local st = addStroke(btn, Theme.Border, 0.84, 1)
                addPadding(btn, 0, 9, 0, 9)
                create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 4),
                    Parent = btn,
                })
                if fInfo.Icon then
                    local ic = createIcon(fInfo.Icon, 10, fInfo.Color or Theme.AccentBright, btn, 7)
                    ic.LayoutOrder = 1
                elseif fInfo.Color then
                    local d = create("Frame", {
                        LayoutOrder = 1,
                        Size = UDim2.fromOffset(5, 5),
                        BackgroundColor3 = fInfo.Color,
                        BorderSizePixel = 0,
                        ZIndex = 7,
                        Parent = btn,
                    })
                    addCorner(d, 99)
                end
                local lbl = create("TextLabel", {
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(0, 18),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = fInfo.Label,
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 11,
                    ZIndex = 7,
                    Parent = btn,
                })
                table.insert(filterButtons, { Name = fInfo.Name, Color = fInfo.Color, Btn = btn, Stroke = st, Label = lbl })
                connect(btn.MouseButton1Click, function()
                    activeFilter = fInfo.Name
                    refreshFilterVisuals()
                    applyFiltersAndSort()
                end)
            end
            refreshFilterVisuals()

            connect(SkinSearchInput:GetPropertyChangedSignal("Text"), applyFiltersAndSort)

            connect(SortBtn.MouseButton1Click, function()
                sortIdx = (sortIdx % #sortModes) + 1
                sortLbl.Text = sortModes[sortIdx] == "Default" and "Sort" or sortModes[sortIdx]
                applyFiltersAndSort()
            end)

            -- Public Handle API + Per-Game Profile Serialization
            function SkinHandle:Select(idOrName, silent)
                for _, sk in ipairs(skinsData) do
                    if sk.Id == idOrName or sk.Name == idOrName then
                        loadIntoInspector(sk)
                        if not silent then safeCallback(scOpts.OnSelect, sk) end
                        self:_emit(sk.Id or sk.Name)
                        return true
                    end
                end
                return false
            end

            function SkinHandle:Set(idOrName, silent) return self:Select(idOrName, silent) end
            function SkinHandle:Get() return self.Value end
            function SkinHandle:GetSelectedSkin() return selectedSkin end
            function SkinHandle:GetEquipped() return equippedByCat end

            function SkinHandle:Equip(idOrName)
                for _, sk in ipairs(skinsData) do
                    if sk.Id == idOrName or sk.Name == idOrName then
                        local cat = tostring(sk.Category or "Default")
                        equippedByCat[cat] = sk.Id or sk.Name
                        loadIntoInspector(sk)
                        safeCallback(scOpts.OnEquip, sk, true)
                        return true
                    end
                end
                return false
            end

            function SkinHandle:SetSkins(newList)
                skinsData = newList or {}
                selectedSkin = nil
                rebuildGrid()
            end

            function SkinHandle:AddSkin(skinData)
                if type(skinData) == "table" then
                    table.insert(skinsData, skinData)
                    rebuildGrid()
                end
            end

            function SkinHandle:Serialize()
                local favArr = {}
                for k, v in pairs(favMap) do if v then table.insert(favArr, k) end end
                return {
                    Selected = self.Value,
                    Equipped = equippedByCat,
                    Favorites = favArr,
                    AutoEquip = autoEquipEnabled,
                }
            end

            function SkinHandle:Deserialize(data)
                if type(data) == "table" then
                    if type(data.Equipped) == "table" then
                        equippedByCat = {}
                        for k, v in pairs(data.Equipped) do equippedByCat[k] = v end
                        self.Equipped = equippedByCat
                    end
                    if type(data.Favorites) == "table" then
                        favMap = {}
                        for _, id in ipairs(data.Favorites) do favMap[id] = true end
                        self.Favorites = favMap
                    end
                    if data.AutoEquip ~= nil then
                        setAutoEquipVisual(data.AutoEquip == true)
                    end
                    if data.Selected then self:Select(data.Selected, true) end
                    refreshInspectorButtons()
                    applyFiltersAndSort()
                    if autoEquipEnabled then
                        applyLoadoutAll()
                    end
                elseif type(data) == "string" then
                    self:Select(data)
                end
            end

            registerFlag(flag, SkinHandle)
            rebuildGrid()
            return SkinHandle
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
        local _, opened = openExternalUrl(getKeyUrl)
        if type(options.OnGetKey) == "function" then
            safeCallback(options.OnGetKey, getKeyUrl, opened)
        end
        Loader:Notify({
            Text = opened and "Key link opened & copied" or "Key link copied to clipboard",
            Type = "info",
            Duration = 2.6,
        })
    end)

    makeSecondaryBtn(0.5, 5, "Discord", "discord", true, function()
        local _, opened = openExternalUrl(discordUrl)
        if type(options.OnDiscord) == "function" then
            safeCallback(options.OnDiscord, discordUrl, opened)
        end
        Loader:Notify({
            Text = opened and "Discord opened & link copied" or "Discord link copied to clipboard",
            Type = "info",
            Duration = 2.6,
        })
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

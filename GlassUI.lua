--[[
    GlassUI v2.0 — Premium Translucent Acrylic Glassmorphism UI Library for Roblox (Runtime / Executor)
    Single-file, real Lucide vector icons, BuilderSans modern typography, real 3D Acrylic frosted blur.

    Features:
    - Real localized frosted glass Acrylic blur (DepthOfFieldEffect + camera-synced Glass Part) + noise grain + ambient shadow
    - Real Lucide vector icons (60+ built-in verified Lucide Roblox assets + custom rbxassetid support)
    - Modern BuilderSans FontFace typography (Regular / Medium / SemiBold / Bold)
    - Top bar: Glowing brand badge, Profile selector + Save button, Live global Search (Ctrl+K),
      "Stop all" button, Pin, Minimize, Close
    - Left sidebar: Glowing active tab indicator + Bottom Player Profile card (Avatar + Premium badge)
    - 2-column Bento glass cards with top-lit rim gradients
    - Components: Toggle (gradient + glow + inline Keybind + Badge), Slider (gradient + halo thumb + animated Reset),
      Dropdown (shadowed overlay, rotating chevron, single/multi), Button, Input, Keybind, Label
    - Bottom live Status Bar (Ping · FPS · [Insert] Hide) + Bottom-right shadowed Toast Notifications
    - Config Save/Load via writefile/readfile with automatic in-memory fallback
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
    Version = "2.0.0",
    Windows = {},
}

--------------------------------------------------------------------------------
-- Verified Lucide Vector Icons (Tarmac / Roblox Official Lucide Pack)
--------------------------------------------------------------------------------
local LucideIcons = {
    ["activity"]       = "rbxassetid://10709752035",
    ["alert-triangle"] = "rbxassetid://10709753149",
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
    ["layers"]         = "rbxassetid://10723424505",
    ["lock"]           = "rbxassetid://10723434711",
    ["map-pin"]        = "rbxassetid://10734886004",
    ["minus"]          = "rbxassetid://10734896206",
    ["moon"]           = "rbxassetid://10734897102",
    ["move"]           = "rbxassetid://10734900011",
    ["navigation"]     = "rbxassetid://10734906744",
    ["package"]        = "rbxassetid://10734909540",
    ["palette"]        = "rbxassetid://10734910430",
    ["pin"]            = "rbxassetid://10734922324",
    ["pin-off"]        = "rbxassetid://10734922180",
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

-- Glass & Shadow Assets (verified public Roblox assets)
local ASSETS = {
    Shadow      = "rbxassetid://8992230677",
    NoiseLight  = "rbxassetid://9968344105",
    NoiseGrain  = "rbxassetid://9968344227",
    RadialGlow  = "rbxassetid://5028857084",
}

GlassUI.Icons = LucideIcons

--------------------------------------------------------------------------------
-- Modern Typography (BuilderSans with clean FontFace + fallback)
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
    Regular  = makeFont(Enum.FontWeight.Regular, Enum.Font.Gotham),
    Medium   = makeFont(Enum.FontWeight.Medium, Enum.Font.GothamMedium),
    SemiBold = makeFont(Enum.FontWeight.SemiBold, Enum.Font.GothamSemibold),
    Bold     = makeFont(Enum.FontWeight.Bold, Enum.Font.GothamBold),
}

--------------------------------------------------------------------------------
-- Premium Glass Theme Palette
--------------------------------------------------------------------------------
local DefaultTheme = {
    Accent       = Color3.fromRGB(52, 134, 255),
    AccentBright = Color3.fromRGB(102, 178, 255),
    AccentDeep   = Color3.fromRGB(34, 102, 238),

    WindowTop          = Color3.fromRGB(24, 30, 40),
    WindowMid          = Color3.fromRGB(18, 23, 31),
    WindowBottom       = Color3.fromRGB(13, 17, 24),
    WindowTransparency = 0.28, -- Translucent frosted glass

    CardBg           = Color3.fromRGB(20, 25, 34),
    CardTransparency = 0.56,

    SurfaceBg                = Color3.fromRGB(255, 255, 255),
    SurfaceTransparency      = 0.93,
    SurfaceHoverTransparency = 0.87,

    Border                   = Color3.fromRGB(255, 255, 255),
    BorderTransparency       = 0.85,
    WindowBorderTop          = Color3.fromRGB(220, 234, 255),
    WindowBorderBottom       = Color3.fromRGB(110, 128, 155),
    WindowBorderTransparency = 0.68,
    DividerTransparency      = 0.90,

    TextPrimary   = Color3.fromRGB(245, 248, 255),
    TextSecondary = Color3.fromRGB(198, 208, 224),
    TextMuted     = Color3.fromRGB(138, 150, 170),

    ToggleOffBg   = Color3.fromRGB(62, 70, 84),
    ToggleOffKnob = Color3.fromRGB(218, 224, 234),
    ToggleOnKnob  = Color3.fromRGB(255, 255, 255),

    SliderTrack = Color3.fromRGB(70, 80, 96),
    SliderKnob  = Color3.fromRGB(218, 235, 255),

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

-- Glass rim stroke: brighter at top, softer at bottom (macOS / VisionOS light catch)
local function addGlassRim(parent, topColor, bottomColor, baseTrans, thickness)
    local st = addStroke(parent, Color3.fromRGB(255, 255, 255), baseTrans or 0.78, thickness or 1)
    create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(topColor or Color3.fromRGB(230, 240, 255), bottomColor or Color3.fromRGB(120, 138, 165)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.45, 0.35),
            NumberSequenceKeypoint.new(1, 0.55),
        }),
        Parent = st,
    })
    return st
end

local function addDropShadow(parent, transparency, pad, zIndex)
    pad = pad or 48
    return create("ImageLabel", {
        Name = "DropShadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 4),
        Size = UDim2.new(1, pad * 2, 1, pad * 2),
        BackgroundTransparency = 1,
        Image = ASSETS.Shadow,
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = transparency or 0.45,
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
    if iconInput:find("rbxassetid://") then
        return iconInput
    end
    if iconInput:match("^%d+$") then
        return "rbxassetid://" .. iconInput
    end
    local key = iconInput:lower():gsub("^lucide%-", "")
    if LucideIcons[key] then
        return LucideIcons[key]
    end
    local alias = IconAliases[key]
    if alias and LucideIcons[alias] then
        return LucideIcons[alias]
    end
    return LucideIcons["layers"]
end

local function createIcon(iconName, size, color, parent, zIndex)
    size = size or 16
    color = color or Color3.fromRGB(205, 214, 228)

    local img = create("ImageLabel", {
        Name = "Icon",
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        Image = resolveIconAsset(iconName),
        ImageColor3 = color,
        ScaleType = Enum.ScaleType.Fit,
        ResampleMode = Enum.ResamplerMode.Default,
        ZIndex = zIndex or 2,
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

--------------------------------------------------------------------------------
-- Real Localized Frosted Glass Acrylic Engine (DepthOfField + Glass Part)
--------------------------------------------------------------------------------
local function attachAcrylicBlur(targetFrame, enabled)
    if not enabled then
        return {
            SetVisible = function() end,
            Update = function() end,
            Destroy = function() end,
        }
    end

    local ok, controller = pcall(function()
        local blurFolder = Instance.new("Folder")
        blurFolder.Name = "GlassUI_AcrylicBlur"

        local dof = Instance.new("DepthOfFieldEffect")
        dof.Name = "GlassUI_AcrylicDOF"
        dof.FarIntensity = 0
        dof.FocusDistance = 0.05
        dof.InFocusRadius = 0.1
        dof.NearIntensity = 0.85

        local savedDofs = {}
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("DepthOfFieldEffect") and child.Name ~= "GlassUI_AcrylicDOF" then
                savedDofs[child] = child.Enabled
                child.Enabled = false
            end
        end
        dof.Parent = Lighting

        local glassPart = create("Part", {
            Name = "GlassBlurPlane",
            Color = Color3.new(0, 0, 0),
            Material = Enum.Material.Glass,
            Size = Vector3.new(1, 1, 0.001),
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            Locked = true,
            CastShadow = false,
            Transparency = 0.985,
        }, {
            create("SpecialMesh", {
                MeshType = Enum.MeshType.Brick,
                Offset = Vector3.new(0, 0, -0.000001),
            }),
        })
        glassPart.Parent = blurFolder

        local mesh = glassPart:FindFirstChildOfClass("SpecialMesh")
        local isVisible = true
        local destroyed = false
        local distance = 0.001

        local function bindCamera()
            local cam = workspace.CurrentCamera
            if cam and not destroyed then
                blurFolder.Parent = cam
            end
        end
        bindCamera()

        local function viewportToWorld(cam, pt)
            local ray = cam:ScreenPointToRay(pt.X, pt.Y)
            return ray.Origin + ray.Direction * distance
        end

        local function render()
            if destroyed or not isVisible or not targetFrame or not targetFrame.Parent then return end
            local cam = workspace.CurrentCamera
            if not cam then return end
            if blurFolder.Parent ~= cam then
                blurFolder.Parent = cam
            end

            local absPos = targetFrame.AbsolutePosition
            local absSize = targetFrame.AbsoluteSize
            if absSize.X <= 2 or absSize.Y <= 2 then
                glassPart.Transparency = 1
                return
            end

            -- Responsive inset so the blur plane stays cleanly inside the rounded glass corners
            local inset = math.clamp(cam.ViewportSize.Y * 0.008, 6, 18)
            local tl = absPos + Vector2.new(inset, inset)
            local tr = Vector2.new(absPos.X + absSize.X - inset, absPos.Y + inset)
            local br = absPos + absSize - Vector2.new(inset, inset)

            local tl3 = viewportToWorld(cam, tl)
            local tr3 = viewportToWorld(cam, tr)
            local br3 = viewportToWorld(cam, br)

            local w = (tr3 - tl3).Magnitude
            local h = (tr3 - br3).Magnitude
            local cf = cam.CFrame

            glassPart.Transparency = 0.985
            glassPart.CFrame = CFrame.fromMatrix((tl3 + br3) / 2, cf.XVector, cf.YVector, cf.ZVector)
            if mesh then
                mesh.Scale = Vector3.new(w, h, 0)
            end
        end

        local conns = {}
        table.insert(conns, RunService.RenderStepped:Connect(render))
        table.insert(conns, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))

        return {
            SetVisible = function(_, vis)
                isVisible = vis
                dof.Enabled = vis
                glassPart.Transparency = vis and 0.985 or 1
                if vis then render() end
            end,
            Update = render,
            Destroy = function()
                if destroyed then return end
                destroyed = true
                for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
                pcall(function() blurFolder:Destroy() end)
                pcall(function() dof:Destroy() end)
                for eff, wasEnabled in pairs(savedDofs) do
                    pcall(function()
                        if eff and eff.Parent then eff.Enabled = wasEnabled end
                    end)
                end
            end,
        }
    end)

    if ok and controller then
        return controller
    end
    return {
        SetVisible = function() end,
        Update = function() end,
        Destroy = function() end,
    }
end

--------------------------------------------------------------------------------
-- Window Constructor
--------------------------------------------------------------------------------
function GlassUI:CreateWindow(options)
    options = options or {}
    local Theme = mergeTheme(options.Theme)

    local titleText      = options.Title or "Script Hub"
    local toggleKey      = normalizeKeyCode(options.ToggleKey) or Enum.KeyCode.Insert
    local windowSize     = options.Size or UDim2.fromOffset(860, 525)
    local configFolder   = options.ConfigFolder or "GlassUI_Configs"
    local defaultProfile = options.DefaultProfile or "Default"
    local initialProfiles = options.Profiles or { defaultProfile }
    local useAcrylic     = options.Acrylic ~= false
    local showProfileBar = options.ShowProfileBar ~= false
    local showStopAll    = options.ShowStopAll ~= false
    local showSearch     = options.ShowSearch ~= false
    local showUserCard   = options.ShowUserCard ~= false
    local userRole       = options.UserRole or "Premium"
    local displayName    = options.UserName or (LocalPlayer and LocalPlayer.Name) or "Player"
    local guiName        = "GlassUI_" .. titleText:gsub("%s+", "_")

    -- Clean up previous window of the same name on re-execution
    local guiParent = getGuiParent()
    local existing = guiParent:FindFirstChild(guiName)
    if existing then
        pcall(function() existing:Destroy() end)
    end
    -- Clean up any stray acrylic blur folder from a force-closed previous run
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            local oldBlur = cam:FindFirstChild("GlassUI_AcrylicBlur")
            if oldBlur then oldBlur:Destroy() end
        end
        local oldDof = Lighting:FindFirstChild("GlassUI_AcrylicDOF")
        if oldDof then oldDof:Destroy() end
    end)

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
    -- Bottom-Right Frosted Toast Notifications
    ----------------------------------------------------------------------------
    local NotifyHolder = create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -22, 1, -22),
        Size = UDim2.fromOffset(340, 420),
        BackgroundTransparency = 1,
        ZIndex = 120,
        Parent = ScreenGui,
    })

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 9),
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
            Size = UDim2.fromOffset(0, 42),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Parent = NotifyHolder,
        })

        local toast = create("Frame", {
            Name = "Toast",
            Position = UDim2.fromOffset(52, 0),
            Size = UDim2.fromOffset(0, 42),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Color3.fromRGB(20, 25, 34),
            BackgroundTransparency = 1,
            ZIndex = 121,
            Parent = wrap,
        })
        addCorner(toast, 11)
        local toastStroke = addGlassRim(toast, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1, 1)
        local toastShadow = addDropShadow(toast, 1, 28, 120)
        addPadding(toast, 0, 15, 0, 15)

        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
            Parent = toast,
        })

        -- Glowing indicator dot
        local dotWrap = create("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromOffset(14, 14),
            BackgroundTransparency = 1,
            ZIndex = 122,
            Parent = toast,
        })
        local dotHalo = create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 1,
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
        addCorner(dotCore, 99)

        local msgLabel = create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontMedium,
            Text = text,
            TextColor3 = Theme.TextPrimary,
            TextSize = 14,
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
                FontFace = Theme.FontBold,
                Text = "·",
                TextColor3 = Theme.TextMuted,
                TextSize = 15,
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
                FontFace = Theme.FontMedium,
                Text = keyText,
                TextColor3 = Theme.TextSecondary,
                TextSize = 12,
                TextTransparency = 1,
                ZIndex = 123,
                Parent = capFrame,
            })
        end

        -- Animate in
        tween(toast, 0.26, { Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 0.20 }, Enum.EasingStyle.Quint)
        tween(toastStroke, 0.24, { Transparency = 0.72 })
        tween(toastShadow, 0.24, { ImageTransparency = 0.52 })
        tween(dotHalo, 0.24, { ImageTransparency = 0.35 })
        tween(dotCore, 0.22, { BackgroundTransparency = 0 })
        tween(msgLabel, 0.22, { TextTransparency = 0 })
        if sepLabel then tween(sepLabel, 0.22, { TextTransparency = 0 }) end
        if capFrame then
            tween(capFrame, 0.22, { BackgroundTransparency = 0.92 })
            tween(capStroke, 0.22, { Transparency = 0.80 })
            tween(capText, 0.22, { TextTransparency = 0 })
        end

        task.delay(duration, function()
            if not wrap or not wrap.Parent then return end
            tween(toast, 0.24, { Position = UDim2.fromOffset(52, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(toastStroke, 0.20, { Transparency = 1 })
            tween(toastShadow, 0.20, { ImageTransparency = 1 })
            tween(dotHalo, 0.20, { ImageTransparency = 1 })
            tween(dotCore, 0.20, { BackgroundTransparency = 1 })
            tween(msgLabel, 0.20, { TextTransparency = 1 })
            if sepLabel then tween(sepLabel, 0.20, { TextTransparency = 1 }) end
            if capFrame then
                tween(capFrame, 0.20, { BackgroundTransparency = 1 })
                tween(capStroke, 0.20, { Transparency = 1 })
                tween(capText, 0.20, { TextTransparency = 1 })
            end
            task.wait(0.26)
            if wrap and wrap.Parent then wrap:Destroy() end
        end)
    end

    ----------------------------------------------------------------------------
    -- Root Wrapper (Shadow outside) + Main Acrylic Glass Window (Clipped inside)
    ----------------------------------------------------------------------------
    local RootWrapper = create("Frame", {
        Name = "WindowRoot",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = windowSize,
        BackgroundTransparency = 1,
        Parent = ScreenGui,
    })

    -- Rich ambient floating shadow outside the glass frame
    addDropShadow(RootWrapper, 0.38, 56, 1)

    local MainFrame = create("Frame", {
        Name = "MainWindow",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = Theme.WindowTransparency,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = RootWrapper,
    })
    addCorner(MainFrame, 15)
    addGlassRim(MainFrame, Theme.WindowBorderTop, Theme.WindowBorderBottom, Theme.WindowBorderTransparency, 1.15)

    -- Deep frosted slate glass vertical gradient
    create("UIGradient", {
        Rotation = 110,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.WindowTop),
            ColorSequenceKeypoint.new(0.5, Theme.WindowMid),
            ColorSequenceKeypoint.new(1, Theme.WindowBottom),
        }),
        Parent = MainFrame,
    })

    -- Frosted glass micro-grain textures (acrylic physical glass feel)
    create("ImageLabel", {
        Name = "AcrylicNoise1",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = ASSETS.NoiseLight,
        ImageTransparency = 0.965,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(128, 128),
        ZIndex = 2,
        Parent = MainFrame,
    })
    create("ImageLabel", {
        Name = "AcrylicNoise2",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = ASSETS.NoiseGrain,
        ImageTransparency = 0.945,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(128, 128),
        ZIndex = 2,
        Parent = MainFrame,
    })

    -- Subtle cool studio light sheen across top glass edge
    local GlassSheen = create("Frame", {
        Name = "GlassSheen",
        Size = UDim2.new(1, 0, 0, 140),
        BackgroundColor3 = Color3.fromRGB(165, 205, 255),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = MainFrame,
    })
    create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.945),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = GlassSheen,
    })

    -- Specular 1px top catchlight (fades cleanly at edges)
    local SpecularLine = create("Frame", {
        Name = "TopSpecular",
        Size = UDim2.new(1, -24, 0, 1),
        Position = UDim2.fromOffset(12, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.72,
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

    -- Attach real localized frosted glass Acrylic blur behind MainFrame
    local Acrylic = attachAcrylicBlur(MainFrame, useAcrylic)

    local UIScale = create("UIScale", {
        Scale = 0.95,
        Parent = RootWrapper,
    })
    tween(UIScale, 0.30, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    ----------------------------------------------------------------------------
    -- Top Header Bar (56px)
    ----------------------------------------------------------------------------
    local HeaderHeight = 56
    local SidebarWidth = 188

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

    -- Brand Area (Glowing Obsidian Logo Badge + Bold Title)
    local BrandFrame = create("Frame", {
        Name = "Brand",
        Position = UDim2.fromOffset(15, 0),
        Size = UDim2.new(0, SidebarWidth - 15, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = Header,
    })

    local LogoBox = create("Frame", {
        Name = "LogoBox",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = Color3.fromRGB(12, 16, 28),
        BackgroundTransparency = 0.08,
        ClipsDescendants = true,
        ZIndex = 6,
        Parent = BrandFrame,
    })
    addCorner(LogoBox, 9)
    addStroke(LogoBox, Theme.Accent, 0.42, 1.2)

    -- Soft radial blue glow inside LogoBox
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

    if options.LogoImage then
        create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            Image = options.LogoImage,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 7,
            Parent = LogoBox,
        })
    else
        local glyph = options.LogoText or string.sub(titleText, 1, 1):upper()
        local logoTxt = create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontBold,
            Text = glyph,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 19,
            ZIndex = 7,
            Parent = LogoBox,
        })
        create("UIGradient", {
            Rotation = 45,
            Color = ColorSequence.new(Color3.fromRGB(145, 210, 255), Theme.Accent),
            Parent = logoTxt,
        })
    end

    create("TextLabel", {
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 42, 0.5, 0),
        Size = UDim2.new(1, -46, 0, 26),
        BackgroundTransparency = 1,
        FontFace = Theme.FontBold,
        Text = titleText,
        TextColor3 = Theme.TextPrimary,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = BrandFrame,
    })

    ----------------------------------------------------------------------------
    -- Header Controls
    ----------------------------------------------------------------------------
    local HeaderControls = create("Frame", {
        Name = "HeaderControls",
        Position = UDim2.fromOffset(SidebarWidth + 16, 0),
        Size = UDim2.new(1, -(SidebarWidth + 30), 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = Header,
    })

    local function makeHeaderPill(size, parent)
        local btn = create("TextButton", {
            Size = size,
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = Theme.SurfaceTransparency,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 6,
            Parent = parent,
        })
        addCorner(btn, 8)
        local st = addGlassRim(btn, Theme.WindowBorderTop, Theme.WindowBorderBottom, 0.80, 1)
        connect(btn.MouseEnter, function()
            tween(btn, 0.14, { BackgroundTransparency = Theme.SurfaceHoverTransparency })
            tween(st, 0.14, { Transparency = 0.66 })
        end)
        connect(btn.MouseLeave, function()
            tween(btn, 0.14, { BackgroundTransparency = Theme.SurfaceTransparency })
            tween(st, 0.14, { Transparency = 0.80 })
        end)
        return btn, st
    end

    -- Shadowed Overlay Dropdown Menu
    local function openOverlayMenu(anchorObj, items, selectedLookup, onPick, multi, widthOverride, onClosed)
        closeActiveDropdown()

        local absPos = anchorObj.AbsolutePosition
        local absSize = anchorObj.AbsoluteSize
        local overlayPos = OverlayLayer.AbsolutePosition
        local vpSize = OverlayLayer.AbsoluteSize
        local menuWidth = math.max(widthOverride or absSize.X, 140)
        local maxVisible = math.min(#items, 6)
        local itemH = 30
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
            ZIndex = 104,
            Parent = OverlayLayer,
        })
        addDropShadow(menuWrap, 0.48, 28, 104)

        local menu = create("Frame", {
            Name = "DropdownMenu",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(20, 25, 35),
            BackgroundTransparency = 0.08,
            ClipsDescendants = true,
            ZIndex = 105,
            Parent = menuWrap,
        })
        addCorner(menu, 10)
        addGlassRim(menu, Theme.WindowBorderTop, Theme.WindowBorderBottom, 0.68, 1)

        local scroll = create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.fromOffset(0, #items * (itemH + 2) + 12),
            ZIndex = 106,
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
                r.label.TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary
                r.bg.BackgroundTransparency = active and 0.84 or 1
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
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -32, 1, 0),
                BackgroundTransparency = 1,
                FontFace = Theme.FontMedium,
                Text = tostring(optVal),
                TextColor3 = Theme.TextSecondary,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 108,
                Parent = row,
            })

            local checkIcon = createIcon("check", 14, Theme.AccentBright, row, 108)
            checkIcon.AnchorPoint = Vector2.new(1, 0.5)
            checkIcon.Position = UDim2.new(1, -8, 0.5, 0)
            checkIcon.Visible = false

            table.insert(rowRefs, { value = optVal, bg = row, label = lbl, check = checkIcon })

            connect(row.MouseEnter, function()
                if not selectedLookup(optVal) then
                    tween(row, 0.10, { BackgroundTransparency = 0.92 })
                end
            end)
            connect(row.MouseLeave, function()
                if not selectedLookup(optVal) then
                    tween(row, 0.10, { BackgroundTransparency = 1 })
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
        tween(menuWrap, 0.16, { Position = UDim2.fromOffset(posX, posY) }, Enum.EasingStyle.Quint)

        Window._activeDropdownClose = function()
            if menuWrap and menuWrap.Parent then
                menuWrap:Destroy()
            end
            if onClosed then onClosed() end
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
            if ok and type(decoded) == "table" then data = decoded end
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

    -- Profile Selector + Save Button
    local ProfileValueLabel
    if showProfileBar then
        local ProfileGroup = create("Frame", {
            Name = "ProfileGroup",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(124, 32),
            BackgroundTransparency = 1,
            ZIndex = 6,
            Parent = HeaderControls,
        })

        local ProfileBtn = makeHeaderPill(UDim2.fromOffset(82, 32), ProfileGroup)
        ProfileValueLabel = create("TextLabel", {
            Position = UDim2.fromOffset(11, 0),
            Size = UDim2.new(1, -30, 1, 0),
            BackgroundTransparency = 1,
            FontFace = Theme.FontMedium,
            Text = Window.CurrentProfile,
            TextColor3 = Theme.TextPrimary,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
            Parent = ProfileBtn,
        })
        local profChevron = createIcon("chevron-down", 13, Theme.TextMuted, ProfileBtn, 7)
        profChevron.AnchorPoint = Vector2.new(1, 0.5)
        profChevron.Position = UDim2.new(1, -8, 0.5, 0)

        connect(ProfileBtn.MouseButton1Click, function()
            tween(profChevron, 0.16, { Rotation = 180 })
            openOverlayMenu(
                ProfileBtn,
                Window.Profiles,
                function(v) return v == Window.CurrentProfile end,
                function(picked)
                    ProfileValueLabel.Text = picked
                    Window:LoadConfig(picked)
                end,
                false,
                138,
                function()
                    tween(profChevron, 0.16, { Rotation = 0 })
                end
            )
        end)

        local SaveBtn = makeHeaderPill(UDim2.fromOffset(32, 32), ProfileGroup)
        SaveBtn.Position = UDim2.fromOffset(88, 0)
        local saveIcon = createIcon("save", 15, Theme.TextSecondary, SaveBtn, 7)
        saveIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        saveIcon.Position = UDim2.fromScale(0.5, 0.5)

        connect(SaveBtn.MouseButton1Click, function()
            Window:SaveConfig(Window.CurrentProfile)
        end)
    end

    -- Right Controls Group (Search, Stop all, Pin, Minimize, Close)
    local RightGroup = create("Frame", {
        Name = "RightGroup",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(450, 32),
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

    -- Search Input ("Search features..." + Ctrl K badge)
    local SearchInput
    if showSearch then
        local SearchBox = create("Frame", {
            Name = "SearchBox",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(212, 32),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = Theme.SurfaceTransparency,
            ZIndex = 6,
            Parent = RightGroup,
        })
        addCorner(SearchBox, 8)
        local searchStroke = addGlassRim(SearchBox, Theme.WindowBorderTop, Theme.WindowBorderBottom, 0.80, 1)

        local searchIcon = createIcon("search", 14, Theme.TextMuted, SearchBox, 7)
        searchIcon.AnchorPoint = Vector2.new(0, 0.5)
        searchIcon.Position = UDim2.new(0, 10, 0.5, 0)

        SearchInput = create("TextBox", {
            Position = UDim2.fromOffset(30, 0),
            Size = UDim2.new(1, -78, 1, 0),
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
            Size = UDim2.fromOffset(40, 20),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.94,
            ZIndex = 7,
            Parent = SearchBox,
        })
        addCorner(CtrlKBadge, 5)
        addStroke(CtrlKBadge, Theme.Border, 0.82, 1)
        create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = Theme.FontMedium,
            Text = "Ctrl K",
            TextColor3 = Theme.TextMuted,
            TextSize = 11,
            ZIndex = 7,
            Parent = CtrlKBadge,
        })

        connect(SearchInput.Focused, function()
            tween(searchStroke, 0.14, { Color = Theme.Accent, Transparency = 0.30 })
        end)
        connect(SearchInput.FocusLost, function()
            tween(searchStroke, 0.14, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.80 })
        end)
    end

    -- "Stop all" Button
    if showStopAll then
        local StopBtn = makeHeaderPill(UDim2.fromOffset(86, 32), RightGroup)
        StopBtn.LayoutOrder = 2

        local pwrIcon = createIcon("power", 14, Theme.TextPrimary, StopBtn, 7)
        pwrIcon.AnchorPoint = Vector2.new(0, 0.5)
        pwrIcon.Position = UDim2.new(0, 11, 0.5, 0)

        create("TextLabel", {
            Position = UDim2.fromOffset(29, 0),
            Size = UDim2.new(1, -35, 1, 0),
            BackgroundTransparency = 1,
            FontFace = Theme.FontMedium,
            Text = "Stop all",
            TextColor3 = Theme.TextPrimary,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7,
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

    -- Chrome Buttons: Pin, Minimize, Close (Real Lucide Icons)
    local function makeChromeBtn(iconName, order, onClick)
        local btn = create("TextButton", {
            LayoutOrder = order,
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 6,
            Parent = RightGroup,
        })
        addCorner(btn, 7)
        local ico, setIcoColor = createIcon(iconName, 15, Theme.TextSecondary, btn, 7)
        ico.AnchorPoint = Vector2.new(0.5, 0.5)
        ico.Position = UDim2.fromScale(0.5, 0.5)

        connect(btn.MouseEnter, function()
            tween(btn, 0.12, { BackgroundTransparency = 0.90 })
            setIcoColor(iconName == "x" and Theme.Danger or Theme.TextPrimary, true)
        end)
        connect(btn.MouseLeave, function()
            tween(btn, 0.12, { BackgroundTransparency = 1 })
            setIcoColor(iconName == "pin" and Window.Pinned and Theme.AccentBright or Theme.TextSecondary, true)
        end)
        connect(btn.MouseButton1Click, function()
            onClick(setIcoColor, ico)
        end)
        return btn, setIcoColor
    end

    makeChromeBtn("pin", 3, function(setIcoColor, ico)
        Window.Pinned = not Window.Pinned
        ico.Image = resolveIconAsset(Window.Pinned and "pin-off" or "pin")
        setIcoColor(Window.Pinned and Theme.AccentBright or Theme.TextSecondary, true)
        Window:Notify({
            Text = Window.Pinned and "Window position pinned" or "Window position unpinned",
            Type = "info",
            Duration = 1.8,
        })
    end)

    local BodyContainer
    makeChromeBtn("minus", 4, function()
        closeActiveDropdown()
        Window.Minimized = not Window.Minimized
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

    makeChromeBtn("x", 5, function()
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
                startPos = RootWrapper.Position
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
                RootWrapper.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end)
    end

    ----------------------------------------------------------------------------
    -- Body Container (Left Sidebar + Right Content)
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
        BackgroundColor3 = Color3.fromRGB(10, 13, 19),
        BackgroundTransparency = 0.72,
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

    local userCardSpace = showUserCard and 78 or 12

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
    addPadding(TabListScroll, 14, 11, 10, 11)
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
            Position = UDim2.new(0.5, 0, 1, -14),
            Size = UDim2.new(1, -22, 0, 54),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 0.92,
            ZIndex = 5,
            Parent = Sidebar,
        })
        addCorner(UserCard, 11)
        addGlassRim(UserCard, Theme.WindowBorderTop, Theme.WindowBorderBottom, 0.82, 1)

        local AvatarBg = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 9, 0.5, 0),
            Size = UDim2.fromOffset(36, 36),
            BackgroundColor3 = Color3.fromRGB(32, 40, 54),
            ClipsDescendants = true,
            ZIndex = 6,
            Parent = UserCard,
        })
        addCorner(AvatarBg, 9)
        addStroke(AvatarBg, Theme.Border, 0.78, 1)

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
            Position = UDim2.fromOffset(52, 8),
            Size = UDim2.new(1, -58, 0, 17),
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = displayName,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 6,
            Parent = UserCard,
        })

        local RolePill = create("Frame", {
            Position = UDim2.fromOffset(52, 28),
            Size = UDim2.fromOffset(0, 17),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.80,
            ZIndex = 6,
            Parent = UserCard,
        })
        addCorner(RolePill, 99)
        addStroke(RolePill, Theme.AccentBright, 0.45, 1)
        addPadding(RolePill, 0, 9, 0, 9)

        create("TextLabel", {
            Size = UDim2.fromOffset(0, 17),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            FontFace = Theme.FontSemiBold,
            Text = userRole,
            TextColor3 = Color3.fromRGB(165, 212, 255),
            TextSize = 10,
            ZIndex = 6,
            Parent = RolePill,
        })
    end

    ----------------------------------------------------------------------------
    -- Right Content Area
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
        Position = UDim2.fromOffset(20, 15),
        Size = UDim2.new(1, -40, 0, 30),
        BackgroundTransparency = 1,
        FontFace = Theme.FontSemiBold,
        Text = options.Greeting or ("Welcome back, " .. displayName),
        TextColor3 = Theme.TextPrimary,
        TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
        Parent = ContentArea,
    })

    local PagesContainer = create("Frame", {
        Name = "PagesContainer",
        Position = UDim2.fromOffset(0, 52),
        Size = UDim2.new(1, 0, 1, -(52 + FooterHeight)),
        BackgroundTransparency = 1,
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
            ZIndex = 4,
            Parent = PagesContainer,
        })
        addPadding(scroll, 4, 20, 12, 20)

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
            Size = UDim2.new(0.5, -7, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 4,
            Parent = cols,
        })
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 13),
            Parent = leftCol,
        })

        local rightCol = create("Frame", {
            Name = "RightColumn",
            Position = UDim2.new(0.5, 7, 0, 0),
            Size = UDim2.new(0.5, -7, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 4,
            Parent = cols,
        })
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 13),
            Parent = rightCol,
        })

        local function syncCanvas()
            local h = math.max(leftCol.AbsoluteSize.Y, rightCol.AbsoluteSize.Y)
            scroll.CanvasSize = UDim2.fromOffset(0, h + 22)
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

    -- Bottom Status Bar (Ping · FPS · [Insert] Hide)
    local FooterLabel = create("TextLabel", {
        Name = "StatusFooter",
        Position = UDim2.new(0, 20, 1, -FooterHeight),
        Size = UDim2.new(1, -40, 0, FooterHeight),
        BackgroundTransparency = 1,
        FontFace = Theme.FontRegular,
        Text = "0 ms  ·  60 FPS  ·  [" .. keyCodeToLabel(toggleKey) .. "] Hide",
        TextColor3 = Theme.TextMuted,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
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
        Acrylic:SetVisible(state)
        if state then
            RootWrapper.Visible = true
            UIScale.Scale = 0.96
            tween(UIScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Quint)
        else
            tween(UIScale, 0.14, { Scale = 0.96 }, Enum.EasingStyle.Quad)
            task.delay(0.14, function()
                if not Window.Visible and RootWrapper then
                    RootWrapper.Visible = false
                end
            end)
        end
    end

    function Window:SetToggleKey(newKey)
        local kc = normalizeKeyCode(newKey)
        if kc then
            Window.ToggleKey = kc
        end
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
        Acrylic:Destroy()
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
            tween(tab.Button, 0.18, { BackgroundTransparency = active and 0.89 or 1 })
            tween(tab.Stroke, 0.18, { Transparency = active and 0.80 or 1 })
            tween(tab.Indicator, 0.20, {
                BackgroundTransparency = active and 0 or 1,
                Size = UDim2.fromOffset(3, active and 20 or 6),
            })
            tween(tab.IndicatorGlow, 0.20, { ImageTransparency = active and 0.55 or 1 })
            tween(tab.Label, 0.16, { TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary })
            tab.SetIconColor(active and Theme.TextPrimary or Theme.TextMuted, true)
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
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = Theme.SurfaceBg,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            ClipsDescendants = true,
            Text = "",
            ZIndex = 5,
            Parent = TabListScroll,
        })
        addCorner(tabBtn, 9)
        local tabStroke = addGlassRim(tabBtn, Theme.WindowBorderTop, Theme.WindowBorderBottom, 1, 1)

        -- Subtle blue glow behind active indicator
        local indGlow = create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, -14, 0.5, 0),
            Size = UDim2.fromOffset(48, 48),
            BackgroundTransparency = 1,
            Image = ASSETS.RadialGlow,
            ImageColor3 = Theme.Accent,
            ImageTransparency = 1,
            ZIndex = 5,
            Parent = tabBtn,
        })

        -- Left glowing vertical accent bar
        local indicator = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(3, 6),
            BackgroundColor3 = Theme.AccentBright,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 6,
            Parent = tabBtn,
        })
        addCorner(indicator, 99)

        local icoImg, setIconColor = createIcon(tabIcon, 16, Theme.TextMuted, tabBtn, 6)
        icoImg.AnchorPoint = Vector2.new(0, 0.5)
        icoImg.Position = UDim2.new(0, 13, 0.5, 0)

        local tabLabel = create("TextLabel", {
            Position = UDim2.fromOffset(38, 0),
            Size = UDim2.new(1, -44, 1, 0),
            BackgroundTransparency = 1,
            FontFace = Theme.FontMedium,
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
                setIconColor(Theme.TextSecondary, true)
            end
        end)
        connect(tabBtn.MouseLeave, function()
            if Window.ActiveTab ~= Tab then
                tween(tabBtn, 0.14, { BackgroundTransparency = 1 })
                setIconColor(Theme.TextMuted, true)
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
        -- Section Card API (Frosted Bento Glass Card)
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
                ZIndex = 4,
                Parent = targetCol,
            })
            addCorner(Card, 13)
            addGlassRim(Card, Theme.WindowBorderTop, Theme.WindowBorderBottom, 0.80, 1)
            addPadding(Card, 14, 16, 14, 16)

            create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 9),
                Parent = Card,
            })

            create("TextLabel", {
                Name = "SectionTitle",
                LayoutOrder = 0,
                Size = UDim2.new(1, 0, 0, 17),
                BackgroundTransparency = 1,
                FontFace = Theme.FontSemiBold,
                Text = secTitle:upper(),
                TextColor3 = Theme.TextMuted,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5,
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

            -- Helper for clickable Keybind Cap
            local function attachKeycap(parentRow, initialKey, onTrigger, onChanged)
                local currentKey = normalizeKeyCode(initialKey)
                local bindEntry = { Key = currentKey, Callback = onTrigger }
                table.insert(Window.Keybinds, bindEntry)

                local cap = create("TextButton", {
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(math.max(21, #keyCodeToLabel(currentKey) * 7 + 10), 20),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = 0.93,
                    AutoButtonColor = false,
                    FontFace = Theme.FontMedium,
                    Text = keyCodeToLabel(currentKey),
                    TextColor3 = Theme.TextMuted,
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
                    cap.Size = UDim2.fromOffset(math.max(21, #txt * 7 + 10), 20)
                    if fromUser then
                        safeCallback(onChanged, newKc)
                    end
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
                            cap.TextColor3 = Theme.TextMuted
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
            -- Component 1: Toggle (Gradient Pill + Blue Glow + Keybind + Crown)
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
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = Card,
                })

                local leftMeta = create("Frame", {
                    Size = UDim2.new(1, -52, 1, 0),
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
                    FontFace = Theme.FontMedium,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 5,
                    Parent = leftMeta,
                })

                -- Switch container with ambient ON glow
                local switchWrap = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(42, 22),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = row,
                })

                local switchGlow = create("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(62, 42),
                    BackgroundTransparency = 1,
                    Image = ASSETS.RadialGlow,
                    ImageColor3 = Theme.Accent,
                    ImageTransparency = value and 0.62 or 1,
                    ZIndex = 4,
                    Parent = switchWrap,
                })

                local switchBtn = create("TextButton", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = value and Color3.fromRGB(255, 255, 255) or Theme.ToggleOffBg,
                    BackgroundTransparency = value and 0 or 0.36,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 6,
                    Parent = switchWrap,
                })
                addCorner(switchBtn, 99)

                local switchGrad = create("UIGradient", {
                    Rotation = 0,
                    Color = ColorSequence.new(Theme.AccentDeep, Theme.AccentBright),
                    Enabled = value,
                    Parent = switchBtn,
                })

                local switchStroke = addStroke(switchBtn, value and Theme.AccentBright or Theme.Border, value and 0.40 or 0.80, 1)

                local knob = create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = value and UDim2.new(1, -19.5, 0.5, 0) or UDim2.new(0, 2.5, 0.5, 0),
                    Size = UDim2.fromOffset(17, 17),
                    BackgroundColor3 = value and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
                    BorderSizePixel = 0,
                    ZIndex = 7,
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

                    switchGrad.Enabled = value
                    tween(switchBtn, 0.18, {
                        BackgroundColor3 = value and Color3.fromRGB(255, 255, 255) or Theme.ToggleOffBg,
                        BackgroundTransparency = value and 0 or 0.36,
                    })
                    tween(switchGlow, 0.22, { ImageTransparency = value and 0.62 or 1 })
                    tween(switchStroke, 0.18, {
                        Color = value and Theme.AccentBright or Theme.Border,
                        Transparency = value and 0.40 or 0.80,
                    })
                    tween(knob, 0.20, {
                        Position = value and UDim2.new(1, -19.5, 0.5, 0) or UDim2.new(0, 2.5, 0.5, 0),
                        BackgroundColor3 = value and Theme.ToggleOnKnob or Theme.ToggleOffKnob,
                    }, Enum.EasingStyle.Quint)

                    if not silent then
                        safeCallback(opts.Callback, value)
                    end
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
                                Duration = 2.4,
                            })
                        end
                    end, opts.OnKeyChanged)
                end

                if opts.Badge then
                    local badgeIcon = createIcon(opts.Badge == true and "crown" or tostring(opts.Badge), 14, Theme.TextMuted, leftMeta, 6)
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
            -- Component 2: Slider (Gradient Fill + Glowing Thumb + Lucide Reset)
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
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = Card,
                })

                create("TextLabel", {
                    Size = UDim2.new(0, 108, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontMedium,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = row,
                })

                -- Real Lucide rotate-ccw Reset button
                local resetBtn = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(18, 18),
                    BackgroundTransparency = 1,
                    Text = "",
                    ZIndex = 6,
                    Parent = row,
                })
                local resetIco, setResetColor = createIcon("rotate-ccw", 13, Theme.TextMuted, resetBtn, 6)
                resetIco.AnchorPoint = Vector2.new(0.5, 0.5)
                resetIco.Position = UDim2.fromScale(0.5, 0.5)

                connect(resetBtn.MouseEnter, function() setResetColor(Theme.TextPrimary, true) end)
                connect(resetBtn.MouseLeave, function() setResetColor(Theme.TextMuted, true) end)

                -- Value label
                local valueLabel = create("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -22, 0.5, 0),
                    Size = UDim2.fromOffset(42, 20),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontSemiBold,
                    Text = formatNumber(value, decimals) .. suffix,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    ZIndex = 5,
                    Parent = row,
                })

                -- Track hitbox
                local trackHit = create("TextButton", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 112, 0.5, 0),
                    Size = UDim2.new(1, -180, 0, 22),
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
                    BackgroundTransparency = 0.25,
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

                local thumb = create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(initPct, 0, 0.5, 0),
                    Size = UDim2.fromOffset(13, 13),
                    BackgroundColor3 = Theme.SliderKnob,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                    Parent = trackBg,
                })
                addCorner(thumb, 99)
                addStroke(thumb, Color3.fromRGB(255, 255, 255), 0.25, 1)

                -- Subtle glowing halo around slider thumb
                local thumbGlow = create("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(26, 26),
                    BackgroundTransparency = 1,
                    Image = ASSETS.RadialGlow,
                    ImageColor3 = Theme.AccentBright,
                    ImageTransparency = 0.58,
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
                    if not silent then
                        safeCallback(opts.Callback, value)
                    end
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
                        tween(thumb, 0.12, { Size = UDim2.fromOffset(15, 15) })
                        tween(thumbGlow, 0.12, { ImageTransparency = 0.35 })
                        updateFromX(input.Position.X)
                        input.Changed:Connect(function()
                            if input.UserInputState == Enum.UserInputState.End then
                                sliding = false
                                tween(thumb, 0.12, { Size = UDim2.fromOffset(13, 13) })
                                tween(thumbGlow, 0.12, { ImageTransparency = 0.58 })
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
                    tween(resetIco, 0.32, { Rotation = -360 }, Enum.EasingStyle.Quint)
                    SliderHandle:Reset()
                end)

                Window.Flags[flag] = value
                Window.Controls[flag] = SliderHandle
                registerRow(name, row)
                return SliderHandle
            end

            --------------------------------------------------------------------
            -- Component 3: Dropdown (Glass Pill + Rotating Lucide Chevron)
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
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = Card,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -132, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontMedium,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 5,
                    Parent = row,
                })

                local trigger = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(124, 27),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = Theme.SurfaceTransparency,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 6,
                    Parent = row,
                })
                addCorner(trigger, 7)
                local trigStroke = addGlassRim(trigger, Theme.WindowBorderTop, Theme.WindowBorderBottom, 0.80, 1)

                local valLbl = create("TextLabel", {
                    Position = UDim2.fromOffset(10, 0),
                    Size = UDim2.new(1, -28, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontRegular,
                    Text = formatSelected(),
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 6,
                    Parent = trigger,
                })

                local chev = createIcon("chevron-down", 13, Theme.TextMuted, trigger, 6)
                chev.AnchorPoint = Vector2.new(1, 0.5)
                chev.Position = UDim2.new(1, -7, 0.5, 0)

                connect(trigger.MouseEnter, function()
                    tween(trigger, 0.12, { BackgroundTransparency = Theme.SurfaceHoverTransparency })
                    tween(trigStroke, 0.12, { Transparency = 0.66 })
                end)
                connect(trigger.MouseLeave, function()
                    tween(trigger, 0.12, { BackgroundTransparency = Theme.SurfaceTransparency })
                    tween(trigStroke, 0.12, { Transparency = 0.80 })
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
                    tween(chev, 0.16, { Rotation = 180 })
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
                        148,
                        function()
                            tween(chev, 0.16, { Rotation = 0 })
                        end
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
                    Size = UDim2.new(1, 0, 0, 31),
                    BackgroundColor3 = accentStyle and Color3.fromRGB(255, 255, 255) or Theme.SurfaceBg,
                    BackgroundTransparency = accentStyle and 0.14 or Theme.SurfaceTransparency,
                    AutoButtonColor = false,
                    FontFace = Theme.FontSemiBold,
                    Text = name,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
                    ZIndex = 6,
                    Parent = Card,
                })
                addCorner(btn, 8)
                if accentStyle then
                    create("UIGradient", {
                        Color = ColorSequence.new(Theme.AccentDeep, Theme.Accent),
                        Parent = btn,
                    })
                end
                local st = addStroke(btn, accentStyle and Theme.AccentBright or Theme.Border, accentStyle and 0.42 or 0.80, 1)

                connect(btn.MouseEnter, function()
                    tween(btn, 0.12, { BackgroundTransparency = accentStyle and 0.04 or Theme.SurfaceHoverTransparency })
                    tween(st, 0.12, { Transparency = accentStyle and 0.22 or 0.66 })
                end)
                connect(btn.MouseLeave, function()
                    tween(btn, 0.12, { BackgroundTransparency = accentStyle and 0.14 or Theme.SurfaceTransparency })
                    tween(st, 0.12, { Transparency = accentStyle and 0.42 or 0.80 })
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
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = Card,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -132, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontMedium,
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
                    Size = UDim2.fromOffset(124, 27),
                    BackgroundColor3 = Theme.SurfaceBg,
                    BackgroundTransparency = Theme.SurfaceTransparency,
                    ZIndex = 6,
                    Parent = row,
                })
                addCorner(boxWrap, 7)
                local boxStroke = addGlassRim(boxWrap, Theme.WindowBorderTop, Theme.WindowBorderBottom, 0.80, 1)

                local box = create("TextBox", {
                    Position = UDim2.fromOffset(9, 0),
                    Size = UDim2.new(1, -18, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontRegular,
                    PlaceholderText = opts.Placeholder or "Type here...",
                    PlaceholderColor3 = Theme.TextMuted,
                    Text = value,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 13,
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
                    tween(boxStroke, 0.14, { Color = Theme.Accent, Transparency = 0.30 })
                end)
                connect(box.FocusLost, function(enterPressed)
                    tween(boxStroke, 0.14, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.80 })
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
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                    Parent = Card,
                })

                create("TextLabel", {
                    Size = UDim2.new(1, -66, 1, 0),
                    BackgroundTransparency = 1,
                    FontFace = Theme.FontMedium,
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

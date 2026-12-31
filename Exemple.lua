--[[
    SynoraHub — Exemple complet GlassUI v5.1 (Liquid Glass tinté par thème, Logs modernisés, Active Features HUD, AFK Eco OLED)
    Clés de test :
      - "SYNORA-PREMIUM" : accès Premium (footer sans timer de clé)
      - "SYNORA-FREE"    : accès Free avec timer 11h 42m dans le footer
      - "SYNORA-SOON"    : accès Free < 15 min (timer orange #F59E0B)
]]

local GlassUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/lecookie54/GlassUI/refs/heads/main/GlassUI.lua?v=" .. tostring(os.time())))()

local function launchMainHub(keyInfo)
    keyInfo = keyInfo or {}

    local Hub = GlassUI:CreateWindow({
        Title = "SynoraHub",
        LogoImage = "rbxthumb://type=Asset&id=92819816460079&w=150&h=150",
        Blur = true,
        BlurSize = 10,
        ToggleKey = Enum.KeyCode.Insert,
        Size = UDim2.fromOffset(880, 505),
        ConfigFolder = "SynoraHub_Configs",
        PerGameConfig = true,   -- Sauvegarde automatique par game.PlaceId
        AutoLoad = true,        -- Charge automatiquement le dernier profil sauvegardé pour ce jeu
        FloatingButton = "Auto", -- "Auto" (toujours visible sur mobile/tactile), true (quand masqué), "Always", ou false
        MinimizeStyle = "Pill",  -- "Pill" (pilule compacte 248×42) ou "Icon" (bouton carré flottant 44×44)
        Watermark = true,        -- Pilule HUD flottante (reste visible même hub fermé avec [Insert])
        KeybindList = true,      -- Mini-carte live des options actives & touches (visible même hub fermé)
        AccentPreset = "Liquid Blue", -- "Liquid Blue" | "Amethyst" | "Emerald" | "Crimson" | "Ice White" | "Sunset Amber"
        Sounds = true,           -- Micro-sons UI doux (désactivables dans Settings)
        DefaultProfile = "Default",
        Profiles = { "Default", "Farm", "Boss" },
        IsPremium = keyInfo.IsPremium ~= false,
        KeyTimeRemaining = keyInfo.KeyTimeRemaining,
        OnUnload = function()
            print("[SynoraHub] Unloaded cleanly!")
        end,
    })

    ----------------------------------------------------------------------------
    -- Onglets de la barre latérale (catégories GENERAL / GAMEPLAY / SYSTEM + pastille d'activité auto)
    ----------------------------------------------------------------------------
    Hub:AddSidebarCategory("GENERAL")
    local DashboardTab = Hub:AddTab({ Name = "Dashboard",         Icon = "home" })
    local AutoFarmTab  = Hub:AddTab({ Name = "Auto Farm",         Icon = "crosshair", Header = "Auto Farm & Live Telemetry" })

    Hub:AddSidebarCategory("GAMEPLAY")
    local SkinsTab     = Hub:AddTab({ Name = "Skin Changer",      Icon = "star",      Header = "3D Skin Changer" })
    local ActionTab    = Hub:AddTab({ Name = "Actions",           Icon = "swords",    Header = "Action Controls" })
    local VisualsTab   = Hub:AddTab({ Name = "Visuals",           Icon = "eye",       Header = "Visuals & Overlay" })
    local MovementTab  = Hub:AddTab({ Name = "Movement",          Icon = "wind",      Header = "Movement Settings" })
    local LocationsTab = Hub:AddTab({ Name = "Locations",         Icon = "map-pin",   Header = "Waypoints & Zones" })
    local InventoryTab = Hub:AddTab({ Name = "Inventory",         Icon = "briefcase", Header = "Items & Utilities" })

    Hub:AddSidebarCategory("SYSTEM")
    local SettingsTab  = Hub:AddTab({ Name = "Settings & Config", Icon = "settings",  Header = "Settings & Configuration" })

    ----------------------------------------------------------------------------
    -- Dashboard (Grille Bento 2 colonnes)
    ----------------------------------------------------------------------------
    local FavoritesCard = DashboardTab:AddSection({ Title = "PINNED FAVORITES", Side = "Left" })

    FavoritesCard:AddToggle({
        Name = "Primary task mode",
        Flag = "PrimaryTask",
        Default = true,
        Tooltip = "Active la routine principale. Cliquez sur l'icône engrenage pour régler le délai et la priorité.",
        Settings = function(sub)
            sub:AddSlider({
                Name = "Task delay",
                Flag = "PrimaryTaskDelay",
                Min = 0,
                Max = 5,
                Default = 0.5,
                Decimals = 1,
                Increment = 0.1,
                Suffix = "s",
                SpecialValues = { [0] = "Instant" },
            })
            sub:AddDropdown({
                Name = "Priority",
                Flag = "PrimaryTaskPriority",
                Options = { "Nearest", "Highest Reward", "Lowest HP" },
                Default = "Nearest",
            })
            sub:AddToggle({
                Name = "Auto retry",
                Flag = "PrimaryTaskRetry",
                Default = true,
            })
        end,
        Callback = function(state)
            print("Primary task mode:", state)
        end,
    })

    FavoritesCard:AddToggle({
        Name = "Secondary routine",
        Flag = "SecondaryRoutine",
        Default = false,
        Callback = function(state)
            print("Secondary routine:", state)
        end,
    })

    FavoritesCard:AddDropdown({
        Name = "Task strategy",
        Flag = "TaskStrategy",
        Options = { "Optimal route", "Balanced", "Fast cycle", "Safe mode" },
        Default = "Optimal route",
        Callback = function(selected)
            print("Task strategy:", selected)
        end,
    })

    FavoritesCard:AddDropdown({
        Name = "Loadout preset",
        Flag = "LoadoutPreset",
        Options = { "Preset Alpha", "Preset Beta", "Preset Gamma" },
        Default = "Preset Alpha",
        Callback = function(selected)
            print("Loadout preset:", selected)
        end,
    })

    FavoritesCard:AddToggle({
        Name = "Auto collect rewards",
        Flag = "AutoCollect",
        Default = true,
        Badge = "crown",
        Callback = function(state)
            print("Auto collect:", state)
        end,
    })

    local VisualsCard = DashboardTab:AddSection({ Title = "VISUALS & DISPLAY", Side = "Left" })

    VisualsCard:AddToggle({
        Name = "Highlight markers",
        Flag = "HighlightMarkers",
        Default = true,
        Keybind = Enum.KeyCode.V,
        ColorPicker = {
            Flag = "HighlightColor",
            Default = Color3.fromRGB(59, 130, 246),
            Transparency = 0.25,
            Callback = function(col, trans)
                -- print("Highlight color:", col, trans)
            end,
        },
        Callback = function(state)
            print("Highlight markers:", state)
        end,
    })

    VisualsCard:AddToggle({
        Name = "Distance indicators",
        Flag = "DistanceIndicators",
        Default = false,
    })

    VisualsCard:AddToggle({
        Name = "Item labels",
        Flag = "ItemLabels",
        Default = false,
    })

    local ActionCard = DashboardTab:AddSection({ Title = "ACTIONS & CONTROLS", Side = "Right" })

    ActionCard:AddToggle({
        Name = "Quick assist",
        Flag = "QuickAssist",
        Default = true,
        Keybind = Enum.KeyCode.F,
        Callback = function(state)
            print("Quick assist:", state)
        end,
    })

    ActionCard:AddToggle({
        Name = "Auto guard",
        Flag = "AutoGuard",
        Default = false,
        Keybind = Enum.KeyCode.G,
    })

    ActionCard:AddSlider({
        Name = "Camera FOV",
        Flag = "CameraFOV",
        Min = 40,
        Max = 150,
        Default = 120,
        Suffix = "°",
        Tooltip = "Ajuste le champ de vision de la caméra. Cliquez sur la valeur pour saisir un nombre exact.",
    })

    ActionCard:AddSlider({
        Name = "Scale multiplier",
        Flag = "ScaleMultiplier",
        Min = 1.0,
        Max = 5.0,
        Default = 2.5,
        Decimals = 1,
        Increment = 0.1,
        Suffix = "×",
    })

    ActionCard:AddToggle({
        Name = "Smart combo chain",
        Flag = "ComboChain",
        Default = false,
        Badge = "crown",
    })

    local MovementCard = DashboardTab:AddSection({ Title = "MOVEMENT", Side = "Right" })

    MovementCard:AddSlider({
        Name = "Speed value",
        Flag = "SpeedValue",
        Min = 16,
        Max = 150,
        Default = 75,
    })

    MovementCard:AddSlider({
        Name = "Jump height",
        Flag = "JumpHeight",
        Min = 50,
        Max = 200,
        Default = 120,
    })

    MovementCard:AddToggle({
        Name = "Air jump mode",
        Flag = "AirJump",
        Default = false,
    })

    ----------------------------------------------------------------------------
    -- Onglet Auto Farm (démonstration complète des nouveaux composants v4.0)
    ----------------------------------------------------------------------------
    local FarmTelemetry = AutoFarmTab:AddSection({ Title = "LIVE TELEMETRY", Side = "Left" })

    local FarmStatus = FarmTelemetry:AddStatusBadge({
        Label = "Farm engine",
        Status = "En pause",
        State = "paused",
    })

    local FarmStats = FarmTelemetry:AddStatGrid({
        Columns = 2,
        Items = {
            { Id = "pets",    Label = "Pets",    Value = "6 / 6" },
            { Id = "targets", Label = "Cibles",  Value = "0" },
            { Id = "gains",   Label = "Gains/h", Value = "0" },
            { Id = "session", Label = "Session", Value = "00:00" },
        },
    })

    -- Barre de progression lumineuse (niveau / quête / inventaire)
    local FarmProgress = FarmTelemetry:AddProgressBar({
        Name = "Quest progress",
        Value = 78,
        Min = 0,
        Max = 100,
        RightText = "Lv. 42 · 78%",
    })

    local FarmLogsCard = AutoFarmTab:AddSection({ Title = "LIVE ACTIVITY LOGS", Side = "Left" })
    local FarmLogs = FarmLogsCard:AddLogViewer({
        Height = 138,
        MaxLines = 100,
        ShowTimestamps = true,
    })
    FarmLogs:Info("SynoraHub farm engine initialized")
    FarmLogs:Drop("Obtained Mythic Crystal (+250 XP)")
    FarmLogs:Warn("Inventory at 78% capacity")

    local FarmControls = AutoFarmTab:AddSection({ Title = "FARM CONTROLS", Side = "Right" })

    local farmCycles = 0
    local farmStart = os.time()

    -- Toggle avec boucle managée (pcall, délai dynamique lié au slider "FarmDelay", arrêt auto sur Stop all)
    FarmControls:AddLoopToggle({
        Name = "Auto Farm",
        Flag = "AutoFarm",
        Default = false,
        Keybind = Enum.KeyCode.E,
        Delay = "FarmDelay", -- Suit dynamiquement la valeur du slider ci-dessous
        Settings = function(sub)
            sub:AddSlider({
                Name = "Max range",
                Flag = "FarmRange",
                Min = 0,
                Max = 500,
                Default = 0,
                Suffix = "m",
                SpecialValues = { [0] = "Infini" },
            })
            sub:AddToggle({
                Name = "Prioritize bosses",
                Flag = "FarmBosses",
                Default = true,
            })
        end,
        OnStart = function()
            farmStart = os.time()
            FarmStatus:Set("Actif", "active")
            FarmLogs:Info("Auto Farm started")
        end,
        OnStop = function()
            FarmStatus:Set("En pause", "paused")
            FarmLogs:Warn("Auto Farm paused")
        end,
        Loop = function()
            farmCycles = farmCycles + 1
            local elapsed = math.max(1, os.time() - farmStart)
            local mins = math.floor(elapsed / 60)
            local secs = elapsed % 60
            local pct = (78 + farmCycles * 2) % 101
            FarmStats:SetAll({
                targets = tostring((farmCycles % 12) + 1),
                gains   = tostring(math.floor(farmCycles * 3600 / elapsed)),
                session = string.format("%02d:%02d", mins, secs),
            })
            FarmProgress:Set(pct, string.format("Lv. 42 · %d%%", pct))
            if farmCycles % 4 == 0 then
                FarmLogs:Drop("Cycle #" .. tostring(farmCycles) .. " completed (+120 coins)")
            end
        end,
    })

    -- Dropdown avancé : Searchable + Multi + bouton ↻ OnRefresh intégré
    local zoneList = {
        "Spawn Plaza", "Emerald Forest", "Crystal Cave", "Frost Peak",
        "Volcano Core", "Sky Citadel", "Void Sanctum", "Cyber District",
    }
    FarmControls:AddDropdown({
        Name = "Target zones",
        Flag = "TargetZones",
        Options = zoneList,
        Default = { "Spawn Plaza", "Crystal Cave" },
        Multi = true,
        Searchable = true,
        OnRefresh = function(dd)
            Hub:Notify({ Text = "Zones scanned (" .. tostring(#zoneList) .. ")", Type = "info", Duration = 2 })
            return zoneList -- Appelle automatiquement dd:SetValues(zoneList)
        end,
    })

    -- Slider intelligent : SpecialValues (0 = Infini) + clic sur la valeur pour taper au clavier
    FarmControls:AddSlider({
        Name = "Loop delay",
        Flag = "FarmDelay",
        Min = 0,
        Max = 5,
        Default = 0.5,
        Decimals = 1,
        Increment = 0.1,
        Suffix = "s",
        SpecialValues = { [0] = "Infini" },
    })

    ----------------------------------------------------------------------------
    -- Onglet 3D Skin Changer (ViewportFrame interactif 360° + catégories + raretés)
    ----------------------------------------------------------------------------
    local function makePart(parent, size, cf, color, mat, shape)
        local p = Instance.new("Part")
        p.Size = size
        p.CFrame = cf
        p.Color = color
        p.Material = mat or Enum.Material.SmoothPlastic
        if shape then p.Shape = shape end
        p.Anchored = true
        p.CanCollide = false
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.Parent = parent
        return p
    end

    local function buildKarambitFade()
        local m = Instance.new("Model")
        -- Curved fade blade (4 angled segments: magenta -> violet -> cyan)
        makePart(m, Vector3.new(0.14, 0.72, 0.42), CFrame.new(-0.32, 0.35, 0) * CFrame.Angles(0, 0, math.rad(18)),  Color3.fromRGB(168, 85, 247), Enum.Material.Neon)
        makePart(m, Vector3.new(0.13, 0.72, 0.36), CFrame.new(-0.56, 0.96, 0) * CFrame.Angles(0, 0, math.rad(6)),   Color3.fromRGB(232, 121, 249), Enum.Material.Neon)
        makePart(m, Vector3.new(0.11, 0.65, 0.26), CFrame.new(-0.58, 1.54, 0) * CFrame.Angles(0, 0, math.rad(-14)), Color3.fromRGB(192, 132, 252), Enum.Material.Neon)
        makePart(m, Vector3.new(0.08, 0.50, 0.14), CFrame.new(-0.42, 1.98, 0) * CFrame.Angles(0, 0, math.rad(-32)), Color3.fromRGB(56, 189, 248), Enum.Material.Neon)
        -- Ergonomic dark handle
        makePart(m, Vector3.new(0.24, 0.45, 0.44), CFrame.new(0.10, -0.05, 0) * CFrame.Angles(0, 0, math.rad(-42)), Color3.fromRGB(30, 34, 42), Enum.Material.Metal)
        makePart(m, Vector3.new(0.24, 0.65, 0.40), CFrame.new(0.56, -0.30, 0) * CFrame.Angles(0, 0, math.rad(-68)), Color3.fromRGB(24, 28, 36), Enum.Material.Metal)
        -- Finger ring (cyan-violet)
        local ring = makePart(m, Vector3.new(0.22, 0.62, 0.62), CFrame.new(1.06, -0.38, 0) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(56, 189, 248), Enum.Material.Neon, Enum.PartType.Cylinder)
        ring.Size = Vector3.new(0.20, 0.56, 0.56)
        makePart(m, Vector3.new(0.24, 0.30, 0.30), CFrame.new(1.06, -0.38, 0) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(14, 18, 28), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
        return m
    end

    local function buildClassicSword()
        local m = Instance.new("Model")
        makePart(m, Vector3.new(0.14, 2.8, 0.34), CFrame.new(0, 1.35, 0), Color3.fromRGB(195, 206, 222), Enum.Material.Metal)
        makePart(m, Vector3.new(0.12, 0.45, 0.24), CFrame.new(0, 2.90, 0) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(215, 225, 240), Enum.Material.Metal)
        makePart(m, Vector3.new(0.26, 0.20, 1.15), CFrame.new(0, -0.05, 0), Color3.fromRGB(234, 179, 8), Enum.Material.Metal)
        makePart(m, Vector3.new(0.22, 0.85, 0.24), CFrame.new(0, -0.58, 0), Color3.fromRGB(45, 52, 66), Enum.Material.Fabric)
        makePart(m, Vector3.new(0.32, 0.32, 0.32), CFrame.new(0, -1.06, 0), Color3.fromRGB(234, 179, 8), Enum.Material.Metal, Enum.PartType.Ball)
        return m
    end

    local function buildDefaultKnife()
        local m = Instance.new("Model")
        makePart(m, Vector3.new(0.12, 1.75, 0.38), CFrame.new(0, 0.85, 0), Color3.fromRGB(150, 162, 178), Enum.Material.Metal)
        makePart(m, Vector3.new(0.10, 0.36, 0.24), CFrame.new(0, 1.82, -0.04) * CFrame.Angles(math.rad(-25), 0, 0), Color3.fromRGB(175, 188, 205), Enum.Material.Metal)
        makePart(m, Vector3.new(0.24, 0.16, 0.56), CFrame.new(0, -0.04, 0), Color3.fromRGB(202, 138, 4), Enum.Material.Metal)
        makePart(m, Vector3.new(0.22, 0.86, 0.30), CFrame.new(0, -0.55, 0), Color3.fromRGB(32, 37, 46), Enum.Material.Metal)
        return m
    end

    local function buildCyberKatana()
        local m = Instance.new("Model")
        makePart(m, Vector3.new(0.08, 3.2, 0.20), CFrame.new(0, 1.55, 0), Color3.fromRGB(56, 189, 248), Enum.Material.Neon)
        makePart(m, Vector3.new(0.12, 3.1, 0.10), CFrame.new(0, 1.52, 0.09), Color3.fromRGB(24, 34, 52), Enum.Material.Metal)
        makePart(m, Vector3.new(0.30, 0.12, 0.58), CFrame.new(0, -0.05, 0), Color3.fromRGB(59, 130, 246), Enum.Material.Metal)
        makePart(m, Vector3.new(0.18, 0.98, 0.22), CFrame.new(0, -0.60, 0), Color3.fromRGB(18, 24, 36), Enum.Material.Metal)
        return m
    end

    local function buildPhantomPistol()
        local m = Instance.new("Model")
        makePart(m, Vector3.new(0.34, 0.42, 1.95), CFrame.new(0, 0.35, -0.20), Color3.fromRGB(26, 33, 46), Enum.Material.Metal)
        makePart(m, Vector3.new(0.36, 0.10, 1.65), CFrame.new(0, 0.50, -0.25), Color3.fromRGB(139, 92, 246), Enum.Material.Neon)
        makePart(m, Vector3.new(0.30, 0.92, 0.42), CFrame.new(0, -0.22, 0.48) * CFrame.Angles(math.rad(-16), 0, 0), Color3.fromRGB(20, 25, 36), Enum.Material.Metal)
        makePart(m, Vector3.new(0.16, 0.16, 0.35), CFrame.new(0, 0.35, -1.25), Color3.fromRGB(148, 163, 184), Enum.Material.Metal)
        return m
    end

    local function buildSolarRifle()
        local m = Instance.new("Model")
        makePart(m, Vector3.new(0.36, 0.50, 2.50), CFrame.new(0, 0.25, 0), Color3.fromRGB(30, 38, 52), Enum.Material.Metal)
        makePart(m, Vector3.new(0.38, 0.12, 2.10), CFrame.new(0, 0.42, -0.10), Color3.fromRGB(249, 115, 22), Enum.Material.Neon)
        makePart(m, Vector3.new(0.20, 0.20, 1.25), CFrame.new(0, 0.30, -1.75), Color3.fromRGB(70, 82, 100), Enum.Material.Metal)
        makePart(m, Vector3.new(0.28, 0.78, 0.38), CFrame.new(0, -0.32, 0.45) * CFrame.Angles(math.rad(-14), 0, 0), Color3.fromRGB(22, 28, 40), Enum.Material.Metal)
        makePart(m, Vector3.new(0.26, 0.65, 0.32), CFrame.new(0, -0.25, -0.35) * CFrame.Angles(math.rad(12), 0, 0), Color3.fromRGB(249, 115, 22), Enum.Material.Metal)
        makePart(m, Vector3.new(0.32, 0.54, 0.90), CFrame.new(0, 0.15, 1.55), Color3.fromRGB(24, 30, 42), Enum.Material.Metal)
        return m
    end

    local function buildNeonDagger(bladeCol, hiltCol)
        return function()
            local m = Instance.new("Model")
            makePart(m, Vector3.new(0.11, 1.9, 0.28), CFrame.new(0, 0.95, 0), bladeCol, Enum.Material.Neon)
            makePart(m, Vector3.new(0.24, 0.14, 0.62), CFrame.new(0, -0.04, 0), hiltCol, Enum.Material.Metal)
            makePart(m, Vector3.new(0.18, 0.80, 0.22), CFrame.new(0, -0.52, 0), Color3.fromRGB(22, 28, 40), Enum.Material.Metal)
            return m
        end
    end

    local function buildColorPistol(accentCol)
        return function()
            local m = Instance.new("Model")
            makePart(m, Vector3.new(0.32, 0.40, 1.85), CFrame.new(0, 0.34, -0.18), Color3.fromRGB(24, 30, 44), Enum.Material.Metal)
            makePart(m, Vector3.new(0.35, 0.11, 1.55), CFrame.new(0, 0.48, -0.22), accentCol, Enum.Material.Neon)
            makePart(m, Vector3.new(0.28, 0.86, 0.40), CFrame.new(0, -0.20, 0.44) * CFrame.Angles(math.rad(-16), 0, 0), Color3.fromRGB(18, 24, 35), Enum.Material.Metal)
            return m
        end
    end

    SkinsTab:AddSkinChanger({
        Flag = "SelectedSkin",
        Categories = { "Knives", "Guns" },
        Rarities = {
            { Name = "Unique",    Color = Color3.fromRGB(249, 115, 22) },
            { Name = "Ancient",   Color = Color3.fromRGB(139, 92, 246) },
            { Name = "Godly",     Color = Color3.fromRGB(236, 72, 153) },
            { Name = "Vintage",   Color = Color3.fromRGB(234, 179, 8) },
            { Name = "Legendary", Color = Color3.fromRGB(239, 68, 68) },
            { Name = "Custom",    Color = Color3.fromRGB(56, 189, 248) },
        },
        Columns = 4,
        AutoRotate = true,
        AutoEquip = true,
        Skins = {
            { Id = "karambit_fade",   Name = "Karambit",      Category = "Knives", Rarity = "Custom",    BuildModel = buildKarambitFade, Zoom = 0.98 },
            { Id = "classic_sword",   Name = "Classic Sword", Category = "Knives", Rarity = "Vintage",   BuildModel = buildClassicSword, RotationOffset = CFrame.Angles(0, 0, math.rad(-55)), Zoom = 0.98 },
            { Id = "default_knife",   Name = "Default Knife", Category = "Knives", Rarity = "Unique",    BuildModel = buildDefaultKnife, RotationOffset = CFrame.Angles(0, 0, math.rad(-55)), Zoom = 0.98 },
            { Id = "cyber_katana",    Name = "Cyber Katana",  Category = "Knives", Rarity = "Godly",     BuildModel = buildCyberKatana,  RotationOffset = CFrame.Angles(0, 0, math.rad(-52)), Zoom = 1.00 },
            { Id = "crimson_edge",    Name = "Crimson Edge",  Category = "Knives", Rarity = "Godly",     BuildModel = buildNeonDagger(Color3.fromRGB(236, 72, 153), Color3.fromRGB(244, 114, 182)), RotationOffset = CFrame.Angles(0, 0, math.rad(-52)) },
            { Id = "void_fang",       Name = "Void Fang",     Category = "Knives", Rarity = "Ancient",   BuildModel = buildNeonDagger(Color3.fromRGB(139, 92, 246), Color3.fromRGB(167, 139, 250)), RotationOffset = CFrame.Angles(0, 0, math.rad(-52)) },
            { Id = "inferno_fang",    Name = "Inferno Fang",  Category = "Knives", Rarity = "Legendary", BuildModel = buildNeonDagger(Color3.fromRGB(239, 68, 68),  Color3.fromRGB(252, 165, 165)), RotationOffset = CFrame.Angles(0, 0, math.rad(-52)) },
            { Id = "frost_shard",     Name = "Frost Shard",   Category = "Knives", Rarity = "Custom",    BuildModel = buildNeonDagger(Color3.fromRGB(56, 189, 248), Color3.fromRGB(186, 230, 253)), RotationOffset = CFrame.Angles(0, 0, math.rad(-52)) },
            { Id = "phantom_pistol",  Name = "Phantom",       Category = "Guns",   Rarity = "Ancient",   BuildModel = buildPhantomPistol, RotationOffset = CFrame.Angles(0, math.rad(90), 0), Zoom = 1.00 },
            { Id = "solar_rifle",     Name = "Solar Rifle",   Category = "Guns",   Rarity = "Unique",    BuildModel = buildSolarRifle,    RotationOffset = CFrame.Angles(0, math.rad(90), 0), Zoom = 1.00 },
            { Id = "rose_deagle",     Name = "Rose Deagle",   Category = "Guns",   Rarity = "Godly",     BuildModel = buildColorPistol(Color3.fromRGB(236, 72, 153)), RotationOffset = CFrame.Angles(0, math.rad(90), 0) },
            { Id = "gold_luger",      Name = "Gold Luger",    Category = "Guns",   Rarity = "Vintage",   BuildModel = buildColorPistol(Color3.fromRGB(234, 179, 8)),  RotationOffset = CFrame.Angles(0, math.rad(90), 0) },
            { Id = "ruby_revolver",   Name = "Ruby Revolver", Category = "Guns",   Rarity = "Legendary", BuildModel = buildColorPistol(Color3.fromRGB(239, 68, 68)),  RotationOffset = CFrame.Angles(0, math.rad(90), 0) },
        },
        OnSelect = function(skin)
            print("[SynoraHub Skins] Preview:", skin.Name, skin.Rarity)
        end,
        OnEquip = function(skin, isEquipped)
            print("[SynoraHub Skins]", isEquipped and "Equipped:" or "Unequipped:", skin.Name)
        end,
        OnReset = function(category)
            print("[SynoraHub Skins] Restored default skin for:", category)
        end,
        OnFavorite = function(skin, isFav)
            print("[SynoraHub Skins] Favorite:", skin.Name, isFav)
        end,
    })

    ----------------------------------------------------------------------------
    -- Onglet Visuals (Color Picker Liquid Glass + Sélecteur de joueurs auto)
    ----------------------------------------------------------------------------
    local VisColorsCard = VisualsTab:AddSection({ Title = "ESP COLORS & STYLES", Side = "Left" })

    VisColorsCard:AddToggle({
        Name = "Player Chams",
        Flag = "PlayerChams",
        Default = true,
        ColorPicker = {
            Flag = "ChamsColor",
            Default = Color3.fromRGB(56, 189, 248),
            Transparency = 0.35,
            Rainbow = false,
        },
    })

    VisColorsCard:AddColorPicker({
        Name = "Accent glow color",
        Flag = "AccentGlowColor",
        Default = Color3.fromRGB(139, 92, 246),
        Transparency = 0.15,
        Rainbow = false,
        Callback = function(col, trans)
            -- print("Accent glow:", col, trans)
        end,
    })

    local VisPlayersCard = VisualsTab:AddSection({ Title = "PLAYER TARGETING", Side = "Right" })

    VisPlayersCard:AddPlayerDropdown({
        Name = "Spectate / Focus",
        Flag = "FocusPlayer",
        ExcludeLocalPlayer = false,
        Searchable = true,
        Callback = function(plr)
            if plr then
                Hub:Notify({ Text = "Selected player: " .. plr.DisplayName, Type = "info", Duration = 2 })
            end
        end,
    })

    VisPlayersCard:AddPlayerDropdown({
        Name = "Whitelist players",
        Flag = "WhitelistPlayers",
        ExcludeLocalPlayer = true,
        Multi = true,
        Searchable = true,
    })

    ----------------------------------------------------------------------------
    -- Onglet Settings & Config (IgnoreStopAll, Mode Éco AFK, Dialog, Unload)
    ----------------------------------------------------------------------------
    local ConfigCard = SettingsTab:AddSection({ Title = "INTERFACE & PROFILES", Side = "Left" })

    ConfigCard:AddKeybind({
        Name = "Toggle UI Keybind",
        Flag = "UIToggleKey",
        Default = Enum.KeyCode.Insert,
        OnChanged = function(key)
            Hub:SetToggleKey(key)
        end,
    })

    -- IgnoreStopAll = true : reste activé même quand on clique sur "Stop all"
    ConfigCard:AddToggle({
        Name = "Anti-AFK (Keep on Stop all)",
        ShortName = "Anti-AFK",
        Flag = "AntiAFK",
        Default = true,
        IgnoreStopAll = true,
        Tooltip = "Empêche l'expulsion AFK et reste protégé lorsque vous cliquez sur Stop all.",
    })

    ConfigCard:AddToggle({
        Name = "Show Watermark HUD",
        Flag = "ShowWatermark",
        Default = true,
        IgnoreStopAll = true,
        HideFromKeybindList = true,
        Callback = function(state)
            Hub:SetWatermark(state)
        end,
    })

    ConfigCard:AddToggle({
        Name = "Show Active Features HUD",
        Flag = "ShowKeybindList",
        Default = true,
        IgnoreStopAll = true,
        HideFromKeybindList = true,
        Callback = function(state)
            Hub:SetKeybindList(state)
        end,
    })

    ConfigCard:AddDropdown({
        Name = "HUD filter mode",
        Flag = "HudFilterMode",
        Options = { "All active", "Keybinds only" },
        Default = "All active",
        Tooltip = "Choisissez d'afficher toutes les options actives ou uniquement celles avec raccourci clavier.",
        Callback = function(mode)
            Hub:SetKeybindListMode(mode)
        end,
    })

    ConfigCard:AddButton({
        Name = "Enable AFK Eco Screen",
        Tooltip = "Coupe le rendu 3D + limite les FPS à 15 pour économiser GPU et batterie.",
        Callback = function()
            Hub:SetAfkScreen(true, function(elapsed, live)
                return {
                    { Label = "Cycles", Value = tostring(farmCycles) },
                    { Label = "Status", Value = Hub.Flags.AutoFarm.Value and "Farming" or "Idle" },
                    { Label = "Net",    Value = live.NetText },
                }
            end, { FpsCap = 15 })
        end,
    })

    ConfigCard:AddButton({
        Name = "Save current profile",
        Primary = true,
        Callback = function()
            Hub:SaveConfig()
        end,
    })

    ConfigCard:AddButton({
        Name = "Export Share Code",
        Icon = "copy",
        Tooltip = "Copie un code SYNORA1:... contenant toute votre config + thème pour le partager sur Discord.",
        Callback = function()
            Hub:ExportConfig(true)
        end,
    })

    ConfigCard:AddButton({
        Name = "Import Share Code",
        Icon = "clipboard",
        Tooltip = "Collez le code de profil d'un ami pour appliquer instantanément ses réglages.",
        Callback = function()
            Hub:OpenImportDialog()
        end,
    })

    local InfoCard = SettingsTab:AddSection({ Title = "APPEARANCE & ABOUT", Side = "Right" })
    InfoCard:AddDropdown({
        Name = "Accent theme",
        Flag = "AccentTheme",
        Options = Hub:GetAccentPresets(),
        Default = "Liquid Blue",
        Tooltip = "Change dynamiquement la couleur d'accent de toute l'interface en 1 clic.",
        Callback = function(preset)
            Hub:SetAccent(preset)
        end,
    })
    InfoCard:AddToggle({
        Name = "UI Micro-sounds",
        Flag = "UISounds",
        Default = true,
        IgnoreStopAll = true,
        HideFromKeybindList = true,
        Tooltip = "Active de légers clics audio sur les onglets, toggles et notifications.",
        Callback = function(state)
            Hub:SetSoundsEnabled(state)
        end,
    })
    InfoCard:AddSlider({
        Name = "UI Opacity",
        Flag = "UIOpacity",
        Min = 50,
        Max = 96,
        Default = 78,
        Suffix = "%",
        Callback = function(val)
            Hub:SetOpacity(val)
        end,
    })
    InfoCard:AddSlider({
        Name = "UI Scale",
        Flag = "UIScale",
        Min = 0.8,
        Max = 1.2,
        Default = 1.0,
        Decimals = 2,
        Increment = 0.05,
        Suffix = "×",
        Callback = function(val)
            Hub:SetScale(val)
        end,
    })
    InfoCard:AddDropdown({
        Name = "Minimize style",
        Flag = "MinimizeStyle",
        Options = { "Pill", "Icon" },
        Default = "Pill",
        Callback = function(style)
            Hub:SetMinimizeStyle(style)
        end,
    })
    InfoCard:AddButton({
        Name = "Join Discord",
        Icon = "discord",
        Callback = function()
            Hub:OpenDiscord("https://discord.gg/5w6ZKtkbx5")
        end,
    })
    InfoCard:AddLabel("SynoraHub · GlassUI v" .. GlassUI.Version .. " — PlaceId: " .. Hub.PlaceId)
    InfoCard:AddButton({
        Name = "Unload SynoraHub",
        Icon = "power",
        Callback = function()
            Hub:Dialog({
                Title = "Unload SynoraHub?",
                Text = "All active loops, connections and UI elements will be stopped cleanly.",
                Danger = true,
                ConfirmText = "Unload",
                CancelText = "Cancel",
                OnConfirm = function()
                    Hub:Unload()
                end,
            })
        end,
    })

    -- Exemple d'accès direct aux Flags globaux :
    -- print("AutoFarm flag:", Hub.Flags.AutoFarm.Value)

    Hub:Notify({
        Text = "Key verified",
        Type = "info",
        Duration = 3,
    })
end

--------------------------------------------------------------------------------
-- Key Loader (AutoVerify = true ouvre directement si la clé sauvegardée est valide)
--------------------------------------------------------------------------------
GlassUI:CreateKeyLoader({
    Title = "SynoraHub",
    Subtitle = "Enter your access key to continue",
    FooterText = "Secure loader",
    LogoImage = "rbxthumb://type=Asset&id=92819816460079&w=150&h=150",
    ToggleKey = Enum.KeyCode.Insert,
    ConfigFolder = "SynoraHub_Configs",
    SaveKeyFile = "saved_key.txt",
    RememberDefault = true,
    AutoVerify = true,
    GetKeyUrl = "https://discord.gg/5w6ZKtkbx5",
    DiscordUrl = "https://discord.gg/5w6ZKtkbx5",
    Blur = true,
    BlurSize = 10,
    Snow = true,
    SnowCount = 30,

    Verify = function(key)
        task.wait(0.6)
        local upper = key:upper()
        if upper == "SYNORA-PREMIUM" then
            return true, { IsPremium = true }
        elseif upper == "SYNORA-FREE" or upper == "TEST" then
            return true, { IsPremium = false, KeyTimeRemaining = 11 * 3600 + 42 * 60 }
        elseif upper == "SYNORA-SOON" then
            return true, { IsPremium = false, KeyTimeRemaining = 12 * 60 + 30 }
        end
        return false, "Invalid access key"
    end,

    OnSuccess = function(validKey, keyInfo)
        launchMainHub(keyInfo)
    end,
})

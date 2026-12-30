--[[
    SynoraHub — Exemple complet GlassUI v4.0 (Key Loader + Composants Farm + Helpers Hub)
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
        DefaultProfile = "Default",
        Profiles = { "Default", "Farm", "Boss" },
        IsPremium = keyInfo.IsPremium ~= false,
        KeyTimeRemaining = keyInfo.KeyTimeRemaining,
        OnUnload = function()
            print("[SynoraHub] Unloaded cleanly!")
        end,
    })

    ----------------------------------------------------------------------------
    -- Onglets de la barre latérale (avec pastille bleue d'activité automatique)
    ----------------------------------------------------------------------------
    local DashboardTab = Hub:AddTab({ Name = "Dashboard",         Icon = "home" })
    local AutoFarmTab  = Hub:AddTab({ Name = "Auto Farm",         Icon = "crosshair", Header = "Auto Farm & Live Telemetry" })
    local ActionTab    = Hub:AddTab({ Name = "Actions",           Icon = "swords",    Header = "Action Controls" })
    local VisualsTab   = Hub:AddTab({ Name = "Visuals",           Icon = "eye",       Header = "Visuals & Overlay" })
    local MovementTab  = Hub:AddTab({ Name = "Movement",          Icon = "wind",      Header = "Movement Settings" })
    local LocationsTab = Hub:AddTab({ Name = "Locations",         Icon = "map-pin",   Header = "Waypoints & Zones" })
    local InventoryTab = Hub:AddTab({ Name = "Inventory",         Icon = "briefcase", Header = "Items & Utilities" })
    local SettingsTab  = Hub:AddTab({ Name = "Settings & Config", Icon = "settings",  Header = "Settings & Configuration" })

    ----------------------------------------------------------------------------
    -- Dashboard (Grille Bento 2 colonnes)
    ----------------------------------------------------------------------------
    local FavoritesCard = DashboardTab:AddSection({ Title = "PINNED FAVORITES", Side = "Left" })

    FavoritesCard:AddToggle({
        Name = "Primary task mode",
        Flag = "PrimaryTask",
        Default = true,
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
        end,
        OnStop = function()
            FarmStatus:Set("En pause", "paused")
        end,
        Loop = function()
            farmCycles = farmCycles + 1
            local elapsed = math.max(1, os.time() - farmStart)
            local mins = math.floor(elapsed / 60)
            local secs = elapsed % 60
            FarmStats:SetAll({
                targets = tostring((farmCycles % 12) + 1),
                gains   = tostring(math.floor(farmCycles * 3600 / elapsed)),
                session = string.format("%02d:%02d", mins, secs),
            })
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
    -- Onglet Settings & Config (IgnoreStopAll, Mode Éco AFK, Unload)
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
        Flag = "AntiAFK",
        Default = true,
        IgnoreStopAll = true,
    })

    ConfigCard:AddButton({
        Name = "Enable AFK Eco Screen",
        Callback = function()
            Hub:SetAfkScreen(true, function(elapsed)
                return {
                    { Label = "Cycles", Value = tostring(farmCycles) },
                    { Label = "Status", Value = Hub.Flags.AutoFarm.Value and "Farming" or "Idle" },
                    { Label = "Mode",   Value = "Eco 3D Off" },
                }
            end)
        end,
    })

    ConfigCard:AddButton({
        Name = "Save current profile",
        Primary = true,
        Callback = function()
            Hub:SaveConfig()
        end,
    })

    local InfoCard = SettingsTab:AddSection({ Title = "APPEARANCE & ABOUT", Side = "Right" })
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
    InfoCard:AddLabel("SynoraHub · GlassUI v" .. GlassUI.Version .. " — PlaceId: " .. Hub.PlaceId)
    InfoCard:AddButton({
        Name = "Unload SynoraHub",
        Callback = function()
            Hub:Unload()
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
    GetKeyUrl = "https://synorahub.example/get-key",
    DiscordUrl = "https://discord.gg/synorahub",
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

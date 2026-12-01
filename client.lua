local S = { health = 100, armour = 0, food = 100, water = 100 }
local lastSent = ''

local function nui(msg) SendNUIMessage(msg) end
local function clamp(v) return math.max(0, math.min(100, v)) end

-- true when ESX or QBCore supplies food / water
local function externalNeeds()
    local fw = Config.Framework
    if fw == 'esx' or fw == 'qb' or fw == 'qbox' then return true end
    if fw == 'auto' then
        return GetResourceState('es_extended') == 'started' or GetResourceState('qb-core') == 'started'
            or GetResourceState('qbx_core') == 'started'
    end
    return false
end

-- Qbox: only show the HUD once a character is loaded (not on the character screen)
local function loggedIn()
    local fw = Config.Framework
    if fw == 'qbox' or (fw == 'auto' and GetResourceState('qbx_core') == 'started') then
        return LocalPlayer.state.isLoggedIn == true
    end
    return true
end

-- UI setup. The UI tells us when it has loaded, so nothing is lost on start/restart.
local function sendSetup()
    nui({ type = 'config', cornerMask = not Config.UseCircleMask })
    nui({ type = 'layout', left = Config.Ui.left, bottom = Config.Ui.bottom, size = Config.Ui.size })
end

RegisterNUICallback('ready', function(_, cb)
    lastSent = ''
    sendSetup()
    cb('ok')
end)

-- Minimap ---------------------------------------------------------------
CreateThread(function()
    if Config.UseCircleMask then
        RequestStreamedTextureDict('circlemap', false)
        local tries = 0
        while not HasStreamedTextureDictLoaded('circlemap') and tries < 50 do
            Wait(100); tries = tries + 1
        end
        if HasStreamedTextureDictLoaded('circlemap') then
            AddReplaceTexture('platform:/textures/graphics', 'radarmasksm', 'circlemap', 'radarmasksm')
        else
            print('[fatpat_hud] circlemap.ytd not found in stream/, minimap will stay square')
        end
    end

    SetMinimapClipType(Config.UseCircleMask and 1 or 0)
    local m = Config.Minimap
    SetMinimapComponentPosition('minimap', 'L', 'B', table.unpack(m.minimap))
    SetMinimapComponentPosition('minimap_mask', 'L', 'B', table.unpack(m.mask))
    SetMinimapComponentPosition('minimap_blur', 'L', 'B', table.unpack(m.blur))
    SetBlipAlpha(GetNorthRadarBlip(), 0) -- keep the radar clean
    DisplayRadar(true)
    SetRadarBigmapEnabled(true, false)
    Wait(0)
    SetRadarBigmapEnabled(false, false)
end)

-- Stats -> UI (only sends when something changed) -----------------------
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local maxHp = GetEntityMaxHealth(ped) - 100
        S.health = maxHp > 0 and clamp((GetEntityHealth(ped) - 100) / maxHp * 100) or 0
        S.armour = clamp(GetPedArmour(ped))

        local payload = json.encode({
            health = math.floor(S.health), armour = math.floor(S.armour),
            food = math.floor(clamp(S.food)), water = math.floor(clamp(S.water))
        })
        if payload ~= lastSent then
            lastSent = payload
            nui({ type = 'hud', values = json.decode(payload) })
        end
        Wait(200)
    end
end)

-- Hide while the pause menu is open or before the character is logged in -------------------------------------
CreateThread(function()
    local wasShown = nil
    while true do
        local show = not IsPauseMenuActive() and loggedIn()
        if show ~= wasShown then
            wasShown = show
            nui({ type = 'visible', value = show })
            DisplayRadar(show)
        end
        Wait(250)
    end
end)

-- Food / water: built-in -------------------------------------------------
CreateThread(function()
    while true do
        Wait(Config.Decay.interval)
        if not externalNeeds() and not IsEntityDead(PlayerPedId()) then
            S.food = clamp(S.food - Config.Decay.food)
            S.water = clamp(S.water - Config.Decay.water)
            if S.food <= 0 or S.water <= 0 then
                local ped = PlayerPedId()
                SetEntityHealth(ped, math.max(0, GetEntityHealth(ped) - Config.StarveDamage))
            end
        end
    end
end)

exports('AddFood', function(n) S.food = clamp(S.food + (n or 25)) end)
exports('AddWater', function(n) S.water = clamp(S.water + (n or 25)) end)
exports('SetNeeds', function(food, water) S.food = clamp(food or S.food); S.water = clamp(water or S.water) end)

if Config.DebugCommands then
    RegisterCommand('eat', function() S.food = clamp(S.food + 25) end)
    RegisterCommand('drink', function() S.water = clamp(S.water + 25) end)
    RegisterCommand('hurt', function()
        local ped = PlayerPedId()
        SetEntityHealth(ped, math.max(101, GetEntityHealth(ped) - 25))
    end)
end

-- Food / water: ESX -------------------------------------------------------
RegisterNetEvent('esx_status:onTick', function(status)
    if Config.Framework == 'standalone' or Config.Framework == 'qb' then return end
    for _, s in ipairs(status) do
        if s.name == 'hunger' then S.food = s.percent
        elseif s.name == 'thirst' then S.water = s.percent end
    end
end)

-- Food / water: QBCore ----------------------------------------------------
local function fromMeta(md)
    if md then S.food = md.hunger or S.food; S.water = md.thirst or S.water end
end

RegisterNetEvent('hud:client:UpdateNeeds', function(hunger, thirst)
    if Config.Framework == 'standalone' or Config.Framework == 'esx' then return end
    S.food = hunger; S.water = thirst
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(d)
    if Config.Framework == 'standalone' or Config.Framework == 'esx' then return end
    if d then fromMeta(d.metadata) end
end)

CreateThread(function()
    if Config.Framework == 'standalone' or Config.Framework == 'esx' then return end
    for _ = 1, 30 do
        if GetResourceState('qb-core') == 'started' then
            local ok, pd = pcall(function() return exports['qb-core']:GetCoreObject().Functions.GetPlayerData() end)
            if ok and pd and pd.metadata and pd.metadata.hunger then fromMeta(pd.metadata) return end
        end
        Wait(1000)
    end
end)

-- Food / water: Qbox (reads qbx_core player data once a second) ----------
CreateThread(function()
    if Config.Framework ~= 'qbox' and Config.Framework ~= 'auto' then return end
    while true do
        if GetResourceState('qbx_core') == 'started' then
            local ok, pd = pcall(function() return exports.qbx_core:GetPlayerData() end)
            if ok and pd and pd.metadata then fromMeta(pd.metadata) end
        end
        Wait(1000)
    end
end)

-- Alignment helpers -------------------------------------------------------
local align = false
RegisterCommand('hudalign', function()
    align = not align
    nui({ type = 'align', value = align })
end)

RegisterCommand('hudmove', function(_, args)
    local l, b, s = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
    if not (l and b and s) then
        TriggerEvent('chat:addMessage', { args = { 'fatpat_hud', 'Use: /hudmove <left> <bottom> <size>   e.g. /hudmove 1.1 2.4 25' } })
        return
    end
    Config.Ui.left, Config.Ui.bottom, Config.Ui.size = l, b, s
    nui({ type = 'layout', left = l, bottom = b, size = s })
    local line = ('Config.Ui = { left = %s, bottom = %s, size = %s }'):format(l, b, s)
    print('[fatpat_hud] ' .. line)
    TriggerEvent('chat:addMessage', { args = { 'fatpat_hud', 'Put this in config.lua: ' .. line } })
end)

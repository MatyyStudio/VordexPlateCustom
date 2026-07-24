local ESX, QBCore = nil, nil

-- Framework initialization
if Config.Framework == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
elseif Config.Framework == 'qbcore' then
    QBCore = exports['qb-core']:GetCoreObject()
end

-- Get player identifier based on framework
local function GetPlayerIdentifierDB(source)
    if Config.Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.identifier
    elseif Config.Framework == 'qbcore' then
        local Player = QBCore.Functions.GetPlayer(source)
        return Player and Player.PlayerData.citizenid
    end
end

-- Extract Discord ID from player identifiers
local function GetDiscordId(source)
    for i = 0, GetNumPlayerIdentifiers(source) - 1 do
        local id = GetPlayerIdentifier(source, i)
        if string.find(id, "discord:") then
            return string.gsub(id, "discord:", "")
        end
    end
    return nil
end

-- Fetch Discord roles via Promise (async) + DEBUG LOGS
local function GetDiscordRoles(discordId)
    local p = promise.new()
    local endpoint = ("https://discord.com/api/v10/guilds/%s/members/%s"):format(Config.Discord.GuildId, discordId)
    
    if Config.Debug then
        print("^3[VordexScripts DEBUG]^7 Attempting to fetch roles for Discord ID: " .. tostring(discordId))
    end
    
    PerformHttpRequest(endpoint, function(errorCode, resultData, resultHeaders)
        if Config.Debug then
            print("^3[VordexScripts DEBUG]^7 Discord API responded with code: " .. tostring(errorCode))
        end
        
        if errorCode == 200 then
            local data = json.decode(resultData)
            if data.roles then
                if Config.Debug then
                    print("^2[VordexScripts DEBUG]^7 Found " .. #data.roles .. " roles.")
                    for i, roleId in ipairs(data.roles) do
                        print("  -> Has role: " .. tostring(roleId))
                    end
                end
            else
                if Config.Debug then
                    print("^1[VordexScripts DEBUG]^7 Player found, but 'roles' array is empty.")
                end
            end
            p:resolve(data.roles or {})
        else
            if Config.Debug then
                print("^1[VordexScripts DEBUG] ERROR!^7 Discord API returned: " .. tostring(resultData))
            end
            p:resolve({}) -- Error or member not found
        end
    end, 'GET', '', { ['Authorization'] = Config.Discord.BotToken })
    
    return Citizen.Await(p)
end

-- Send Discord Webhook log
local function SendWebhookLog(source, oldPlate, newPlate, method)
    if Config.Discord.WebhookURL == "" then return end

    local playerName = GetPlayerName(source)
    local discordId = GetDiscordId(source)
    local discordMention = discordId and ("<@"..discordId..">") or _U('unknown_discord')

    local embed = {
        {
            ["title"] = _U('webhook_title', method),
            ["color"] = Config.Discord.LogColor,
            ["fields"] = {
                { ["name"] = _U('player'), ["value"] = playerName, ["inline"] = true },
                { ["name"] = _U('discord'), ["value"] = discordMention, ["inline"] = true },
                { ["name"] = _U('old_plate'), ["value"] = oldPlate, ["inline"] = false },
                { ["name"] = _U('new_plate'), ["value"] = newPlate, ["inline"] = false }
            },
            ["footer"] = { ["text"] = "VordexScripts" },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
    }

    PerformHttpRequest(Config.Discord.WebhookURL, function(err, text, headers) end, 'POST', json.encode({username = "System", embeds = embed}), { ['Content-Type'] = 'application/json' })
end

-- Main Callback for changing the plate
lib.callback.register('vordex_plates:server:changePlate', function(source, oldPlate, newPlate, netId, method)
    local src = source
    local identifier = GetPlayerIdentifierDB(src)
    local discordId = GetDiscordId(src)

    if not identifier then return false, 'Identifier error' end

    -- Command logic (Roles & Limits check)
    if method == 'command' then
        if not discordId then return false, _U('no_discord') end

        local roles = GetDiscordRoles(discordId)
        local allowedLimit = 0

        -- Check for the highest role limit
        for _, roleId in pairs(roles) do
            if Config.Roles[roleId] and Config.Roles[roleId] > allowedLimit then
                allowedLimit = Config.Roles[roleId]
            end
        end

        if allowedLimit == 0 then
            return false, _U('no_permission')
        end

        -- Database limit check
        local date = os.date('*t')
        local month, year = date.month, date.year
        local result = MySQL.query.await('SELECT used_count FROM vordex_plate_limits WHERE identifier = ? AND month = ? AND year = ?', {identifier, month, year})
        local usedCount = result[1] and result[1].used_count or 0

        if usedCount >= allowedLimit then
            return false, _U('limit_reached')
        end

        -- Update monthly usage
        if result[1] then
            MySQL.update('UPDATE vordex_plate_limits SET used_count = used_count + 1 WHERE identifier = ? AND month = ? AND year = ?', {identifier, month, year})
        else
            MySQL.insert('INSERT INTO vordex_plate_limits (identifier, month, year, used_count) VALUES (?, ?, ?, ?)', {identifier, month, year, 1})
        end
    end

    local vehicleTable = Config.Framework == 'esx' and 'owned_vehicles' or 'player_vehicles'
    local ownerColumn = Config.Framework == 'esx' and 'owner' or 'citizenid'

    -- Duplicate plate check
    local plateExists = MySQL.scalar.await('SELECT plate FROM '..vehicleTable..' WHERE plate = ?', {newPlate})
    if plateExists then return false, _U('plate_exists') end

    -- Ownership check
    local isOwner = MySQL.scalar.await('SELECT plate FROM '..vehicleTable..' WHERE plate = ? AND '..ownerColumn..' = ?', {oldPlate, identifier})
    if not isOwner then return false, _U('not_owner') end

    -- Update database vehicle data
    local vehiclePropsQuery = MySQL.query.await('SELECT vehicle FROM '..vehicleTable..' WHERE plate = ?', {oldPlate})
    
    if vehiclePropsQuery[1] then
        local updateColumn = Config.Framework == 'esx' and 'vehicle' or 'mods'
        local mods = json.decode(vehiclePropsQuery[1][updateColumn])
        mods.plate = newPlate
        
        MySQL.update('UPDATE '..vehicleTable..' SET plate = ?, '..updateColumn..' = ? WHERE plate = ?', {newPlate, json.encode(mods), oldPlate})
    end

    -- Send log (Command or Item)
    local logMethodText = method == 'command' and _U('method_cmd') or _U('method_item')
    SendWebhookLog(src, oldPlate, newPlate, logMethodText)

    return true, nil
end)

-- Register Command
RegisterCommand('plate', function(source, args, rawCommand)
    TriggerClientEvent('vordex_plates:client:openMenu', source, 'command')
end, false)

-- Register Items based on framework
if Config.Framework == 'esx' then
    ESX.RegisterUsableItem(Config.ItemName, function(source)
        local xPlayer = ESX.GetPlayerFromId(source)
        xPlayer.removeInventoryItem(Config.ItemName, 1)
        TriggerClientEvent('vordex_plates:client:openMenu', source, 'item')
    end)
elseif Config.Framework == 'qbcore' then
    QBCore.Functions.CreateUseableItem(Config.ItemName, function(source, item)
        local Player = QBCore.Functions.GetPlayer(source)
        Player.Functions.RemoveItem(Config.ItemName, 1, item.slot)
        TriggerClientEvent('vordex_plates:client:openMenu', source, 'item')
    end)
end
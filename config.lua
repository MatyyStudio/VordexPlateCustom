Config = {}

-- DEBUG SETTINGS
Config.Debug = false -- Nastav na true, pokud chceš vidět výpisy v konzoli serveru

Config.Framework = 'esx' -- 'esx' or 'qbcore'
Config.ItemName = 'custom_plate'
Config.MaxPlateLength = 8

-- LANGUAGE SETTINGS ('cs' for Czech, 'en' for English)
Config.Locale = 'cs' 

-- DISCORD SETTINGS
Config.Discord = {
    -- Your bot token (Must start with 'Bot ', e.g. 'Bot MTAx...')
    BotToken = 'Bot YOUR_BOT_TOKEN_HERE',
    -- Your Discord server ID
    GuildId = 'YOUR_GUILD_ID_HERE',
    -- Webhook URL for logging changes
    WebhookURL = 'YOUR_WEBHOOK_HERE',
    -- Embed color (green)
    LogColor = 3066993 
}

-- Roles and their limits (Discord Role ID = number of uses per month)
Config.Roles = {
    ['111122223333444455'] = 3, -- VIP
    ['999988887777666655'] = 5, -- Sponsor
}

-- TRANSLATIONS
Config.Locales = {
    ['cs'] = {
        no_vehicle = 'Musíš sedět ve vozidle (na místě řidiče)!',
        not_owner = 'Tohle vozidlo ti nepatří!',
        plate_exists = 'Tato SPZ už je zabraná!',
        success = 'SPZ byla úspěšně změněna na: ',
        limit_reached = 'Vyčerpal jsi svůj měsíční limit pro změnu SPZ!',
        no_permission = 'Nemáš dostatečnou roli pro tento příkaz.',
        no_discord = 'Nemáš propojený Discord účet s FiveM!',
        menu_title = 'Vordex Custom SPZ',
        input_label = 'Nová SPZ',
        input_desc = 'Maximálně %d znaků. Používej pouze písmena a čísla.',
        error_title = 'Chyba',
        success_title = 'Úspěch',
        webhook_title = '🚗 Změna SPZ (%s)',
        method_cmd = 'Přes Příkaz /plate',
        method_item = 'Přes Item',
        player = 'Hráč',
        discord = 'Discord',
        old_plate = 'Původní SPZ',
        new_plate = 'Nová SPZ',
        unknown_discord = 'Neznámý Discord'
    },
    ['en'] = {
        no_vehicle = 'You must be sitting in the driver\'s seat!',
        not_owner = 'You do not own this vehicle!',
        plate_exists = 'This license plate is already taken!',
        success = 'License plate successfully changed to: ',
        limit_reached = 'You have reached your monthly limit for plate changes!',
        no_permission = 'You do not have the required role for this command.',
        no_discord = 'Your Discord account is not linked to FiveM!',
        menu_title = 'Vordex Custom Plate',
        input_label = 'New License Plate',
        input_desc = 'Maximum %d characters. Use only letters and numbers.',
        error_title = 'Error',
        success_title = 'Success',
        webhook_title = '🚗 Plate Change (%s)',
        method_cmd = 'Via Command /plate',
        method_item = 'Via Item',
        player = 'Player',
        discord = 'Discord',
        old_plate = 'Old Plate',
        new_plate = 'New Plate',
        unknown_discord = 'Unknown Discord'
    }
}

-- Helper translation function
function _U(str, ...)
    local locale = Config.Locales[Config.Locale]
    if not locale or not locale[str] then return 'Translation missing: ' .. str end
    return string.format(locale[str], ...)
end
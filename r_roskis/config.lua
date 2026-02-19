Config = {}

Config.framework = "esx"  -- Framework: "esx" or "qbcore".

Config.Cooldown = 300  -- Cooldown time in seconds.

-- Localization
Config.Locale = 'fi' -- default language file (file in the `locales` folder, without extension)
Config.LocaleFolder = 'locales' -- folder where language files are stored

-- Styling / notify options
Config.NotifyDuration = 5000 -- default duration for notifications (ms)

-- Update checker
Config.CheckForUpdates = true -- set to false to disable the HTTP update check
Config.UpdateURL = 'https://raw.githubusercontent.com/rewonki/rs_dustbin/main/version.txt' -- URL that returns latest version string
Config.Version = '1.3.1' -- current version of this resource


Config.LootItems = {  -- Possible trash loot items.
    {item = 'water', chance = 17, min = 1, max = 1},
    {item = 'battery', chance = 11, min = 1, max = 1},
    {item = 'money', chance = 13, min = 2, max = 14},
    {item = 'lockpick', chance = 1, min = 1, max = 1},
    {item = 'phone', chance = 2, min = 1, max = 1},
    {item = 'jail_lighter', chance = 21, min = 1, max = 1},
    {item = 'tape', chance = 15, min = 1, max = 1},
    {item = 'metal_scrap', chance = 10, min = 1, max = 1},
    {item = 'WEAPON_BOTTLE', chance = 0.5, min = 1, max = 1},
    {item = 'trash', chance = 31, min = 1, max = 1},
    {item = 'trash_bread', chance = 13, min = 1, max = 1},
    {item = 'trash_burger', chance = 21, min = 1, max = 1},
    {item = 'radio', chance = 7, min = 1, max = 1},
    {item = 'burger', chance = 21, min = 1, max = 1},
    {item = 'mustard', chance = 15, min = 1, max = 1},
    {item = 'cigarette', chance = 14, min = 1, max = 1}
}

Config.TrashModels = {  -- Bin models that can be looted.
    'prop_dumpster_01a',
    'prop_dumpster_02a',
    'prop_dumpster_4a',
    'prop_dumpster_02b',
    'prop_dumpster_4b',
    'prop_bin_05a',
    'prop_bin_01a',
    'r_roskis'
}

Config.DumpsterModels = {  -- Bin models that can be hide items.
    GetHashKey('prop_dumpster_01a'),
    GetHashKey('prop_dumpster_02a'),
    GetHashKey('prop_dumpster_02b'),
    GetHashKey('prop_dumpster_3a'),
    GetHashKey('prop_dumpster_4a'),
    GetHashKey('prop_dumpster_4b')
}

Config.DumpsterAttributes = {
    slots = 60,
    maxWeight = 20000  -- in grams
}

return Config
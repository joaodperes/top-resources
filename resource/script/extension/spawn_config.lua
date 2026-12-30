-- spawn_config.lua
-- Central config for every map's random/weighted spawns (treasure chests etc).
-- To add a new map: add a GlobalRandomSpawns[mapname] entry below. Nothing
-- else changes -- the loop at the bottom picks it up automatically, and
-- that map's ctrl.lua only needs its usual one-line respawn-tick stub:
--   function map_run_<mapname>(map) SpawnerCore.RunRespawnQueue("<mapname>") end
--
-- Load this from exactly one place (mlist.lua), after spawner_core.lua.
-- Unlike spawner_core.lua, this file has a side effect when it runs (it
-- actually spawns), so it is NOT meant to be dofile'd defensively from
-- multiple entry points the way spawner_core.lua is. The guard below just
-- protects against an accidental second load of THIS file specifically --
-- it doesn't make loading it from many places a good idea.

GlobalRandomSpawns["garner"] = {
    {
        MonsterID = 1404, -- Treasure Chest 1 (Lvl 30)
        Enabled = true,
        quantity = 2,
        RespawnTime = 1800, --0h30
        locations = { -- Abandon Mine 1
            {x = 181900, y = 273700, weight = 1, angle = 275},
            {x = 181000, y = 268000, weight = 1, angle = 275},
            {x = 178900, y = 272900, weight = 1, angle = 275},
            {x = 185100, y = 269300, weight = 1, angle = 275},
        }
    },
    {
        MonsterID = 1405, -- Treasure Chest 2 (Lvl 40)
        Enabled = true,
        quantity = 2,
        RespawnTime = 1800, --0h30
        locations = { -- Andes Forest
            {x = 63600, y = 273700, weight = 2, angle = 275},
            {x = 68600, y = 281700, weight = 1, angle = 275}, --easiest spot
            {x = 62700, y = 283800, weight = 2, angle = 275},
            {x = 59500, y = 288800, weight = 5, angle = 275}, -- hardest spot
        }
    },
    {
        MonsterID = 1406, -- Treasure Chest 3 (Lvl 50)
        Enabled = true,
        quantity = 2,
        RespawnTime = 3600, --1h00
        locations = { -- Outlaw Isle
            {x = 357200, y = 81700, weight = 3, angle = 275},
            {x = 352000, y = 78200, weight = 3, angle = 275},
            {x = 350100, y = 73000, weight = 3, angle = 275},
            {x = 356700, y = 75100, weight = 1, angle = 275},
        }
    },
    {
        MonsterID = 1406, -- Treasure Chest 3 (Lvl 50)
        Enabled = true,
        quantity = 2,
        RespawnTime = 3600, --1h00
        locations = { -- Glacier Isle
            {x = 219500, y = 114100, weight = 1, angle = 275},
            {x = 217500, y = 110200, weight = 1, angle = 275},
            {x = 223500, y = 111800, weight = 1, angle = 275},
            {x = 219000, y = 112100, weight = 1, angle = 275},
        }
    },
    {
        MonsterID = 1408, -- Treasure Chest 5 (Lvl 70)
        Enabled = true,
        quantity = 2,
        RespawnTime = 3600, --1h00
        locations = { -- Sanctuary Maze
            {x = 35200, y = 235900, weight = 1, angle = 275},
            {x = 32000, y = 238100, weight = 1, angle = 275},
            {x = 33700, y = 241800, weight = 1, angle = 275},
            {x = 38000, y = 241400, weight = 1, angle = 275},
            {x = 36500, y = 231500, weight = 4, angle = 275}, --hardest spot
        }
    },
}
GlobalRandomSpawns["magicsea"] = {
}

-- Add future maps here, e.g.:
-- GlobalRandomSpawns["darkblue"] = { ... }

if not SpawnConfigInitialized then
    SpawnConfigInitialized = true
    for mapName, _ in pairs(GlobalRandomSpawns) do
        local ok, err = pcall(function()
            local m = SetCurMap(mapName)
            if m == 1 then
                SpawnerCore.SpawnInitial(mapName)
 
                --[[ local existing = _G["map_run_" .. mapName]
                if type(existing) == "function" then
                    print("SpawnConfig: found existing map_run_" .. mapName .. " -- hooking it")
                else
                    print("SpawnConfig: no existing map_run_" .. mapName .. " yet -- installing fresh")
                end
                _G["map_run_" .. mapName] = function(map)
                    print("SpawnConfig: our wrapper fired for " .. mapName) -- TEMPORARY, remove once confirmed
                    if existing then existing(map) end
                    SpawnerCore.RunRespawnQueue(mapName)
                end ]]
            end
            -- m ~= 1 means this process doesn't host mapName -- skip silently,
            -- same as mlist.lua's own `if m==1` pattern does for PM().
        end)
        if not ok then
            print("System: spawn_config failed for map '" .. mapName .. "': " .. tostring(err))
        end
    end
end


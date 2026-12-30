-- spawner_core.lua
-- Shared weighted-random spawn + respawn-queue module.
-- Every global here is guarded with `if X == nil then ... end`, so it's
-- safe -- expected, even -- to dofile() this from more than one entry
-- Map files should contain DATA ONLY (GlobalRandomSpawns[mapName] = {...})
-- plus a one-line hook into this module 
-- Safe init: only create these if nothing has already populated them.
print("System: Loading Spawner Module")

if GlobalRandomSpawns   == nil then GlobalRandomSpawns   = {} end
if GlobalRespawnQueue   == nil then GlobalRespawnQueue   = {} end  -- GlobalRespawnQueue[mapName] = { ...tasks... }
if GlobalSpawnInstances == nil then GlobalSpawnInstances = {} end  -- handle -> {map, index}
if SpawnerCore          == nil then SpawnerCore          = {} end

math.randomseed(os.time())

-- Weighted-random pick from a location list. `used_indices` (optional) lets
-- a batch of picks avoid repeating the same spot. Returns x, y, angle, index
-- (angle is nil if that specific location doesn't set one -- callers fall
-- back to spawner.angle in that case).
function SpawnerCore.GetRandomLocation(locations, used_indices)
    used_indices = used_indices or {}
    local totalWeight = 0
    local available = {}

    for i, loc in ipairs(locations) do
        if not used_indices[i] then
            totalWeight = totalWeight + (loc.weight or 1)
            table.insert(available, {index = i, data = loc})
        end
    end

    if totalWeight == 0 then
        return locations[1].x, locations[1].y, locations[1].angle, 1
    end

    local randomVal = math.random(1, totalWeight)
    local currentWeight = 0
    for _, item in ipairs(available) do
        currentWeight = currentWeight + (item.data.weight or 1)
        if randomVal <= currentWeight then
            return item.data.x, item.data.y, item.data.angle, item.index
        end
    end

    return available[1].data.x, available[1].data.y, available[1].data.angle, available[1].index
end

-- Remembers which map + spawner index a freshly-created character came from,
-- so a later kill traces back to its EXACT cluster instead of being
-- re-guessed from MonsterID (what let Outlaw/Glacier Isle collide before).
local function TrackInstance(handle, mapName, spawnerIndex)
    GlobalSpawnInstances[handle] = {map = mapName, index = spawnerIndex}
end

-- The original garner_monsterconf.lua created this as a side effect, on
-- whichever map happened to load first -- fine when garner was the only
-- map with random spawns, fragile once a central config can reach any map
-- first. This guarantees it exists before the first CreateChaX this module
-- ever makes, on whichever map is current at that moment (call SetCurMap
-- before SpawnInitial/RunRespawnQueue, same as the central loop below does).
-- NOTE: only verified so far for spawns on the same map the dummy itself
-- was created on (that's all garner-only ever exercised). If a second map's
-- spawns come out wrong while a different map's dummy already exists, this
-- likely needs to become per-map (GlobalServerDummy[mapName]) instead.
local function EnsureGlobalServerDummy()
    if GlobalServerDummy == nil then
        GlobalServerDummy = CreateCha(1, 114, 77, 0, 1)
        print("System: Spawned Global Server Dummy at 0,0")
    end
end

local function SpawnOne(mapName, spawnerIndex, spawner, x, y, angle)
    -- Optional scatter so spawns don't look robotic -- uncomment to enable.
    -- Applies to both initial spawns and respawns automatically now, since
    -- both paths go through this one function.
    -- x = x + math.random(-150, 150)
    -- y = y + math.random(-150, 150)

    local Refresh = 1900000
    --local life = 1800000
    local new = CreateChaX(spawner.MonsterID, x, y, angle, Refresh, GlobalServerDummy)
    --SetChaLifeTime(new, life)
    TrackInstance(new, mapName, spawnerIndex)
    return new
end

-- Initial population for one map. Call once per map, e.g. from the bottom
-- of each mapname_monsterconf.lua: SpawnerCore.SpawnInitial("garner")
function SpawnerCore.SpawnInitial(mapName)
    local spawners = GlobalRandomSpawns[mapName]
    if not spawners then return end

    EnsureGlobalServerDummy()
    if GlobalRespawnQueue[mapName] == nil then GlobalRespawnQueue[mapName] = {} end

    for index, spawner in ipairs(spawners) do
        if spawner.Enabled then
            local used_spots = {}
            for i = 1, spawner.quantity do
                local rx, ry, rangle, picked_idx = SpawnerCore.GetRandomLocation(spawner.locations, used_spots)
                used_spots[picked_idx] = true
                SpawnOne(mapName, index, spawner, rx, ry, rangle or spawner.angle)
            end
        end
    end
end

-- Call from your kill hook (e.g. GetExp_PKM) with the dead character's
-- handle. No map name needed -- the tracked instance already knows it.
-- Does nothing for monsters that weren't spawned by this system.
function SpawnerCore.RegisterKill(deadHandle)
    local info = GlobalSpawnInstances[deadHandle]
    GlobalSpawnInstances[deadHandle] = nil -- consume either way, avoid leaking entries

    if not info then return end

    local spawner = GlobalRandomSpawns[info.map] and GlobalRandomSpawns[info.map][info.index]
    if not spawner or not spawner.Enabled then return end

    if GlobalRespawnQueue[info.map] == nil then GlobalRespawnQueue[info.map] = {} end
    table.insert(GlobalRespawnQueue[info.map], {
        index = info.index,
        respawn_time = os.time() + spawner.RespawnTime
    })
end

-- Processes due respawns for one map. Call from that map's ctrl.lua tick,
-- e.g: function map_run_garner(map) SpawnerCore.RunRespawnQueue("garner") end
function SpawnerCore.RunRespawnQueue(mapName)
    local queue = GlobalRespawnQueue[mapName]
    if not queue then return end
    --print("running respawn queue for "..mapName)
    EnsureGlobalServerDummy()
    local current_time = os.time()
    for i = table.getn(queue), 1, -1 do
        local task = queue[i]
        if current_time >= task.respawn_time then
            local spawner = GlobalRandomSpawns[mapName] and GlobalRandomSpawns[mapName][task.index]
            if spawner and spawner.Enabled then
                local rx, ry, rangle = SpawnerCore.GetRandomLocation(spawner.locations)
                SpawnOne(mapName, task.index, spawner, rx, ry, rangle or spawner.angle)
            end
            table.remove(queue, i)
        end
    end
end

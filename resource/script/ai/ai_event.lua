-- Event: Found a target
function ai_event_find_target(c, t)
    SetChaTarget(c, t)	
end

-- Event: Random movement
function ai_event_rand_move(c)
    rand_move(c, 400)
end

-- Event: Begin new patrol loop
function ai_event_patrol_begin(c)
    local px, py = GetChaPatrolPos(c) -- Retrieve patrol coordinates
    ChaMove(c, px, py)
    SetChaPatrolState(c, 2) -- Set state to moving
end

-- Event: Pause/Rest at patrol destination
function ai_event_patrol_end_idle(c)
    SetChaPatrolState(c, 1)
end

-- Event: Return from patrol destination
function ai_event_patrol_return(c)
    local ox, oy = GetChaSpawnPos(c)  -- Retrieve spawn position
    ChaMove(c, ox, oy)
    SetChaPatrolState(c, 3)
end

-- Event: Pause/Rest at patrol origin
function ai_event_patrol_start_idle(c)
    SetChaPatrolState(c, 0)   
end

-- Event: Return to spawn location
function ai_event_go_home(c)
    clear_target(c)      -- Clear current target
    local x, y = GetChaSpawnPos(c)
    ChaMoveToSleep(c, x, y)
    set_moving_back(c, 1)
end

-- Event: Clear current target
function ai_event_clear_target(c)
    clear_target(c) 
end

-- Event: Switch target to highest threat
function ai_event_update_target(c)
    local t = GetChaTarget(c) -- Retrieve current target
    local tNew = GetChaFirstTarget(c) -- Get priority target
    if tNew~=nil and tNew~=t then
        clear_target(c)         -- Clear old target
        SetChaTarget(c, tNew)   -- Set new target
        return 1
    end
    return 0
end
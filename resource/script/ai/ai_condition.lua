--------------------------------------------------------------------------------
-- Universal AI Condition Functions
--------------------------------------------------------------------------------

-- Condition: At spawn position
function aic_at_spawnpos(c)
    local x, y = GetChaSpawnPos(c)

    if is_near_pos(c, x, y, 100)==1 then
        return 1
    end
    return 0
end

-- Condition: Too far from spawn point
function aic_at_spawn_toofar(c)
    local chase_r = GetChaChaseRange(c)
    local x, y = GetChaSpawnPos(c)
    local now_x, now_y = GetChaPos(c)
    local dis = (now_x - x) * (now_x - x) + (now_y - y) * (now_y - y)
    
    if dis > chase_r * chase_r then
        return 1
    end
    return 0
end

-- Condition: Target is out of sight
function aic_target_outofsight(c)
    local t = GetChaTarget(c)           -- Current target
    local vision = GetChaVision(c)      -- Entity vision range
    
    if is_near(c, t, vision)==0 then    -- Target distance exceeds vision
        return 1
    end
    return 0
end

--���� : ����Ŀ��
function aic_seek_target(c)
	
	local t = find_target(c, 0) --û��Ŀ��, ��Ѱ��һ��, û���ҵ���tΪ��
    if t~=nil then
        return 1
    end
    return 0
end

-- Condition: 20% Probability (1 in 5)
function aic_rand_5_1(c)
    if Rand(5)==1 then
        return 1
    end
end

--------------------------------------------------------------------------------
-- Patrol Specific Conditions
--------------------------------------------------------------------------------

-- Condition: Rest ended at patrol start
function aic_patrol_begin(c)
    local patrol_state = GetChaPatrolState(c)
    if patrol_state==0 then return 1 end
    return 0
end

-- Condition: Arrived at patrol destination
function aic_patrol_arrive_end(c)
    local px, py = GetChaPatrolPos(c)
    if is_near_pos(c, px, py, 40)==1 then return 1 end
    return 0    
end

-- Condition: Rest ended at patrol destination
function aic_patrol_return(c)
    local patrol_state = GetChaPatrolState(c)
    if patrol_state==1 then return 1 end
    return 0
end

-- Condition: Check target updates
function aic_update_target(c)
    if Rand(100) < CHANGE_TARGET_RATIO then
        return 1
    end
    return 0
end
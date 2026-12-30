dofile(GetResPath("script/help/help.lua"))
dofile(GetResPath("script/ai/ai_define.lua"))

-- Reload AI Script System
function reload_ai_sdk()
    dofile(GetResPath("script/ai/ai.lua"))
end

--------------------------------------------------------------------------------
-- Helper & Engine Interface Functions
--------------------------------------------------------------------------------

-- Checks if destination coordinate is reachable for the entity
function is_pos_valid(cha, x, y)
    can_move = IsPosValid(cha, x, y)
    if can_move==0 then
        LG("lua_ai", "Destination point", x, " ", y, " is allowed to reach")
    end
    return can_move
end

-- Scans for surrounding targets within vision radius
function find_target(cha, flag)
    x, y = GetChaPos(cha)
    vision = GetChaVision(cha)
    return GetChaByRange(cha, x, y, vision, flag)
end

-- Clears entity's current target
function clear_target(c)
    LG("lua_ai", "clear target clear_target()")
    SetChaTarget(c, 0)
    SetChaPatrolState(c, 0)
end

-- Moves toward target without initiating attack
function move_to(cha, target, flag)
    if is_near(cha, target, 250)==1 then return 2 end
  
    x, y = GetChaPos(target)
    rx = 110 - Rand(220)
    ry = 110 - Rand(220)
    x = x + rx
    y = y + ry
  
    if is_pos_valid(cha, x, y)==0 then return 0 end
  
    ChaMove(cha, x, y)
    return 1
end

-- Follow host/master movement logic
function star_move_to(cha, target)
    local host_cha = GetChaHost(cha)
    local x1, y1 = GetChaPos(host_cha)
	
    if is_near_pos(cha, x1, y1, 200)==1 then return 1 end
	
    local rx = x1 + 200 - Rand(200 * 2)
    local ry = y1 + 200 - Rand(200 * 2)
	
    if is_pos_valid(cha, x1, y1)==0 then return 0 end
	
    ChaMove(cha, rx, ry)
    return 1
end

-- Self-deletes non-combat follower entities when idle
function star_delete_to(cha)
    local life = 1
    SetChaLifeTime( cha, life )
    return 1
end

-- Flees away from target
function flee(cha, target)
    x, y = GetChaFacePos(target)
    ChaMove(cha, x, y)
end

-- Moves randomly within specified range
function rand_move(cha, range)
    x, y = GetChaPos(cha)
    rx = x + range - Rand(range * 2)
    ry = y + range - Rand(range * 2)
    if is_pos_valid(cha, x, y)==0 then return end
    ChaMove(cha, rx, ry)
end

-- Moves randomly near spawn point (Throttled frequency)
function birth_rand_move(cha, range)
    local move_flag = Rand(20)
    if move_flag > 1 then return end -- 1/18 chance to throttle movement
  
    x, y = GetChaSpawnPos(cha)
    rx = x + range - Rand(range * 2)
    ry = y + range - Rand(range * 2)
    if is_pos_valid(cha, x, y)==0 then return end
    ChaMove(cha, rx, ry)
end

-- Returns 1 if distance between entities is less than r
function is_near(cha, target, r)
    if target==nil or target==0 then return 0 end
    local x, y = GetChaPos(cha)
    local tx, ty = GetChaPos(target)
    if ((tx - x) * (tx - x) + (ty - y) * (ty - y)) < (r * r) then
        return 1
    end
    return 0
end

-- Returns 1 if distance between entity and coordinates is less than r
function is_near_pos(cha, tx, ty, r)
    local x, y = GetChaPos(cha)
    local dis = math.sqrt((tx - x) * (tx - x) + (ty - y) * (ty - y))
    if dis < r then return 1 end
    return 0
end

-- Returns distance between two characters
function get_distance(c1, c2)
    local x, y = GetChaPos(c1)
    local tx, ty = GetChaPos(c2)
    return math.sqrt((tx - x) * (tx - x) + (ty - y) * (ty - y))
end

-- Evaluates if entity should continue pursuing its target
function is_chase(cha)
    if GetChaTypeID(cha)==350 then return 1 end  -- Turrets chase endlessly

    local chase_r = GetChaChaseRange(cha)
    if chase_r==0 then return 1 end -- 0 means infinite chase range
   
    local x, y = GetChaSpawnPos(cha)
    local host = GetChaHost(cha)

    if host~=nil then
        x, y = GetChaPos(host) -- Use host's coordinates if summoned
    end
   
    local now_x, now_y = GetChaPos(cha)
    local dis = (now_x - x) * (now_x - x) + (now_y - y) * (now_y - y)
   
    if dis > chase_r * chase_r then
        if is_patrol(cha)==1 then
            local x, y = GetChaPatrolPos(cha)
            local dis2 = (now_x - x) * (now_x - x) + (now_y - y) * (now_y - y)
            if dis2 < chase_r * chase_r then return 1 end
        end    
        return 0
    else
        return 1
    end
    return 0
end

-- Returns whether monster can summon allies
function is_cha_can_summon(c1)
    if GetChaPatrolState(c1)>=10 then return 0 end
    local type_id = GetChaTypeID(c1)
    if ai_flag_summon[type_id]~=nil then return 1 end
    return 0
end

--���ؽ�ɫ�Ƿ��ܷ����
function is_cha_can_pick(c)
	--if ai_type<=5 then return 1 end --���������Ĺ��ǲ�����
	return 0
end


--�ٻ�С��������
function summon_child(c, t)
   if Rand(25) > 1 then return end
   chaType = GetChaTypeID(c)
   x, y = GetChaPos(c)
   if chaType==206 then
       LG("lua_ai", "Mini Bees have been defeated, summon 3 Forest Spirits!")
       nx = x + 100 - Rand(200)
       ny = y + 100 - Rand(200)
       cha1 = CreateCha(103, nx, ny, 90, 1000)
       SetChaTarget(cha1, t)
       
       nx = x + 100 - Rand(200)
       ny = y + 100 - Rand(200)
       cha2 = CreateCha(103, nx, ny, 145, 1000)
       SetChaTarget(cha2, t)
       
       nx = x + 100 - Rand(200)
       ny = y + 100 - Rand(200)
       cha3 = CreateCha(103, nx, ny, 180, 1000)
       SetChaTarget(cha3, t)
   end
end


--��ɫѡ��ǰҪʹ�õļ���
function select_skill(c)
    local num = GetChaSkillNum(c) - 1
    local s = 0
    local r = Rand(100)
    local skill_id = 0
    
    for i = 0, num do
        skill_id, ratio = GetChaSkillInfo(c, i)
        local e = s + ratio
        if r > s and r<=e then break end
        s = s + ratio
    end
    return skill_id
end


--����Ѳ��ai�Ĺ�
function CreatePatrolCha(t_id, x, y, dir, relive_time, px, py)
    local cha = CreateCha(t_id, x, y, dir, relive_time)
    SetChaPatrolPos(cha, px, py)
    return cha
end

--�ٻ�����������æ
function summon_monster(cnn, t)
    SetChaEmotion(cnn, 10)
    SetChaPatrolState(cnn, 10)
    local x, y = GetChaPos(cnn)
    local m_type = GetChaTypeID(cnn)
    local m = {}
    m[0], m[1], m[2], m[3] = GetChaSetByRange(cnn, x, y, 800, m_type)
    
    for id, monster in pairs(m) do
        if monster~=nil then
            local skill_id = select_skill(monster)
            SetChaTarget(monster, t)
            ChaUseSkill(monster, t, skill_id)
            SetChaEmotion(monster, 11)
       SetChaPatrolState(monster, 11) --����Ϊ�Ѿ����ٻ�����
    end
  end
end

-- Acquire monsters within range and activate them; returns success if the node combat state value is met.
-- Set as designated target, and execute attack [on target].
function tempt_monster(cha, m_type)
    LG("lua_tempt", "Check nearby monster, type", GetChaTypeID(cha));
    x, y = GetChaPos(cha)
    local m = {}
    
    -- Finds up to 4 monsters of m_type within a 900 unit radius
    m[0], m[1], m[2], m[3] = GetChaSetByRange(cha, x, y, 900, m_type)
    
    for id, monster in m do
        if monster ~= nil then
            local name = GetChaDefaultName(monster)
            
            -- Logs the event with a flavor text (e.g., baiting a hungry monster)
            LG("lua_tempt", name, " There are things to eat, appear now, target:", GetChaDefaultName(cha))
            
            -- Force the monster's aggro onto the character (cha)
            SetChaTarget(monster, cha)
            
            -- Here, it selects its own skill based on its default AI/settings
            local skill_id = select_skill(monster) 
            
            -- Monster executes the skill on the character
            ChaUseSkill(monster, cha, skill_id)
            
            -- Triggers an emotion or animation state (11 is likely an "alert" or "angry" visual effect)
            SetChaEmotion(monster, 11)
        end
    end
end

-- Checks if monster has patrol coordinates set
function is_patrol(c)
    local px, py = GetChaPatrolPos(c)
    if px==0 then return 0 end
    return 1
end

-- Patrol return status helper functions
function is_moving_back(c)
    if GetChaPatrolState(c)==9 then return 1 end
    return 0
end

function set_moving_back(c, bFlag)
    if bFlag==1 then
        SetChaPatrolState(c, 9)
    else
        if is_moving_back(c)==1 then
            SetChaPatrolState(c, 0)
        end
    end
end
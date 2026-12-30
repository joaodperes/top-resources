dofile(GetResPath("script/ai/ai_sdk.lua"))

vvv = 0
function debugout(c, info)
    -- Debugging function placeholder
end

--------------------------------------------------------------------------------
-- Idle Behavior (Random movement or patrolling when out of combat)
--------------------------------------------------------------------------------
function ai_idle(c)
    if ai_host(c)==1 then return end -- If attached to a master, execute follow behavior instead

    if is_patrol(c)==0 then 
        birth_rand_move(c, 600)  -- Move randomly within a 6-meter radius of spawn point
    else
        local px, py = GetChaPatrolPos(c) -- Get patrol destination coordinates
        local ox, oy = GetChaSpawnPos(c)  -- Get original spawn coordinates
        local patrol_state = GetChaPatrolState(c)
     
        if patrol_state==0 then 
            ChaMove(c, px, py)
            SetChaPatrolState(c, 2) -- Set state to moving toward patrol point
        elseif patrol_state==1 then
            ChaMove(c, ox, oy)
            SetChaPatrolState(c, 3) -- Set state to moving toward spawn point
        elseif patrol_state==2 then 
            if is_near_pos(c, px, py, 40)==1 then
                SetChaPatrolState(c, 1)   
            end
        elseif patrol_state==3 then
            if is_near_pos(c, ox, oy, 40)==1 then
                SetChaPatrolState(c, 0)   
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Host/Master Following Handler
--------------------------------------------------------------------------------
function ai_host(c)
    if GetChaAIType(c)==AI_NONE then return 0 end  -- Static entities do not follow
    
    local host = GetChaHost(c) 

    if host~=nil then 
        local dis = get_distance(c, host)
        
        if dis > 400 then -- If master is farther than 4 meters, follow close by
            local hx, hy = GetChaPos(host)
            local rx = 200 - Rand(400)
            local ry = 200 - Rand(400)
            ChaMove(c, hx + rx, hy + ry)
        end
        return 1    
    end

    return 0
end

--------------------------------------------------------------------------------
-- Obstacle Unstuck Handler
--------------------------------------------------------------------------------
function ai_block(c, t)
    if GetChaBlockCnt(c) > 0 then -- Blocked by terrain/obstacle
        local flee_flag = Rand(10)
        if t~=nil and flee_flag > 5 then
            flee(c, t)           -- 50% chance to move away from target when stuck
        else
            local move_flag = 1
            if move_flag==1 then rand_move(c, 400) end    -- Move randomly within 4 meters
        end
        SetChaBlockCnt(c, 0)  -- Reset obstacle counter
    end
end

--------------------------------------------------------------------------------
-- Combat Execution Handler (When entity has a target)
--------------------------------------------------------------------------------
function ai_target(c, t)
    local ai_type = GetChaAIType(c)
   
	if ai_type == AI_PET then

		local host = GetChaHost(c)

		if t == host then

			local enemy = GetChaFirstTarget(host)

			if enemy ~= nil then
				SetChaTarget(c, enemy)
				return
			end

			star_move_to(c, host)
			return
		end

	end

    if ai_type ~= 4 then
        if ai_update_target(c, t, ai_type)==1 then -- Target changed/lost
            return 
        end 
    end
    
    -- AI type specific combat actions
    if ai_type==AI_FLEE then             -- Cowardly AI flees upon attack
        flee(c, t)
        return
    elseif ai_type==4 then               -- Follower AI (Non-combat)
        star_move_to(c, t)
        return
    elseif ai_type==AI_ATK_FLEE then     -- Kiting AI flees if target gets close
        if is_near(c, t, 400)==1 then    
            flee(c, t)
            return
        end
    end

    -- Boss AI Special Routines (>20)
    if ai_type>20 then          
        special_ai(c, t, ai_type)
    else
        local skill_id = select_skill(c) -- Randomly select skill based on defined probabilities
        ChaUseSkill(c, t, skill_id)      -- Approach target and cast skill
    end
  
    -- Call allies if monster has summoning capability enabled
    if is_cha_can_summon(c)==1 then 
        summon_monster(c, t)        
    end
end

--------------------------------------------------------------------------------
-- Out-of-Combat Handler (When entity has no target)
--------------------------------------------------------------------------------
function ai_no_target(c)
    local ai_type = GetChaAIType(c)

--[[ 	if GetChaTypeID(c) == 1109 then
		local host = GetChaHost(c)

		if host == nil then
			print("1109: Host is nil")
		else
			print("1109: Host OK")
		end
	end ]]
	    
    if ai_type==4 then             -- Follower AI deletes itself when idle
        star_delete_to(c)
        return
    end 

    -- Custom Pet AI Logic (AI_PET = 15)
    if ai_type == AI_PET then
        if ai_seek_target(c) == 0 then  -- If no enemy target found
            ai_host(c)                  -- Follow the summoner/master
        end
        return                          -- Skip wild monster tethering logic
    end

    local x, y = GetChaSpawnPos(c)

    if is_near_pos(c, x, y, 100)==1 then
        SetChaPatrolState(c, 0)
    end
    
    if ai_seek_target(c)==0 then       -- No target found
        if is_moving_back(c)==0 then   -- Not currently returning to spawn
            local now_x, now_y = GetChaPos(c)
            local dis = (now_x - x) * (now_x - x) + (now_y - y) * (now_y - y)
          
            if dis > 5000 then        
                ChaMove(c, x, y)
            else
                ai_idle(c)
            end
        else
            local move_flag = Rand(2)
            if move_flag==1 then
                ChaMove(c, x, y)
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Target Acquisition (Scans for enemies to attack)
--------------------------------------------------------------------------------
function ai_seek_target(c)
    
    local ai_t = GetChaAIType(c)
    
    if ai_t<=AI_R_ATK then 
        return 0 
    end

    local host = GetChaHost(c)

    if host ~= nil then

        local enemy = find_host_enemy(c)

        if enemy ~= nil then
			print("PET FOUND ENEMY", GetChaTypeID(enemy))
            SetChaTarget(c, enemy)
            return 1
        end

        return 0
    end

    local t = find_target(c,0)

    if t ~= nil then
        SetChaTarget(c,t)
        return 1
    end

    return 0
end

--------------------------------------------------------------------------------
-- Target Validation & Reset Handler
--------------------------------------------------------------------------------
function ai_update_target(c, t, ai_type)
    -- Clear target if passive or if host accidentally becomes targeted (friendly fire prevention)
    if ai_type<=AI_N_ATK or t==GetChaHost(c) then 
        clear_target(c)
        return 1 
    end
  
    local tNew = nil
    
    -- Chance to switch target based on highest threat/damage
    if Rand(100) < CHANGE_TARGET_RATIO then
        tNew = GetChaFirstTarget(c) 
        if tNew~=nil and tNew~=t then
            clear_target(c)        
            SetChaTarget(c, tNew)  
            return 1
        end
    end
    
    local vision = GetChaVision(c)
    if is_near(c, t, vision)==0 then -- Target moved out of vision range
        clear_target(c) 
        return 1
    end
    
    -- Target moved beyond pursuit/chase limit
    if is_chase(c)==0 then 
        clear_target(c)     
        local x, y = GetChaSpawnPos(c)
        ChaMoveToSleep(c, x, y)
        set_moving_back(c, 1)
        return 1
    end

    return 0 -- Target remains valid
end

--------------------------------------------------------------------------------
-- Main AI Loop Execution
--------------------------------------------------------------------------------
function ai_loop(c)
    local ai_type = GetChaAIType(c)

    if ai_type==AI_NONE then return end

    local t = GetChaTarget(c) -- Retrieve current target

	if ai_type == AI_PET then
		local host = GetChaHost(c)

		if t == host then
			clear_target(c)

			local newTarget = GetChaFirstTarget(host)

			if newTarget ~= nil then
				SetChaTarget(c,newTarget)
			end

			return
		end
	end

    if t~=nil then 
        ai_target(c, t) -- Perform combat action
    else
        ai_no_target(c) -- Perform idle/follow action
    end
    
    ai_tick(c, t) -- Periodic check
end

--------------------------------------------------------------------------------
-- AI Tick Updates (Anti-Stealth and Obstacles)
--------------------------------------------------------------------------------
function ai_tick(c, t)
    local type_id = GetChaTypeID(c)
    
    -- Reveal stealthed units in vision range if entity has anti-stealth flag
    if ai_flag_nohide[type_id]==1 then
        local vision = GetChaVision(c)
        ClearHideChaByRange(c, 0, 0, vision, 0)
    end

    -- Handle obstacles
    ai_block(c, t)
end

--------------------------------------------------------------------------------
-- Boss Special AI Implementations
--------------------------------------------------------------------------------
function special_ai(c, t, ai_type)

	if ai_type == MWHH then    --ڤ���û��������ʥ�����򣬲���Ǳ�У���Ŀ�겻��ѣ��״̬��Ǳ�У����Ŀ���Ѿ�ѣ�Σ���ͨ�������������ʥ�������Ѿ�Ǳ�У�Ŀ�겻��ѣ��״̬����裬Ŀ��ѣ�Σ���ͨ�����������ʥ��������ͨ������
		local StateLv = GetChaStateLv ( c , STATE_SYZY )
		if StateLv == 0 then
			local StateLv = GetChaStateLv ( c , STATE_YS )
			if StateLv == 0 then
				local StateLv = GetChaStateLv ( t , STATE_XY )
				if StateLv == 0 then
					ChaUseSkill(c, c, 123)
					ChaUseSkill(c, t, 86)
					local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
					ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���

					return
				else
					local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
					ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
					return
				end
			else
				local StateLv = GetChaStateLv ( t , STATE_XY )
				if StateLv == 0 then
					ChaUseSkill(c, t, 86)
					local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
					ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
					return
				else
					local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
					ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
					return
				end
			end
		else
					local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
					ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
					return
		end
	end
---------------------------------------------------------------------------------------------------------

	if ai_type == MWYH then  --���������Ⱦ�,Ȼ���־�,�ٿ�ʼ��ͨ����
		local StateLv = GetChaStateLv ( t , SK_TJ )
		if StateLv ~= 0 then
			local StateLv = GetChaStateLv ( t , SK_SJ )
			if StateLv == 0 then
				ChaUseSkill(c, t, 95)
				local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
				ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
				return
			else
				local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
				ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
				return
			end
		else
			ChaUseSkill(c, t, 94)
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			return
		end
	end
---------------------------------------------------------------------------------------------------------

	if ai_type == MWXS then
		if is_near(c, t, 750)~=1 then    --Ŀ���Ѿ�����
			ChaUseSkill(c, t, 325)
		end
		local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
		ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
	end
---------------------------------------------------------------------------------------------------------
	if ai_type == MWBK then
		if is_near(c, t, 750)~=1 then    --Ŀ���Ѿ�����
			ChaUseSkill(c, t, 325)
		end
		local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
		ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���		
	end

---------------------------------------------------------------------------------------------------------
	if ai_type == MWFH then
		local StateLv = GetChaStateLv ( c , STATE_FNQ )
		if StateLv ~= 0 then
			local StateLv = GetChaStateLv ( t , STATE_BDJ )
			if StateLv == 0 then
				ChaUseSkill(c, t, 93)
				local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
				ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
				return
			else
				local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
				ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
				return
			end
		else
			ChaUseSkill(c, c, 223)
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			return
		end
	end
---------------------------------------------------------------------------------------------------------

	if ai_type == MWJW then
		local StateLv = GetChaStateLv ( c , STATE_MFD )
		if StateLv == 0 then
			local sp = GetChaAttr( c , ATTR_SP ) 
			local mxsp = GetChaAttr( c , ATTR_MXSP )
			local percent = sp/mxsp
			if percent>=0.1 then
				ChaUseSkill( c, c, 106 )
			else
				local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
				ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			end
			return
		end

		local StateLv = GetChaStateLv ( c , STATE_TSHD )
		if StateLv == 0 then
			ChaUseSkill(c, c, 103 ) 
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			return
		end

		local StateLv = GetChaStateLv ( c , STATE_FZLZ )
		if StateLv == 0 then
			ChaUseSkill(c, c, 101)
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			return
		end

		local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
		ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���

	end
---------------------------------------------------------------------------------------------------------

	if ai_type == MWLH then
		local StateLv = GetChaStateLv ( t , STATE_JNJZ )
		if StateLv == 0 then
			ChaUseSkill( c, t, 104 )
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			return
		end

		local StateLv = GetChaStateLv ( t , STATE_GJJZ )
		if StateLv == 0 then
			ChaUseSkill(c, t, 105 ) 
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			return
		end

		local StateLv = GetChaStateLv ( t , STATE_SYNZ )
		if StateLv == 0 then
			ChaUseSkill(c, t, 121)
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			return
		end

		local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
		ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
	end
---------------------------------------------------------------------------------------------------------

	if ai_type == MWHS then
		local job = GetChaAttr( t , ATTR_JOB )
		if job == 8 then
			ChaUseSkill(c, t, 213)
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
			return
		else
			local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
			ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
		end
	end
---------------------------------------------------------------------------------------------------------

	if ai_type == MWHDS then
		local StateLv = GetChaStateLv ( c , STATE_XY )
		if StateLv~=0 then
			State_Xy_Rem ( c , StateLv )
		end

		local StateLv = GetChaStateLv ( c , STATE_SJ )
		if StateLv~=0 then
			State_Sj_Rem ( c , StateLv )
		end

		local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
		ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���
	end
---------------------------------------------------------------------------------------------------------

	if ai_type == MHKL then

		local StateLv = GetChaStateLv ( c , STATE_XY )
		if StateLv~=0 then
			State_Xy_Rem ( c , StateLv )
		end

		local StateLv = GetChaStateLv ( c , STATE_SJ )
		if StateLv~=0 then
			State_Sj_Rem ( c , StateLv )
		end

		local skill_id = select_skill(c) --���ﰴ�ձ���ѡ���Լ��ļ���  
		ChaUseSkill(c, t, skill_id)      --��Ŀ���ƶ���ʹ�ü���

	end

end

function find_host_enemy(c)

    local host = GetChaHost(c)
    if host == nil then
        return nil
    end

    local m = {}

    m[1],m[2],m[3],m[4],m[5],m[6],
    m[7],m[8],m[9],m[10],m[11],m[12] =
        GetChaSetByRange(host,0,0,800,0)

    for i = 1,12 do

        if m[i] ~= nil then

            if GetChaTarget(m[i]) == host then

                -- Tell the monster to also hate the pet
                AddHate(m[i], c, 5000)

                return m[i]

            end
        end
    end

    return nil
end
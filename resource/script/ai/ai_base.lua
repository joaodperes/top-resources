--- Implementation Principles:
--- 1. State + Condition + Event
--- 2. When conditions are met, trigger corresponding events
--- 3. Combine conditions and events to build simple state sets
--- 4. Select different state sets to construct distinct AI behaviors

AI_NONE			=  0  --���ƶ�
AI_N_ATK			=  1  --������
AI_FLEE			=  2  --�������󷴷�������
AI_MOVETOHOST  		=  4  --��������
AI_R_ATK			=  5  --�������󷴻�
AI_ATK			= 10  --�������� 
AI_ATK_FLEE		= 11 
AI_PET = 15

--------------------------------------------------------------------------------
-- AI State Condition Sets
--------------------------------------------------------------------------------

-- Guard State (Scans for targets)
as_guard = {}
as_guard[aic_seek_target] = ai_event_find_target

-- Idle State (Random movement)
as_idle = {}
as_idle[aic_rand_5_1] = ai_event_rand_move

-- Patrol State (Moves along patrol points and guards)
as_patrol = {}
as_patrol[aic_at_spawnpos]   = ai_event_patrol_start_idle
as_patrol[aic_patrol_begin]  = ai_event_patrol_begin
as_patrol[aic_patrol_arrive] = ai_event_patrol_end_idle
as_patrol[aic_patrol_return] = ai_event_patrol_return
as_patrol[aic_seek_target]   = ai_event_find_target

-- Chase State (Pursues target, returns home if host/spawn is too far)
as_chase = {}
as_chase[aic_at_spawn_toofar] 	= ai_event_go_home
as_chase[aic_target_outofsight] = ai_event_clear_target
as_chase[aic_update_target]   	= ai_event_update_target

--------------------------------------------------------------------------------
-- AI Behavior Mapping
--------------------------------------------------------------------------------

-- AI Type 1: Useless / Passive (Wandors, no combat)
ai_type[1]  = { no_target = as_idle,	has_target = nil      , tick = nil 	}

-- AI Type 5: Standard Neutral / Aggressive
ai_type[5]  = { no_target = as_guard,	has_target = as_chase , tick = nil 	}

-- AI Type 2: Cowardly (Flees when targeted)
ai_type[2]  = { no_target = as_idle,	has_target = as_flee  , tick = nil 	}

-- AI Type 11: Tactical Ranged (Kites enemies)
ai_type[11] = { no_target = as_guard,	has_target = as_around, tick = nil	}

-- AI Type 6: Patrol Monster
ai_type[6]  = { no_target = as_patrol,	has_target = as_chase , tick = nil 	}

-- AI Type 15: Custom Combat Pet (Scans for host's targets, chases enemies)
ai_type[15] = { no_target = as_guard,   has_target = as_chase , tick = nil  }

--------------------------------------------------------------------------------
-- Core Handler Functions
--------------------------------------------------------------------------------

-- Evaluates state conditions and fires corresponding events
function handle_state(c, state)
	if state==nil then return end
	
	for con, event in pairs(state) do
		if con(c)==1 then event(c) end
	end
end

-- State loop executed per entity
function ai_loop(c)
 	local ai_def = GetChaAIType(c)
 	if ai_def==AI_NONE then return end
  
    local ai_t = ai_type[ai_def]
    local t    = GetChaTarget(c) -- Retrieve character's current target
    
	if t~=nil then
        handle_state(c, ai_t.has_target)
    else
    	handle_state(c, ai_t.no_target)
    end
  	
    handle_state(c, ai_t.tick)
end
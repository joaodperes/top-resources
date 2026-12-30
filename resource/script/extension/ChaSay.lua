-----------------------------------------------
-- Talking NPC
-----------------------------------------------
print("Start[TalkingNPC] v.1.0.1")

function ChaSay(role,target,text)
	local pkt = GetPacket()
	local tid = GetCharID( target )
	WriteCmd( pkt, 501 );
	WriteDword( pkt, tid );
	WriteString( pkt, text);
	SendPacket( role, pkt );
end

function cha_npc_timer(ignore, character, freq, time)
    local name = GetChaDefaultName(character)
    local tid = GetCharID(character)
    --print("tid is "..tid.." and chadefaultname is "..name)
    
    local target = find_target(character, 300)
    if target ~= nil then
        local playername = GetChaDefaultName(target)
        if playername ~= nil then
            local Rad = math.random(1, 3600)
            if Rad == 1 then
                ChaSay(target, character, "Welcome, " .. playername .. "!")
            end
        end
    end
end
	
Hook:AddPostHook("cha_timer", cha_npc_timer, 2)
	
	print("Loading[TalkingNPC] Succeded")
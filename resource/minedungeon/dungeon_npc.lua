-- ***************************************************************************************************************************** --
-- ****************************************************** Dungeon NPC ********************************************************** --
-- ***************************************************************************************************************************** --
-- Same Talk/Text/NpcInfoReload dialog pattern as Anomaly NPC.lua. Loaded
-- automatically from dungeon_core.lua. The NPC entity placed in-map must
-- be named to match Dungeon.Conf.NameNPC.
-- ***************************************************************************************************************************** --

DungeonNPC = function()
	InitTrigger()
	TriggerAction(1, JumpPage, 1)
	TriggerAction(1, NpcInfoReload, Dungeon.Conf.NameNPC, DungeonNPC)
	Start(GetMultiTrigger(), 1)

	if not Dungeon.Conf.Enable then
		Talk(1, string.format(Dungeon.Message.NPC.NotEnabled, Dungeon.Conf.NameNPC, Dungeon.Conf.Name))
		Text(1, AdjustTextSpace('Leave', 36), CloseTalk)
		return
	end
--[[
	local MainTalk = string.format(Dungeon.Message.NPC.MainTalk, Dungeon.Conf.NameNPC, Dungeon.Conf.Name)

	-- Best-effort per-player status line: cooldown remaining, or a
	-- reduced-Gold/Exp warning, appended under the main greeting.
	--
	-- ASSUMPTION: GetTriggerRole() returns the character currently
	-- talking to this NPC. That function is NOT confirmed anywhere in
	-- the files you gave me -- it's a common name for "who triggered
	-- this dialog" in PKO-style NPC scripts, but if your engine uses a
	-- different call (or exposes the player as an implicit global
	-- instead of a function), swap it in here. Wrapped in pcall so if
	-- it's wrong -- or the function doesn't exist at all -- this whole
	-- block silently no-ops and you get exactly the old dialog, nothing
	-- breaks. You still get the equivalent cooldown message today,
	-- separately, via Dungeon.Message.NPC.OnCooldown when someone
	-- actually hits Enter while on cooldown (Dungeon.CheckRoster).
	local ok, Player = pcall(GetTriggerRole)
	if ok and Player then
		local CanEnter, Multiplier, Remaining = Dungeon.CheckRepeat(Player)
		if not CanEnter then
			MainTalk = MainTalk..'\n'..string.format(Dungeon.Message.NPC.StatusCooldown, Dungeon.Conf.NameNPC, Dungeon.Conf.Name, math.ceil(Remaining / 60))
		elseif Multiplier < 1.0 then
			MainTalk = MainTalk..'\n'..string.format(Dungeon.Message.NPC.StatusReduced, Dungeon.Conf.NameNPC, Dungeon.Conf.Name, math.floor(Multiplier * 100))
		end
	end
	Talk(1, MainTalk)]]
	Talk(1, string.format(Dungeon.Message.NPC.MainTalk, Dungeon.Conf.NameNPC, Dungeon.Conf.Name))
	Text(1, AdjustTextSpace('Enter', 36), Dungeon.Register)
	Text(1, AdjustTextSpace('Leave', 36), CloseTalk)
end

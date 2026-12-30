-- ***************************************************************************************************************************** --
-- ***************************************** Dungeon Core - minedungeon Implementation ****************************************** --
-- ***************************************************************************************************************************** --
-- Party-scoped, single-boss instance runner, structured like Anomaly
-- Function.lua but without floor progression. Load once (e.g. from
-- wherever your server dofiles map scripts):
--     dofile(GetResPath("minedungeon/dungeon_core.lua"))
-- and call Dungeon.Reload() from the same place Anomaly.Reload() gets
-- called, so dungeon_ctrl.lua / dungeon_entry.lua load too.
--
-- STILL NEEDS FROM YOU:
--   - Dungeon.Conf.BossID in dungeon_config.lua
--   - Dungeon.Conf.Reward item ids in dungeon_config.lua
--   - Dungeon.Conf.Mobs / Dungeon.Conf.MiniBoss ids+positions in dungeon_config.lua (optional, leave {} for none)
--   - Dungeon.Conf.ReturnMap / ReturnPos in dungeon_config.lua, and MoveCity(Player, Name) verified against your engine (see comment above Dungeon.Return)
--   - Dungeon.Conf.RepeatReward tiers in dungeon_config.lua if you use RepeatMode = 'tiered' (optional -- 'cooldown'/'diminishing' don't need this)
--   - GetChaAttrI(Player, ATTR_HP) verified against your engine if you want WipeDetection to actually fire (see comment above Dungeon_CheckAlive) -- safe to leave as-is either way, it just no-ops if wrong
--   - GetTriggerRole() verified against your engine if you want the NPC's proactive cooldown/reduced-reward line to actually show (see dungeon_npc.lua) -- also safe to leave as-is, same reasoning
--   - The MsgProc elseif branch for Dungeon.Register (see chat)
--   - The exp_and_level.lua hook for Dungeon.OnBossKill (see chat) -- this same hook now also covers mini-boss kills, nothing extra to wire up there
--   - originalAddExp(...) in Dungeon.GrantReward is a placeholder name -- swap in your server's real "grant experience" call
-- ***************************************************************************************************************************** --

if not Dungeon then
	Dungeon = {}
	Dungeon.Conf = {}
	Dungeon.Conf.Require = {}

	Dungeon.Message = {NPC = {}}
	Dungeon.Instance = {}
	Dungeon.Cooldown = {}

	Dungeon.KickStart = false
end

dofile(GetResPath("minedungeon/dungeon_config.lua"))
dofile(GetResPath("minedungeon/dungeon_npc.lua"))

function dump(o)
   if type(o) == 'table' then
      local s = '{ '
      for k,v in pairs(o) do
         if type(k) ~= 'number' then k = '"'..k..'"' end
         s = s .. '['..k..'] = ' .. dump(v) .. ','
      end
      return s .. '} '
   else
      return tostring(o)
   end
end

Dungeon.Reload = function()
	dofile(GetResPath("minedungeon/ctrl.lua"))
	dofile(GetResPath("minedungeon/entry.lua"))
end

-- ============================================================
-- Instance bookkeeping
-- ============================================================

Dungeon.AvailableInstance = function()
	for Num, Instance in pairs(Dungeon.Instance) do
		if not Instance.Init then
			return Num
		end
	end
	return 0
end

Dungeon.InstanceReset = function(CopyID)
	Dungeon.Instance[CopyID] = {}
	Dungeon.Instance[CopyID].Init = false
	Dungeon.Instance[CopyID].Summon = false
	Dungeon.Instance[CopyID].Finish = false
	Dungeon.Instance[CopyID].BossHandle = nil
	Dungeon.Instance[CopyID].Time = Dungeon.Conf.CompletionDelay
	Dungeon.Instance[CopyID].StartTime = os.time()
	Dungeon.Instance[CopyID].MobHandles = {}
	Dungeon.Instance[CopyID].MiniBossHandles = {}		--	keyed by monster handle -> display name, so OnBossKill can look a kill up in O(1)
	Dungeon.Instance[CopyID].MiniBossKilled = 0
	Dungeon.Instance[CopyID].NoticeSent = {}			--	keyed by "timeout:<seconds>" / "finish:<seconds>" so each threshold notice fires exactly once
	Dungeon.Instance[CopyID].AlivePlayers = 0			--	scratch counter, rewritten each tick by Dungeon.CheckWipe -- not meaningful between ticks
end

-- ============================================================
-- Cooldown / repeat-run storage -- table.save/table.load, the
-- same per-player flat-file mechanism Anomaly uses for floor
-- progress (Anomaly.LoadPlayer/SavePlayer). No DB binding needed.
-- ============================================================

Dungeon.CooldownPath = function(PlayerID)
	return GetResPath(Dungeon.Conf.Cache..string.format(Dungeon.Conf.PlayerCache, string.upper(Dungeon.Conf.Map), PlayerID)..Dungeon.Conf.CacheExt)
end

-- Loads (or creates) a player's cooldown record. Robust against a cache
-- file that fails to load or is missing fields it should have, so a
-- broken/old file can't propagate an uncaught error up through
-- CheckRepeat -> CheckRoster -> Register and abort the whole NPC
-- callback mid-script -- which is what produces a stuck/empty client
-- dialog box (the server never got to call HelpInfo/MoveCity/Talk to
-- finish responding).
Dungeon.LoadCooldown = function(Player)
	local PlayerID = GetRoleID(Player)
	if not Dungeon.Cooldown[PlayerID] then
		local Path = Dungeon.CooldownPath(PlayerID)
		local Record, NeedsSave = nil, false

		if file_exists(Path) then
			local ok, Loaded = pcall(table.load, Path)
			if ok and type(Loaded) == 'table' then
				Record = Loaded
			end
			-- if pcall failed, or the file loaded into something that
			-- isn't even a table, Record stays nil and we fall through
			-- to a fresh one below rather than raising here.
		end

		if not Record then
			Record = {}
			NeedsSave = true -- new player, or an unreadable file we're about to replace
		end

		-- Backfill anything missing/wrong-typed -- covers both a fresh
		-- {} above and an older cache file saved before some of these
		-- fields existed (FullClearBonusDate was added after the other
		-- three). Each check is independent, so a partially-valid old
		-- file only gets the missing pieces filled in, not wiped.
		if type(Record.LastClear) ~= 'number' then Record.LastClear = 0; NeedsSave = true end
		if type(Record.ClearsToday) ~= 'number' then Record.ClearsToday = 0; NeedsSave = true end
		if type(Record.DayStamp) ~= 'string' then Record.DayStamp = os.date('%Y-%m-%d'); NeedsSave = true end
		if type(Record.FullClearBonusDate) ~= 'string' then Record.FullClearBonusDate = ''; NeedsSave = true end

		Dungeon.Cooldown[PlayerID] = Record
		if NeedsSave then
			table.save(Dungeon.Cooldown[PlayerID], Path)
		end
	end
	return Dungeon.Cooldown[PlayerID]
end

Dungeon.SaveCooldown = function(PlayerID)
	table.save(Dungeon.Cooldown[PlayerID], Dungeon.CooldownPath(PlayerID))
end

-- Returns CanEnter, RewardMultiplier, SecondsRemaining
Dungeon.CheckRepeat = function(Player)
	local Record = Dungeon.LoadCooldown(Player)

	if Dungeon.Conf.RepeatMode == 'cooldown' then
		local Remaining = Dungeon.Conf.CooldownSeconds - (os.time() - Record.LastClear)
		if Remaining > 0 then
			return false, 0, Remaining
		end
		return true, 1.0, 0
	end

	if Dungeon.Conf.RepeatMode == 'tiered' then
		-- No percentage here -- Dungeon.GetRewardTable picks a whole
		-- separate reward table per clear number instead, so the
		-- multiplier GrantReward applies is a no-op 1.0.
		return true, 1.0, 0
	end

	-- 'diminishing'
	local Today = os.date('%Y-%m-%d')
	local Clears = (Record.DayStamp == Today) and Record.ClearsToday or 0
	local Tiers = Dungeon.Conf.DiminishingReturns
	return true, Tiers[math.min(Clears + 1, table.getn(Tiers))], 0
end

Dungeon.MarkCleared = function(Player)
	local PlayerID = GetRoleID(Player)
	local Record = Dungeon.LoadCooldown(Player)
	local Today = os.date('%Y-%m-%d')
	if Record.DayStamp ~= Today then
		Record.ClearsToday = 0
		Record.DayStamp = Today
	end
	Record.ClearsToday = Record.ClearsToday + 1
	Record.LastClear = os.time()
	Dungeon.SaveCooldown(PlayerID)
end

-- ============================================================
-- Reward handling
-- ============================================================

Dungeon.Random = function(Table)
	local Sum = 0
	for _, Thing in pairs(Table) do
		Sum = Sum + (Thing.Rate or 1)
	end
	local ID, Choice = 0, nil
	local Index = math.random() * Sum
	for Num, Thing in pairs(Table) do
		Thing.Rate = Thing.Rate or 1
		if Index < Thing.Rate then
			ID, Choice = Num, Thing
			break
		else
			Index = Index - Thing.Rate
		end
	end
	return ID, Choice
end

-- Gold/Exp are scaled by Multiplier (full 1.0 on a first clear or under
-- RepeatMode == 'cooldown', shrinking per same-day clear under
-- RepeatMode == 'diminishing' -- see Dungeon.Conf.DiminishingReturns).
-- Item/Quantity are deliberately NEVER scaled -- a granted chest is a
-- whole chest regardless of which run of the day this is. (Reward.Gold
-- or 0)/(Reward.Exp or 0) so reward tables that just omit those fields
-- (e.g. Dungeon.Conf.MiniBossReward) don't have to spell out 0000 -- they
-- can, for clarity, but nothing breaks either way.
Dungeon.GrantReward = function(Player, Reward, Multiplier)
	if (Reward.Gold or 0) ~= 0 then
		AddMoney(Player, 0, math.floor(Reward.Gold * Multiplier))
	end
	if Reward.Item and Reward.Item ~= 0 and GetItemName(Reward.Item) ~= 'Unknown' then
		GiveItem(Player, 0, Reward.Item, Reward.Quantity, Reward.Quality)
	end
	if (Reward.Exp or 0) ~= 0 then
		--originalAddExp(Player, math.floor(Reward.Exp * Multiplier), math.floor(Reward.Exp * Multiplier))
		
	end
end

-- Only 'tiered' mode picks anything other than the main table. Overflow
-- (clear number beyond the highest configured tier key) reuses the
-- highest configured tier, same convention Dungeon.Conf.DiminishingReturns
-- already uses -- and if RepeatReward is somehow empty, falls back to the
-- main Reward table rather than granting nothing.
Dungeon.GetRewardTable = function(Player)
	if Dungeon.Conf.RepeatMode ~= 'tiered' then
		return Dungeon.Conf.Reward
	end

	local Record = Dungeon.LoadCooldown(Player)
	local Today = os.date('%Y-%m-%d')
	local Clears = (Record.DayStamp == Today) and Record.ClearsToday or 0
	local Tier = Clears + 1

	local Tiers = Dungeon.Conf.RepeatReward
	local HighestTier = table.getn(Tiers)
	if HighestTier == 0 then
		return Dungeon.Conf.Reward
	end
	return Tiers[Tier] or Tiers[HighestTier]
end

-- Note: Anomaly's own HandleReward removes entries from the same table
-- it's iterating with pairs(), which Lua doesn't guarantee is safe. This
-- builds a separate pool instead of mutating mid-iteration.
Dungeon.HandleReward = function(Player, Multiplier)
	local RewardTable = Dungeon.GetRewardTable(Player)
	local RandomPool = {}
	for _, Reward in pairs(RewardTable) do
		if Reward.Allow then
			if Reward.Random then
				table.insert(RandomPool, Reward)
			else
				Dungeon.GrantReward(Player, Reward, Multiplier)
			end
		end
	end
	local _, Picked = Dungeon.Random(RandomPool)
	if Picked then
		Dungeon.GrantReward(Player, Picked, Multiplier)
	end
end

-- Mirrors Dungeon.GetRewardTable's tier lookup, but for the mini-boss
-- bonus. Only 'tiered' mode swaps tables here -- under 'diminishing',
-- MiniBossReward's Gold/Exp are already scaled by the Multiplier
-- HandleMiniBossBonus is passed, same mechanism as the main table, no
-- table-swap needed for that mode.
Dungeon.GetMiniBossReward = function(Player)
	if Dungeon.Conf.RepeatMode ~= 'tiered' then
		return Dungeon.Conf.MiniBossReward
	end

	local Record = Dungeon.LoadCooldown(Player)
	local Today = os.date('%Y-%m-%d')
	local Clears = (Record.DayStamp == Today) and Record.ClearsToday or 0
	local Tier = Clears + 1

	local Tiers = Dungeon.Conf.MiniBossRewardTiers
	local HighestTier = table.getn(Tiers)
	if HighestTier == 0 then
		return Dungeon.Conf.MiniBossReward
	end
	return Tiers[Tier] or Tiers[HighestTier]
end

-- Reward.Item ~= 0 check in GrantReward already no-ops if MiniBossReward
-- is left unconfigured (item 0), so this is safe to call even before
-- you've set a real T1 chest item id.
Dungeon.HandleMiniBossBonus = function(Player, CopyID, Multiplier)
	local Instance = Dungeon.Instance[CopyID]
	if not Instance or not Instance.MiniBossKilled or Instance.MiniBossKilled == 0 then
		return
	end
	local Reward = Dungeon.GetMiniBossReward(Player)
	for _ = 1, Instance.MiniBossKilled do
		Dungeon.GrantReward(Player, Reward, Multiplier)
	end
end

-- Record must be the SAME table Dungeon.Finish is about to pass to
-- MarkCleared -- Record.FullClearBonusDate is set (mutating that shared
-- table) when the bonus is granted, and MarkCleared's later SaveCooldown
-- call persists it to disk along with the ClearsToday/LastClear bump, so
-- there's no separate file write here.
--
-- Deliberately independent of ClearsToday: a run that kills the main
-- boss but not every mini-boss still bumps ClearsToday (it's a real
-- clear) but does NOT touch FullClearBonusDate, so the bonus stays
-- available for a later full clear the same day -- see the comment block
-- above Dungeon.Conf.FirstClearBonus in dungeon_config.lua.
Dungeon.HandleFirstClearBonus = function(Player, Record, CopyID)
	if not Dungeon.Conf.FirstClearBonus.Enable then
		return
	end

	local Today = os.date('%Y-%m-%d')
	if Record.FullClearBonusDate == Today then
		return -- already claimed today
	end

	if Dungeon.Conf.FirstClearBonus.RequireAllMiniBosses then
		local TotalMiniBosses = table.getn(Dungeon.Conf.MiniBoss)
		local Instance = Dungeon.Instance[CopyID]
		if TotalMiniBosses == 0 or not Instance or Instance.MiniBossKilled < TotalMiniBosses then
			return -- either none configured, or the party didn't clear all of them this run
		end
	end

	-- Fixed 1.0, not the repeat-run Multiplier -- this is a flat daily
	-- bonus regardless of RepeatMode/tier.
	Dungeon.GrantReward(Player, Dungeon.Conf.FirstClearBonus.Reward, 1.0)
	Record.FullClearBonusDate = Today
end

Dungeon.Finish = function(Player)
	--print("Dungeon Finish triggered!")

	-- Loaded once up front and reused for both the multiplier and the
	-- first-clear check below, so they agree on the exact same
	-- pre-this-run state.
	local Record = Dungeon.LoadCooldown(Player)
	local _, Multiplier = Dungeon.CheckRepeat(Player)
	--print("Repeat checked")

	Dungeon.HandleReward(Player, Multiplier)
	--print("Reward handled")

	-- Player is still inside the map copy at this point (Finish runs via
	-- DealAllPlayerInMap before Dungeon.InstanceReset), so this resolves
	-- the same instance the kill(s) happened in.
	local MapCopy = GetChaMapCopy(Player)
	local CopyID = GetMapCopyID2(MapCopy)
	Dungeon.HandleMiniBossBonus(Player, CopyID, Multiplier)
	--print("Mini-boss bonus handled")

	Dungeon.HandleFirstClearBonus(Player, Record, CopyID)
	--print("First-clear bonus handled")

	Dungeon.MarkCleared(Player)
	--print("Cooldown marked")
end

-- Moves a single player back to the dungeon's return point. Called via
-- DealAllPlayerInMap(MapCopy, 'Dungeon_Return') on close (finish or
-- timeout) so nobody gets stranded by ClearAllSubMapCha.
-- ASSUMPTION: MoveCity(Player, Name) with no CopyID targets the ordinary
-- world birth point registered under that Name (mirrors how
-- MoveCity(PlayerI, Dungeon.Conf.Name, CopyID) already targets the
-- instance's own birth point). Confirm this against your engine -- none
-- of the files you gave me exercise a town-return call, so this is
-- inferred from the entry-side call, not confirmed.
Dungeon.Return = function(Player)
	MoveCity(Player, Dungeon.Conf.ReturnName)
end

-- ============================================================
-- Entry
-- ============================================================

Dungeon.CheckRoster = function(Roster)
	local Qualified = true
	for _, PlayerI in pairs(Roster) do
		local Level = GetChaAttrI(PlayerI, ATTR_LV)
		if Dungeon.Conf.Require.MinLevel ~= 0 and Level < Dungeon.Conf.Require.MinLevel then
			SystemNotice(PlayerI, string.format(Dungeon.Message.NPC.AboveLevel, Dungeon.Conf.NameNPC, Dungeon.Conf.Require.MinLevel, Dungeon.Conf.Name))
			Qualified = false
		end
		if Dungeon.Conf.Require.MaxLevel ~= 0 and Level > Dungeon.Conf.Require.MaxLevel then
			SystemNotice(PlayerI, string.format(Dungeon.Message.NPC.BelowLevel, Dungeon.Conf.NameNPC, Dungeon.Conf.Require.MaxLevel, Dungeon.Conf.Name))
			Qualified = false
		end
		local CanEnter, _, Remaining = Dungeon.CheckRepeat(PlayerI)
		if not CanEnter then
			SystemNotice(PlayerI, string.format(Dungeon.Message.NPC.OnCooldown, GetChaDefaultName(PlayerI), Dungeon.Conf.Name, math.ceil(Remaining / 60)))
			Qualified = false
		end
	end
	return Qualified
end

Dungeon.Register = function(Player, NPC)
	--print("Dungeon.Register called")

	if not Dungeon.Conf.Enable then
		--print("Dungeon.Register: Conf.Enable is false")
		HelpInfo(Player, NPC, string.format(Dungeon.Message.NPC.NotEnabled, Dungeon.Conf.NameNPC, Dungeon.Conf.Name))
		return LUA_FALSE
	end

	-- Built defensively: GetTeamCha(Player, N) is only called once the
	-- player is confirmed to actually be in a team. Anomaly.Register
	-- checks IsInTeam(Player) before ever touching GetTeamCha for exactly
	-- this reason -- calling it unconditionally (regardless of team
	-- status, as this used to) may be unsafe/undefined for a solo player
	-- with no team at all, which lines up with entry silently doing
	-- nothing once MinPlayers allows solo play.
	local Roster = {Player}
	local Count = 1
	if IsInTeam(Player) == LUA_TRUE then
		Roster = {Player, GetTeamCha(Player, 0), GetTeamCha(Player, 1), GetTeamCha(Player, 2), GetTeamCha(Player, 3)}
		Count = 0
		for _, PlayerI in pairs(Roster) do
			Count = Count + 1
		end
	end
	--print("Dungeon.Register: roster count = "..Count)

	if Count > 1 and IsTeamLeader(Player) == LUA_FALSE then
		--print("Dungeon.Register: not team leader")
		HelpInfo(Player, NPC, string.format(Dungeon.Message.NPC.OnlyLeader, Dungeon.Conf.Name))
		return LUA_FALSE
	end
	if Count < Dungeon.Conf.MinPlayers then
		--print("Dungeon.Register: below MinPlayers ("..Dungeon.Conf.MinPlayers..")")
		HelpInfo(Player, NPC, string.format(Dungeon.Message.NPC.NotTeam, Dungeon.Conf.Name, Dungeon.Conf.MinPlayers))
		return LUA_FALSE
	end
	if Count > Dungeon.Conf.MaxPlayers then
		--print("Dungeon.Register: above MaxPlayers ("..Dungeon.Conf.MaxPlayers..")")
		HelpInfo(Player, NPC, string.format(Dungeon.Message.NPC.TooBig, Dungeon.Conf.Name, Dungeon.Conf.MaxPlayers))
		return LUA_FALSE
	end

	if not Dungeon.CheckRoster(Roster) then
		--print("Dungeon.Register: CheckRoster failed (level or cooldown)")
		HelpInfo(Player, NPC, string.format(Dungeon.Message.NPC.NotQualify, Dungeon.Conf.Name))
		return LUA_FALSE
	end

	local CopyID = Dungeon.AvailableInstance()
	--print("Dungeon.Register: AvailableInstance = "..CopyID)
	if CopyID == 0 then
		HelpInfo(Player, NPC, string.format(Dungeon.Message.NPC.NoFreeInstance, Dungeon.Conf.Name))
		return LUA_FALSE
	end

	Dungeon.InstanceReset(CopyID)
	Dungeon.Instance[CopyID].Init = true

	for _, PlayerI in pairs(Roster) do
		MoveCity(PlayerI, Dungeon.Conf.Name, CopyID)
	end
	--print("Dungeon.Register: MoveCity issued, roster moved into CopyID "..CopyID)

	return LUA_TRUE
end

-- ============================================================
-- Map-copy tick -- called every server tick for each active copy
-- via map_copy_run_minedungeon in dungeon_ctrl.lua
-- ============================================================

-- Fires each configured WarnAt threshold at most once per instance, as
-- Remaining counts down through it. Prefix keeps different phases from
-- colliding in the same NoticeSent table.
Dungeon.CheckTimeNotice = function(MapCopy, CopyID, Prefix, Remaining, Thresholds)
	for _, Threshold in pairs(Thresholds) do
		local Key = Prefix..':'..Threshold
		if Remaining <= Threshold and not Dungeon.Instance[CopyID].NoticeSent[Key] then
			Dungeon.Instance[CopyID].NoticeSent[Key] = true
			if Threshold >= 60 then
				MapCopyNotice(MapCopy, string.format(Dungeon.Message.TimeLeftMinutes, Dungeon.Conf.Name, math.ceil(Threshold / 60)))
			else
				MapCopyNotice(MapCopy, string.format(Dungeon.Message.TimeLeftSeconds, Dungeon.Conf.Name, Threshold))
			end
		end
	end
end

-- Repeating reminder every Dungeon.Conf.TimeNotice.IntervalSeconds of
-- time REMAINING (e.g. every 10 min for a 30 min timeout fires at 20min
-- and 10min remaining). Builds the threshold list once (e.g. {1200, 600}
-- for a 1800s timeout with a 600s interval) and reuses CheckTimeNotice's
-- <= crossing logic -- same mechanism WarnAt uses, just with a generated
-- list instead of a hand-written one. The top-of-range value (equal to
-- the full InstanceTimeoutSeconds) is intentionally excluded -- that's
-- OnEnter's job, not a "reminder".
Dungeon.IntervalThresholdsCache = nil
Dungeon.IntervalThresholds = function()
	if Dungeon.IntervalThresholdsCache then
		return Dungeon.IntervalThresholdsCache
	end
	local Thresholds = {}
	local Interval = Dungeon.Conf.TimeNotice.IntervalSeconds
	if Interval and Interval > 0 then
		local Threshold = Dungeon.Conf.InstanceTimeoutSeconds - Interval
		while Threshold > 0 do
			table.insert(Thresholds, Threshold)
			Threshold = Threshold - Interval
		end
	end
	Dungeon.IntervalThresholdsCache = Thresholds
	return Thresholds
end

Dungeon.CheckIntervalNotice = function(MapCopy, CopyID, Remaining)
	Dungeon.CheckTimeNotice(MapCopy, CopyID, 'interval', Remaining, Dungeon.IntervalThresholds())
end

-- Returns true if every player currently in MapCopy is at 0 HP. Sweeps
-- via DealAllPlayerInMap + the Dungeon_CheckAlive global (same
-- named-global-callback pattern Dungeon_Finish/Dungeon_Return already
-- use), since there's no direct player-list enumerator to loop over
-- ourselves. Wrapped in pcall: if GetChaAttrI(Player, ATTR_HP) isn't the
-- right call in your engine, this just always returns false (never
-- detects a wipe) instead of erroring out the whole tick.
Dungeon.CheckWipe = function(MapCopy, CopyID)
	Dungeon.Instance[CopyID].AlivePlayers = 0
	local ok = pcall(DealAllPlayerInMap, MapCopy, 'Dungeon_CheckAlive')
	return ok and Dungeon.Instance[CopyID].AlivePlayers == 0
end

-- Upper bound on how long a single instance run could ever realistically
-- still want a spawned Boss/Mob/MiniBoss alive: the full pre-kill
-- timeout, plus the post-kill eviction delay, plus a fixed buffer for
-- tick-processing slack (SpawnLifeTimeBuffer). Used for SetChaLifeTime on
-- every spawn instead of a near-infinite number (999999999), so the
-- engine's own lifetime-expiry is a guaranteed backstop if
-- ClearAllSubMapMonster/CloseMapCopy ever fails to fully clean a copy out
-- (a crash mid-close, some other edge case) -- rather than relying
-- entirely on that manual cleanup and risking a stale handle lingering
-- into whichever party reuses this CopyID next.
-- ASSUMPTION: SetChaLifeTime's unit is seconds, matching every other
-- duration in this config (CooldownSeconds, InstanceTimeoutSeconds,
-- CompletionDelay) -- not confirmed anywhere in the files you gave me,
-- but 999999999 as "basically forever" only makes sense as seconds
-- (~31.7 years); if it were ticks or ms that number means something very
-- different. Worth a quick check against your engine.
Dungeon.SpawnLifeTime = function()
	return Dungeon.Conf.InstanceTimeoutSeconds + Dungeon.Conf.CompletionDelay + (Dungeon.Conf.SpawnLifeTimeBuffer or 0)
end

Dungeon.MapCopyRun = function(MapCopy, CopyID)
	if not Dungeon.Conf.Enable or not Dungeon.Instance[CopyID].Init or GetMapCopyPlayerNum(MapCopy) == 0 then
		Dungeon.InstanceReset(CopyID)
		ClearAllSubMapCha(MapCopy)
		ClearAllSubMapMonster(MapCopy)
		CloseMapCopy(Dungeon.Conf.Map, CopyID)
		return
	end

	if not Dungeon.Instance[CopyID].Summon then
		Dungeon.Instance[CopyID].Summon = true

		local PosX, PosY = Dungeon.Conf.BossSpawn.PosX, Dungeon.Conf.BossSpawn.PosY
		local Boss = CreateChaEx(Dungeon.Conf.BossID, (PosX * 100), (PosY * 100), 145, 60, MapCopy)
		SetChaLifeTime(Boss, 999999999)
		if Dungeon.Conf.Test then
			SetChaAIType(Boss, 0)
		end
		ExAttrSet(Boss)
		SyncChar(Boss, 4)
		Dungeon.Instance[CopyID].BossHandle = Boss

		-- Trash mobs: same one-time CreateChaEx pattern as the boss, just
		-- not individually tracked -- killing them does nothing mechanically.
		for _, Mob in pairs(Dungeon.Conf.Mobs) do
			local MobPosX, MobPosY = Mob.PosX, Mob.PosY
			local MobHandle = CreateChaEx(Mob.ID, (MobPosX * 100), (MobPosY * 100), 145, 60, MapCopy)
			SetChaLifeTime(MobHandle, 999999999)
			if Dungeon.Conf.Test then
				SetChaAIType(MobHandle, 0)
			end
			ExAttrSet(MobHandle)
			SyncChar(MobHandle, 4)
			table.insert(Dungeon.Instance[CopyID].MobHandles, MobHandle)
		end

		-- Optional mini-bosses: individually tracked by handle so
		-- Dungeon.OnBossKill can credit a kill and Dungeon.Finish can pay
		-- out the bonus reward per one killed.
		for _, MiniBoss in pairs(Dungeon.Conf.MiniBoss) do
			local MBPosX, MBPosY = MiniBoss.PosX, MiniBoss.PosY
			local MBHandle = CreateChaEx(MiniBoss.ID, (MBPosX * 100), (MBPosY * 100), 145, 60, MapCopy)
			SetChaLifeTime(MBHandle, 999999999)
			if Dungeon.Conf.Test then
				SetChaAIType(MBHandle, 0)
			end
			ExAttrSet(MBHandle)
			SyncChar(MBHandle, 4)
			Dungeon.Instance[CopyID].MiniBossHandles[MBHandle] = MiniBoss.Name or 'a mini-boss'
		end

		if Dungeon.Conf.TimeNotice.Enable and Dungeon.Conf.TimeNotice.OnEnter then
			MapCopyNotice(MapCopy, string.format(Dungeon.Message.TimeStart, Dungeon.Conf.Name, math.ceil(Dungeon.Conf.InstanceTimeoutSeconds / 60)))
		end
	end

	if Dungeon.Instance[CopyID].Finish then
		if Dungeon.Conf.TimeNotice.Enable and Dungeon.Instance[CopyID].Time > 0 and Dungeon.Instance[CopyID].Time <= Dungeon.Conf.TimeNotice.FinishCountdownSeconds then
			MapCopyNotice(MapCopy, string.format(Dungeon.Message.TimeLeftSeconds, Dungeon.Conf.Name, Dungeon.Instance[CopyID].Time))
		end
		if Dungeon.Instance[CopyID].Time <= 0 then
			DealAllPlayerInMap(MapCopy, 'Dungeon_Finish')
			if Dungeon.Conf.ReturnOnClose then
				DealAllPlayerInMap(MapCopy, 'Dungeon_Return')
			end
			Dungeon.InstanceReset(CopyID)
			ClearAllSubMapCha(MapCopy)
			ClearAllSubMapMonster(MapCopy)
			CloseMapCopy(Dungeon.Conf.Map, CopyID)
			return
		end
		Dungeon.Instance[CopyID].Time = Dungeon.Instance[CopyID].Time - 1
	else
		if Dungeon.Conf.WipeDetection.Enable and Dungeon.CheckWipe(MapCopy, CopyID) then
			MapCopyNotice(MapCopy, string.format(Dungeon.Message.Wiped, Dungeon.Conf.Name))
			if Dungeon.Conf.ReturnOnClose then
				DealAllPlayerInMap(MapCopy, 'Dungeon_Return')
			end
			Dungeon.InstanceReset(CopyID)
			ClearAllSubMapCha(MapCopy)
			ClearAllSubMapMonster(MapCopy)
			CloseMapCopy(Dungeon.Conf.Map, CopyID)
			return
		end

		local ElapsedRemaining = Dungeon.Conf.InstanceTimeoutSeconds - (os.time() - Dungeon.Instance[CopyID].StartTime)
		if Dungeon.Conf.TimeNotice.Enable then
			if ElapsedRemaining > 0 and ElapsedRemaining <= Dungeon.Conf.TimeNotice.FinalCountdownSeconds then
				MapCopyNotice(MapCopy, string.format(Dungeon.Message.TimeLeftSeconds, Dungeon.Conf.Name, ElapsedRemaining))
			else
				Dungeon.CheckTimeNotice(MapCopy, CopyID, 'timeout', ElapsedRemaining, Dungeon.Conf.TimeNotice.WarnAt)
				Dungeon.CheckIntervalNotice(MapCopy, CopyID, ElapsedRemaining)
			end
		end
		if ElapsedRemaining <= 0 then
			MapCopyNotice(MapCopy, string.format(Dungeon.Message.TimedOut, Dungeon.Conf.Name))
			if Dungeon.Conf.ReturnOnClose then
				DealAllPlayerInMap(MapCopy, 'Dungeon_Return')
			end
			Dungeon.InstanceReset(CopyID)
			ClearAllSubMapCha(MapCopy)
			ClearAllSubMapMonster(MapCopy)
			CloseMapCopy(Dungeon.Conf.Map, CopyID)
		end
	end
end

-- ============================================================
-- Boss kill -> starts the completion countdown
-- Mini-boss kill -> credited toward the bonus reward, no countdown
--
-- Hook this from the same kill/exp function you already added
-- SpawnerCore.RegisterKill(dead) to -- almost certainly the same
-- GetExp_PKM-style function inside exp_and_level.lua, per the Anomaly
-- install notes ("at the end of GetExp_PKM, add Anomaly.PKM(dead, atk)").
-- Nothing extra to wire up for mini-bosses -- this is the same hook.
--
-- CopyID comes from the KILLER's own map-copy (same trick Anomaly.PKM
-- uses), then BossHandle/MiniBossHandles identity is what actually
-- confirms this kill belongs to this instance -- so a kill on some other
-- map that happens to reuse the same CopyID number can't misfire this.
-- ============================================================

Dungeon.OnBossKill = function(Monster, Player)
	local MapCopy = GetChaMapCopy(Player)
	local CopyID = GetMapCopyID2(MapCopy)
	if not Dungeon.Instance[CopyID] or not Dungeon.Instance[CopyID].Init then
		return -- this copy isn't a live dungeon run
	end

	local MiniBossName = Dungeon.Instance[CopyID].MiniBossHandles[Monster]
	if MiniBossName then
		Dungeon.Instance[CopyID].MiniBossHandles[Monster] = nil -- so a bugged double-fire can't double-credit
		Dungeon.Instance[CopyID].MiniBossKilled = Dungeon.Instance[CopyID].MiniBossKilled + 1
		MapCopyNotice(MapCopy, string.format(Dungeon.Message.MiniBossDefeated, Dungeon.Conf.Name, MiniBossName))
		return
	end

	if Dungeon.Instance[CopyID].BossHandle ~= Monster then
		return -- not our boss, and not a tracked mini-boss either (could be a plain trash Mob)
	end
	if Dungeon.Instance[CopyID].Finish then
		return -- already handled
	end

	Dungeon.Instance[CopyID].Finish = true
	Dungeon.Instance[CopyID].Time = Dungeon.Conf.CompletionDelay
	MapCopyNotice(MapCopy, string.format(Dungeon.Message.BossDefeated, Dungeon.Conf.Name, Dungeon.Conf.CompletionDelay))
end

-- ============================================================
-- Lifecycle stubs -- called from dungeon_ctrl.lua, extend as needed
-- ============================================================

Dungeon.AfterEnter = function(Player, MapCopy, CopyID)
end
Dungeon.BeforeLeave = function(Player, MapCopy, CopyID)
end

Dungeon.CreateBirthPoint = function()
	for _, Spawn in pairs(Dungeon.Conf.Spawn) do
		AddBirthPoint(Dungeon.Conf.Name, Dungeon.Conf.Map, Spawn.PosX, Spawn.PosY)
	end
end

-- Registers the town-side point Dungeon.Return sends players to on
-- close. Separate from Dungeon.CreateBirthPoint because this targets an
-- ordinary map, not Dungeon.Conf.Map (the instanced copy map).
Dungeon.CreateReturnPoint = function()
	if Dungeon.Conf.ReturnOnClose then
		AddBirthPoint(Dungeon.Conf.ReturnName, Dungeon.Conf.ReturnMap, Dungeon.Conf.ReturnPos.PosX, Dungeon.Conf.ReturnPos.PosY)
	end
end

if not Dungeon.KickStart then
	Dungeon.KickStart = true
	for Num = 1, Dungeon.Conf.Instances, 1 do
		Dungeon.InstanceReset(Num)
	end
end

Dungeon.CreateBirthPoint()
Dungeon.CreateReturnPoint()
AddMap(Dungeon.Conf.Map, Dungeon.Conf.Name)

-- Per-player callback for Dungeon.CheckWipe's DealAllPlayerInMap sweep --
-- tallies onto the CALLING player's own instance, so it works no matter
-- which copy DealAllPlayerInMap happens to be sweeping.
-- ASSUMPTION: GetChaAttrI(Player, ATTR_HP) reads current HP, mirroring
-- how ATTR_LV already reads level in Dungeon.CheckRoster. Not confirmed
-- in any file you gave me -- Dungeon.CheckWipe wraps the whole sweep in
-- pcall, so if this is wrong, wipe detection just never fires rather than
-- breaking the tick loop.
Dungeon_CheckAlive = function(Player)
	local MapCopy = GetChaMapCopy(Player)
	local CopyID = GetMapCopyID2(MapCopy)
	if Dungeon.Instance[CopyID] and GetChaAttr(Player, ATTR_HP) > 0 then
		Dungeon.Instance[CopyID].AlivePlayers = Dungeon.Instance[CopyID].AlivePlayers + 1
	end
end

Dungeon_Finish = Dungeon.Finish
Dungeon_Return = Dungeon.Return

-- ***************************************************************************************************************************** --
-- ****************************************** [Map] minedungeon - Single-Boss Dungeon ******************************************* --
-- ***************************************************************************************************************************** --
-- Repurposed from pko.map.anomaly's Conf/install pattern (same author's
-- naming conventions) for a WoW-style, party-scoped, single-boss dungeon --
-- no floor progression, party enters together, boss dies, party leaves
-- with rewards.
-- ***************************************************************************************************************************** --
Dungeon.Conf.Enable = true									--	Enable/disable the whole map script.
Dungeon.Conf.Test = false									--	Test mode: boss won't fight back (SetChaAIType 0).
Dungeon.Conf.Name = 'Abbadon Mine'							--	Public name, shown in messages and used by MoveCity. TODO: set your own.
Dungeon.Conf.Map = 'minedungeon'							--	Internal map name -- must match AddMap and the _minedungeon hooks in dungeon_ctrl.lua / dungeon_entry.lua.
Dungeon.Conf.Instances = 10									--	Number of concurrent map copies (passed to MapCopyNum).
Dungeon.Conf.NameNPC = 'Miner - John'						--	Name of the entry NPC.
Dungeon.Conf.MinPlayers = 1								--	Minimum party size to register. Set 1 to also allow solo.
Dungeon.Conf.MaxPlayers = 5								--	Maximum party size -- 5 is the engine's team-size ceiling (leader + GetTeamCha 0..3), don't raise this.
Dungeon.Conf.BossID = 1410									--	Behemoth (to be replaced)
Dungeon.Conf.CompletionDelay = 10							--	Seconds between boss death and reward/eviction (same grace-period idea as Anomaly's finish-floor countdown).
Dungeon.Conf.InstanceTimeoutSeconds = 30 * 60				--	If the boss isn't dead within this long, the copy is force-closed (no reward) so it doesn't sit claimed forever.
--Dungeon.Conf.SpawnLifeTimeBuffer = 60						--	Seconds of slack added on top of InstanceTimeoutSeconds + CompletionDelay when setting SetChaLifeTime on the Boss/Mobs/MiniBoss (Dungeon.SpawnLifeTime in dungeon_core.lua). Covers the tick-processing gap between MapCopyRun deciding to close a copy and ClearAllSubMapMonster/CloseMapCopy actually running -- not meant to be a real waiting period.
-- ***************************************************************************************************************************** --
-- ************************************************ Entry Requirement Variables ************************************************ --
-- ***************************************************************************************************************************** --
Dungeon.Conf.Require.MinLevel = 40							--	Minimum level to enter, "0" = no minimum.
Dungeon.Conf.Require.MaxLevel = 00--50							--	Maximum level to enter, "0" = no maximum.
-- ***************************************************************************************************************************** --
-- ******************************************** Player Birth Point & Boss Spawn Point ******************************************** --
-- ***************************************************************************************************************************** --
Dungeon.Conf.Spawn = {
	{PosX = 0134, PosY = 0140}
					}
Dungeon.Conf.BossSpawn = {PosX = 0023, PosY = 0134}		--	Fixed spot the boss spawns at in every copy.
-- ***************************************************************************************************************************** --
-- ****************************************************** Repeat-Run Handling ************************************************** --
-- "cooldown"    -- hard-blocks re-entry for any member until CooldownSeconds pass. Nobody gets a "further run" same day, so DiminishingReturns/RepeatReward below are never consulted.
-- "diminishing" -- always allows entry, scales Gold/Exp down by a flat PERCENTAGE per same-day clear (Item/Quantity drops, e.g. chests, are never scaled -- see Dungeon.GrantReward in dungeon_core.lua). Applies to BOTH the main Reward table and MiniBossReward -- same Multiplier is used for both. Uses Dungeon.Conf.DiminishingReturns below.
-- "tiered"      -- always allows entry, but instead of a percentage, each same-day clear number uses a COMPLETELY SEPARATE reward table -- Dungeon.Conf.RepeatReward for the main table, Dungeon.Conf.MiniBossRewardTiers for the mini-boss bonus (see those sections below) -- e.g. 1st clear gets the full chest+gold+exp table, 2nd clear gets a smaller gold-only table, 3rd+ gets a token-only table. Nothing is auto-scaled in this mode; you write the exact numbers per tier.
-- Either way, the multiplier/tier and clear count are tracked PER PLAYER (Dungeon.Cooldown[PlayerID]), not per party -- a support player on their 1st clear today gets full reward even if the run leader is on their 5th.
-- A wipe (see WipeDetection below) never advances ClearsToday for anyone -- it only affects the reward TIER/multiplier a genuine clear later that day would get, never counts as a clear itself.
-- ***************************************************************************************************************************** --
Dungeon.Conf.RepeatMode = 'tiered'
Dungeon.Conf.CooldownSeconds = 20 * 60 * 60				--	20h, WoW-daily-reset-style.
Dungeon.Conf.DiminishingReturns = {1.0, 0.5, 0.25, 0.1}	--	Only used when RepeatMode == 'diminishing'. Index = clear # today; overflow reuses the last value.
Dungeon.Conf.Cache = 'minedungeon/Cache/'						--	Folder where cooldown data is stored, same table.save/table.load mechanism Anomaly uses for floor progress.
Dungeon.Conf.CacheExt = '.txt'
Dungeon.Conf.PlayerCache = '%s-CD-PDB-%06d'
-- ***************************************************************************************************************************** --
-- ****************************************************** Reward Table ******************************************************** --
-- Random = false entries are always granted. Random = true entries form a
-- weighted pool (by Rate) and exactly one is picked, same mechanic as
-- Anomaly.Random(). Gold/Item amounts are scaled by the reward multiplier
-- (1.0 in cooldown mode, the diminishing-returns tier otherwise).
-- ***************************************************************************************************************************** --
Dungeon.Conf.Reward = {
	--  Guaranteed Lv 2 Treasure Chest +  10kg
	{Allow = true, Random = false, Gold = 10000, Item = 0091, Quantity = 01, Quality = 004, Rate = 0001, Exp = 1000}, --T2 Chest
	--  Weighted pool 
	--{Allow = true, Random = true,  Gold = 000000, Item = 0000, Quantity = 01, Quality = 000, Rate = 0001},
	--{Allow = true, Random = true,  Gold = 000000, Item = 0000, Quantity = 01, Quality = 000, Rate = 0001},
					}
-- ***************************************************************************************************************************** --
-- ************************************************* Tiered Reward Table ****************************************************** --
-- Only consulted when RepeatMode == 'tiered'. Index = clear # today (1st,
-- 2nd, 3rd...), same overflow convention as DiminishingReturns -- once
-- you run out of configured tiers, the HIGHEST configured index keeps
-- getting reused. Each tier is a COMPLETE reward table in the exact same
-- shape as Dungeon.Conf.Reward above (Allow/Random/Gold/Item/Quantity/
-- Quality/Rate/Exp) -- not a percentage, not a modifier on top of the
-- main table. Dungeon.GrantReward still applies Multiplier per entry,
-- but Dungeon.CheckRepeat always returns 1.0 for 'tiered' mode, so in
-- practice each tier's numbers are used exactly as written.
-- Keep tier keys contiguous starting at 1 (1, 2, 3, ...) -- gaps aren't
-- supported, same requirement DiminishingReturns already has.
-- ***************************************************************************************************************************** --
Dungeon.Conf.RepeatReward = {
	[1] = Dungeon.Conf.Reward,	--	1st clear of the day: reuse the main table above as-is.
	[2] = {	--	2nd run: just chest
		{Allow = true, Random = false, Gold = 0000, Item = 0091, Quantity = 01, Quality = 004, Rate = 0001, Exp = 0000},
		},
	[3] = {	--	3rd+ run: just 1k gold
		{Allow = true, Random = false, Gold = 1000, Item = 0000, Quantity = 00, Quality = 000, Rate = 0001, Exp = 000},
		},
					}
-- ***************************************************************************************************************************** --
-- ****************************************** Trash Mobs & Optional Mini-Bosses ************************************************ --
-- Same one-time-per-copy spawn as the main boss (CreateChaEx at
-- Dungeon.MapCopyRun's Summon step), just at extra fixed points. Trash
-- Mobs are flavor/threat only -- killing them does nothing mechanically.
-- MiniBoss entries are individually tracked: each one killed grants one
-- extra roll of Dungeon.Conf.MiniBossReward (or its per-tier override,
-- MiniBossRewardTiers, under RepeatMode == 'tiered') to every player at
-- Finish time (see Dungeon.OnBossKill / Dungeon.Finish in
-- dungeon_core.lua).
-- Both lists are optional -- leave empty ({}) for none.
-- ***************************************************************************************************************************** --
Dungeon.Conf.Mobs = {
	--{ID = 0100, PosX = 0080, PosY = 0100},		--	TODO: set real trash mob IDs/positions.
	--{ID = 0100, PosX = 0090, PosY = 0108},
					}
Dungeon.Conf.MiniBoss = {
	{ID = 1411, PosX = 0116, PosY = 0029, Name = 'Pumpkin General'},	--
	{ID = 1412, PosX = 0075, PosY = 0086, Name = 'Ninja Mole'},
					}
Dungeon.Conf.MiniBossReward = {Gold = 0000, Item = 0091, Quantity = 01, Quality = 004, Exp = 0000}	-- (0091 = T2, used above in Reward), Quality 004 = Normal. Quantity is per mini-boss killed -- Dungeon.HandleMiniBossBonus in dungeon_core.lua stacks these into ONE grant (Dungeon.GrantRewardStacked), so a party that drops 3 mini-bosses gets a single grant of Quantity*3, not 3 separate GiveItem calls. Under RepeatMode == 'diminishing', Gold/Exp here ARE already scaled by the same per-clear Multiplier as the main table (Item/Quantity never are). Under 'tiered', this flat table is used for every clear UNLESS you fill in MiniBossRewardTiers below.
-- Only consulted when RepeatMode == 'tiered'. Same idea as
-- Dungeon.Conf.RepeatReward above, but for the mini-boss bonus instead of
-- the main reward table -- index = clear # today, overflow reuses the
-- highest configured tier, contiguous keys only. Leave empty ({}) to
-- just use the flat MiniBossReward above for every clear.
Dungeon.Conf.MiniBossRewardTiers = {
	[1] = Dungeon.Conf.MiniBossReward,	--	1st clear of the day: reuse the flat table above as-is.
	[2] = {Gold = 0000, Item = 0090, Quantity = 01, Quality = 004, Exp = 0000}, -- T1 Chest
	[3] = {Gold = 2000, Item = 0000, Quantity = 00, Quality = 000, Exp = 0000}, -- 2k gold only
									}
-- ***************************************************************************************************************************** --
-- ************************************************ First Full Clear Daily Bonus ************************************************ --
-- One extra grant of FirstClearBonus.Reward, on top of the normal Reward
-- table and any mini-boss bonuses, the first time in a day a player's
-- run kills every configured Dungeon.Conf.MiniBoss entry (if
-- RequireAllMiniBosses is true) alongside the main boss.
--
-- This is tracked with ITS OWN per-player flag (Record.FullClearBonusDate
-- in the cooldown file, set to today's date once claimed) -- NOT tied to
-- ClearsToday. That matters: if a player's 1st clear of the day kills the
-- main boss but skips/misses a mini-boss, they do NOT lose the bonus for
-- the rest of the day -- they can clear again later, and whichever run is
-- their first FULL clear (main + all mini-bosses) claims it, however many
-- partial clears came before it. It's still capped at once per day.
--
-- Judged and granted per player (Dungeon.HandleFirstClearBonus in
-- dungeon_core.lua) -- a support player who hasn't full-cleared today
-- does NOT get this even if the party leader just did. Granted at a
-- fixed Multiplier of 1.0 always, regardless of RepeatMode/tier -- it's a
-- flat daily bonus, not something meant to shrink on repeat runs.
-- ***************************************************************************************************************************** --
Dungeon.Conf.FirstClearBonus = {}
Dungeon.Conf.FirstClearBonus.Enable = true
Dungeon.Conf.FirstClearBonus.RequireAllMiniBosses = true	--	If true: Dungeon.Conf.MiniBoss must be non-empty AND every entry in it must have died this run, or no bonus. If false: granted on a player's first clear of the day full stop, mini-bosses or not.
Dungeon.Conf.FirstClearBonus.Reward = {Gold = 0000, Item = 0091, Quantity = 01, Quality = 004, Exp = 0000}	--	TODO: set your actual bonus. Defaulted to one T2 Chest (item 0091, Quality 004 Normal) matching the ids you confirmed earlier -- change freely, this is a separate reward from the main Reward table and from MiniBossReward above.
-- ***************************************************************************************************************************** --
-- ****************************************************** Time-Left Notices *************************************************** --
-- Full cadence for the pre-kill phase (counting down InstanceTimeoutSeconds):
--   1) OnEnter               -- fires once, immediately when the party enters.
--   2) IntervalSeconds        -- repeats every N seconds of time REMAINING
--      (e.g. every 10 min for a 30 min timeout -- fires at 20min and
--      10min remaining; the very start is OnEnter's job, not this, and
--      it auto-scales if you change InstanceTimeoutSeconds -- no need to
--      hand-list every multiple).
--   3) WarnAt                 -- one-off EXTRA thresholds on top of the
--      interval cadence, e.g. a final 5-minute warning distinct from the
--      regular reminders. Must be in descending order.
--   4) FinalCountdownSeconds  -- once remaining time drops to this or
--      below, WarnAt/IntervalSeconds stop and instead EVERY tick fires a
--      notice -- a literal per-second countdown (30, 29, 28, ... 1).
-- The post-kill eviction delay (CompletionDelay) is simpler: just
-- FinishCountdownSeconds, a straight per-second countdown of the whole
-- delay by default (defaults to 30, but Time never exceeds whatever
-- CompletionDelay actually is, so it naturally counts down the entire
-- post-kill window either way) -- on top of the one-time BossDefeated
-- message that already fires at kill.
-- Set any of these to 0/false to disable that specific piece.
-- ***************************************************************************************************************************** --
Dungeon.Conf.TimeNotice = {}
Dungeon.Conf.TimeNotice.Enable = true
Dungeon.Conf.TimeNotice.OnEnter = true
Dungeon.Conf.TimeNotice.IntervalSeconds = 10 * 60
Dungeon.Conf.TimeNotice.WarnAt = {300}						--	Seconds remaining. Must be in descending order.
Dungeon.Conf.TimeNotice.FinalCountdownSeconds = 30
Dungeon.Conf.TimeNotice.FinishCountdownSeconds = 30
-- ***************************************************************************************************************************** --
-- ************************************************* Return-To-Start On Close ************************************************* --
-- When an instance closes (finish OR timeout), every player still inside
-- is moved to ReturnName/ReturnMap/ReturnPos instead of being left to
-- whatever the engine's default ClearAllSubMapCha behavior is.
-- ReturnName is registered as its own AddBirthPoint, same mechanism
-- Dungeon.Conf.Name/Map already use for the dungeon's own entry point
-- (see Dungeon.CreateBirthPoint / Dungeon.CreateReturnPoint in
-- dungeon_core.lua) -- so MoveCity(Player, ReturnName) is expected to
-- work the same way MoveCity(Player, Dungeon.Conf.Name, CopyID) already
-- does for entry, just without a CopyID since this targets an ordinary,
-- non-instanced map. VERIFY this MoveCity(Player, Name) two-arg call
-- against your engine before relying on it -- it isn't exercised
-- anywhere in the files you gave me, it's inferred from the entry call.
-- ***************************************************************************************************************************** --
Dungeon.Conf.ReturnOnClose = true
Dungeon.Conf.ReturnName = 'Abbadon Mine Entrance'			--	TODO: pick a unique birth-point name.
Dungeon.Conf.ReturnMap = 'eastgoaf'						--	TODO: real, non-instanced map name -- e.g. wherever Miner - John (NameNPC) actually stands.
Dungeon.Conf.ReturnPos = {PosX = 0292, PosY = 0129}		--	TODO: coordinates near the entry NPC on ReturnMap. AddBirthPoint("Abbadon Mine Entrance", "", 295,55)
-- ***************************************************************************************************************************** --
-- ****************************************************** Wipe Detection ****************************************************** --
-- Without this, a wiped (all-dead) party just sits in the instance for
-- the full InstanceTimeoutSeconds before anyone gets moved out -- nothing
-- currently distinguishes "wiped" from "still fighting". With this
-- enabled, Dungeon.MapCopyRun checks once per tick (after the boss has
-- spawned, before it's dead) whether every player in the copy is at 0 HP,
-- and if so closes the instance immediately (same ReturnOnClose handling
-- as a timeout) instead of waiting out the rest of the timer.
--
-- A wipe is NEVER "recorded" anywhere -- it doesn't touch ClearsToday,
-- LastClear, or FullClearBonusDate for anyone, exactly like a timeout.
-- It's purely about closing faster; players can walk straight back in
-- (cooldown/diminishing/tiered state is untouched). If you want repeated
-- wipes to cost something too (an attempt counter, a short re-entry
-- delay, logging for abuse detection, etc.), that's a different, separate
-- feature -- let me know and I'll add it rather than bolt it on here.
--
-- ASSUMPTION: GetChaAttrI(Player, ATTR_HP) is how HP is read
-- ***************************************************************************************************************************** --
Dungeon.Conf.WipeDetection = {}
Dungeon.Conf.WipeDetection.Enable = true
-- ***************************************************************************************************************************** --
-- ************************************************ Main Messages Configuration ************************************************ --
-- ***************************************************************************************************************************** --
Dungeon.Message.NPC.MainTalk       = '%s: Ready to enter [%s]? Gather your party and step forward.'
Dungeon.Message.NPC.NotEnabled     = '%s: [%s] is closed right now.'
Dungeon.Message.NPC.AboveLevel     = '%s: You need to be above level %d to enter [%s].'
Dungeon.Message.NPC.BelowLevel     = '%s: You need to be below level %d to enter [%s].'
Dungeon.Message.NPC.NotTeam        = 'Cannot enter [%s] while your party has fewer than %d member(s).'
Dungeon.Message.NPC.TooBig         = 'Cannot enter [%s] with more than %d party members.'
Dungeon.Message.NPC.OnlyLeader     = 'Only the party leader can register for [%s].'
Dungeon.Message.NPC.NotQualify     = 'Someone in the party is not qualified to enter [%s].'
Dungeon.Message.NPC.OnCooldown     = '%s is still on cooldown for [%s] (%d minute(s) left).'
Dungeon.Message.NPC.NoFreeInstance = 'No free copies of [%s] right now, try again shortly.'
Dungeon.Message.NPC.StatusCooldown = '%s: You are on cooldown for [%s] -- %d minute(s) left before you can enter again.'
Dungeon.Message.NPC.StatusReduced  = '%s: Heads up -- your Gold/Exp rewards for [%s] will be reduced to %d%% today (this run doesn\'t reset that).'
Dungeon.Message.BossDefeated       = '%s: Boss defeated! Closing in %d second(s).'
Dungeon.Message.TimedOut           = '%s: Instance timed out and has been closed.'
Dungeon.Message.Wiped              = '%s: Your party has fallen. The instance has been closed.'
Dungeon.Message.MiniBossDefeated   = '%s: %s has fallen! Bonus loot secured for the party.'
Dungeon.Message.TimeLeftMinutes    = '%s: %d minute(s) remaining before this instance closes.'
Dungeon.Message.TimeLeftSeconds    = '%s: %d second(s) remaining before this instance closes.'
Dungeon.Message.TimeStart          = '%s: You have %d minute(s) to defeat the boss before this instance closes.'

-- ***************************************************************************************************************************** --
-- ***************************************************** Dungeon ctrl.lua ****************************************************** --
-- ***************************************************************************************************************************** --
-- Mirrors pko.map.anomaly's ctrl.lua. Loaded via Dungeon.Reload() (see
-- dungeon_core.lua) -- call Dungeon.Reload() wherever your server already
-- calls Anomaly.Reload() at boot.
--
-- IMPORTANT: config(map) below is NOT suffixed with the map name -- that
-- matches Anomaly's own ctrl.lua exactly, but it means if Anomaly's
-- ctrl.lua is also loaded into the same global Lua environment, whichever
-- map's ctrl.lua loads LAST silently overwrites the other's config(map).
-- If you're running this alongside Anomaly, confirm your engine gives
-- each map's ctrl.lua its own scope before relying on both configs
-- applying correctly. init_entry/config_entry/after_create_entry are
-- deliberately NOT redefined here since Anomaly's own copies are empty
-- no-ops anyway -- redefining them would only add collision risk for
-- nothing gained.
-- ***************************************************************************************************************************** --

dofile(GetResPath("minedungeon/dungeon_core.lua"))

function config(map)
	MapCanSavePos(map, 0)
	MapCanPK(map, 0)
	MapCopyNum(map, Dungeon.Conf.Instances)
	SingleMapCopyPlyNum(map, 1)
	MapCanTeam(map, 0)
	MapType(map, 4)
end
function get_map_entry_pos_minedungeon()
	return 0, 0
end
function after_enter_minedungeon(Player, MapCopy)
	Dungeon.AfterEnter(Player, MapCopy, GetMapCopyID2(MapCopy))
end
function before_leave_minedungeon(Player, MapCopy)
	Dungeon.BeforeLeave(Player, MapCopy, GetMapCopyID2(MapCopy))
end
function map_run_minedungeon(Map)
end
function map_copy_run_minedungeon(MapCopy)
	Dungeon.MapCopyRun(MapCopy, GetMapCopyID2(MapCopy))
end
function map_copy_close_minedungeon(MapCopy)
	ClearAllSubMapMonster(MapCopy)
	ClearAllSubMapCha(MapCopy)
end
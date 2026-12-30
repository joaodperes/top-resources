-- ***************************************************************************************************************************** --
-- **************************************************** Dungeon entry.lua ****************************************************** --
-- ***************************************************************************************************************************** --
-- Mirrors pko.map.anomaly's entry.lua. All stubs, same as the source --
-- extend if you need pre-entry checks (check_can_enter) or post-entry
-- setup (begin_enter) beyond what Dungeon.Register already gates.
-- ***************************************************************************************************************************** --

function after_destroy_entry_minedungeon(Entry)
end
function after_player_login_minedungeon(Entry, Player)
end
function check_can_enter_minedungeon(Player, CopyMGR)
end
function begin_enter_minedungeon(Player, CopyMGR)
end
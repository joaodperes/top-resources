------------------------------------------------------------
-- NPCScript02.lua Created by BT 2004.12.29.
--
-- L.38 -> Line 38
------------------------------------------------------------
-- L.20   [ ɱ�����񣺰����佫������ ]
-- L.289  [ RandMapList ] L.245 [ ���� ] L.362 [ ɳ� ] L.422 [ ���� ] L.482 [ ���� ] L.542 [ ���� ] L.612 [ ͨ�� ]
-- L.682  [ Сɽ�������� ]
--
--
--
--
--
--
--
--
--
--
------------------------------------------------------------
-- ɱ�����񣺰����佫������
------------------------------------------------------------

print( "loading NPCScript02.lua" )


------------------------------------------------------------
-- ͨ�ô��ͽű�
------------------------------------------------------------

-- ==========================================
-- 1. DATA CONFIGURATION
-- ==========================================
TeleportData = {
    { name = "Argent City", map = "garner", x = 2232, y = 2787 },
    { name = "Thundoria Castle", map = "garner", x = 736, y = 1592 },
    { name = "Shaitan City", map = "magicsea", x = 891, y = 3575 }, 
    { name = "Icicle Castle", map = "darkblue", x = 1316, y = 536 },
    --{ name = "Arena Isle", map = "darkblue", x = 471, y = 3407 },
    { name = "Chaldea Haven", map = "garner", x = 633, y = 2100 },
    { name = "Andes Forest Haven", map = "garner", x = 1007, y = 2966 },
    { name = "Abandon Mine Haven", map = "garner", x = 1903, y = 2807 },
	{ name = "Abandon Mine 1", map = "garner", x = 1642, y = 2698 },
    { name = "Rockery Haven", map = "garner", x = 1517, y = 3091 },
    { name = "Valhalla Haven", map = "garner", x = 1120, y = 2773 },
    { name = "Solace Haven", map = "garner", x = 535, y = 2433 },
    { name = "Oasis Haven", map = "magicsea", x = 787, y = 3121 },
    { name = "Babul Haven", map = "magicsea", x = 1214, y = 3203 },
    { name = "Icicle Haven", map = "darkblue", x = 807, y = 360 },
    { name = "Atlantis Haven", map = "darkblue", x = 1050, y = 656 },
    { name = "Skeleton Haven", map = "darkblue", x = 2146, y = 542 },
    { name = "Icespire Haven", map = "darkblue", x = 2681, y = 647 },
    { name = "Zephyr Isle", map = "garner", x = 3260, y = 3280 },
    { name = "Glacier Isle", map = "garner", x = 2273, y = 1122 },
    { name = "Outlaw Isle", map = "garner", x = 3590, y = 755 },
    { name = "Isle of Chill", map = "magicsea", x = 2376, y = 725 },
    { name = "Canary Isle", map = "magicsea", x = 1730, y = 3775 },
    { name = "Cupid Isle", map = "magicsea", x = 2527, y = 2399 },
    { name = "Isle of Fortune", map = "darkblue", x = 1631, y = 1974 },
    { name = "Thundoria Harbor", map = "garner", x = 990, y = 1263 },
    { name = "Sacred Snow Mountain", map = "garner", x = 914, y = 1072 },
    { name = "Lone Tower Entrace", map = "garner", x = 271, y = 1775 },
    { name = "Barren Cavern Entrance", map = "magicsea", x = 1369, y = 3033 },
    --{ name = "Abandon Mine 2", map = "eastgoaf", x = 116, y = 28 },
    --{ name = "Silver Mine 2", map = "eastgoaf", x = 238, y = 27 },
    --{ name = "Silver Mine 3", map = "eastgoaf", x = 382, y = 123 },
    --{ name = "Lone Tower 2", map = "lonetower", x = 35, y = 21 },
    --{ name = "Lone Tower 3", map = "lonetower", x = 120, y = 406 },
    --{ name = "Lone Tower 4", map = "lonetower", x = 320, y = 175 },
    --{ name = "Lone Tower 5", map = "lonetower", x = 483, y = 121 },
    --{ name = "Lone Tower 6", map = "lonetower", x = 494, y = 297 },
    --{ name = "Argent Bar", map = "garner", x = 2207, y = 2887 },
    { name = "Spring Town", map = "darkblue", x = 3323, y = 2507 },
    { name = "Summer Island", map = "darkblue", x = 3681, y = 2653 },
    { name = "Autumn Island", map = "darkblue", x = 2635, y = 3004 },
    { name = "Caribbean", map = "jialebi", x = 620, y = 951 },
    -- { name = "Caribbean Abaddon 4", map = "jialebi", x = 153, y = 905 }, 
}

-- Global variable to track choice
local Global_TeleIndex = 0

-- ==========================================
-- 2. NPC ENTRY POINT (REFRESH LOGIC)
-- ==========================================
function GoToWhere()
    -- Like BossRecord, we force a refresh of the NPC structure
    GenerateTeleportPages()
	Talk(1, "Hi! Would you like to teleport somwhere?")
	Text(1, "Yes, show me the locations.", JumpPage, 4)
	Text(1, "I wish to record my spawn point here.", JumpPage, 3)

	Talk(2, "Not enough money!")
    --Text(2, "Yes! Send me there.", DoTeleportNow)
    Text(2, "Sorry, I'll return with the gold", CloseTalk)

	InitTrigger()
	TriggerCondition( 1, IsMapNpc, "garner", 96 )
	TriggerAction( 1, SetSpawnPos, "Abandon Mine Haven")
	TriggerCondition( 2, IsMapNpc, "garner", 94 )
	TriggerAction( 2, SetSpawnPos, "Rockery Haven")
	TriggerCondition( 3, IsMapNpc, "garner", 95 )
	TriggerAction( 3, SetSpawnPos, "Valhalla Haven")
	TriggerCondition( 4, IsMapNpc, "garner", 97 )
	TriggerAction( 4, SetSpawnPos, "Solace Haven")
	TriggerCondition( 5, IsMapNpc, "garner", 55 )
	TriggerAction( 5, SetSpawnPos, "Chaldea Haven")
	TriggerCondition( 6, IsMapNpc, "garner", 56 )
	TriggerAction( 6, SetSpawnPos, "Andes Forest Haven")
	TriggerCondition( 7, IsMapNpc, "magicsea", 50 )
	TriggerAction( 7, SetSpawnPos, "Oasis Haven")
	TriggerCondition( 8, IsMapNpc, "magicsea", 46 )
	TriggerAction( 8, SetSpawnPos, "Babul Haven")
	TriggerCondition( 9, IsMapNpc, "darkblue", 56 )
	TriggerAction( 9, SetSpawnPos, "Icicle Haven")
	TriggerCondition( 10, IsMapNpc, "darkblue", 42 )
	TriggerAction( 10, SetSpawnPos, "Atlantis Haven")
	TriggerCondition( 11, IsMapNpc, "darkblue", 46 )
	TriggerAction( 11, SetSpawnPos, "Skeleton Haven")
	TriggerCondition( 12, IsMapNpc, "darkblue", 51 )
	TriggerAction( 12, SetSpawnPos, "Icespire Haven")
	TriggerCondition( 13, IsMapNpc, "garner", 0 )
	TriggerAction( 13, SetSpawnPos, "Argent City")
	TriggerCondition( 14, IsMapNpc, "magicsea", 0 )
	TriggerAction( 14, SetSpawnPos, "Shaitan City")
	TriggerCondition( 15, IsMapNpc, "garner", 43 )
	TriggerAction( 15, SetSpawnPos, "Thundoria Castle")
	TriggerCondition( 16, IsMapNpc, "darkblue", 12 )
	TriggerAction( 16, SetSpawnPos, "Icicle City")
	--TriggerCondition( 17, IsMapNpc, "darkblue", 15 )
	TriggerFailure( 16, JumpPage, 2 )
	Talk( 3, "Do you wish to record here?" )
	Text( 3, "Yes. Please record.", MultiTrigger, GetMultiTrigger(), 16 )
	Text( 3, "No, thank you",CloseTalk )
end

-- ==========================================
-- 3. PAGE GENERATOR
-- ==========================================
function GenerateTeleportPages()
    local PageSize = 6
    local CurrentPage = 4
    local Counter = 0
    
    Talk(CurrentPage, "Where would you like to travel? Cost: 500G (Free < Lv 41).")

    for i, loc in ipairs(TeleportData) do
        if Counter == PageSize then
            -- Link to next page
            Text(CurrentPage, "Next Page ->", JumpPage, CurrentPage + 1)
            
            CurrentPage = CurrentPage + 1
            Counter = 0
            
            Talk(CurrentPage, "Where would you like to travel? (Page " .. CurrentPage .. ")")
            Text(CurrentPage, "<- Previous Page", JumpPage, CurrentPage - 1)
        end
        
		InitTrigger()
    		-- Free Logic (Under 41)
		TriggerCondition( 1, LvCheck, "<", 41 )
		TriggerAction( 1, GoTo, loc.x, loc.y, loc.map )
		
		-- Paid Logic (41+)
		TriggerCondition( 2, HasMoney, 500 )
		TriggerAction( 2, TakeMoney, 500 )
		TriggerAction( 2, GoTo, loc.x, loc.y, loc.map )
		TriggerFailure( 2, JumpPage, 2 ) -- Return to confirmation if no money

		-- Link to the Generic Confirmation Page (Page 10)
        Text(CurrentPage, "Go to " .. loc.name, MultiTrigger,GetMultiTrigger(), 2)
        Counter = Counter + 1

    end

end

------------------------------------------------------------
-- ����վ���ͽű�
------------------------------------------------------------
function transmittal()
	GoToWhere()
end

function orignal_transmittal()

	--ȡ�����ͷ���ѡ���͵ص�ĶԻ����ݺ�ҳ����
	--local ReSelectTalk = "I need to reconsider��"
	--local ReSelectPage = 1

	--ȡ�����ͺ��˳����͵ĶԻ���ҳ����
	local CancelSelectTalk = "Forget it��I will stay here"
	local CancelSelectPage = 27

	--��ͼ������Ϣ
	local CurMapName1 = "garner"
	local CurMapName2 = "magicsea"
	local CurMapName3 = "eastgoaf"
	local CurMapName4 = "lonetower"
	local CurMapName5 = "darkblue"

	--�Ͽ󲹸�վ
	local GoTo01X = 1903
	local GoTo01Y = 2807
	local GoTo01M = CurMapName1

	--���￩������վ
	local GoTo02X = 1517
	local GoTo02Y = 3091
	local GoTo02M = CurMapName1

	--�߶�ŵ����վ
	local GoTo03X = 1120
	local GoTo03Y = 2773
	local GoTo03M = CurMapName1

	--���ǲ���վ
	local GoTo04X = 535
	local GoTo04Y = 2433
	local GoTo04M = CurMapName1

	--�����ӵ�����
	local GoTo05X = 633
	local GoTo05Y = 2100
	local GoTo05M = CurMapName1

	--����ɭ������
	local GoTo06X = 1007
	local GoTo06Y = 2966
	local GoTo06M = CurMapName1

	--ɳȪ����վ
	local GoTo07X = 787
	local GoTo07Y = 3121
	local GoTo07M = CurMapName2

	--�Ͳ�����վ
	local GoTo08X = 1214
	local GoTo08Y = 3203
	local GoTo08M = CurMapName2

	--��������վ
	local GoTo09X = 807
	local GoTo09Y = 360
	local GoTo09M = CurMapName5

	--������˹����վ
	local GoTo10X = 1050
	local GoTo10Y = 656
	local GoTo10M = CurMapName5

	--����Ӫ�ز���վ
	local GoTo11X = 2146
	local GoTo11Y = 542
	local GoTo11M = CurMapName5

	--��������վ
	local GoTo12X = 2681
	local GoTo12Y = 647
	local GoTo12M = CurMapName5

	Talk( 1, "Meiya: Hi! I am the Teleporter. How can I help you?" )
	Text( 1, "Go to Rockery Haven!", JumpPage, 14 )
	Text( 1, "Record Spawn point", JumpPage, 25 )		--�Ͽ󲹸�վ
	
	Talk( 2, "Felicia: Hi! I am Teleporter Felicia! How can I help you?" )
	Text( 2, "Go to Abandon Mine Haven!", JumpPage, 13 )
	Text( 2, "Go to Andes Forest Haven!", JumpPage, 18 )
	Text( 2, "Record Spawn point", JumpPage, 25 )		--���￩������վ

	Talk( 3, "Wendy: Hi! I am the teleporter! Can I help you?" )
	Text( 3, "Go to Valhalla Haven!", JumpPage, 15 )
	Text( 3, "Go to Rockery Haven!", JumpPage, 14 )
	Text( 3, "Record Spawn point", JumpPage, 25 )		--����ɭ�ֲ���վ

	Talk( 4, "Elizabeth: Hi! I am the Teleporter! How may I help you?" )
	Text( 4, "Go to Solace Haven!", JumpPage, 16 )
	Text( 4, "Go to Andes Forest Haven!", JumpPage, 18 )
	Text( 4, "Record Spawn point", JumpPage, 25 )		--�߶�ŵ����վ

	Talk( 5, "Meila: Hi! I am the Teleporter. How can I help you?" )
	Text( 5, "Go to Chaldea Haven!", JumpPage, 17 )
	Text( 5, "Go to Valhalla Haven!", JumpPage, 15 )
	Text( 5, "Record Spawn point", JumpPage, 25 )		--���ò���վ

	Talk( 6, "Mabel: Hi! I am Island Teleporter Mabel. Anything I can help you with?" )
	Text( 6, "Go to Solace Haven!", JumpPage, 16 )
	Text( 6, "Record Spawn point", JumpPage, 25 )		--�����ӵ²���վ

	Talk( 7, "Aina: Hi! I am the Teleporter! How may I help you?" )
	Text( 7, "Go to Babul Haven!", JumpPage, 20 )
	Text( 7, "Record Spawn point", JumpPage, 25 )		--ɳȪ����վ

	Talk( 8, "Berlin: Hi! I am Teleporter Berlin. How can I help you?" )
	Text( 8, "Go to Oasis Haven!", JumpPage, 19 )
	Text( 8, "Record Spawn point", JumpPage, 25 )		--�Ͳ�����վ

	Talk( 9, "Lily: Hi! I am Teleporter Lily. How can I help you?" )
	Text( 9, "Go to Atlantis Haven!", JumpPage, 22 )
	Text( 9, "Record Spawn point", JumpPage, 25 )		--��������վ

	Talk( 10, "Sofia: Hi, I am the teleporter. Do you need any help?" )
	Text( 10, "Go to Skeleton Haven!", JumpPage, 23 )
	Text( 10, "Go to Icicle Haven!", JumpPage, 21 )
	Text( 10, "Record Spawn point", JumpPage, 25 )		--������˹����վ

	Talk( 11, "Mina: Hi, I am the teleporter. Do you need any help?" )
	Text( 11, "Go to Icespire Haven!", JumpPage, 24 )
	Text( 11, "Go to Atlantis Haven!", JumpPage, 22 )
	Text( 11, "Record Spawn point", JumpPage, 25 )		--����Ӫ�ز���վ

	Talk( 12, "Artemis: Hi! I am the Teleporter! How may I help you?" )
	Text( 12, "Go to Skeleton Haven!", JumpPage, 23 )
	Text( 12, "Record Spawn point", JumpPage, 25 )		--��������վ
	
	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo01X, GoTo01Y, GoTo01M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 13, "Teleport to Abandon Mine Haven? No problem! Please pay 200G!" )
	Text( 13, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 13, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo02X, GoTo02Y, GoTo02M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 14, "Teleport to Rockery Haven? No problem! Please pay 200G!" )
	Text( 14, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 14, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo03X, GoTo03Y, GoTo03M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 15, "Teleports to Valhalla Haven? No problem! Please pay 200G. Thanks!" )
	Text( 15, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 15, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo04X, GoTo04Y, GoTo04M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 16, "Teleport to Solace Haven? No problem! Please pay 200G!" )
	Text( 16, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 16, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo05X, GoTo05Y, GoTo05M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 17, "Teleports to Chaldea Haven? No problem! Please pay 200G! Thank you!" )
	Text( 17, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 17, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo06X, GoTo06Y, GoTo06M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 18, "Teleport to Andes Forest Haven? No problem! Please pay 200G!" )
	Text( 18, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 18, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo07X, GoTo07Y, GoTo07M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 19, "Teleports to Oasis Haven? No problem! Please pay 200G. Thanks!" )
	Text( 19, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 19, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo08X, GoTo08Y, GoTo08M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 20, "Teleports to Babul Haven? No problem! Please pay 200G!" )
	Text( 20, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 20, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo09X, GoTo09Y, GoTo09M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 21, "Teleports to Icicle Haven? No problem! Please pay 200G. Thanks!" )
	Text( 21, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 21, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo10X, GoTo10Y, GoTo10M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 22, "Teleport to Atlantis Haven? No problem! Please pay 200G!" )
	Text( 22, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 22, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo11X, GoTo11Y, GoTo11M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 23, "Teleports to Skeleton Haven? No problem! Please pay 200G. Thanks!" )
	Text( 23, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 23, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 200 )
	TriggerAction( 1, TakeMoney, 200 )
	TriggerAction( 1, GoTo, GoTo12X, GoTo12Y, GoTo12M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 24, "Teleports to Icespire Haven? No problem! Please pay 200G. Thanks!" )
	Text( 24, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 24, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, IsMapNpc, "garner", 96 )
	TriggerAction( 1, SetSpawnPos, "Abandon Mine Haven")
	TriggerCondition( 2, IsMapNpc, "garner", 94 )
	TriggerAction( 2, SetSpawnPos, "Rockery Haven")
	TriggerCondition( 3, IsMapNpc, "garner", 95 )
	TriggerAction( 3, SetSpawnPos, "Valhalla Haven")
	TriggerCondition( 4, IsMapNpc, "garner", 97 )
	TriggerAction( 4, SetSpawnPos, "Solace Haven")
	TriggerCondition( 5, IsMapNpc, "garner", 55 )
	TriggerAction( 5, SetSpawnPos, "Chaldea Haven")
	TriggerCondition( 6, IsMapNpc, "garner", 56 )
	TriggerAction( 6, SetSpawnPos, "Andes Forest Haven")
	TriggerCondition( 7, IsMapNpc, "magicsea", 50 )
	TriggerAction( 7, SetSpawnPos, "Oasis Haven")
	TriggerCondition( 8, IsMapNpc, "magicsea", 46 )
	TriggerAction( 8, SetSpawnPos, "Babul Haven")
	TriggerCondition( 9, IsMapNpc, "darkblue", 56 )
	TriggerAction( 9, SetSpawnPos, "Icicle Haven")
	TriggerCondition( 10, IsMapNpc, "darkblue", 42 )
	TriggerAction( 10, SetSpawnPos, "Atlantis Haven")
	TriggerCondition( 11, IsMapNpc, "darkblue", 46 )
	TriggerAction( 11, SetSpawnPos, "Skeleton Haven")
	TriggerCondition( 12, IsMapNpc, "darkblue", 51 )
	TriggerAction( 12, SetSpawnPos, "Icespire Haven")
	TriggerFailure( 12, JumpPage, 28 )
	Talk( 25, "Do you wish to record here?" )
	Text( 25, "Yes. Please record.", MultiTrigger, GetMultiTrigger(), 12 )
	Text( 25, "No, thank you",CloseTalk )

	Talk( 26, "Sorry! You do not have enough gold to teleport." )

	Talk( 27, "Remember to look for me if you need teleportation services", CloseTalk )

	Talk( 28, "Error, unable to record, Call Robin", CloseTalk )
	
	InitTrigger()
	TriggerCondition( 1, IsMapNpc, "garner", 96 )
	TriggerAction( 1, JumpPage, 1 )
	TriggerCondition( 2, IsMapNpc, "garner", 94 )
	TriggerAction( 2, JumpPage, 2 )
	TriggerCondition( 3, IsMapNpc, "garner", 95 )
	TriggerAction( 3, JumpPage, 4 )
	TriggerCondition( 4, IsMapNpc, "garner", 97 )
	TriggerAction( 4, JumpPage, 5 )
	TriggerCondition( 5, IsMapNpc, "garner", 55 )
	TriggerAction( 5, JumpPage, 6 )
	TriggerCondition( 6, IsMapNpc, "garner", 56 )
	TriggerAction( 6, JumpPage, 3 )
	TriggerCondition( 7, IsMapNpc, "magicsea", 50 )
	TriggerAction( 7, JumpPage, 7 )
	TriggerCondition( 8, IsMapNpc, "magicsea", 46 )
	TriggerAction( 8, JumpPage, 8 )
	TriggerCondition( 9, IsMapNpc, "darkblue", 56 )
	TriggerAction( 9, JumpPage, 9 )
	TriggerCondition( 10, IsMapNpc, "darkblue", 42 )
	TriggerAction( 10, JumpPage, 10 )
	TriggerCondition( 11, IsMapNpc, "darkblue", 46 )
	TriggerAction( 11, JumpPage, 11 )
	TriggerCondition( 12, IsMapNpc, "darkblue", 51 )
	TriggerAction( 12, JumpPage, 12 )
	Start( GetMultiTrigger(), 12 )

end



------------------------------------------------------------
-- ���촫�ͽű�
------------------------------------------------------------

function island()

	--ȡ�����ͷ���ѡ���͵ص�ĶԻ����ݺ�ҳ����
	--local ReSelectTalk = "I need to reconsider��"
	--local ReSelectPage = 1

	--ȡ�����ͺ��˳����͵ĶԻ���ҳ����
	local CancelSelectTalk = "Forget it��I will stay here"
	local CancelSelectPage = 27

	--��ͼ������Ϣ
	local CurMapName1 = "garner"
	local CurMapName2 = "magicsea"
	local CurMapName3 = "eastgoaf"
	local CurMapName4 = "lonetower"
	local CurMapName5 = "darkblue"

	--���絺
	local GoTo01X = 3260
	local GoTo01Y = 3280
	local GoTo01M = CurMapName1

	--�����
	local GoTo02X = 2273
	local GoTo02Y = 1122
	local GoTo02M = CurMapName1

	--ѩ����
	local GoTo03X = 3590
	local GoTo03Y = 755
	local GoTo03M = CurMapName1

	--��ѩ��
	local GoTo04X = 2376
	local GoTo04Y = 725
	local GoTo04M = CurMapName2

	--��ɳ��
	local GoTo05X = 1730
	local GoTo05Y = 3775
	local GoTo05M = CurMapName2

	--�氮��
	local GoTo06X = 2529
	local GoTo06Y = 2406
	local GoTo06M = CurMapName2

	--���˵�
	local GoTo07X = 1631
	local GoTo07Y = 1974
	local GoTo07M = CurMapName5

	--������
	local GoTo08X = 2231
	local GoTo08Y = 2788
	local GoTo08M = CurMapName1

	Talk( 1, "Silvius: Hi! I am Island Teleporter Silvius. Anything I can help you with?" )
	Text( 1, "Go to Zephyr Isle!", JumpPage, 14 )
	Text( 1, "Go to Glacier Isle!", JumpPage, 15 )
	Text( 1, "Go to Outlaw Isle!", JumpPage, 16 )
	Text( 1, "Go to Isle of Chill!", JumpPage, 17 )
	Text( 1, "Go to Canary Isle!", JumpPage, 18 )
	Text( 1, "Go to Cupid Isle!", JumpPage, 19 )
	Text( 1, "Go to Isle of Fortune!", JumpPage, 20 )
	Text( 1, "Record Spawn point", JumpPage, 25 )		--������
	
	Talk( 2, "Andrea: Hi! I am Island Teleporter Andrea. How can I help you?" )
	Text( 2, "Go to Argent City!", JumpPage, 21 )
	Text( 2, "Go to Glacier Isle!", JumpPage, 15 )
	Text( 2, "Go to Outlaw Isle!", JumpPage, 16 )
	Text( 2, "Go to Isle of Chill!", JumpPage, 17 )
	Text( 2, "Go to Canary Isle!", JumpPage, 18 )
	Text( 2, "Go to Cupid Isle!", JumpPage, 19 )
	Text( 2, "Go to Isle of Fortune!", JumpPage, 20 )
	Text( 2, "Record Spawn point", JumpPage, 25 )		--���絺

	Talk( 3, "Arsene: Hi! I am the Island Teleporter. How can I help you?" )
	Text( 3, "Go to Argent City!", JumpPage, 21 )
	Text( 3, "Go to Zephyr Isle!", JumpPage, 14 )
	Text( 3, "Go to Outlaw Isle!", JumpPage, 16 )
	Text( 3, "Go to Isle of Chill!", JumpPage, 17 )
	Text( 3, "Go to Canary Isle!", JumpPage, 18 )
	Text( 3, "Go to Cupid Isle!", JumpPage, 19 )
	Text( 3, "Go to Isle of Fortune!", JumpPage, 20 )
	Text( 3, "Record Spawn point", JumpPage, 25 )	--�����

	Talk( 4, "Shayala: Hi! I am Island Teleporter Shayala. How can I help you?" )
	Text( 4, "Go to Argent City!", JumpPage, 21 )
	Text( 4, "Go to Zephyr Isle!", JumpPage, 14 )
	Text( 4, "Go to Glacier Isle!", JumpPage, 15 )
	Text( 4, "Go to Isle of Chill!", JumpPage, 17 )
	Text( 4, "Go to Canary Isle!", JumpPage, 18 )
	Text( 4, "Go to Cupid Isle!", JumpPage, 19 )
	Text( 4, "Go to Isle of Fortune!", JumpPage, 20 )
	Text( 4, "Record Spawn point", JumpPage, 25 )          ---ѩ����

	Talk( 5, "Julie: Hi, I am the island teleporter! How can I help you?" )
	Text( 5, "Go to Argent City!", JumpPage, 21 )
	Text( 5, "Go to Zephyr Isle!", JumpPage, 14 )
	Text( 5, "Go to Glacier Isle!", JumpPage, 15 )
	Text( 5, "Go to Outlaw Isle!", JumpPage, 16 )
	Text( 5, "Go to Canary Isle!", JumpPage, 18 )
	Text( 5, "Go to Cupid Isle!", JumpPage, 19 )
	Text( 5, "Go to Isle of Fortune!", JumpPage, 20 )
	Text( 5, "Record Spawn point", JumpPage, 25 )          ---��ѩ��

	Talk( 6, "Winnie: Hi! I am the Island Teleporter. How can I help you?" )
	Text( 6, "Go to Argent City!", JumpPage, 21 )
	Text( 6, "Go to Zephyr Isle!", JumpPage, 14 )
	Text( 6, "Go to Glacier Isle!", JumpPage, 15 )
	Text( 6, "Go to Outlaw Isle!", JumpPage, 16 )
	Text( 6, "Go to Isle of Chill!", JumpPage, 17 )
	Text( 6, "Go to Cupid Isle!", JumpPage, 19 )
	Text( 6, "Go to Isle of Fortune!", JumpPage, 20 )
	Text( 6, "Record Spawn point", JumpPage, 25 )          ---��ɳ��

	Talk( 7, "Wanda: Hi! I am Island Teleporter Wanda. How can I help you?" )
	Text( 7, "Go to Argent City!", JumpPage, 21 )
	Text( 7, "Go to Zephyr Isle!", JumpPage, 14 )
	Text( 7, "Go to Glacier Isle!", JumpPage, 15 )
	Text( 7, "Go to Outlaw Isle!", JumpPage, 16 )
	Text( 7, "Go to Isle of Chill!", JumpPage, 17 )
	Text( 7, "Go to Canary Isle!", JumpPage, 18 )
	Text( 7, "Go to Isle of Fortune!", JumpPage, 20 )
	Text( 7, "Record Spawn point", JumpPage, 25 )          ---�氮��

	Talk( 8, "Juliet: Hi, I am the island teleporter! How can I help you?" )
	Text( 8, "Go to Argent City!", JumpPage, 21 )
	Text( 8, "Go to Zephyr Isle!", JumpPage, 14 )
	Text( 8, "Go to Glacier Isle!", JumpPage, 15 )
	Text( 8, "Go to Outlaw Isle!", JumpPage, 16 )
	Text( 8, "Go to Isle of Chill!", JumpPage, 17 )
	Text( 8, "Go to Canary Isle!", JumpPage, 18 )
	Text( 8, "Go to Cupid Isle!", JumpPage, 19 )
	Text( 8, "Record Spawn point", JumpPage, 25 )          ---���˵�

	InitTrigger()
	TriggerCondition( 1, HasMoney, 2000 )
	TriggerAction( 1, TakeMoney, 2000 )
	TriggerAction( 1, GoTo, GoTo01X, GoTo01Y, GoTo01M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 14, "Teleport to Zephyr Isle? No problem! Please pay 2000G!" )
	Text( 14, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 14, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 2000 )
	TriggerAction( 1, TakeMoney, 2000 )
	TriggerAction( 1, GoTo, GoTo02X, GoTo02Y, GoTo02M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 15, "Teleport to Glacier Isle? No problem! Please pay 2000G!" )
	Text( 15, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 15, CancelSelectTalk, JumpPage , CancelSelectPage )
	
	InitTrigger()
	TriggerCondition( 1, HasMoney, 2000 )
	TriggerAction( 1, TakeMoney, 2000 )
	TriggerAction( 1, GoTo, GoTo03X, GoTo03Y, GoTo03M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 16, "Teleport to Outlaw Isle? No problem! Please pay 2000G!" )
	Text( 16, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 16, CancelSelectTalk, JumpPage , CancelSelectPage )
	
	InitTrigger()
	TriggerCondition( 1, HasMoney, 2000 )
	TriggerAction( 1, TakeMoney, 2000 )
	TriggerAction( 1, GoTo, GoTo04X, GoTo04Y, GoTo04M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 17, "Teleports to Isle of Chill? No problem! Please pay 2000G!" )
	Text( 17, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 17, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 2000 )
	TriggerAction( 1, TakeMoney, 2000 )
	TriggerAction( 1, GoTo, GoTo05X, GoTo05Y, GoTo05M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 18, "Teleport to Canary Isle? No problem! Please pay 2000G!" )
	Text( 18, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 18, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 2000 )
	TriggerAction( 1, TakeMoney, 2000 )
	TriggerAction( 1, GoTo, GoTo06X, GoTo06Y, GoTo06M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 19, "Going to Cupid Isle? No problem! Please pay 2000G!" )
	Text( 19, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 19, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 2000 )
	TriggerAction( 1, TakeMoney, 2000 )
	TriggerAction( 1, GoTo, GoTo07X, GoTo07Y, GoTo07M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 20, "Teleport to Isle of Fortune? No problem! Please pay 2000G!" )
	Text( 20, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 20, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, HasMoney, 2000 )
	TriggerAction( 1, TakeMoney, 2000 )
	TriggerAction( 1, GoTo, GoTo08X, GoTo08Y, GoTo08M )
	TriggerFailure( 1, JumpPage, 26 )
	Talk( 21, "Teleport to Argent City? No problem! Please pay 2000G!" )
	Text( 21, "Teleport",MultiTrigger, GetMultiTrigger(), 1 ) 
	Text( 21, CancelSelectTalk, JumpPage , CancelSelectPage )

	InitTrigger()
	TriggerCondition( 1, IsMapNpc, "garner", 123 )
	TriggerAction( 1, SetSpawnPos, "Argent City")
	TriggerCondition( 2, IsMapNpc, "garner", 124 )
	TriggerAction( 2, SetSpawnPos, "Zephyr Isle")
	TriggerCondition( 3, IsMapNpc, "garner", 125 )
	TriggerAction( 3, SetSpawnPos, "Glacier Isle")
	TriggerCondition( 4, IsMapNpc, "garner", 126 )
	TriggerAction( 4, SetSpawnPos, "Outlaw Isle")
	TriggerCondition( 5, IsMapNpc, "magicsea", 69 )
	TriggerAction( 5, SetSpawnPos, "Isle of Chill")
	TriggerCondition( 6, IsMapNpc, "magicsea", 70)
	TriggerAction( 6, SetSpawnPos, "Canary Isle")
	TriggerCondition( 7, IsMapNpc, "magicsea", 71 )
	TriggerAction( 7, SetSpawnPos, "Cupid Isle")
	TriggerCondition( 8, IsMapNpc, "darkblue", 65 )
	TriggerAction( 8, SetSpawnPos, "Isle of Fortune")
	TriggerFailure( 8, JumpPage, 28 )
	Talk( 25, "Do you wish to record here?" )
	Text( 25, "Yes. Please record.", MultiTrigger, GetMultiTrigger(), 8 )
	Text( 25, "No, thank you",CloseTalk )

	Talk( 26, "Sorry! You do not have enough gold to teleport." )

	Talk( 27, "Remember to look for me if you need teleportation services", CloseTalk )

	Talk( 28, "Error, unable to record, Call Robin", CloseTalk )

	InitTrigger()
	TriggerCondition( 1, IsMapNpc, "garner", 123 )
	TriggerAction( 1, JumpPage, 1 )
	TriggerCondition( 2, IsMapNpc, "garner", 124 )
	TriggerAction( 2, JumpPage, 2 )
	TriggerCondition( 3, IsMapNpc, "garner", 125 )
	TriggerAction( 3, JumpPage, 3 )
	TriggerCondition( 4, IsMapNpc, "garner", 126 )
	TriggerAction( 4, JumpPage, 4 )
	TriggerCondition( 5, IsMapNpc, "magicsea", 69 )
	TriggerAction( 5, JumpPage, 5)
	TriggerCondition( 6, IsMapNpc, "magicsea", 70)
	TriggerAction( 6, JumpPage, 6 )
	TriggerCondition( 7, IsMapNpc, "magicsea", 71 )
	TriggerAction( 7, JumpPage, 7)
	TriggerCondition( 8, IsMapNpc, "darkblue", 65 )
	TriggerAction( 8, JumpPage, 8 )
	Start( GetMultiTrigger(), 8 )
end
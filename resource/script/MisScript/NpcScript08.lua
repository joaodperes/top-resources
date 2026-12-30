-------------------------------------------------------------------
--									--
--									--
--NPCScript03.lua Created by Robin 2006.3.31.				--
--									--
--									--
--------------------------------------------------------------------------
print( "loading NPCScript08.lua" )

dofile(GetResPath("script\\extension\\hook.lua"))
dofile(GetResPath("script\\extension\\serialize.lua"))
dofile(GetResPath("script\\extension\\initial.lua"))

bgtalk1_1 = "I am Event NPC - Pappa. You can check out available events here. If you are interested, select the event for more detail or visit our website at: http://www.piratekingonline.com/"
bganswer1_13 = "Pirate King Online New Year Race"
bganswer1_14 = "Pirate's Day"
bganswer1_15 = "Distinguished family of the pirates"
bganswer1_16 = "Survey of Pirate King Online. To see which group of player you belong to"
bganswer1_17 = "4 Slots, Black Dragon"

bgtalk13 = "0"
bgtalk14 = "Event is not released. Please check out the website for more details."
bgtalk15 = "Starting from 1st January, accumulate reputation points and you stand a chance to win Gem of Soul, Blacksmith Pliers, Refining Gems and other items from Argent's bar."
bgtalk16 = "http: //vote.hdwonline.moliyo.com/vote1/ Check for more details,"
bgtalk17 = "0"

function UnfuseNpc(role)
    local Apparel = GetChaItem(role,2,3)
    local ApparelID = GetItemID(Apparel)
    local MainApparelID = ApparelID
    if Apparel == nil then
        HelpInfo(role,0,"You must put a fused equipment on your 4th Inventory Slot.")
        return
    end

    if MainApparelID > 5000 then
        MainApparelID = GetItemAttr(Apparel,ITEMATTR_VAL_FUSIONID)
    else
        HelpInfo(role,0,"Your equipment is not fused in any apparel.")
        return
    end

    local ApparelFusedID = GetItemAttr(Apparel,ITEMATTR_VAL_FUSIONID)
    if ApparelFusedID == 0 then
        HelpInfo(role,0,"Your apparel is not fused in any equipment.")
        return
    end

    local EquipGems = GetItemForgeParam(Apparel,1)
    local r1 = 0
    local r2 = 0
    r1,r2 = MakeItem(role,MainApparelID,1,18)
    GiveItem(role,0,ApparelID,1,1)
    local Remove = 0
    Remove = RemoveChaItem(role,MainApparelID,2,2,3,2,1)
    if Remove == 0 then
        HelpInfo(role,0,"Delete main item failed.")
        return
    end

    local NewEquip = GetChaItem(role,2,r2)
    local ParanTransfered = SetItemForgeParam(NewEquip,1,EquipGems)
    if ParanTransfered == 0 then
        HelpInfo(role,0,"Failed to set forging attribute settings.")
        return
    else
        HelpInfo(role,0,"Apparel unfused sucessful!")
        RefreshCha(role)
    end
end

function Trader_NPC (role)
    Talk(1, "Hi, anything you would like to trade today?")
    Text(1, "Exchange",SendExchangeData )
    Text(1, "That'll do for now", CloseTalk)

    InitExchange()
	ExchangeData( 3989 , 10 , 3910 , 1 , 1) -- Ash Wood Log to Super Candy Stick
	ExchangeData( 3990 , 49 , 3910 , 6 , 2) -- Birch Wood Log
	ExchangeData( 4543 , 99 , 3910 , 99 , 3) -- Wood
    --ExchangeData( 855, 600 , 789 , 1 , 4) --Test 1
    --ExchangeData( 855, 99 , 863 , 1 , 5) -- Test 2 (doesn't work as it is not part of the ChangeItemList table in variable.lua)
	--ExchangeDate(ItemID, Amount, RewardID, RewardAmount, Item Line?)
--[[
Fairy Rations 227
St Protection 244
St Berserk 246
St Magic 250
St Recover 254
St Meditation 260
Auto Ration 2312
Fruit of Growth 578
]]

end

--QuestionNpc Object
QuestionNpc = {}
--SavePath for the table to check if a player has answered the question already.
QuestionNpc.SavePath = GetResPath("script/extension/CharsAlreadyAnswered.txt")

--Table to check if a player has answered the question already.
QuestionNpc.CharsAlreadyAnswered = {}

--Table containing the currently active questions
QuestionNpc.ChosenQuestions = {}

--Start page for the question NPC
QuestionNpc.StartPage = 9

--Stored error message for the player
QuestionNpc.Error = ""

--Stores time of last refresh
QuestionNpc.Time = 0

--The 4 possible error messages.
QuestionNpc.FullBag = "Bag is full. Can not answer question."
QuestionNpc.WrongAnswer = "Wrong answer!"
QuestionNpc.CorrectAnswer = "Correct answer!"
QuestionNpc.AlreadyAnswered = "You have already answered this question. You can't earn a prize again!"

--Table containing all Question Npcs names
QuestionNpc.Name = {"Questions"}

--Initial text from the npc.
QuestionNpc.Talk = "Hello there! Would you like to participate in a quiz?"

--Set a delay in seconds for automaticly refreshing questions.
--Doesn't persist after restart (this is intentional, as questions are always refreshed on restart)
--Set to 0 to disable.
QuestionNpc.RefreshDelay = 604800 -- (60 seconds * 60 minutes * 24 hours * 7 days)

--Setting this to true will clear question records after a refresh.
QuestionNpc.ClearOnRefresh = false

--Table containing all questions, answers and prizes.

QuestionNpc.Questions = {
	{MaxLevel = 40 , MinLevel = 5,Question = "How do I play for prizes?", Answers = {"Pick the right answer and win, once per character.", "What if I press the wrong answer?"},Answer = 1, Reward = {ID = 2, Amount = 1} }, -- Mini amp
	{MaxLevel = 100 , MinLevel = 30,Question = "What is the treasure chest system?", Answers = {"A way to earn rewards while exploring.","Reward system for boat combat.","An updated version of New Sheepskin Scroll."},Answer = 1, Reward = {ID = 3, Amount = 1} }, -- LV 1 Treasure Chest
	{MaxLevel = 100 , MinLevel = 10, Question = "How do I earn fruits to level pets?", Answers = {"Defeating mobs in Silver Mine.","Defeating players in PvP.", "Ask a GM."},Answer = 2, Reward = {ID = 888, Amount = 1} }, -- Gem Voucher
	--{MaxLevel = nil , MinLevel = nil,Question = "Test no level values: 20+1", Answers = {17,18,21},Answer = 3, Reward = {ID = 5, Amount = 1} }, -- Ref Gem Voucher
	{MaxLevel = 100 , MinLevel = 5,Question = "What is mining for?", Answers = {"To earn valuable ore.","Breaking down walls.","Digging a trench."},Answer = 1, Reward = {ID = 208, Amount = 1} }, -- Gold Pickaxe
	{MaxLevel = 100 , MinLevel = 5,Question = "What is woodcutting for?", Answers = {"To exchange wood for valuable items.","To cause deforestation.","Trees aren't real."},Answer = 1, Reward = {ID = 207, Amount = 1} }, -- Gold Axe
	{MaxLevel = 100 , MinLevel = 5,Question = "Lucky Day! Free Prize.", Answers = {"Claim Free Prize!"},Answer = 1, Reward = {ID = 274, Amount = 1} }, -- Second Prize

}

--TBD: add at least 1 question per skeletar chest class + 1 per unsealed 35 equipment
--OR create rewards table(s) with different weights and pick from there
QuestionNpc.RewardPool = {
    [1] = { 
		{id=101, chance=80}, 
		{id=102, chance=20}, 
	}, -- Low level rewards
    [2] = { 
		{id=201, chance=90}, 
		{id=202, chance=10}, 
	}, -- High level rewards
}

--Initially creating file for the table, to avoid server hang if file not found on first run.
function QuestionNpc.Initial()
	Table = io.open(QuestionNpc.SavePath,"r")
	if Table~=nil then 
		QuestionNpc.CharsAlreadyAnswered = table.load(QuestionNpc.SavePath,"r")
		io.close(Table) 
	else 
		table.save({},QuestionNpc.SavePath,"w")
	end
end
QuestionNpc.Initial()

--Npc function.
function QuestionNPC()
	QuestionNpc.RefreshTimer()
	Talk(1,QuestionNpc.Talk)
    InitTrigger()
    TriggerCondition(1, HasMission, 31)
    TriggerCondition(1,PfEqual, 0) -- Newbie
    TriggerCondition(1, LvCheck, ">", 9)
	TriggerCondition(1, NoRecord, 31)
    TriggerAction(1, JumpPage, 4)
    TriggerFailure(1, JumpPage, 2)
    Text(1, "First Class Advancement", MultiTrigger,GetMultiTrigger(),1)
	InitTrigger()
    TriggerCondition(1, HasMission, 32)
    TriggerCondition(1, LvCheck, ">", 39)
	TriggerCondition(1, NoRecord, 32)
    TriggerAction(1, JumpPage, 21)
    TriggerFailure(1, JumpPage, 26)
    Text(1, "Second Class Advancement", MultiTrigger,GetMultiTrigger(),1)
    Text(1, "Play for prizes", JumpPage, QuestionNpc.StartPage)

    Talk(2, "You need to be at least level 10 and a newbie to take this quiz.")
    Text(2, "Thanks, I'll come back later.", CloseTalk)

    Talk(3, "Wrong answer! Try again after you've learnt some more.")
    Text(3, "I'll study harder and come back later.", CloseTalk)

    Talk(4, "First Question: what is the best way to level up?")
    Text(4, "Defeating monsters", JumpPage, 3)
    Text(4, "Completing quests", JumpPage, 5)
    Text(4, "Fighting in PvP", JumpPage, 3)

    Talk(5, "Correct! Quest EXP adjusts to your level, making it the most consistent way of getting exp. Now, what are the classes that focus on magical damage?")
    Text(5, "Explorer and Herbalist", JumpPage, 6)
    Text(5, "Hunter and Swordsman", JumpPage, 3)
    Text(5, "Engineer and Crusader", JumpPage, 3)

    Talk(6, "Well done! The Explorer and Herbalist classes specialize in magical damage. Last question: what are story quests?")
    Text(6, "A unique questline which grants lifeskill points", JumpPage, 7)
    Text(6, "Procedurally generated lore quests", JumpPage, 3)
    Text(6, "Daily repeatable quests", JumpPage, 3)

    Talk(7, "Congratulations! You've answered all questions correctly. Please have at least one free slot in the inventory to receive your Test Result, then take it to Job Changer NPC!")
    InitTrigger()
	TriggerCondition( 1, HasLeaveBagGrid, 1 )
	TriggerCondition( 1, KitbagLock, 0 )
    TriggerAction(1, GiveItem, 35, 1,4) -- ID, quantity, quality
    --TriggerAction(1, AddMoney, 10000)
	--TriggerAction(1, SetRecord, 31)
    TriggerFailure(1, JumpPage, 8)
    Text(7, "Receive rewards", MultiTrigger,GetMultiTrigger(),1)

    Talk(8, "Please make sure you have at least one free slot in your inventory and that it is not locked.")
    Text(8, "I'll check again.", JumpPage, 7)

	Talk(26, "You need to be at least level 40 and completed 1st class advancement to take this quiz.")
    Text(26, "Thanks, I'll come back later.", CloseTalk)

	QuestionNpc.CreateQuestion(QuestionNpc.StartPage,10) -- three random questions per week
	QuestionNpc.CreateQuestion(QuestionNpc.StartPage,11)
	QuestionNpc.CreateQuestion(QuestionNpc.StartPage,12)

    Talk(20, "Wrong answer! Try again after you've learnt some more.")
    Text(20, "I'll study harder and come back later.", CloseTalk)

    Talk(21, "First Question: how can pet fruits be obtained?")
    Text(21, "Defeating monsters and players in Chaos Argent", JumpPage, 22)
    Text(21, "Purchasing from the Item Mall", JumpPage, 20)
    Text(21, "Exchanged for wood", JumpPage, 20)

    Talk(22, "Correct! Defeating monsters will give you a standard Fruit, and a player a Great Fruit. Now, how can you obtain unique necklaces and rings?")
    Text(22, "Purchase from Acessory NPCs", JumpPage, 20)
    Text(22, "Exchange runestones from mazes", JumpPage, 23)
    Text(22, "Craft them using bluprints", JumpPage, 20)

    Talk(23, "Well done! The power of the gear will depend on the maze you got the runestones from. Last question: at what level can you start the Rebirth Quest?")
    Text(23, "Level 75", JumpPage, 24)
    Text(23, "Level 80", JumpPage, 20)
    Text(23, "Level 70", JumpPage, 20)

    Talk(24, "Congratulations! You've answered all questions correctly. Please have at least one free slot in the inventory to receive your Test Result, then take it to Job Changer NPC!")
    InitTrigger()
	TriggerCondition( 1, HasLeaveBagGrid, 1 )
	TriggerCondition( 1, KitbagLock, 0 )
    TriggerAction(1, GiveItem, 36, 1,4) -- ID, quantity, quality
    --TriggerAction(1, AddMoney, 10000)
	--TriggerAction(1, SetRecord, 31)
    TriggerFailure(1, JumpPage, 25)
    Text(24, "Receive rewards", MultiTrigger,GetMultiTrigger(),1)

	Talk(25, "Please make sure you have at least one free slot in your inventory and that it is not locked.")
	Text(25, "I'll check again.", JumpPage, 24)


end

--Timer to automaticaly refresh the questions after X seconds.
function QuestionNpc.RefreshTimer()
	if QuestionNpc.RefreshDelay ~= 0 then
		InitTrigger()
			TriggerCondition( 1, QuestionNpc.CheckTime , QuestionNpc.RefreshDelay )
			TriggerAction( 1, JumpPage,1)
			TriggerAction( 1, QuestionNpc.Reload)
			TriggerFailure( 1, JumpPage,1)
		Start( GetMultiTrigger(), 1)
	end
end

--Checks the current time against the stored time of last refresh.
function QuestionNpc.CheckTime(Seconds)
	local Time = QuestionNpc.SystemTimeNow()
	if  Time >= (QuestionNpc.Time + Seconds) then
		QuestionNpc.Time = Time
		return 1
	else
		return 0
	end
end

--Generates the question page.
function QuestionNpc.CreateQuestion(link,page)
	if QuestionNpc.CheckRemainingQuestions() == false then
		return
	end
	local TotalQuestions = table.getn(QuestionNpc.Questions) 
	local ChosenQuestion = math.random(1,TotalQuestions)
	while (QuestionNpc.ChosenQuestions[ChosenQuestion] ~= nil) do
		ChosenQuestion = math.random(1,TotalQuestions)
	end
	QuestionNpc.ChosenQuestions[ChosenQuestion] = true
	Text(link,QuestionNpc.Questions[ChosenQuestion].Question,JumpPage,page)
	Talk(page,QuestionNpc.Questions[ChosenQuestion].Question)
	for i,v in pairs(QuestionNpc.Questions[ChosenQuestion].Answers) do
		InitTrigger()
			TriggerCondition( 1, QuestionNpc.CheckLevel,ChosenQuestion)
			TriggerCondition( 1, QuestionNpc.CheckAlreadyAnswered,ChosenQuestion)
			TriggerCondition( 1, QuestionNpc.CheckAnswer,ChosenQuestion,i)
			TriggerAction( 1,  GiveItem, QuestionNpc.Questions[ChosenQuestion].Reward.ID,QuestionNpc.Questions[ChosenQuestion].Reward.Amount,1)
			TriggerAction( 1,  QuestionNpc.ErrorPage)
			TriggerFailure( 1, QuestionNpc.ErrorPage)
		Text(page,v,MultiTrigger,GetMultiTrigger(),1)
	end
end

--Prevents a hang if you try to add more questions than you have defined.
function QuestionNpc.CheckRemainingQuestions()
	local TotalQuestions = table.getn(QuestionNpc.Questions)
	for i,v in pairs(QuestionNpc.Questions) do	
		if QuestionNpc.ChosenQuestions[i] == nil then
			return true
		else
			if i == TotalQuestions then
				return false
			end
		end
	end
end

--Checks if the selected answer is correct.
function QuestionNpc.CheckAnswer(QuestionID,AnswerID)
	if QuestionNpc.Questions[QuestionID].Answer == AnswerID then
		QuestionNpc.Error = QuestionNpc.CorrectAnswer
		return 1
	else
		QuestionNpc.Error = QuestionNpc.WrongAnswer
		return 0
	end
end

--Checks that the player is high enough to answer the question.
function QuestionNpc.CheckLevel(role, QuestionID)
    local questionData = QuestionNpc.Questions[QuestionID]
   
    local MaxLevel = questionData.MaxLevel
    if MaxLevel == nil then MaxLevel = 999 end
    
    local MinLevel = questionData.MinLevel
    if MinLevel == nil then MinLevel = 0 end
    
    local ClassRestriction = questionData.Class
    local Level = GetChaAttr(role, 0)
    local Class = GetChaAttr(role, ATTR_JOB)

    -- 1. Level Check
    if Level > MaxLevel or Level < MinLevel then
        QuestionNpc.Error = QuestionNpc.MultiLinePadString("You must be level " .. MinLevel .. " to " .. MaxLevel .. " for this.")
        return 0
    end

--[[     -- 2. Class Check 
    if ClassRestriction ~= nil then
        local isAllowed = 0 -- Use 0/1 for older logic flags if preferred
        for k, v in pairs(ClassRestriction) do
            if v == Class then
                isAllowed = 1
                break
            end
        end

        if isAllowed == 0 then
            QuestionNpc.Error = QuestionNpc.MultiLinePadString("Your class cannot answer this.")
            return 0
        end
    end ]]
    return 1
end

--Checks that the user has space for the prize, and hasnt previously answered.
--Also records an attempt at answering this question.
function QuestionNpc.CheckAlreadyAnswered(role,QuestionID)
	if GetChaFreeBagGridNum ( role ) < 1 then
		QuestionNpc.Error = QuestionNpc.FullBag
		return 0
	end
	QuestionNpc.CharsAlreadyAnswered = table.load(QuestionNpc.SavePath,"r")
	if QuestionNpc.CharsAlreadyAnswered[GetRoleID(role)] == nil then
		QuestionNpc.CharsAlreadyAnswered[GetRoleID(role)] = {}
	end
	if QuestionNpc.CharsAlreadyAnswered[GetRoleID(role)][QuestionID] ~= nil then
		QuestionNpc.Error = QuestionNpc.AlreadyAnswered
		return 0
	else
		QuestionNpc.CharsAlreadyAnswered[GetRoleID(role)][QuestionID] = true
		table.save(QuestionNpc.CharsAlreadyAnswered,QuestionNpc.SavePath,"w")
		return 1
	end
end

--Display a message to the user, dependant on their input.
function QuestionNpc.ErrorPage(role)
	HelpInfo(role,0,QuestionNpc.Error)
end

--Clears question records, allowing users to answer the same questions again.
function QuestionNpc.ClearResults()
	QuestionNpc.CharsAlreadyAnswered = table.load(QuestionNpc.SavePath,"r")
	table.save({},QuestionNpc.SavePath,"w")
end

--Reload question NPC, changes the displayed questions
function QuestionNpc.Reload()
	QuestionNpc.Time = QuestionNpc.SystemTimeNow()
	QuestionNpc.ChosenQuestions = {}
	for i,v in pairs(QuestionNpc.Name) do
		NpcInfoReload(v,QuestionNPC)
	end
	if QuestionNpc.ClearOnRefresh  == true then
		QuestionNpc.ClearResults()
	end
end

--Returns the standard Unix time.
function QuestionNpc.SystemTimeNow()
	local TimeNow = os.date("*t")
	local Value = os.time{day = TimeNow.day ,month = TimeNow.month,year = TimeNow.year,hour = TimeNow.hour, min = TimeNow.min,sec = TimeNow.sec}
	return Value
end

--Pads string to 42 chars.
function QuestionNpc.PadString(str)
	local Len = string.len(str)
	local Lines = math.ceil(Len/42)
	if Len == 42 then
		return str
	end
	if Len < 42 then
		for i = 1,42-Len do
			str = str.." "
		end
	end
	return str
end

--Pad a string to multiple lines
function QuestionNpc.MultiLinePadString (str)
	local words = split(str, " ")
	local finalStrings = {}
	local Lines = 0
	finalStrings[Lines] = ""
	for i,v in words do
		if string.len(finalStrings[Lines]) + string.len(v)  > 42 then
			finalStrings[Lines] = QuestionNpc.PadString(finalStrings[Lines])
			Lines = Lines + 1
			finalStrings[Lines] = ""
		end
		finalStrings[Lines] = finalStrings[Lines]..v.." "
	end
	local finalString = ""
	for i = 0, Lines do
		finalString = finalString..finalStrings[i]
	end
	return finalString
end

-------------------------------------------------------
--------------------- Job Changer ---------------------
-------------------------------------------------------
JobCh = {}
JobCh.Money = {}
--JobCh.Money.First = 5000	-- Money needed for first class advancement.
--JobCh.Money.Second = 50000	-- Money needed for second class advancement.
JobCh.Level = {}
JobCh.Level.First = 10		-- Level needed for first class advancement.
JobCh.Level.Second = 40		-- Level needed for second class advancement.
JobCh.Record = {}
JobCh.Record.First = 31		-- Record needed for first class advancement.
JobCh.Item = {}
JobCh.Item.First = 35		-- Item needed for first class advancement.
JobCh.Item.FirstQuantity = 1	-- Quantity of item needed for first class advancement.
JobCh.Item.Second = 36		-- Item needed for second class advancement.
JobCh.Item.SecondQuantity = 1	-- Quantity of item needed for second class advancement.

function JobChanger()
	local first_itemname = GetItemName ( JobCh.Item.First )
	local second_itemname = GetItemName ( JobCh.Item.Second )

	Talk(1, "Class Trainer: Good to see you. What would you like to do?")

	InitTrigger()
	-- Carsise: Swordsman
	TriggerCondition(1, PfEqual, 0)
	TriggerCondition(1, IsCategory, 2)
	TriggerAction(1, JumpPage, 2)
	-- Carsise Champion / Lance Champion
	TriggerCondition(2, PfEqual, 1)
	TriggerCondition(2, IsCategory, 2)
	TriggerAction(2, JumpPage, 3)
	TriggerCondition(3, PfEqual, 1)
	TriggerCondition(3, IsCategory, 1)
	TriggerAction(3, JumpPage, 3)
	-- Lance: Swordsman/Hunter/Explorer/Paladin
	TriggerCondition(4, PfEqual, 0)
	TriggerCondition(4, IsCategory, 1)
	TriggerAction(4, JumpPage, 4)
	-- Phyllis: Swordsman/Hunter/Explorer/Herbalist
	TriggerCondition(5, PfEqual, 0)
	TriggerCondition(5, IsCategory, 3)
	TriggerAction(5, JumpPage, 5)
	-- Ami: Explorer/Herbalist
	TriggerCondition(6, PfEqual, 0)
	TriggerCondition(6, IsCategory, 4)
	TriggerAction(6, JumpPage, 6)
	-- Carsise/Lance/Phyllis: Crusader
	TriggerCondition(7, PfEqual, 1)
	TriggerCondition(7, IsCategory, 2)
	TriggerAction(7, JumpPage, 7)
	TriggerCondition(8, PfEqual, 1)
	TriggerCondition(8, IsCategory, 1)
	TriggerAction(8, JumpPage, 7)
	TriggerCondition(9, PfEqual, 1)
	TriggerCondition(9, IsCategory, 3)
	TriggerAction(9, JumpPage, 7)
	-- Lance/Phyllis: Sharpshooter
	TriggerCondition(10, PfEqual, 2)
	TriggerAction(10, JumpPage, 8)
	-- Lance/Phyllis/Ami: Voyager
	TriggerCondition(11, PfEqual, 4)
	TriggerAction(11, JumpPage, 9)
	-- Phyllis/Ami: Cleric/Seal Master
	TriggerCondition(12, PfEqual, 5)
	TriggerAction(12, JumpPage, 10)
	TriggerAction(13, JumpPage, 13)

	Text(1, "Change Class", MultiTrigger, GetMultiTrigger(), 13)
	Text(1, "Purchase reset Books", BuyPage)
	InitTrade()
	Defence(0899)
	Defence(0900)
	Defence(0901)
	Defence(0902)
	Defence(0903)
	Text(1, "I wish to reset stats or abilities", JumpPage, 14)

	Text(1, "Leave", CloseTalk)

	Talk(2, "Class Trainer: You want to become a Swordsman?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, SetProfession, 1)
	TriggerFailure(1, JumpPage, 11)
	Text(2, "Swordsman", MultiTrigger, GetMultiTrigger(), 1)

	Talk(3, "Class Trainer: You want to become a Champion?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.Second - 1)
	TriggerCondition(1, HasItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, SetProfession, 8)
	TriggerFailure(1, JumpPage, 12)
	Text(3, "Champion", MultiTrigger, GetMultiTrigger(), 1)

	Talk(4, "Class Trainer: You want to change class?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 1)
	TriggerFailure(1, JumpPage, 11)
	Text(4, "Swordsman", MultiTrigger, GetMultiTrigger(), 1)
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 2)
	TriggerFailure(1, JumpPage, 11)
	Text(4, "Hunter", MultiTrigger, GetMultiTrigger(), 1)
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 4)
	TriggerFailure(1, JumpPage, 11)
	Text(4, "Explorer", MultiTrigger, GetMultiTrigger(), 1)
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 10)
	TriggerFailure(1, JumpPage, 11)
	Text(4, "Paladin", MultiTrigger, GetMultiTrigger(), 1)

	Talk(5, "Class Trainer: You want to change class?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 1)
	TriggerFailure(1, JumpPage, 11)
	Text(5, "Swordsman", MultiTrigger, GetMultiTrigger(), 1)
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 2)
	TriggerFailure(1, JumpPage, 11)
	Text(5, "Hunter", MultiTrigger, GetMultiTrigger(), 1)
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 4)
	TriggerFailure(1, JumpPage, 11)
	Text(5, "Explorer", MultiTrigger, GetMultiTrigger(), 1)
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 5)
	TriggerFailure(1, JumpPage, 11)
	Text(5, "Herbalist", MultiTrigger, GetMultiTrigger(), 1)

	Talk(6, "Class Trainer: You want to change class?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 4)
	TriggerFailure(1, JumpPage, 11)
	Text(6, "Explorer", MultiTrigger, GetMultiTrigger(), 1)
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.First - 1)
	TriggerCondition(1, HasRecord, JobCh.Record.First)
	TriggerCondition(1, HasItem, JobCh.Item.First, JobCh.Item.FirstQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.First, JobCh.Item.FirstQuantity)	
	TriggerAction(1, SetProfession, 5)
	TriggerFailure(1, JumpPage, 11)
	Text(6, "Herbalist", MultiTrigger, GetMultiTrigger(), 1)

	Talk(7, "Class Trainer: You want to change class?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.Second - 1)
	TriggerCondition(1, HasItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, SetProfession, 9)
	TriggerFailure(1, JumpPage, 12)
	Text(7, "Crusader", MultiTrigger, GetMultiTrigger(), 1)

	Talk(8, "Class Trainer: You want to change class?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.Second - 1)
	TriggerCondition(1, HasItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, SetProfession, 12)
	TriggerFailure(1, JumpPage, 12)
	Text(8, "Sharpshooter", MultiTrigger, GetMultiTrigger(), 1)

	Talk(9, "Class Trainer: You want to change class?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.Second - 1)
	TriggerCondition(1, HasItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, SetProfession, 16)
	TriggerFailure(1, JumpPage, 12)
	Text(9, "Voyager", MultiTrigger, GetMultiTrigger(), 1)

	Talk(10, "Class Trainer: You want to change class?")
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.Second - 1)
	TriggerCondition(1, HasItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, SetProfession, 13)
	TriggerFailure(1, JumpPage, 12)
	Text(10, "Cleric", MultiTrigger, GetMultiTrigger(), 1)
	InitTrigger()
	TriggerCondition(1, LvCheck, ">", JobCh.Level.Second - 1)
	TriggerCondition(1, HasItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, TakeItem, JobCh.Item.Second, JobCh.Item.SecondQuantity)
	TriggerAction(1, SetProfession, 14)
	TriggerFailure(1, JumpPage, 12)
	Text(10, "Seal Master", MultiTrigger, GetMultiTrigger(), 1)

	Talk(11, "Class Trainer: you need to be Lv"..JobCh.Level.First.." and have "..first_itemname.." to do First Class Advancement.")
	Text(11, "Leave", CloseTalk)

	Talk(12, "Class Trainer: you need to be Lv"..JobCh.Level.Second.." and have "..second_itemname.." to do Second Class Advancement.")
	Text(12, "Leave", CloseTalk)

	Talk(13, "Class Trainer: You don't meet the requirements for any class advancement right now.")
	Text(13, "Leave", CloseTalk)

	Talk(14, "Class Trainer: You can reset your stats and abilities here. Please note that this will not reset your level or class, and each reset costs 1M gold.")
	Text(14, "Reset Stats", ResetStats)
	Text(14, "Reset Skills", ResetAbilities)
	Text(14, "Leave", CloseTalk)

	AddNpcMission(62) -- First Class Advancement
	AddNpcMission(63) -- Second Class Advancement
end

function MergeShopTables(shop1, shop2)

    local result = {}

    local function MergeShop(shop)

        if shop == nil then
            return
        end

        for class, pages in pairs(shop) do

            if result[class] == nil then
                result[class] = {
                    Weapon = {},
                    Defence = {},
                    Other = {}
                }
            end

            if pages.Weapon ~= nil then
                for i = 1, table.getn(pages.Weapon) do
                    table.insert(result[class].Weapon, pages.Weapon[i])
                end
            end

            if pages.Defence ~= nil then
                for i = 1, table.getn(pages.Defence) do
                    table.insert(result[class].Defence, pages.Defence[i])
                end
            end

            if pages.Other ~= nil then
                for i = 1, table.getn(pages.Other) do
                    table.insert(result[class].Other, pages.Other[i])
                end
            end

        end

    end

    MergeShop(shop1)
    MergeShop(shop2)

    return result

end

SkillbookShopItems = {}

for _, skill in ipairs(skillbook_level_map) do

    local job = skill.requiredJob

    if SkillbookShopItems[job] == nil then
        SkillbookShopItems[job] = {
            Weapon = {},
            Defence = {},
            Other = {}
        }
    end

    table.insert(SkillbookShopItems[job].Weapon, skill.id)

end

GrocerExtraItems = {}
GrocerExtraItems[-1] = { -- fallback/available for all classes
	Weapon = {},
	Defence = { 3294, 3226, 3225, 3296, 4274, 4275, 4276, 4277, 4278, 4279, 4280, 4281, 4282, 4283, 4284, 4285, 0996}, -- Lifeskill (excludes Salvage 3295)
	Other = { 4602, 4603, 4604, 3141, 332, 563, 583, 2445, 2447, 2491, 3048, 3049, 3050, 3051, 3052, 3053, 3054, 3073, 3056, 3057, 3058, 3055 }
	--3059, 3060, 3070, 3071, 3072 LT tickets
}
--GrocerClassItems[0] = { 0001, 0002 } -- 0 is a valid class (newbie)
GrocerExtraItems[5] = { Weapon = {}, Defence = { 3462 }, Other = {} }
GrocerExtraItems[13] = { Weapon = {}, Defence = { 3462 }, Other = {} }
GrocerExtraItems[14] = { Weapon = {}, Defence = { 3462 }, Other = {} }

GrocerClassItems = MergeShopTables(
    SkillbookShopItems,
    GrocerExtraItems
)

function npc_Grocer()
	Talk(1, "Grocer: Hello! What would you like to do?")
	Text(1, "Buy", ClassBuyPage, GrocerClassItems)
end
-- ============================================================================
-- Sailor Piece | UI by XEROX HUP (KT_UI-V1)
-- ============================================================================

-- [[ โหลด UI Library ]]
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/kentatvv1-tech/UI-BYKENTA/refs/heads/main/KT_UI-V1"))()

-- ============================================================================
-- SERVICES & PLAYERS
-- ============================================================================
local Players           = game:GetService("Players")
local LP                = Players.LocalPlayer
local RS                = game:GetService("ReplicatedStorage")
local ReplicatedStorage = RS
local Workspace         = game:GetService("Workspace")
local TweenService      = game:GetService("TweenService")
local RunService        = game:GetService("RunService")
local TeleportService   = game:GetService("TeleportService")
local VirtualUser       = game:GetService("VirtualUser")
local HttpService       = game:GetService("HttpService")
local UIS               = game:GetService("UserInputService")
local player            = LP

-- ============================================================================
-- REMOTE / MODULE (โหลดก่อน UI)
-- ============================================================================
local CombatRemote    = RS:WaitForChild("CombatSystem"):WaitForChild("Remotes"):WaitForChild("RequestHit")
local QuestModule     = require(ReplicatedStorage.Modules.QuestConfig)
local quests          = QuestModule.RepeatableQuests
local QuestEvent      = ReplicatedStorage.RemoteEvents.QuestAccept
local StatEvent       = RS:WaitForChild("RemoteEvents"):WaitForChild("AllocateStat")
local Data            = LP:WaitForChild("Data")
local StatPoints      = Data:WaitForChild("StatPoints")
local MerchantConfig  = require(ReplicatedStorage.Modules.MerchantConfig)
local PurchaseRemote  = RS.Remotes.MerchantRemotes.PurchaseMerchantItem
local remotes         = ReplicatedStorage:WaitForChild("Remotes")
local requestRemote   = remotes:WaitForChild("RequestInventory")
local updateRemote    = remotes:WaitForChild("UpdateInventory")
local ItemRarityConfig= require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ItemRarityConfig"))
local LoadoutEvent    = ReplicatedStorage.RemoteEvents.LoadoutLoad
local PortalRemote    = ReplicatedStorage.Remotes:WaitForChild("TeleportToPortal")
local TraitConfig     = require(ReplicatedStorage.Modules.TraitConfig)
local RaceConfig      = require(ReplicatedStorage.Modules.RaceConfig)
local ClanConfig      = require(ReplicatedStorage.Modules.ClanConfig)
local GetStockRemote  = RS.Remotes.MerchantRemotes.GetMerchantStock

-- ============================================================================
-- GLOBAL FLAGS
-- ============================================================================
_G.PrioriySystem     = false
_G.PrioriySystem2    = false
_G.modeSelcX         = "Normal"
_G.SpeedTweenS       = 190
_G.SelectModeTP      = "Tween"
_G.AutoBuildSwitch   = false
_G.LuckBuild         = 1
_G.DamageBuild       = 2
_G.BuildThreshold    = 15
_G.Floor             = 50
_G.ModeAT            = "Behind"
_G.Adis              = 11
_G.DelayWeapn        = 15
_G.AutoSkill         = false
_G.SkillZ            = false
_G.SkillX            = false
_G.SkillC            = false
_G.SkillV            = false
_G.SkillF            = false
_G.AutoEquipBest     = false
_G.TargetStats       = {}
_G.StatPriority      = {Damage=2,CritChance=1.8,CritDamage=1.6,DamageReduction=1.2,HPRegen=1,Defense=0.8}
_G.selectedTrait     = {}
_G.selectedRaces     = {}
_G.selectedClans     = {}
_G.selectedMerchantItems = {}
_G.AutoBuyMerchant   = false
_G.MerchantStockCache= {}
_G.WebhookLink       = "None"
_G.WebhookDelay      = 60
_G.WebhookStart      = false

local TELEPORT_COOLDOWN = 1
local CurrentBuild      = nil
local isProcessing      = false
local selectedWeapon    = "None"
local selectedNPC       = "None"   -- single string แทน multi
local selectedBossList  = {}
local selectedBossForPity = "SaberBoss"
local selectedSummonBoss  = "SaberBoss"
local selectedSummonPity  = "SaberBoss"
local selectedClanTarget  = "None"
local selectedRaceTarget  = "None"
local selectedTraitTarget = "None"
local selectedMerchItem   = "All"

-- ============================================================================
-- ISLAND POSITIONS
-- ============================================================================
local IslandPositions = {
    Starter      = {Position=Vector3.new(140.46,16.02,-232.61),   Distance=300},
    Jungle       = {Position=Vector3.new(-549.46,-1.64,450.97),   Distance=250},
    Desert       = {Position=Vector3.new(-858.28,7.40,-423.22),   Distance=180},
    Snow         = {Position=Vector3.new(-404.01,8.78,-1108.41),  Distance=350},
    Sailor       = {Position=Vector3.new(241.34,58.22,878.63),    Distance=320},
    Shibuya      = {Position=Vector3.new(1634.83,94.87,249.18),   Distance=700},
    HollowIsland = {Position=Vector3.new(-548.87,0.32,1172.33),   Distance=400},
    Boss         = {Position=Vector3.new(768.43,-0.67,-1087.13),  Distance=180},
    Shinjuku     = {Position=Vector3.new(320.88,-4.18,-2004.64),  Distance=750},
    Slime        = {Position=Vector3.new(-1183.34,44.49,212.57),  Distance=400},
    Academy      = {Position=Vector3.new(963.09,2.26,1327.11),    Distance=250},
    Judgement    = {Position=Vector3.new(-1244.10,77.02,-1236.86),Distance=420},
    SoulDominion = {Position=Vector3.new(-1303.73,1624.64,1672.50),Distance=170},
    Ninja        = {Position=Vector3.new(-1975.72,41.43,-669.12), Distance=270},
    Lawless      = {Position=Vector3.new(106.38,35.14,1883.34),   Distance=270},
}

local DungeonPieces = {
    Vector3.new(88.92,10.04,-135.73),
    Vector3.new(-396.66,0.85,510.32),
    Vector3.new(-1056.19,6.78,-306.51),
    Vector3.new(-313.79,-0.52,-1187.91),
    Vector3.new(1716.48,139.94,-27.62),
    Vector3.new(-685.66,99.73,1335.25),
}

local SlimePositions = {
    Vector3.new(-855.04,-0.67,-321.86),
    Vector3.new(-434.95,20.95,-1183.80),
    Vector3.new(61.13,32.33,-144.24),
    Vector3.new(-583.71,54.84,317.22),
    Vector3.new(1744.80,6.84,494.51),
    Vector3.new(-435.40,23.02,1399.24),
    Vector3.new(787.80,64.32,-2309.13),
}

local ListTrade = {
    ["Atomic"]           = {{Name="Atomic Omen",Amount=1},{Name="Eminence Essence",Amount=3},{Name="Shadow Remnant",Amount=9},{Name="Magic Shard",Amount=16},{Name="Abyss Sigil",Amount=80}},
    ["Atomic Skill F"]   = {{Name="Atomic Omen",Amount=1},{Name="Eminence Essence",Amount=3},{Name="Shadow Remnant",Amount=9},{Name="Magic Shard",Amount=16},{Name="Abyss Sigil",Amount=140}},
    ["Madara"]           = {{Name="Path Fragment",Amount=1},{Name="Eternal Core",Amount=3},{Name="Battle Sigil",Amount=8},{Name="Power Remnant",Amount=15}},
    ["Gojo V2"]          = {{Name="Six Eye",Amount=6},{Name="Reversal Pulse",Amount=9},{Name="Blue Singularity",Amount=6},{Name="Infinity Essence",Amount=1}},
    ["Sukuna V2"]        = {{Name="Cursed Flesh",Amount=1},{Name="Malevolent Soul",Amount=3},{Name="Vessel Ring",Amount=7},{Name="Awakened Cursed Finger",Amount=20}},
    ["Rimuru"]           = {{Name="Sage Pulse",Amount=9},{Name="Tempest Seal",Amount=6},{Name="Slime Remnant",Amount=3},{Name="Slime Core",Amount=1}},
    ["Anos"]             = {{Name="Calamity Seal",Amount=65},{Name="Demonic Fragment",Amount=12},{Name="Demonic Shard",Amount=6},{Name="Destruction Eye",Amount=2},{Name="Imperial Mark",Amount=1}},
    ["SJW V1"]           = {{Name="Abyss Edge",Amount=6},{Name="Dark Ring",Amount=3},{Name="Shadow Heart",Amount=1}},
    ["Gojo V1"]          = {{Name="Void Fragment",Amount=6},{Name="Limitless Ring",Amount=3},{Name="Infinity Core",Amount=1}},
    ["Sukuna V1"]        = {{Name="Crimson Heart",Amount=1},{Name="Cursed Finger",Amount=6},{Name="Dismantle Fang",Amount=3}},
    ["Yamato"]           = {{Name="Azure Heart",Amount=1},{Name="Silent Storm",Amount=3},{Name="Yamato",Amount=7},{Name="Frozen Will",Amount=14}},
    ["Aizen V2"]         = {{Name="Evolution Fragment",Amount=1},{Name="Transcendent Core",Amount=3},{Name="Divinity Essence",Amount=8},{Name="Fusion Ring",Amount=15},{Name="Chrysalis Sigil",Amount=75}},
    ["Blessing Set 1-10"]= {{Name="Wood",Amount=1185},{Name="Iron",Amount=575},{Name="Obsidian",Amount=365},{Name="Mythril",Amount=170},{Name="Adamantite",Amount=40}},
}
local TradeNames = {}
for name in pairs(ListTrade) do table.insert(TradeNames, name) end
table.sort(TradeNames)
local selectedTradeItem = TradeNames[1]

local ckck       = workspace:WaitForChild("ServiceNPCs")
local npcSlimeX  = ckck:FindFirstChild("SlimeCraftNPC")
local DungeonNPCModel = ckck:FindFirstChild("DungeonPortalsNPC")

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================
local function GetHRP()
    local char = LP.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function GetClosestIsland(npcPos)
    local closest, closestDist = nil, math.huge
    for name, data in pairs(IslandPositions) do
        local d = (npcPos - data.Position).Magnitude
        if d < closestDist then closestDist = d; closest = name end
    end
    return closest, IslandPositions[closest]
end

local function TeleportToIsland(islandName)
    PortalRemote:FireServer(islandName)
    local char = LP.Character or LP.CharacterAdded:Wait()
    repeat task.wait() until char:FindFirstChild("HumanoidRootPart")
end

local function TpTween(Pos)
    local char = LP.Character; if not char then return end
    local hum  = char:FindFirstChildOfClass("Humanoid"); if not hum or hum.Health <= 0 then return end
    local hrp  = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    local dist = (hrp.Position - Pos.Position).Magnitude
    TweenService:Create(hrp, TweenInfo.new(dist/_G.SpeedTweenS, Enum.EasingStyle.Linear), {CFrame=Pos}):Play()
end

local function TPInstant(Pos)
    local char = LP.Character; if not char then return end
    local hrp  = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.CFrame = Pos
end

local function TP(Pos)
    if _G.SelectModeTP == "Instant" then TPInstant(Pos) else TpTween(Pos) end
end

local function SafeTeleportTo(pos)
    local hrp = GetHRP(); if not hrp then return end
    local iName, iData = GetClosestIsland(pos)
    if iData and (hrp.Position - iData.Position).Magnitude > 800 then
        TeleportToIsland(iName); task.wait(1)
    end
    TP(CFrame.new(pos))
end

local function getAttackPos()
    local d = _G.Adis or 11
    if _G.ModeAT == "Above" then return CFrame.new(0,d,0)*CFrame.Angles(math.rad(-90),0,0)
    elseif _G.ModeAT == "Below" then return CFrame.new(0,-d,0)*CFrame.Angles(math.rad(90),0,0)
    else return CFrame.new(0,0,d) end
end

local function LockedAim(pos, tc)
    if _G.LockedAM then
        pcall(function()
            RS.AbilitySystem.Remotes.AbilityAimPosition:FireServer(Vector3.new(pos), tc)
        end)
    end
end

local function AktifSkill()
    if not _G.AutoSkill then return end
    pcall(function()
        local ar = RS.AbilitySystem.Remotes.RequestAbility
        if _G.SkillZ then ar:FireServer(1) end
        if _G.SkillX then ar:FireServer(2) end
        if _G.SkillC then ar:FireServer(3) end
        if _G.SkillV then ar:FireServer(4) end
        if _G.SkillF then ar:FireServer(5) end
    end)
end

local function findNPC(name, mode)
    if name == "None" or name == "" then return nil end
    local npcsFolder = Workspace:FindFirstChild("NPCs"); if not npcsFolder then return nil end
    for _, npc in pairs(npcsFolder:GetChildren()) do
        local hum = npc:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        if mode == "IncludeUnderscore" then
            if npc.Name == name then return npc end
        else
            if npc.Name:find("_") then continue end
            if npc.Name:gsub("%d+",""):match("^%s*(.-)%s*$") == name then return npc end
        end
    end
    return nil
end

local function getNPC(includeUnderscore)
    local list, seen = {}, {}
    local folder = Workspace:FindFirstChild("NPCs"); if not folder then return list end
    for _, npc in ipairs(folder:GetChildren()) do
        if npc:FindFirstChild("Humanoid") then
            local name = npc.Name
            if not includeUnderscore and name:find("_") then continue end
            name = name:gsub("%d+",""):match("^%s*(.-)%s*$")
            if name ~= "" and not seen[name] then seen[name]=true; table.insert(list, name) end
        end
    end
    table.sort(list)
    return list
end

local function IsBusoActive()
    local char = player.Character; if not char then return false end
    for _, pName in ipairs({"Right Arm","Left Arm"}) do
        local part = char:FindFirstChild(pName)
        if part and part:IsA("Part") and part.Color.R==0 and part.Color.G==0 and part.Color.B==0 then return true end
    end
    return false
end

local function equipWeapon(toolName)
    if not toolName or toolName=="None" then return end
    local char = LP.Character; if not char then return end
    local hum  = char:FindFirstChild("Humanoid"); if not hum then return end
    if char:FindFirstChild(toolName) then return end
    local tool = LP.Backpack:FindFirstChild(toolName)
    if tool then hum:EquipTool(tool); task.wait() end
end

local function getAllWeapons()
    local weapons, seen = {"None"}, {None=true}
    local backpack = LP:FindFirstChild("Backpack")
    local char     = LP.Character
    local function add(src)
        if not src then return end
        for _, tool in pairs(src:GetChildren()) do
            if tool:IsA("Tool") and not seen[tool.Name] then
                seen[tool.Name]=true; table.insert(weapons, tool.Name)
            end
        end
    end
    add(backpack); add(char)
    return weapons
end

-- Quest helpers
local function QuestR(a) QuestEvent:FireServer(a) end

local function GetCurrentQuestTitle()
    local gui = LP.PlayerGui:FindFirstChild("QuestUI"); if not gui then return nil end
    local qf  = gui:FindFirstChild("Quest"); if not qf then return nil end
    local ok, v = pcall(function() return qf.Quest.Holder.Content.QuestInfo.QuestTitle.Text end)
    return ok and v or nil
end

local function GetCurrentQuestDesk()
    local gui = LP.PlayerGui:FindFirstChild("QuestUI"); if not gui then return nil end
    local qf  = gui:FindFirstChild("Quest"); if not qf then return nil end
    local ok, v = pcall(function() return qf.Quest.Holder.Content.QuestInfo.QuestDescription.Text end)
    return (ok and v and v~="") and v or nil
end

local function GetQuestData()
    local t,d = GetCurrentQuestTitle(), GetCurrentQuestDesk()
    return (t or d) and {Title=t, Description=d} or nil
end

local function GetQuest(npcType)
    local bestNPC
    local function check(name, data)
        if data.requirements then
            for _, req in pairs(data.requirements) do
                if req.npcType == npcType then bestNPC=name; return true end
            end
        end
    end
    for npcName, data in pairs(quests) do
        if check(npcName, data) then break end
        for subName, subData in pairs(data) do
            if type(subData)=="table" and subData.requirements then
                if check(subName, subData) then break end
            end
        end
    end
    if bestNPC then QuestEvent:FireServer(bestNPC) end
    return bestNPC
end

local function GetBestQuest()
    if isProcessing then return nil, nil end
    local levelValue = player.Data.Level.Value
    local bestName, bestNpcType, maxLvl = nil, nil, -1
    for questName, questData in pairs(quests) do
        local reqLvl = questData.recommendedLevel
        if reqLvl and levelValue >= reqLvl and reqLvl > maxLvl then
            maxLvl  = reqLvl
            bestName = questName
            if questData.requirements then
                if questData.requirements.npcType then
                    bestNpcType = questData.requirements.npcType
                else
                    for _, req in pairs(questData.requirements) do
                        if type(req)=="table" and req.npcType then bestNpcType=req.npcType; break end
                    end
                end
            end
        end
    end
    local curTitle = GetCurrentQuestTitle()
    if curTitle then
        if bestName and curTitle ~= quests[bestName].title then
            isProcessing = true
            pcall(function()
                local btn = LP.PlayerGui.QuestUI.Quest.Quest.Holder.Content.Exit.CloseButton
                firesignal(btn.MouseButton1Click)
            end)
            task.wait(1); isProcessing = false
            return nil, nil
        end
        return bestName, bestNpcType
    end
    if bestName then
        isProcessing = true; QuestR(bestName); task.wait(1); isProcessing = false
    end
    return bestName, bestNpcType
end

-- NPC dropdown list for farm
local function GetNPCFromQuest()
    local npcMap = {}
    for questName, questData in pairs(quests) do
        local level = questData.recommendedLevel
        local function proc(req)
            if req and req.npcType and level then
                if not npcMap[req.npcType] or level > npcMap[req.npcType] then
                    npcMap[req.npcType] = level
                end
            end
        end
        if questData.requirements then
            if questData.requirements.npcType then proc(questData.requirements)
            else for _, req in pairs(questData.requirements) do proc(req) end end
        end
    end
    local temp = {}
    for npc, lvl in pairs(npcMap) do table.insert(temp, {name=npc, level=lvl}) end
    table.sort(temp, function(a,b) return a.level < b.level end)
    local final = {}
    for _, d in ipairs(temp) do table.insert(final, d.name.." [Lv."..d.level.."]") end
    return final
end

-- Island / NPC options for TP
local function GetIslandOptions()
    local ok, PortalConfig = pcall(function() return require(ReplicatedStorage:WaitForChild("PortalConfig")) end)
    if not ok then return {"None"} end
    local list = {}
    for portalId in pairs(PortalConfig.Portals) do table.insert(list, portalId) end
    table.sort(list); return list
end

local function GetNPCOptions()
    local folder = workspace:FindFirstChild("ServiceNPCs"); if not folder then return {"None"} end
    local list = {}
    for _, obj in ipairs(folder:GetChildren()) do
        if obj:IsA("Model") then table.insert(list, obj.Name) end
    end
    table.sort(list); return list
end

-- Build swap
local lastCheckBuild = 0
local function LoadBuild(id)
    if CurrentBuild==id then return end
    CurrentBuild=id; LoadoutEvent:FireServer(id)
end
local function CheckBuildByHP(target)
    if not _G.AutoBuildSwitch or not target then return end
    if tick()-lastCheckBuild < 0.2 then return end
    lastCheckBuild = tick()
    local hum = target:FindFirstChild("Humanoid"); if not hum then return end
    local pct = (hum.Health/hum.MaxHealth)*100
    if pct <= _G.BuildThreshold then LoadBuild(_G.LuckBuild) else LoadBuild(_G.DamageBuild) end
end

-- Artifact
local function autoEquipArtifact()
    local ok, data = pcall(function() return RS.RemoteFunctions.GetArtifactData:InvokeServer() end)
    if not ok or not data then return end
    local function getScore(art)
        local score = 0
        if art.MainStat and table.find(_G.TargetStats, art.MainStat.Stat) then
            score += art.MainStat.Value * (_G.StatPriority[art.MainStat.Stat] or 1) * 2
        end
        if art.Substats then
            for _, sub in pairs(art.Substats) do
                if table.find(_G.TargetStats, sub.Stat) then score += sub.Value * (_G.StatPriority[sub.Stat] or 1) end
            end
        end
        return score
    end
    local best = {}
    for uuid, art in pairs(data.Inventory) do
        if art.Locked then continue end
        local score = getScore(art)
        if score <= 0 then continue end
        local cat = art.Category
        if not best[cat] or score > best[cat].Score then best[cat]={UUID=uuid,Score=score} end
    end
    for _, info in pairs(best) do
        RS.RemoteEvents.ArtifactEquip:FireServer(info.UUID); task.wait(0.2)
    end
end

-- Reroll helpers
local DropdownMapTrait = {}
local function GetAllTraitsFormatted()
    local list = {}
    for name, data in pairs(TraitConfig.Traits) do
        local f = name.." -> "..data.Rarity
        table.insert(list, f); DropdownMapTrait[f]=name
    end
    table.sort(list); return list
end

local DropdownMapRace = {}
local function GetAllRacesFormatted()
    local list = {}
    for name, data in pairs(RaceConfig.Races) do
        local f = name.." -> "..(data.rarity or "Common")
        table.insert(list, f); DropdownMapRace[f]=name
    end
    table.sort(list); return list
end

local DropdownMapClan = {}
local function GetAllClansFormatted()
    local list = {}
    for name, data in pairs(ClanConfig.Clans) do
        local f = name.." -> "..(data.rarity or "Common")
        table.insert(list, f); DropdownMapClan[f]=name
    end
    table.sort(list); return list
end

local function GetPlayerStats()
    local ok, data = pcall(function() return RS.RemoteEvents.GetPlayerStats:InvokeServer() end)
    return ok and data or {}
end
local function GetEquippedTrait() local d=GetPlayerStats(); return d.Trait end
local function GetRace() local d=GetPlayerStats(); return d.Inventory and d.Inventory.Equipped and d.Inventory.Equipped.Race end
local function GetClan() local d=GetPlayerStats(); return d.Inventory and d.Inventory.Equipped and d.Inventory.Equipped.Clan end

local UseItemRemote = RS.Remotes.UseItem

local function AutoRerollRace()
    task.spawn(function()
        while _G.AutoRerollRace do
            local cur = GetRace()
            if cur == selectedRaceTarget then rcchub("Got Race: "..tostring(cur)); _G.AutoRerollRace=false; break end
            UseItemRemote:FireServer("Use","Race Reroll",1)
            task.wait(_G.RollDelay or 0.2)
        end
    end)
end

local function AutoRerollClan()
    task.spawn(function()
        while _G.AutoRerollClan do
            local cur = GetClan()
            if cur == selectedClanTarget then rcchub("Got Clan: "..tostring(cur)); _G.AutoRerollClan=false; break end
            UseItemRemote:FireServer("Use","Clan Reroll",1)
            task.wait(_G.ClanRollDelay or 0.2)
        end
    end)
end

local function CheckTrait()
    if selectedTraitTarget == "None" then return end
    local cur = GetEquippedTrait()
    if cur == selectedTraitTarget then rcchub("Got Trait: "..tostring(cur)); return true end
    RS.RemoteEvents.TraitReroll:FireServer()
    return false
end

-- Merchant
local function GetMerchantStock()
    local ok, resp = pcall(function() return GetStockRemote:InvokeServer() end)
    if not ok or not resp or not resp.stock then return nil end
    _G.MerchantStockCache = resp.stock
    return resp.stock
end

local function CheckAndBuy()
    local stock = _G.MerchantStockCache; if not stock then return end
    if selectedMerchItem == "All" then
        for itemName, data in pairs(stock) do
            if data.stock and data.stock > 0 then PurchaseRemote:InvokeServer(itemName, 1) end
        end
    else
        local data = stock[selectedMerchItem]
        if data and data.stock and data.stock > 0 then PurchaseRemote:InvokeServer(selectedMerchItem, 1) end
    end
end

local function GetMerchantItems()
    local list = {"All"}
    for itemName in pairs(MerchantConfig.ITEMS) do table.insert(list, itemName) end
    table.sort(list); return list
end

-- Webhook inventory
local function sendWebhook(itemsText, url)
    local ok, level = pcall(function() return player.Data.Level.Value end)
    local data = {
        username = "Rc Hub",
        embeds = {{
            title = "Inventory | "..player.Name,
            description = "Level: "..(ok and level or "?").."\n```"..itemsText.."```",
            color = 65280
        }}
    }
    local encoded = HttpService:JSONEncode(data)
    local req = http_request or request or (syn and syn.request)
    if req then pcall(function() req({Url=url,Body=encoded,Method="POST",Headers={["Content-Type"]="application/json"}}) end) end
end

local function manualTrigger(link)
    local conn
    conn = updateRemote.OnClientEvent:Connect(function(category, data)
        if category ~= "Items" then return end
        if type(data) ~= "table" then return end
        conn:Disconnect()
        local tierData = {}
        for _, item in pairs(data) do
            if type(item)=="table" and item.name then
                local tier = ItemRarityConfig:GetRarity(item.name) or "Common"
                tierData[tier] = tierData[tier] or {}
                tierData[tier][item.name] = (tierData[tier][item.name] or 0) + (item.quantity or 1)
            end
        end
        local tierOrder = {"Secret","Mythical","Legendary","Epic","Rare","Uncommon","Common"}
        local text = ""
        for _, tier in ipairs(tierOrder) do
            if tierData[tier] then
                text = text.."["..tier.."]\n"
                for name, qty in pairs(tierData[tier]) do text = text.."  "..name.." x"..qty.."\n" end
            end
        end
        if text=="" then text="Empty" end
        sendWebhook(text, link)
    end)
    requestRemote:FireServer()
end

-- Dungeon helpers
local function EnsureNearDungeonNPC()
    if not DungeonNPCModel then return nil end
    local tries = 0
    repeat
        if not _G.AutoDungeonQuest then return nil end
        local hrp2 = DungeonNPCModel:FindFirstChild("HumanoidRootPart")
        if hrp2 then return hrp2 end
        TeleportToIsland("Dungeon"); task.wait(1); tries += 1
    until tries >= 5
    return nil
end

local function ClickDungeonNPC()
    local npcHRP = EnsureNearDungeonNPC(); if not npcHRP then return end
    local prompt = npcHRP:FindFirstChild("DungeonNPCPrompt"); if not prompt then return end
    local tries = 0
    repeat
        if not _G.AutoDungeonQuest then return end
        if (GetHRP() and (GetHRP().Position - npcHRP.Position).Magnitude > 15) then
            TP(npcHRP.CFrame); task.wait(0.5)
        else
            fireproximityprompt(prompt); task.wait(1)
        end
        tries += 1
    until GetQuestData() or tries >= 5
end

local function CollectPieces()
    for i = 1, 6 do
        if not _G.AutoDungeonQuest then break end
        local pos = DungeonPieces[i]
        SafeTeleportTo(pos)
        local reached, start = false, tick()
        repeat
            if not _G.AutoDungeonQuest then return end
            local hrp2 = GetHRP(); if not hrp2 then return end
            if (hrp2.Position - pos).Magnitude <= 10 then
                reached = true
                for _, v in pairs(workspace:GetDescendants()) do
                    if v.Name == "DungeonPuzzlePiece" then
                        local prompt = v:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then
                            prompt.Enabled=true; prompt.MaxActivationDistance=20
                            for j=1,3 do fireproximityprompt(prompt,1); task.wait(0.2) end
                        end
                        local part = v:IsA("BasePart") and v or v:FindFirstChildWhichIsA("BasePart")
                        if part then firetouchinterest(hrp2,part,0); firetouchinterest(hrp2,part,1) end
                        break
                    end
                end
            else TP(CFrame.new(pos)) end
            task.wait(0.2)
        until reached or tick()-start >= 5
        task.wait(2)
    end
end

local WORLDBOSS_LIST = {"GojoBoss","SukunaBoss","YujiBoss","JinwooBoss","AizenBoss","AlucardBoss","MadokaBoss","YamatoBoss","StrongestShinobiBoss"}

local function KillBosses()
    _G.PrioriySystem = true
    for _, bossName in ipairs(WORLDBOSS_LIST) do
        if not _G.AutoDungeonQuest then break end
        local boss = findNPC(bossName, "IncludeUnderscore")
        if boss and boss:FindFirstChild("Humanoid") and boss.Humanoid.Health > 0 then
            local root = boss:FindFirstChild("HumanoidRootPart")
            SafeTeleportTo(boss:GetPivot().Position)
            if root then
                repeat
                    if not _G.AutoDungeonQuest then break end
                    TP(root.CFrame * getAttackPos()); CombatRemote:FireServer(root.Position); AktifSkill(); task.wait()
                until boss.Humanoid.Health <= 0
            end
        end
    end
end

local function summonAnying(bossName)
    local Rep = game:GetService("ReplicatedStorage")
    local pes = bossName
    if pes=="StrongestofTodayBoss" or pes=="StrongestinHistoryBoss" then
        local ev = Rep.Remotes.RequestSpawnStrongestBoss
        ev:FireServer(pes=="StrongestofTodayBoss" and "StrongestToday" or "StrongestHistory", _G.modeSelcX)
    elseif pes=="GilgameshBoss" or pes=="BlessedMaidenBoss" or pes=="SaberAlterBoss" then
        Rep.Remotes.RequestSummonBoss:FireServer(pes, _G.modeSelcX)
    elseif pes=="AnosBoss" then Rep.Remotes.RequestSpawnAnosBoss:FireServer("Anos",_G.modeSelcX)
    elseif pes=="RimuruBoss" then Rep.RemoteEvents.RequestSpawnRimuru:FireServer(_G.modeSelcX)
    elseif pes=="TrueAizenBoss" then Rep.RemoteEvents.RequestSpawnTrueAizen:FireServer(_G.modeSelcX)
    elseif pes=="AtomicBoss" then Rep.RemoteEvents.RequestSpawnAtomic:FireServer(_G.modeSelcX)
    else Rep.Remotes.RequestSummonBoss:FireServer(pes) end
end

local function IsAnyBossAlive(list)
    for _, name in ipairs(list) do
        local npc = findNPC(name, "IncludeUnderscore")
        if npc and npc:FindFirstChild("Humanoid") and npc.Humanoid.Health > 0 then return true end
    end
    return false
end

-- Anti-AFK
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new())
end)

-- ============================================================================
-- FARM NPC LOOP helpers
-- ============================================================================
local function attackTarget(target, stopFlag)
    -- โจมตี target จนตาย หรือจน stopFlag() คืน true
    local root = target:FindFirstChild("HumanoidRootPart"); if not root then return end
    local hum  = target:FindFirstChild("Humanoid"); if not hum then return end
    local islandName, islandData = GetClosestIsland(target.WorldPivot.Position)
    local hrp2 = GetHRP(); if not hrp2 then return end
    if islandData and (hrp2.Position - islandData.Position).Magnitude > 800 then
        TeleportToIsland(islandName); task.wait(1)
    end
    repeat
        local cok = target:FindFirstChild("HumanoidRootPart"); if not cok then break end
        LockedAim(cok.Position, tick())
        TP(cok.CFrame * getAttackPos()); task.wait()
        CombatRemote:FireServer(cok.Position); AktifSkill()
        CheckBuildByHP(target)
    until stopFlag() or not target:FindFirstChild("Humanoid") or target.Humanoid.Health <= 0 or not target:FindFirstChild("HumanoidRootPart")
end

-- ============================================================================
-- CREATE WINDOW (KT_UI-V1)
-- ============================================================================
local WindowSize = UIS.TouchEnabled and UDim2.fromOffset(550,550) or UDim2.fromOffset(570,450)

local Window = Library:Window({
    Title   = "XEROX HUB Sailor Piece",
    Desc    = "RightShift เพื่อเปิด/ปิด UI",
    Icon    = 80134707372943,
    Theme   = "Dark",
    Config  = { Keybind = Enum.KeyCode.RightShift, Size = WindowSize },
    CloseUIButton = { Enabled = true, Text = "Close" }
})

-- rcchub ใช้ Window:Notify
local function rcchub(msg)
    pcall(function()
        Window:Notify({ Title = "XEROX Hub", Desc = tostring(msg), Time = 4 })
    end)
end

-- ============================================================================
-- TAB: Info
-- ============================================================================
local UserInfo = {
    DiscordLink = "https://discord.gg/EvhJBNbgG7",
    ScriptStore = "https://www.youtube.com/@KENTAAAEIEI",
    Developer   = "XEROX HUP ",
    Version     = "v2.23",
    UpdateLog   = "📝 อัพเดตล่าสุด:\n• Merge RC Hub + XEROX UI\n• ลบระบบดูดข้อมูลออก\n• เพิ่ม Auto Farm NPC\n• เพิ่ม Summon Boss\n• เพิ่ม Dungeon / Slime Quest",
    Support     = "สำหรับการสนับสนุนและรายงานบั๊ก"
}

local DashTab = Window:Tab({ Title = " Info", Icon = "info" })
 
DashTab:Section({ Title = "เกี่ยวกับสคริปต์" })
DashTab:Button({
    Title    = "Developer: " .. UserInfo.Developer,
    Desc     = "Version: " .. UserInfo.Version,
    Callback = function() end
})
DashTab:Button({
    Title    = UserInfo.UpdateLog,
    Desc     = "",
    Callback = function() end
})
DashTab:Button({
    Title    = "Discord",
    Desc     = "กดเพื่อ Copy และเปิด Discord",
    Callback = function()
        setclipboard(UserInfo.DiscordLink)
        pcall(function() game:GetService("GuiService"):OpenBrowserPopup(UserInfo.DiscordLink) end)
    end
})
DashTab:Button({
    Title    = "YouTube / Script Store",
    Desc     = "กดเพื่อเปิด YouTube",
    Callback = function()
        pcall(function() game:GetService("GuiService"):OpenBrowserPopup(UserInfo.ScriptStore) end)
    end
})
DashTab:Button({
    Title    = UserInfo.Support,
    Desc     = "Join Discord เพื่อรายงานบั๊ก",
    Callback = function() end
})
 
DashTab:Section({ Title = "Server" })
local reconnecting, errorConn, lastReconnect = false, nil, 0
DashTab:Toggle({ Title = "Auto Reconnect", Desc = "Reconnect เมื่อเกมตัด", Value = false, Callback = function(v)
    reconnecting = v
    if errorConn and errorConn.Connected then errorConn:Disconnect(); errorConn=nil end
    if v then
        errorConn = game:GetService("CoreGui").RobloxPromptGui.promptOverlay.ChildAdded:Connect(function(child)
            if not reconnecting or child.Name~="ErrorPrompt" or tick()-lastReconnect<5 then return end
            lastReconnect = tick(); task.wait(3)
            pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
        end)
    end
end })
 
-- ============================================================================
-- TAB: Farm
-- ============================================================================
local FarmTab = Window:Tab({ Title = " Farm", Icon = "sword" })
 
FarmTab:Section({ Title = "Player Support" })
FarmTab:Toggle({ Title = "Auto Haki",        Desc = "", Value=false, Callback=function(v) _G.FGDXX=v end })
FarmTab:Toggle({ Title = "Auto Observation", Desc = "", Value=false, Callback=function(v) _G.FGDZZ=v end })
FarmTab:Toggle({ Title = "Auto Conqueror",   Desc = "", Value=false, Callback=function(v) _G.FGDZZXC=v end })
FarmTab:Toggle({ Title = "Speed Hack (160)", Desc = "", Value=false, Callback=function(v) _G.FGDSS=v end })
FarmTab:Toggle({ Title = "Infinite Jump",    Desc = "", Value=false, Callback=function(v) _G.infiJMP=v end })
 
spawn(function() while task.wait(0.5) do pcall(function()
    if _G.FGDXX and not IsBusoActive() then RS.RemoteEvents.HakiRemote:FireServer("Toggle") end
    if _G.FGDZZXC then RS.RemoteEvents.ConquerorHakiRemote:FireServer() end
    if _G.FGDZZ and LP.PlayerGui.DodgeCounterUI.MainFrame.Visible==false then RS.RemoteEvents.ObservationHakiRemote:FireServer("Toggle") end
end) end end)
 
task.spawn(function() while task.wait(0.3) do
    if _G.FGDSS then
        local char=player.Character; if not char then continue end
        local hum=char:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed~=160 then hum.WalkSpeed=160 end
    end
end end)
 
if not UIS.TouchEnabled then
    UIS.JumpRequest:Connect(function()
        if _G.infiJMP then
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)
end
 
FarmTab:Section({ Title = "Farm Level (Auto Quest)" })
FarmTab:Button({
    Title = "วิธีใช้ Farm Level",
    Desc  = "สคริปต์จะหา Quest ที่ดีที่สุดตาม Level แล้วฟาร์ม NPC อัตโนมัติ",
    Callback = function() end
})
 
-- โหลด NPC list จาก Quest config
local levelNPCList = {"Auto (Best Quest)"}
local levelNPCMap  = { ["Auto (Best Quest)"] = nil }
pcall(function()
    local npcMap = {}
    for questName, questData in pairs(quests) do
        local level = questData.recommendedLevel
        local function proc(req)
            if req and req.npcType and level then
                if not npcMap[req.npcType] or level > npcMap[req.npcType] then
                    npcMap[req.npcType] = level
                end
            end
        end
        if questData.requirements then
            if questData.requirements.npcType then proc(questData.requirements)
            else for _, req in pairs(questData.requirements) do proc(req) end end
        end
    end
    local temp = {}
    for npc, lvl in pairs(npcMap) do table.insert(temp, {name=npc, level=lvl}) end
    table.sort(temp, function(a,b) return a.level < b.level end)
    for _, d in ipairs(temp) do
        local label = d.name .. " [Lv." .. d.level .. "]"
        table.insert(levelNPCList, label)
        levelNPCMap[label] = d.name
    end
end)
 
local selectedLevelNPC = nil  -- nil = Auto mode
 
FarmTab:Dropdown({
    Title = "เลือก NPC สำหรับ Level Farm",
    List  = levelNPCList,
    Value = "Auto (Best Quest)",
    Callback = function(v)
        selectedLevelNPC = levelNPCMap[v]  -- nil ถ้าเลือก Auto
    end
})
 
FarmTab:Toggle({
    Title = "Auto Farm Max Level",
    Desc  = "Auto = ตาม Quest / Manual = ตาม NPC ที่เลือก",
    Value = false,
    Callback = function(v) _G.StartingLevelingFARM = v end
})
 
-- override loop ให้รองรับ manual NPC
task.spawn(function()
    while task.wait(0.5) do
        if _G.PrioriySystem or _G.PrioriySystem2 then continue end
        if not _G.StartingLevelingFARM then continue end
        local hrp2 = GetHRP(); if not hrp2 then continue end
 
        local success, err = pcall(function()
            local npcTypeX
 
            if selectedLevelNPC then
                -- Manual mode: ใช้ NPC ที่เลือก
                npcTypeX = selectedLevelNPC == "SlimeWarrior" and "Slime" or selectedLevelNPC
            else
                -- Auto mode: หา Quest ที่ดีที่สุด
                local _, npcType = GetBestQuest()
                if not npcType then return end
                npcTypeX = npcType == "SlimeWarrior" and "Slime" or npcType
            end
 
            local target = findNPC(npcTypeX, "IncludeUnderscore")
            if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                if _G.StartQuest then GetQuest(npcTypeX) end
                attackTarget(target, function()
                    return not _G.StartingLevelingFARM
                        or _G.PrioriySystem
                        or _G.PrioriySystem2
                end)
            end
        end)
 
        if not success then rcchub("LevelFarm: " .. tostring(err)) end
    end
end)
 
FarmTab:Section({ Title = "Farm NPC" })
 
local npcQuestList = GetNPCFromQuest()
table.insert(npcQuestList, 1, "None")
FarmTab:Dropdown({ Title = "Select NPC to Farm", List = npcQuestList, Value = "None", Callback = function(v)
    -- แกะชื่อจริงออกจาก "NAME [Lv.X]"
    local name = v:match("^(.-)%s*%[") or v
    selectedNPC = name
end })
 
FarmTab:Toggle({ Title = "Auto Farm NPC",  Desc = "เลือก NPC ด้านบนก่อน", Value=false, Callback=function(v) _G.StartingAUfarm=v end })
FarmTab:Toggle({ Title = "Auto Get Quest", Desc = "รับ quest อัตโนมัติ",   Value=false, Callback=function(v) _G.StartQuest=v end })
 
-- ============================================================================
-- TAB: Setting
-- ============================================================================
local SettingTab = Window:Tab({ Title = " Setting", Icon = "settings" })
 
SettingTab:Section({ Title = "Weapon & Method" })
 
local weaponList = getAllWeapons()
SettingTab:Dropdown({ Title = "Select Weapon", List = weaponList, Value = "None", Callback = function(v) selectedWeapon=v end })
SettingTab:Slider({ Title = "Weapon Switch Cooldown (วินาที)", Desc="Default: 15", Min=1, Max=50, Rounding=1, Value=15, Callback=function(v) _G.DelayWeapn=v end })
SettingTab:Toggle({ Title = "Auto Equip Weapon", Desc="", Value=false, Callback=function(v) _G.EquiD=v end })
 
task.spawn(function()
    while true do task.wait(0.1)
        if not _G.EquiD then continue end
        equipWeapon(selectedWeapon)
        for i=1,(_G.DelayWeapn or 15)*10 do if not _G.EquiD then break end task.wait(0.1) end
    end
end)
 
SettingTab:Dropdown({ Title = "Attack Method",   List={"Above","Behind","Below"}, Value="Behind", Callback=function(v) _G.ModeAT=v end })
SettingTab:Dropdown({ Title = "Teleport Method", List={"Tween","Instant"},        Value="Tween",  Callback=function(v) _G.SelectModeTP=v end })
SettingTab:Slider({ Title="Teleport Cooldown (วินาที)", Desc="Default: 1", Min=1, Max=10, Rounding=1, Value=1,   Callback=function(v) TELEPORT_COOLDOWN=v end })
SettingTab:Slider({ Title="Tween Speed",                Desc="Default: 190",Min=50,Max=360,Rounding=1,Value=190, Callback=function(v) _G.SpeedTweenS=v end })
SettingTab:Slider({ Title="Attack Distance",            Desc="Default: 11", Min=1, Max=25, Rounding=1,Value=11,  Callback=function(v) _G.Adis=v end })
 
SettingTab:Section({ Title = "Misc" })
SettingTab:Toggle({ Title="No Clip",   Desc="", Value=true,  Callback=function(v)
    if v then
        RunService.Stepped:Connect(function()
            if not _G.NoClip then return end
            local char=LP.Character; if not char then return end
            for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
        end)
    end
    _G.NoClip = v
end })
SettingTab:Toggle({ Title="Boost FPS",      Desc="", Value=false, Callback=function(v) if v then
    local L=game:GetService("Lighting"); L.GlobalShadows=false; L.FogEnd=1e10; L.Brightness=1
    for _,v2 in pairs(L:GetChildren()) do if v2:IsA("BlurEffect") or v2:IsA("SunRaysEffect") or v2:IsA("ColorCorrectionEffect") or v2:IsA("BloomEffect") then v2:Destroy() end end
    settings().Rendering.QualityLevel=Enum.QualityLevel.Level01
    for _,obj in pairs(workspace:GetDescendants()) do pcall(function()
        if obj:IsA("BasePart") then obj.Material=Enum.Material.Plastic; obj.Reflectance=0 end
        if obj:IsA("Decal") or obj:IsA("Texture") then obj.Transparency=1 end
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then obj.Enabled=false end
    end) end
end end })
SettingTab:Toggle({ Title="Delete Islands (FPS)", Desc="", Value=false, Callback=function(v) if v then
    for _, name in ipairs({"AcademyIsland","BossIsland","DesertIsland","HollowIsland","JudgementIsland","JungleIsland","SailorIsland","ShibuyaStation","ShinjukuIsland","SlimeIsland","SnowIsland","SoulDominionIsland","StarterIsland","NinjaIsland","LawlessIsland"}) do
        local obj=workspace:FindFirstChild(name); if obj then obj:Destroy() end
    end
end end })
SettingTab:Toggle({ Title="Auto Ascend", Desc="", Value=false, Callback=function(v) _G.Ascend=v
    if v then task.spawn(function() while _G.Ascend do pcall(function() RS.RemoteEvents.RequestAscend:FireServer() end); task.wait(10) end end) end
end })
SettingTab:Button({ Title="Redeem All Codes", Desc="", Callback=function()
    pcall(function()
        local CM=require(RS:WaitForChild("CodesConfig")); local CR=RS.RemoteEvents.CodeRedeem
        for code in pairs(CM.Codes) do task.spawn(function() pcall(function() if CM.IsValid(code) then CR:InvokeServer(code) end end) end); task.wait(0.3) end
    end)
end })
 
SettingTab:Section({ Title = "Skill Ability" })
SettingTab:Toggle({Title="Auto Use Skill",Desc="",Value=false,Callback=function(v) _G.AutoSkill=v end })
SettingTab:Toggle({Title="Skill Z",Desc="",Value=false,Callback=function(v) _G.SkillZ=v end })
SettingTab:Toggle({Title="Skill X",Desc="",Value=false,Callback=function(v) _G.SkillX=v end })
SettingTab:Toggle({Title="Skill C",Desc="",Value=false,Callback=function(v) _G.SkillC=v end })
SettingTab:Toggle({Title="Skill V",Desc="",Value=false,Callback=function(v) _G.SkillV=v end })
SettingTab:Toggle({Title="Skill F",Desc="",Value=false,Callback=function(v) _G.SkillF=v end })
 
SettingTab:Section({ Title = "Artifact" })
SettingTab:Dropdown({Title="Target Stat",List={"Damage","CritChance","CritDamage","DamageReduction","HPRegen","Defense"},Value="Damage",Callback=function(v) _G.TargetStats={v} end })
SettingTab:Toggle({Title="Auto Equip Best Artifact",Desc="",Value=false,Callback=function(v) _G.AutoEquipBest=v end })
task.spawn(function() while task.wait(5) do if _G.AutoEquipBest then pcall(autoEquipArtifact) end end end)
 
-- ============================================================================
-- TAB: Build
-- ============================================================================
local BuildTab = Window:Tab({ Title = " Build", Icon = "layers" })
 
BuildTab:Section({ Title = "Auto Build Swap" })
BuildTab:Button({Title="วิธีใช้",Desc="เปิด Toggle → เลือก Damage/Luck Build → ตั้ง HP% → สคริปต์จะ swap อัตโนมัติ",Callback=function() end})
local buildList = {"1","2","3","4","5"}
BuildTab:Dropdown({Title="Damage Build",List=buildList,Value="2",Callback=function(v) _G.DamageBuild=tonumber(v) end})
BuildTab:Dropdown({Title="Luck Build",  List=buildList,Value="1",Callback=function(v) _G.LuckBuild=tonumber(v) end})
BuildTab:Slider({Title="HP Threshold %",Desc="Swap เมื่อ HP ต่ำกว่า %",Min=1,Max=50,Rounding=1,Value=15,Callback=function(v) _G.BuildThreshold=v end})
BuildTab:Toggle({Title="Enable Auto Build Swap",Desc="",Value=false,Callback=function(v) _G.AutoBuildSwitch=v end})
 
-- ============================================================================
-- TAB: Stats
-- ============================================================================
local StatsTab = Window:Tab({ Title = " Stats", Icon = "bar-chart-2" })
 
StatsTab:Section({ Title = "Auto Allocate Stat Points" })
StatsTab:Toggle({Title="Auto Stats Melee",  Desc="",Value=false,Callback=function(v) _G.AutoStatsMelee=v end})
StatsTab:Toggle({Title="Auto Stats Defense",Desc="",Value=false,Callback=function(v) _G.AutoStatsDefense=v end})
StatsTab:Toggle({Title="Auto Stats Sword",  Desc="",Value=false,Callback=function(v) _G.AutoStatsSword=v end})
StatsTab:Toggle({Title="Auto Stats Power",  Desc="",Value=false,Callback=function(v) _G.AutoStatsPower=v end})
 
task.spawn(function() while task.wait(0.1) do
    if StatPoints.Value > 0 then
        if _G.AutoStatsMelee   then pcall(function() StatEvent:FireServer("Melee",1) end) end
        if _G.AutoStatsDefense then pcall(function() StatEvent:FireServer("Defense",1) end) end
        if _G.AutoStatsSword   then pcall(function() StatEvent:FireServer("Sword",1) end) end
        if _G.AutoStatsPower   then pcall(function() StatEvent:FireServer("Power",1) end) end
    end
end end)
 
-- ============================================================================
-- TAB: Boss
-- ============================================================================
local BossTab = Window:Tab({ Title = " Boss", Icon = "zap" })
 
BossTab:Section({ Title = "World Boss Farm" })
 
local WORLDBOSS_DROPDOWN = {"GojoBoss","SukunaBoss","YujiBoss","JinwooBoss","AizenBoss","AlucardBoss","MadokaBoss","YamatoBoss","StrongestShinobiBoss"}
local PITYBOSS_LIST = {"SaberBoss","IchigoBoss","QinShiBoss"}
 
BossTab:Dropdown({Title="Select Boss to Farm",List=WORLDBOSS_DROPDOWN,Value="AizenBoss",Callback=function(v)
    selectedBossList = {v}
end})
BossTab:Dropdown({Title="Boss for Pity (World)",List=PITYBOSS_LIST,Value="SaberBoss",Callback=function(v)
    selectedBossForPity=v
end})
BossTab:Toggle({Title="Auto Farm Selected Boss", Desc="",Value=false,Callback=function(v) _G.FarmSelectBS=v end})
BossTab:Toggle({Title="Auto Farm With Pity",     Desc="",Value=false,Callback=function(v) _G.FarmWithptBS=v end})
BossTab:Toggle({Title="Auto Farm All World Boss", Desc="",Value=false,Callback=function(v) _G.FarmAllBS=v end})
 
BossTab:Section({ Title = "Summon Boss" })
 
local SUMMON_LIST = {"SaberBoss","IchigoBoss","QinShiBoss","GilgameshBoss","YamatoBoss","RimuruBoss","StrongestofTodayBoss","StrongestinHistoryBoss","AnosBoss","BlessedMaidenBoss","TrueAizenBoss","SaberAlterBoss","AtomicBoss"}
 
BossTab:Dropdown({Title="Summon Mode",List={"Normal","Medium","Hard","Extreme"},Value="Normal",Callback=function(v) _G.modeSelcX=v end})
BossTab:Dropdown({Title="Select Summon Boss",List=SUMMON_LIST,Value="SaberBoss",Callback=function(v) selectedSummonBoss=v end})
BossTab:Dropdown({Title="Summon Pity Boss",  List=SUMMON_LIST,Value="SaberBoss",Callback=function(v) selectedSummonPity=v end})
BossTab:Toggle({Title="Auto Farm Summon Boss",          Desc="",Value=false,Callback=function(v) _G.FarmSUMMON=v end})
BossTab:Toggle({Title="Auto Farm With Pity [Summon]",   Desc="",Value=false,Callback=function(v) _G.FarmSUMMONpity=v end})
BossTab:Toggle({Title="Auto Farm With Pity [World]",    Desc="",Value=false,Callback=function(v) _G.FarmSUMMONpity2=v end})
 
BossTab:Section({ Title = "Material & Pity" })
BossTab:Toggle({Title="Auto Farm Limitless Key", Desc="Strongest Today",  Value=false,Callback=function(v) _G.FarmlK=v end})
BossTab:Toggle({Title="Auto Farm Malevolent Key",Desc="Strongest History",Value=false,Callback=function(v) _G.FarmMK=v end})
BossTab:Toggle({Title="Auto Farm Broken Sword",  Desc="Gilgamesh Boss",  Value=false,Callback=function(v) _G.FarmGILGA=v end})
BossTab:Toggle({Title="Auto Craft Divine Grail", Desc="ต้องการ 3 Broken Sword",Value=false,Callback=function(v) _G.AutoCraftDG=v end})
 
task.spawn(function() while wait(2) do if _G.AutoCraftDG then pcall(function() RS.Remotes.RequestGrailCraft:InvokeServer("DivineGrail",1) end) end end end)
 
-- ============================================================================
-- TAB: Shop / Reroll
-- ============================================================================
local ShopTab = Window:Tab({ Title = " Shop", Icon = "shopping-bag" })
 
ShopTab:Section({ Title = "Merchant" })
ShopTab:Button({Title="Refresh Stock",Desc="กดเพื่อโหลดสต็อกปัจจุบัน",Callback=function()
    local stock = GetMerchantStock()
    if stock then rcchub("โหลดสต็อกสำเร็จ") else rcchub("โหลดสต็อกไม่สำเร็จ") end
end})
 
local merchantItems = GetMerchantItems()
ShopTab:Dropdown({Title="Select Item to Buy",List=merchantItems,Value="All",Callback=function(v) selectedMerchItem=v end})
ShopTab:Toggle({Title="Auto Buy Merchant",Desc="",Value=false,Callback=function(v) _G.AutoBuyMerchant=v end})
 
task.spawn(function() while task.wait(1) do
    if _G.AutoBuyMerchant then pcall(function() GetMerchantStock(); CheckAndBuy() end) end
end end)
 
ShopTab:Section({ Title = "Reroll" })
 
local traitList = GetAllTraitsFormatted()
ShopTab:Dropdown({Title="Target Trait",List=traitList,Value=traitList[1] or "None",Callback=function(v)
    selectedTraitTarget = DropdownMapTrait[v] or "None"
end})
ShopTab:Toggle({Title="Auto Reroll Trait",Desc="",Value=false,Callback=function(v) _G.StartGachaTRAIT=v end})
task.spawn(function() while task.wait(0.5) do if _G.StartGachaTRAIT then pcall(CheckTrait) end end end)
 
local raceList = GetAllRacesFormatted()
ShopTab:Dropdown({Title="Target Race",List=raceList,Value=raceList[1] or "None",Callback=function(v)
    selectedRaceTarget = DropdownMapRace[v] or "None"
end})
ShopTab:Toggle({Title="Auto Reroll Race",Desc="",Value=false,Callback=function(v)
    _G.AutoRerollRace=v; if v then AutoRerollRace() end
end})
 
local clanList = GetAllClansFormatted()
ShopTab:Dropdown({Title="Target Clan",List=clanList,Value=clanList[1] or "None",Callback=function(v)
    selectedClanTarget = DropdownMapClan[v] or "None"
end})
ShopTab:Toggle({Title="Auto Reroll Clan",Desc="",Value=false,Callback=function(v)
    _G.AutoRerollClan=v; if v then AutoRerollClan() end
end})
 
-- ============================================================================
-- TAB: Trading
-- ============================================================================
local TradeTab = Window:Tab({ Title = " Trading", Icon = "repeat" })
 
TradeTab:Section({ Title = "Trade" })
TradeTab:Dropdown({Title="Select Trade",List=TradeNames,Value=TradeNames[1],Callback=function(v) selectedTradeItem=v end})
TradeTab:Button({Title="Add Trade Items",Desc="เพิ่มของลง Trade",Callback=function()
    local tradeItems = ListTrade[selectedTradeItem]
    if not tradeItems then rcchub("ไม่พบ Trade: "..tostring(selectedTradeItem)); return end
    local Event = RS.Remotes.TradeRemotes.AddItemToTrade
    for _, item in ipairs(tradeItems) do
        pcall(function() Event:FireServer("Items", item.Name, item.Amount); task.wait(0.5) end)
    end
    rcchub("เพิ่ม items สำเร็จ")
end})
 
-- ============================================================================
-- TAB: Dungeon
-- ============================================================================
local DungeonTab = Window:Tab({ Title = " Dungeon", Icon = "map" })
 
DungeonTab:Section({ Title = "Dungeon Lobby" })
DungeonTab:Dropdown({Title="Select Dungeon",List={"CidDungeon","RuneDungeon","DoubleDungeon","BossRush","InfiniteTower"},Value="CidDungeon",Callback=function(v) _G.SelectedDungeon=v end})
DungeonTab:Button({Title="Open Dungeon Portal",Desc="",Callback=function()
    pcall(function() RS.Remotes.RequestDungeonPortal:FireServer(_G.SelectedDungeon) end)
end})
 
DungeonTab:Section({ Title = "Dungeon Feature" })
DungeonTab:Dropdown({Title="Difficulty",List={"Easy","Medium","Hard","Extreme"},Value="Easy",Callback=function(v) _G.SelectMODEraid=v end})
DungeonTab:Toggle({Title="Auto Start",         Desc="",Value=false,Callback=function(v) _G.StartRAID=v end})
DungeonTab:Toggle({Title="Auto Replay",        Desc="",Value=false,Callback=function(v) _G.ReplayRAID=v end})
DungeonTab:Toggle({Title="Auto Farm Dungeon",  Desc="",Value=false,Callback=function(v) _G.FarmRAID=v end})
DungeonTab:Slider({Title="Auto Restart Floor (Infinite Tower)",Desc="",Min=1,Max=100,Rounding=1,Value=50,Callback=function(v) _G.Floor=v end})
DungeonTab:Toggle({Title="Auto Restart Floor", Desc="",Value=false,Callback=function(v) _G.FloorInfinite=v end})
 
DungeonTab:Section({ Title = "Puzzle Quest" })
DungeonTab:Toggle({Title="Auto Dungeon Puzzle",Desc="",Value=false,Callback=function(v) _G.AutoDungeonQuest=v end})
DungeonTab:Toggle({Title="Auto Slime Puzzle",  Desc="",Value=false,Callback=function(v) _G.AutoSlimeQuest=v end})
 
-- Dungeon action loops
task.spawn(function() while task.wait(2) do pcall(function()
    if _G.StartRAID then
        local cok = LP.PlayerGui.DungeonUI.ContentFrame.Actions.EasyDifficultyFrame
        if cok and cok.Visible then RS.Remotes.DungeonWaveVote:FireServer(_G.SelectMODEraid) end
    end
end) end end)
 
task.spawn(function() while task.wait(2) do pcall(function()
    if _G.ReplayRAID then
        local frame = LP.PlayerGui.DungeonUI.ReplayDungeonFrameVisibleOnlyWhenClearingDungeon
        if frame and frame.Visible then RS.Remotes.DungeonWaveReplayVote:FireServer("sponsor") end
    end
end) end end)
 
task.spawn(function() while task.wait(0.7) do
    if not _G.FarmRAID then continue end
    local success, err = pcall(function()
        for _, name in ipairs(getNPC(true)) do
            local target = findNPC(name, "IncludeUnderscore")
            if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                attackTarget(target, function() return not _G.FarmRAID end)
            end
        end
    end)
    if not success then rcchub("Dungeon: "..tostring(err)) end
end end)
 
task.spawn(function() while task.wait(1) do pcall(function()
    if not _G.FloorInfinite then return end
    local wave = tonumber(LP.PlayerGui.DungeonUI.ContentFrame.WaveFrame.Holder.TotalWavesAndCurrentWaveYouAreAt.Text)
    if wave and wave >= _G.Floor then LP.Character:BreakJoints() end
end) end end)
 
task.spawn(function() while task.wait(0.7) do
    if not _G.AutoDungeonQuest then continue end
    local success, err = pcall(function()
        local questData = GetQuestData()
        local ck = LP.PlayerGui:FindFirstChild("QuestUI") and LP.PlayerGui.QuestUI:FindFirstChild("Quest")
        if ck and not ck.Visible then TeleportToIsland("Dungeon"); task.wait(2); ClickDungeonNPC() end
        if questData and questData.Description then
            if questData.Description:find("Find 6 ancient pieces") then CollectPieces() end
            if questData.Description:find("Defeat 25 bosses")      then KillBosses() end
        end
        if not GetQuestData() then _G.PrioriySystem=false; TeleportToIsland("Starter"); _G.AutoDungeonQuest=false end
    end)
    if not success then rcchub("DungeonQuest: "..tostring(err)) end
end end)
 
task.spawn(function()
    while task.wait(0.7) do
        if not _G.AutoSlimeQuest then continue end
        local success, err = pcall(function()
            local quest = GetQuestData()
            local desc  = quest and quest.Description
            if not desc or not desc:find("Find 7 Slime") then
                if npcSlimeX then
                    local npcHRP = npcSlimeX:FindFirstChild("HumanoidRootPart")
                    if npcHRP then
                        SafeTeleportTo(npcHRP.Position)
                        local prompt = npcHRP:FindFirstChild("SlimeQuestPrompt")
                        if prompt then for i=1,3 do fireproximityprompt(prompt); task.wait(0.3) end end
                    end
                end
                task.wait(2)
            end
            for _, pos in ipairs(SlimePositions) do
                if not _G.AutoSlimeQuest then break end
                local hrp2 = GetHRP(); if not hrp2 then break end
                if (hrp2.Position - pos).Magnitude > 300 then SafeTeleportTo(pos); task.wait(1) end
                local done, st = false, tick()
                repeat
                    if not _G.AutoSlimeQuest then done=true; break end
                    hrp2 = GetHRP(); if not hrp2 then done=true; break end
                    if (hrp2.Position - pos).Magnitude <= 10 then
                        done = true
                        for _, v in ipairs(workspace:GetDescendants()) do
                            if v.Name=="SlimePuzzlePiece" and v:IsA("BasePart") and (v.Position-pos).Magnitude<50 then
                                local prompt = v:FindFirstChildWhichIsA("ProximityPrompt",true)
                                if prompt then for i=1,3 do fireproximityprompt(prompt); task.wait(0.2) end end
                                firetouchinterest(hrp2,v,0); firetouchinterest(hrp2,v,1); break
                            end
                        end
                    else TP(CFrame.new(pos)) end
                    task.wait(0.2)
                until done or tick()-st>=5
                task.wait(0.5)
                local check = GetQuestData()
                if not check or not check.Description or not check.Description:find("Slime") then break end
            end
        end)
        if not success then rcchub("SlimeQuest: "..tostring(err)) end
    end
end)
 
-- ============================================================================
-- TAB: Teleport
-- ============================================================================
local TpTab = Window:Tab({ Title = " Teleport", Icon = "map-pin" })
 
TpTab:Section({ Title = "Teleport" })
TpTab:Dropdown({Title="Select Island",List=GetIslandOptions(),Value="None",Callback=function(v) _G.SelectedIslandTP=v end})
TpTab:Dropdown({Title="Select NPC",   List=GetNPCOptions(),   Value="None",Callback=function(v) _G.SelectedNPCTP=v end})
TpTab:Toggle({Title="Teleport to Island",Desc="",Value=false,Callback=function(v) _G.TpIslandX=v end})
TpTab:Toggle({Title="Teleport to NPC",   Desc="",Value=false,Callback=function(v) _G.TpNpcX=v end})
 
task.spawn(function() while task.wait(1) do
    if _G.TpIslandX and _G.SelectedIslandTP then
        pcall(function() PortalRemote:FireServer(_G.SelectedIslandTP) end)
    end
end end)
 
task.spawn(function() while task.wait(1) do
    if _G.TpNpcX and _G.SelectedNPCTP then
        pcall(function()
            local folder = workspace:FindFirstChild("ServiceNPCs"); if not folder then return end
            local npcModel = folder:FindFirstChild(_G.SelectedNPCTP); if not npcModel then return end
            TpTween(npcModel:GetPivot())
        end)
    end
end end)
 
-- ============================================================================
-- TAB: Webhook
-- ============================================================================
local WebhookTab = Window:Tab({ Title = " Webhook", Icon = "send" })
 
WebhookTab:Section({ Title = "Webhook" })
WebhookTab:Button({Title="วิธีใช้",Desc="เปิด Console (F9) → พิมพ์: _G.WebhookLink = 'https://discord.com/api/webhooks/...'",Callback=function()
    print("ใส่คำสั่ง: _G.WebhookLink = 'YOUR_WEBHOOK_URL'")
end})
WebhookTab:Button({Title="ทดสอบ Webhook",Desc="กดเพื่อส่งข้อมูล inventory ตอนนี้",Callback=function()
    if not _G.WebhookLink or _G.WebhookLink=="None" then rcchub("กรุณาตั้ง _G.WebhookLink ใน Console ก่อน"); return end
    manualTrigger(_G.WebhookLink); rcchub("ส่ง webhook แล้ว!")
end})
WebhookTab:Slider({Title="Auto Send Delay (วินาที)",Desc="อย่าใส่ต่ำกว่า 10",Min=10,Max=300,Rounding=1,Value=60,Callback=function(v) _G.WebhookDelay=v end})
WebhookTab:Toggle({Title="Auto Send Webhook",Desc="ส่ง inventory ไป Discord อัตโนมัติ",Value=false,Callback=function(v) _G.WebhookStart=v end})
 
task.spawn(function()
    while true do
        task.wait(_G.WebhookDelay or 60)
        if _G.WebhookStart then
            if not _G.WebhookLink or _G.WebhookLink=="None" then
                rcchub("กรุณาตั้ง _G.WebhookLink ใน Console ก่อน")
            else
                manualTrigger(_G.WebhookLink)
            end
        end
    end
end)
 
-- ============================================================================
-- BOSS FARM LOOPS (แยกออกมาต่างหาก)
-- ============================================================================
 
-- World boss / farm selected boss
local bossIndex = 1
task.spawn(function()
    while task.wait(0.5) do
        local hrp2 = GetHRP(); if not hrp2 then continue end
 
        if _G.FarmSelectBS and #selectedBossList > 0 then
            local success, err = pcall(function()
                for _, name in ipairs(selectedBossList) do
                    local target = findNPC(name, "IncludeUnderscore")
                    if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                        _G.PrioriySystem = true
                        attackTarget(target, function() return not _G.FarmSelectBS end)
                    else
                        if not IsAnyBossAlive(selectedBossList) then _G.PrioriySystem=false end
                    end
                end
            end)
            if not success then rcchub("BossSelect: "..tostring(err)) end
 
        elseif _G.FarmAllBS then
            if bossIndex > #WORLDBOSS_LIST then bossIndex=1 end
            local success, err = pcall(function()
                local name = WORLDBOSS_LIST[bossIndex]
                local target = findNPC(name, "IncludeUnderscore")
                if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                    _G.PrioriySystem = true
                    attackTarget(target, function() return not _G.FarmAllBS end)
                else
                    bossIndex += 1
                    if not IsAnyBossAlive(WORLDBOSS_LIST) then _G.PrioriySystem=false end
                end
            end)
            if not success then rcchub("BossAll: "..tostring(err)) end
 
        else
            _G.PrioriySystem = false
        end
    end
end)
 
-- Summon boss loop
local bossIndex2 = 1
task.spawn(function()
    while task.wait(0.5) do
        if _G.PrioriySystem then continue end
        local hrp2 = GetHRP(); if not hrp2 then continue end
 
        if _G.FarmSUMMON then
            local success, err = pcall(function()
                local target = findNPC(selectedSummonBoss, "IncludeUnderscore")
                if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                    _G.PrioriySystem2 = true
                    attackTarget(target, function() return not _G.FarmSUMMON or _G.PrioriySystem end)
                else
                    _G.PrioriySystem2 = false
                    summonAnying(selectedSummonBoss); task.wait(1)
                end
            end)
            if not success then rcchub("Summon: "..tostring(err)) end
 
        elseif _G.FarmSUMMONpity then
            local success, err = pcall(function()
                local pityText = LP.PlayerGui.BossUI.MainFrame.BossHPBar.Pity.text
                local isPity = pityText == "Pity: 24/25"
                local farmTarget = isPity and selectedSummonBoss or selectedSummonPity
                local target = findNPC(farmTarget, "IncludeUnderscore")
                if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                    _G.PrioriySystem2 = true
                    attackTarget(target, function() return not _G.FarmSUMMONpity or _G.PrioriySystem end)
                else
                    _G.PrioriySystem2 = false
                    summonAnying(isPity and selectedSummonBoss or selectedSummonPity); task.wait(1)
                end
            end)
            if not success then rcchub("SummonPity: "..tostring(err)) end
 
        elseif _G.FarmSUMMONpity2 then
            if bossIndex2 > #WORLDBOSS_LIST then bossIndex2=1 end
            local success, err = pcall(function()
                local pityText = LP.PlayerGui.BossUI.MainFrame.BossHPBar.Pity.text
                local isPity = pityText == "Pity: 24/25"
                local name = isPity and selectedSummonBoss or WORLDBOSS_LIST[bossIndex2]
                local target = findNPC(name, "IncludeUnderscore")
                if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                    _G.PrioriySystem2 = true
                    attackTarget(target, function() return not _G.FarmSUMMONpity2 or _G.PrioriySystem end)
                else
                    _G.PrioriySystem2 = false
                    if not isPity then bossIndex2 += 1 end
                    summonAnying(isPity and selectedSummonBoss or WORLDBOSS_LIST[bossIndex2-1]); task.wait(1)
                end
            end)
            if not success then rcchub("SummonPity2: "..tostring(err)) end
 
        else
            _G.PrioriySystem2 = false
        end
    end
end)
 
-- (Farm Level loop ย้ายไปอยู่ใน Section แล้ว)
 
-- Farm Selected NPC loop
task.spawn(function()
    while task.wait(0.2) do
        if _G.PrioriySystem or _G.PrioriySystem2 then continue end
        if not _G.StartingAUfarm then continue end
        if selectedNPC == "None" or selectedNPC == "" then continue end
        local hrp2 = GetHRP(); if not hrp2 then continue end
        local success, err = pcall(function()
            local npcFolder = workspace:FindFirstChild("NPCs"); if not npcFolder then return end
            local npcTypeX = selectedNPC=="SlimeWarrior" and "Slime" or selectedNPC
            -- หา target ที่ใกล้ที่สุด
            local bestTarget, bestDist = nil, math.huge
            for _, npc in ipairs(npcFolder:GetChildren()) do
                if not npc:IsA("Model") then continue end
                local hum = npc:FindFirstChild("Humanoid")
                if not hum or hum.Health <= 0 then continue end
                local clean = npc.Name:gsub("%d+",""):match("^%s*(.-)%s*$")
                if clean ~= npcTypeX then continue end
                local root = npc:FindFirstChild("HumanoidRootPart")
                if not root then continue end
                local d = (hrp2.Position - root.Position).Magnitude
                if d < bestDist then bestDist=d; bestTarget=npc end
            end
            if not bestTarget then return end
            if _G.StartQuest then GetQuest(npcTypeX) end
            attackTarget(bestTarget, function()
                return not _G.StartingAUfarm or _G.PrioriySystem or _G.PrioriySystem2
            end)
        end)
        if not success then rcchub("FarmNPC: "..tostring(err)) end
    end
end)
 
-- With Pity World Boss loop
task.spawn(function()
    while task.wait(0.5) do
        if not _G.FarmWithptBS then continue end
        local hrp2 = GetHRP(); if not hrp2 then continue end
        local success, err = pcall(function()
            local pityText = LP.PlayerGui.BossUI.MainFrame.BossHPBar.Pity.text
            local isPity = pityText == "Pity: 24/25"
            local name = isPity and (selectedBossList[1] or "AizenBoss") or selectedBossForPity
            local target = findNPC(name, "IncludeUnderscore")
            if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                _G.PrioriySystem = true
                attackTarget(target, function() return not _G.FarmWithptBS end)
            else
                _G.PrioriySystem = false
                if not isPity then
                    -- spawn world boss
                    local Rep = RS
                    Rep.Remotes.RequestSummonBoss:FireServer(selectedBossForPity); task.wait(1)
                end
            end
        end)
        if not success then rcchub("WithPity: "..tostring(err)) end
    end
end)
 
-- ============================================================================
-- NOTIFY โหลดเสร็จ
-- ============================================================================
Window:Notify({
    Title = "XEROX HUB",
    Desc  = "โหลดสำเร็จ! RightShift เพื่อเปิด/ปิด UI",
    Time  = 5
})
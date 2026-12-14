--!strict
local Players=game:GetService("Players")
local Session=require(script.Parent.SessionService)
local Inventory=require(script.Parent.InventoryService)
local Powers=require(script.Parent.PowerOwnershipService)
local Rules=require(game:GetService("ReplicatedStorage").Shared.PowerRules)
local Gear=require(game:GetService("ReplicatedStorage").Shared.EquipmentRules)
local rng=Random.new()
local Progress={}
local kills:{[Player]:number}={}
local requests:{[Player]:number}={}
local claimed:{[Player]:boolean}={}
function Progress.sync(player:Player)
 local p=Session.get(player)
 if not p then return end
 if not p.Powers.flame then
  if not p.Inventory.flame then Inventory.add(p,"flame",1) end
  Powers.unlockBase(p,"flame")
 end
 if not p.EquippedPower then Powers.equip(p,"flame") end
 local labels={}
 for i,item in p.Gear or {} do labels[i]=Gear.label(item)..(if item.Locked then " [Locked]" else "")..(if (p.EquippedGear or {})[item.Slot]==i then " [Equipped]" else "") end
 player:SetAttribute("GearList",table.concat(labels,"\n"))
 local stats=p.Stats or {}
 p.Stats=stats
 local spent=0
 for _,key in {"Vitality","Melee","Sword","Power"} do
  spent+=stats[key] or 0
  player:SetAttribute("Stat"..key,stats[key] or 0)
 end
 player:SetAttribute("StatPoints",math.max(0,(p.Level-1)*3-spent))
 player:SetAttribute("EquippedPower",p.EquippedPower or "flame")
 local equipped = p.EquippedPower and p.Powers[p.EquippedPower]
 player:SetAttribute("PowerStage",if equipped then equipped.Evolution else 1)
 player:SetAttribute("PowerMastery",if equipped then equipped.Mastery else 0)
 player:SetAttribute("LightningEvolution",if p.Powers.lightning then p.Powers.lightning.Evolution else 0)
 player:SetAttribute("KitsuneOwned",p.Powers.kitsune~=nil)
 player:SetAttribute("SpiritFragments",p.Inventory.spirit_fragment or 0)
 player:SetAttribute("PlasmaOwned",p.Powers.plasma~=nil)
 player:SetAttribute("LightningOwned",p.Powers.lightning~=nil)
 player:SetAttribute("LightningMastery",if p.Powers.lightning then p.Powers.lightning.Mastery else 0)
 local power=p.Powers.flame
 player:SetAttribute("Level",p.Level)
 player:SetAttribute("XP",p.Experience)
 player:SetAttribute("XPNeeded",p.Level*100)
 player:SetAttribute("Gold",p.Gold)
 player:SetAttribute("FlameMastery",if power then power.Mastery else 0)
 player:SetAttribute("FlameEvolution",if power then power.Evolution else 1)
 player:SetAttribute("QuestKills",kills[player] or 0)
 player:SetAttribute("QuestClaimed",claimed[player]==true)
 player:SetAttribute("SolarCrystals",p.Inventory.solar_crystal or 0)
end
function Progress.hit(player:Player)
 local p=Session.get(player)
 if not p then return end
 local power=p.EquippedPower and p.Powers[p.EquippedPower]
 if power then power.Mastery+=1 end
 Progress.sync(player)
end
function Progress.kill(player:Player)
 local p=Session.get(player)
 if not p then return end
 if p.Level>=5 then Inventory.add(p,"spirit_fragment",1) end
 p.Gold+=10
 p.Experience+=20
 while p.Level<100 and p.Experience>=p.Level*100 do
  p.Experience-=p.Level*100
  p.Level+=1
 end
 kills[player]=math.min(5,(kills[player] or 0)+1)
 Progress.sync(player)
end
function Progress.start()
 local remote=Instance.new("RemoteEvent")
 remote.Name="ProgressionAction"
 remote.OnServerEvent:Connect(function(player,action)
  if type(action)~="string" or os.clock()-(requests[player] or -math.huge)<0.3 then return end
  requests[player]=os.clock()
  local p=Session.get(player)
  if not p then return end
  if action=="ClaimQuest" and (kills[player] or 0)>=5 and not claimed[player] then
   if Inventory.add(p,"solar_crystal",1) then
    claimed[player]=true
    p.Gold+=50
   end
  elseif action=="RollAccessory" or action=="RollTrinket" then if Gear.roll(p,if action=="RollAccessory" then "Accessory" else "Trinket",rng:NextInteger(1,100),rng:NextInteger(1,4)) then player:SetAttribute("GearRevision",(player:GetAttribute("GearRevision") or 0)+1) end
  elseif string.sub(action,1,7)=="Manage:" then
   local operation,revision,index=string.match(action,"^Manage:(%a+):(%d+):(%d+)$")
   if operation and tonumber(revision)==(player:GetAttribute("GearRevision") or 0) and index and Gear.manage(p,tonumber(index) :: number,operation) then player:SetAttribute("GearRevision",(player:GetAttribute("GearRevision") or 0)+1) end
  elseif string.sub(action,1,5)=="Gear:" then local rev,index=string.match(action,"^Gear:(%d+):(%d+)$");if rev and tonumber(rev)==(player:GetAttribute("GearRevision") or 0) and index and Gear.equip(p,tonumber(index) :: number) then player:SetAttribute("GearRevision",(player:GetAttribute("GearRevision") or 0)+1) end
  elseif action=="BuyLightning" and not p.Powers.lightning and p.Gold>=100 then
   if Inventory.add(p,"lightning",1) and Powers.unlockBase(p,"lightning") then p.Gold-=100 end
  elseif action=="EquipLightning" then Powers.equip(p,"lightning")
  elseif action=="EquipFlame" then Powers.equip(p,"flame")
  elseif string.sub(action,1,5)=="Stat:" then
   local key=string.sub(action,6)
   if key=="Vitality" or key=="Melee" or key=="Sword" or key=="Power" then
    local stats=p.Stats or {};p.Stats=stats
    local spent=0;for _,v in pairs(stats) do spent+=v end
    if spent<(p.Level-1)*3 then stats[key]=(stats[key] or 0)+1 end
   end
  elseif action=="EvolveFlame" then Rules.evolve(p,"flame")
  elseif action=="EvolveLightning" then Rules.evolve(p,"lightning")
  elseif action=="FusePlasma" then Rules.fuse(p)
  elseif action=="UnlockKitsune" then
   local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
   if root and root:IsA("BasePart") and (root.Position-Vector3.new(0,4,60)).Magnitude<=10 then Rules.unlockKitsune(p) end
  elseif action=="EquipKitsune" then Powers.equip(p,"kitsune")
  elseif action=="EquipPlasma" then Powers.equip(p,"plasma")
  end
  Progress.sync(player)
 end)
 remote.Parent=game:GetService("ReplicatedStorage"):WaitForChild("AscensionRemotes")
 Players.PlayerRemoving:Connect(function(player) kills[player]=nil;claimed[player]=nil;requests[player]=nil end)
 task.spawn(function()
  while true do
   for _,player in Players:GetPlayers() do
    Progress.sync(player)
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local profile=Session.get(player)
    if hum and profile then hum.MaxHealth=100+5*(((profile.Stats or {}).Vitality or 0)+Gear.bonus(profile,"Vitality")) end
    if char and hum and hum.Health>0 and os.clock()-(char:GetAttribute("LastCombat") or 0)>6 then hum.Health=math.min(hum.MaxHealth,hum.Health+4) end
   end
   task.wait(1)
  end
 end)
end
return Progress

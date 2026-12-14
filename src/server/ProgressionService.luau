--!strict
local Players=game:GetService("Players")
local Session=require(script.Parent.SessionService)
local Inventory=require(script.Parent.InventoryService)
local Powers=require(script.Parent.PowerOwnershipService)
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
 if p.Powers.flame then p.Powers.flame.Mastery+=1 end
 Progress.sync(player)
end
function Progress.kill(player:Player)
 local p=Session.get(player)
 if not p then return end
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
  elseif action=="EvolveFlame" then
   local power=p.Powers.flame
   if power and power.Evolution==1 and power.Mastery>=20 and Inventory.remove(p,"solar_crystal",1) then power.Evolution=2 end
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
    if char and hum and hum.Health>0 and os.clock()-(char:GetAttribute("LastCombat") or 0)>6 then hum.Health=math.min(hum.MaxHealth,hum.Health+4) end
   end
   task.wait(1)
  end
 end)
end
return Progress

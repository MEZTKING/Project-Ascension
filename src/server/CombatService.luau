--!strict
-- PvE-only prototype. Clients send slot and key, never damage or targets.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Definitions = require(ReplicatedStorage.Shared.CombatDefinitions)
local Session = require(script.Parent.SessionService)
local Inventory = require(script.Parent.InventoryService)
local Progress = require(script.Parent.ProgressionService)
local Visuals = require(script.Parent.CombatVisuals)
local Forms=require(script.Parent.TransformationService)
local Gear=require(ReplicatedStorage.Shared.EquipmentRules)
local Combat = {}
type State = {Cooldowns:{[string]:number}, Last:number, Dash:number, Reinforced:boolean, Combo:number, ComboUntil:number}
local states: {[Player]:State} = {}
local function state(player: Player): State
 local s = states[player]
 if not s then s={Cooldowns={},Last=-math.huge,Dash=-math.huge,Reinforced=false,Combo=0,ComboUntil=0}; states[player]=s end
 return s
end
function Combat.start(enemies: Folder)
 local folder = ReplicatedStorage:WaitForChild("AscensionRemotes")
 local remote = Instance.new("RemoteEvent")
 remote.Name = "CombatAction"
 remote.Parent = folder
 remote.OnServerEvent:Connect(function(player: Player, slot: any, key: any)
  if type(slot)~="string" or type(key)~="string" then return end
  local profile = Session.get(player)
  local char = player.Character
  local root = char and char:FindFirstChild("HumanoidRootPart")
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  if not profile or not root or not root:IsA("BasePart") or not hum or hum.Health<=0 then return end
  local s = state(player)
  local now = os.clock()
  if slot=="Equip" then
   if key=="Melee" or key=="Sword" or key=="Power" then
    if char:GetAttribute("VisualSlot")~=key then Visuals.equip(char,key);char:SetAttribute("VisualSlot",key) end
   end
   return
  end
  if now-s.Last<0.08 then return end
  s.Last=now
  if slot=="Utility" then
   if key=="G" then
    if (s.Cooldowns.Form or 0)>now then return end
    s.Cooldowns.Form=now+1.5
    local id=profile.EquippedPower
    local stage=if id and profile.Powers[id] then profile.Powers[id].Evolution else 0
    local on=Forms.toggle(char,id,stage)
    if on then remote:FireAllClients("VFXForm",root.CFrame,id) end
   elseif key=="J" then s.Reinforced=not s.Reinforced; char:SetAttribute("Reinforced",s.Reinforced); Visuals.aura(char,s.Reinforced); remote:FireClient(player,"Reinforcement",s.Reinforced)
   elseif key=="Q" and now-s.Dash>=1.5 then
    s.Dash=now
    local direction = hum.MoveDirection
    if direction.Magnitude<0.1 then direction=root.CFrame.LookVector end
    local horizontal = Vector3.new(direction.X,0,direction.Z)
    if horizontal.Magnitude < 0.01 then return end
    horizontal = horizontal.Unit
    local attachment = Instance.new("Attachment")
    attachment.Name = "AscensionDashAttachment"
    attachment.Parent = root
    local velocity = Instance.new("LinearVelocity")
    velocity.Name = "AscensionDashVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
    velocity.PrimaryTangentAxis = Vector3.xAxis
    velocity.SecondaryTangentAxis = Vector3.zAxis
    velocity.PlaneVelocity = Vector2.new(horizontal.X*70,horizontal.Z*70)
    velocity.MaxForce = math.max(10000,root.AssemblyMass*4000)
    velocity.Parent = root
    Debris:AddItem(velocity,0.22)
    Debris:AddItem(attachment,0.25)
    remote:FireAllClients("VFXDash",CFrame.lookAt(root.Position,root.Position+horizontal))
    remote:FireClient(player,"Dash",1.5)
    print("[Combat] Dash accepted",player.UserId)
   end
   return
  end
  if slot=="Equip" then return end
  if (root.Position-Vector3.new(0,4,25)).Magnitude<=12 then return end
  if slot~="Melee" and slot~="Sword" and slot~="Power" then return end
  local powerId=profile.EquippedPower
  if slot=="Power" and (not powerId or not profile.Powers[powerId]) then return end
  local stage=if powerId and profile.Powers[powerId] then profile.Powers[powerId].Evolution else 1
  local groupName=slot
  if slot=="Power" then
   if powerId=="kitsune" then groupName="Kitsune"
   elseif powerId=="plasma" then groupName="Plasma"
   elseif powerId=="lightning" then groupName=if stage>=5 then "ThunderGod" elseif stage==4 then "Thunderstorm" else "Lightning"
   elseif powerId=="flame" then groupName=if stage>=5 then "Solar" elseif stage==4 then "Inferno" else "Power"
   else return end
  end
  local group=(Definitions :: any)[groupName]
  local ability = group and group[key]
  if not ability then return end
  local cooldownKey=slot..":"..key
  if (s.Cooldowns[cooldownKey] or 0)>now then return end
  s.Cooldowns[cooldownKey]=now+ability.Cooldown
  remote:FireClient(player,"Cooldown",slot,key,ability.Cooldown)
  if char:GetAttribute("VisualSlot")~=slot then Visuals.equip(char,slot);char:SetAttribute("VisualSlot",slot) end
  char:SetAttribute("LastCombat",now)
  remote:FireAllClients("VFXCast",char,root.CFrame,groupName,key,ability.Range,ability.Area==true)
  local targets = {}
  for _, model in enemies:GetChildren() do
   if not model:IsA("Model") then continue end
   local target=model.PrimaryPart
   local enemy=model:FindFirstChildOfClass("Humanoid")
   if not target or not enemy or enemy.Health<=0 then continue end
   local offset=target.Position-root.Position
   local distance=offset.Magnitude
   if distance>ability.Range then continue end
   if not ability.Area and distance>0.1 and root.CFrame.LookVector:Dot(offset.Unit)<0.15 then continue end
   local params=RaycastParams.new()
   params.FilterType=Enum.RaycastFilterType.Exclude
   params.FilterDescendantsInstances={char}
   local hit=workspace:Raycast(root.Position,offset,params)
   if hit and not hit.Instance:IsDescendantOf(model) then continue end
   table.insert(targets,{Model=model,Humanoid=enemy,Root=target,Distance=distance})
  end
  table.sort(targets,function(a,b) return a.Distance<b.Distance end)
  local count=if ability.Area then math.min(#targets,5) else math.min(#targets,1)
  for i=1,count do
   local target=targets[i]
   local damage=ability.Damage*(if s.Reinforced then 1.02 else 1)
   damage*=1+0.01*(((profile.Stats or {})[slot] or 0)+Gear.bonus(profile,slot))
   if slot=="Power" and powerId~="plasma" and stage>=2 and stage<=3 then damage*=if stage==2 then 1.15 else 1.18 end
   local before = target.Humanoid.Health
   local position = target.Root.Position
   target.Humanoid:TakeDamage(damage)
   remote:FireAllClients("VFXImpact",position,groupName,key)
   local dealt=math.max(0,before-target.Humanoid.Health)
   if dealt>0 then
    if target.Humanoid.Health>0 then
     local flash=Instance.new("Highlight");flash.FillColor=Color3.new(1,1,1);flash.FillTransparency=0.25;flash.OutlineTransparency=1;flash.DepthMode=Enum.HighlightDepthMode.Occluded;flash.Parent=target.Model;Debris:AddItem(flash,0.12)
    end
    if slot=="Power" then Progress.hit(player) end
    if ability.Knockback and target.Humanoid.Health>0 then
     local delta=target.Root.Position-root.Position
     local flat=Vector3.new(delta.X,0,delta.Z)
     if flat.Magnitude>0.1 then
      local dest=target.Root.Position+flat.Unit*math.min(8,ability.Knockback/4)
      if math.abs(dest.X)<70 and math.abs(dest.Z)<70 then target.Model:PivotTo(target.Model:GetPivot()+(dest-target.Root.Position)) end
     end
    end
    target.Model:SetAttribute("AggroUserId",player.UserId)
    target.Model:SetAttribute("StunUntil",math.max(target.Model:GetAttribute("StunUntil") or 0,now+(ability.Stun or 0)))
    if now>s.ComboUntil then s.Combo=0 end
    s.Combo+=1
    s.ComboUntil=now+2.5
    remote:FireClient(player,"Hit",dealt,s.Combo,position)
   end
   if before>0 and target.Humanoid.Health<=0 and not target.Model:GetAttribute("Rewarded") then
    target.Model:SetAttribute("Rewarded",true)
    local added, reason = Inventory.add(profile,"iron_ore",3)
    if not added then warn("Training loot rejected", player.UserId, reason) end
    Progress.kill(player)
    remote:FireClient(player,"Loot",if added then 3 else 0,profile.Gold,profile.Experience)
    print("[Training] Kill reward",player.UserId,if added then 3 else 0,"iron ore")
   end
  end
 end)
 local function bind(player: Player)
  player:GetAttributeChangedSignal("EquippedPower"):Connect(function()
   local char=player.Character
   if char and char:GetAttribute("AscensionFormId")~=player:GetAttribute("EquippedPower") then Forms.clear(char) end
  end)
  player.CharacterAdded:Connect(function(char)
   local s=state(player)
   s.Reinforced=false
   s.Combo=0
   char:SetAttribute("Reinforced",false)
   remote:FireClient(player,"Reinforcement",false)
  end)
 end
 Players.PlayerAdded:Connect(bind)
 for _,player in Players:GetPlayers() do bind(player) end
 Players.PlayerRemoving:Connect(function(player) states[player]=nil end)
end
return Combat

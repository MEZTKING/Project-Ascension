--!strict
-- PvE-only prototype. Clients send slot and key, never damage or targets.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Definitions = require(ReplicatedStorage.Shared.CombatDefinitions)
local Session = require(script.Parent.SessionService)
local Inventory = require(script.Parent.InventoryService)
local Combat = {}
type State = {Cooldowns:{[string]:number}, Last:number, Dash:number, Reinforced:boolean}
local states: {[Player]:State} = {}
local function state(player: Player): State
 local s = states[player]
 if not s then s={Cooldowns={},Last=-math.huge,Dash=-math.huge,Reinforced=false}; states[player]=s end
 return s
end
local function effect(position: Vector3, color: Color3)
 local p = Instance.new("Part")
 p.Shape = Enum.PartType.Ball
 p.Size = Vector3.new(3,3,3)
 p.Position = position
 p.Anchored = true
 p.CanCollide = false
 p.CanQuery = false
 p.CanTouch = false
 p.Material = Enum.Material.Neon
 p.Color = color
 p.Parent = workspace
 Debris:AddItem(p,0.2)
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
  if now-s.Last<0.08 then return end
  s.Last=now
  if slot=="Utility" then
   if key=="J" then s.Reinforced=not s.Reinforced; remote:FireClient(player,"Reinforcement",s.Reinforced)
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
    remote:FireClient(player,"Dash",1.5)
    print("[Combat] Dash accepted",player.UserId)
   end
   return
  end
  local group = (Definitions :: any)[slot]
  local ability = group and group[key]
  if not ability then return end
  local cooldownKey=slot..":"..key
  if (s.Cooldowns[cooldownKey] or 0)>now then return end
  s.Cooldowns[cooldownKey]=now+ability.Cooldown
  remote:FireClient(player,"Cooldown",slot,key,ability.Cooldown)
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
   local damage=math.floor(ability.Damage*(if s.Reinforced then 1.02 else 1))
   local before = target.Humanoid.Health
   local position = target.Root.Position
   target.Humanoid:TakeDamage(damage)
   effect(position,if slot=="Power" then Color3.fromRGB(255,100,30) else Color3.fromRGB(120,210,255))
   remote:FireClient(player,"Hit",damage)
   if before>0 and target.Humanoid.Health<=0 and not target.Model:GetAttribute("Rewarded") then
    target.Model:SetAttribute("Rewarded",true)
    local added, reason = Inventory.add(profile,"iron_ore",3)
    if not added then warn("Training loot rejected", player.UserId, reason) end
    profile.Gold+=10
    profile.Experience+=20
    remote:FireClient(player,"Loot",if added then 3 else 0,profile.Gold,profile.Experience)
    print("[Training] Kill reward",player.UserId,if added then 3 else 0,"iron ore")
   end
  end
 end)
 Players.PlayerRemoving:Connect(function(player) states[player]=nil end)
end
return Combat

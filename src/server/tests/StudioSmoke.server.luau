--!strict
-- Explicit opt-in before Play. Never grant fixtures in a persistent session.
local server = script.Parent.Parent
if not game:GetService("RunService"):IsStudio() or script:GetAttribute("RunSmoke") ~= true then return end
assert(server.SessionService:GetAttribute("EnableDevelopmentPersistence") ~= true, "Disable persistence for smoke tests")
local Players = game:GetService("Players")
local Session = require(server.SessionService)
local Inventory = require(server.InventoryService)
local Progress = require(server.ProgressionService)
require(script.Parent.InventorySpec)()
require(script.Parent.ProfileValidatorSpec)()
local remotes = game:GetService("ReplicatedStorage"):WaitForChild("AscensionRemotes",10)
assert(remotes and remotes:WaitForChild("CombatAction",10) and remotes:FindFirstChild("GetInventory") and remotes:FindFirstChild("ProgressionAction"))
local deadline = os.clock()+30
repeat task.wait(.1) until #Players:GetPlayers()>0 or os.clock()>deadline
local player = assert(Players:GetPlayers()[1],"Player failed to join")
-- Capture spawn before session readiness can let a moving tester leave the plaza.
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart",5)
assert(root and root:IsA("BasePart"),"Missing spawn root")
-- CharacterAdded can precede placement. Inspect the first simulated position.
local placementDeadline=os.clock()+5
repeat
 game:GetService("RunService").PostSimulation:Wait()
until character:IsDescendantOf(workspace) or os.clock()>placementDeadline
assert(character:IsDescendantOf(workspace),"Character never entered Workspace")
local spawnPosition=root.Position
assert((spawnPosition-Vector3.new(0,4,25)).Magnitude<12,"Expected safe spawn, observed "..tostring(spawnPosition))
repeat task.wait(.1) until player:GetAttribute("EquippedPower") or os.clock()>deadline
local p = assert(Session.get(player),"No temporary session")
assert(p.Powers.flame and p.EquippedPower=="flame" and not p.Inventory.flame)
local village = workspace.AscensionTraining.Village
assert(village:FindFirstChild("Sea") and village:FindFirstChild("PilgrimWay") and village:FindFirstChild("SpiritCore"))
-- Check that the modeled shoreline has walkable server support, including corners.
local params = RaycastParams.new()
params.RespectCanCollide = true
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={workspace.AscensionTraining}
for _,x in {-23,23} do
 local room=village:FindFirstChild(if x<0 then "TeaRoom" else "DyeRoom")
 assert(room and room:FindFirstChild("VillageTalk",true),"Missing shopkeeper interaction")
 for _,offset in {-1,0,1} do
  for _,height in {2.6,4.9,7.3} do
   local hit=workspace:Raycast(Vector3.new(x+offset,height,25),Vector3.new(0,0,9),params)
   assert(not hit,"Shop entrance obstructed at "..x)
  end
 end
 local floor=workspace:Raycast(Vector3.new(x,5,32),Vector3.new(0,-4,0),params)
 assert(floor and floor.Instance.Name=="Foundation","Missing shop floor")
end
for _,x in {-22,0,22} do
 for z=42,54 do
  local hit=workspace:Raycast(Vector3.new(x,6,z),-Vector3.yAxis*6,params)
  local shrineLanding=x==0 and z==54
  local expected=if shrineLanding then "AltarStep" else "BridgeDeck"
  assert(hit and hit.Instance.Name==expected,"Missing crossing at "..x..", "..z)
 end
 for _,rock in village:GetChildren() do
  if rock.Name=="Outcrop" and rock:IsA("BasePart") then
   local radius=rock.Size.Magnitude*.57
   assert(math.abs(rock.Position.X-x)>4+radius or math.abs(rock.Position.Z-48)>6.5+radius,"Bridge buried by rock")
  end
 end
end
local trail=require(game.ReplicatedStorage.Shared.CapeTrail)
for i=1,#trail-1 do
 local a,b=trail[i],trail[i+1]
 local across=(b-a).Unit:Cross(Vector3.yAxis)
 for _,offset in {-1.8,0,1.8} do
  for sample=0,8 do
   local point=a:Lerp(b,sample/8)+across*offset
   local floor=workspace:Raycast(point+Vector3.yAxis*6,-Vector3.yAxis*7,params)
   assert(floor and math.abs(floor.Position.Y-1)<.16,"Cape trail obstruction or gap at "..tostring(point))
  end
 end
end
for _,z in {-3,0,3} do
 local previous=1
 for i=-1,13 do
  local hit=workspace:Raycast(Vector3.new(83.6+i*1.2,6,z),-Vector3.yAxis*14,params)
  assert(hit and math.abs(hit.Position.Y-previous)<.51,"East coast gap at "..i)
  if i>=0 and i<=12 then
   assert(hit.Instance.Name=="CapeStep" and math.abs(hit.Position.Y-(1-(i+1)*.45))<.01,"Cape surface mismatch")
  end
  previous=hit.Position.Y
 end
end
-- East beach lanes between the talus and the wet sand.
for _,x in {102.5,103.5,104.5} do
 for z=-18,18 do
  local hit=workspace:Raycast(Vector3.new(x,5,z),-Vector3.yAxis*12,params)
  assert(hit and hit.Instance.Name=="SandShelf","Beach lane blocked at "..x..", "..z)
 end
end
for i=0,383 do
 local a = i*math.pi/192
 local direction = Vector3.new(math.cos(a),0,math.sin(a))
 local major = math.max(math.abs(direction.X),math.abs(direction.Z))
 local lateral = math.min(math.abs(direction.X),math.abs(direction.Z))/major
 local radius = 102+9*math.cos(lateral*2.7)+1.4*math.sin(11*a)+.85*math.cos(21*a)-5.8*lateral^12
 radius+=3.8*math.max(0,(direction.X-.91)/.09)^2
 for distance=5,25,2 do
  local origin = direction*((radius-distance)/major)+Vector3.yAxis*10
  assert(workspace:Raycast(origin,-Vector3.yAxis*18,params), "Shore gap at "..tostring(origin))
 end
end
local enemies = workspace.AscensionTraining.Enemies:GetChildren()
assert(#enemies==5,"Expected five golems")
for _,model in enemies do
 assert(model:IsA("Model") and model:GetPivot().LookVector.Z > .99,"Golem facing away from spawn")
end
if script:GetAttribute("SeedArchive")==true then
 for _,id in {"lightning","iron_ore","solar_crystal","training_sword","spirit_fragment","fusion_stone","solar_ring"} do
  assert(Inventory.add(p,id,if id=="iron_ore" then 9 else 1))
 end
 p.Gold = 1250
 Progress.sync(player)
end
print("[Smoke] PASS", "SeedArchive", script:GetAttribute("SeedArchive")==true)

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
repeat task.wait(.1) until player:GetAttribute("EquippedPower") or os.clock()>deadline
local p = assert(Session.get(player),"No temporary session")
assert(p.Powers.flame and p.EquippedPower=="flame" and not p.Inventory.flame)
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart",5)
assert(root and root:IsA("BasePart") and (root.Position-Vector3.new(0,4,25)).Magnitude<12,"Expected safe spawn")
local village = workspace.AscensionTraining.Village
assert(village:FindFirstChild("Sea") and village:FindFirstChild("PilgrimWay") and village:FindFirstChild("SpiritCore"))
-- Check that the modeled shoreline has walkable server support, including corners.
local params = RaycastParams.new()
params.RespectCanCollide = true
for i=0,383 do
 local a = i*math.pi/192
 local direction = Vector3.new(math.cos(a),0,math.sin(a))
 local major = math.max(math.abs(direction.X),math.abs(direction.Z))
 local lateral = math.min(math.abs(direction.X),math.abs(direction.Z))/major
 local radius = 102+9*math.cos(lateral*2.7)+1.4*math.sin(11*a)+.85*math.cos(21*a)-5.8*lateral^12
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

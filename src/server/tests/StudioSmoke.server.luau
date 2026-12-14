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

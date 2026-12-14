--!strict
local Workspace = game:GetService("Workspace")
local World = {}
function World.start(): Folder
 local folder = Instance.new("Folder")
 folder.Name = "AscensionTraining"
 folder.Parent = Workspace
 local floor = Instance.new("Part")
 floor.Name = "Arena"
 floor.Size = Vector3.new(160,2,160)
 floor.Position = Vector3.new(0,0,0)
 floor.Anchored = true
 floor.Color = Color3.fromRGB(55,65,75)
 floor.Parent = folder
 local spawn = Instance.new("SpawnLocation")
 spawn.Size = Vector3.new(8,1,8)
 spawn.Position = Vector3.new(0,2,25)
 spawn.Anchored = true
 spawn.Neutral = true
 spawn.Parent = folder
 local enemies = Instance.new("Folder")
 enemies.Name = "Enemies"
 enemies.Parent = folder
 local function createDummy(position: Vector3)
  local model = Instance.new("Model")
  model.Name = "Training Golem"
  local root = Instance.new("Part")
  root.Name = "HumanoidRootPart"
  root.Size = Vector3.new(3,5,3)
  root.Position = position
  root.Anchored = true
  root.Color = Color3.fromRGB(125,100,85)
  root.Parent = model
  local head = Instance.new("Part")
  head.Name = "Head"
  head.Size = Vector3.new(2,2,2)
  head.Position = position + Vector3.new(0,3.5,0)
  head.Anchored = true
  head.Color = root.Color
  head.Parent = model
  local hum = Instance.new("Humanoid")
  hum.RequiresNeck = false
  hum.MaxHealth = 200
  hum.Health = 200
  hum.Parent = model
  model.PrimaryPart = root
  model.Parent = enemies
  hum.Died:Connect(function()
   task.delay(3,function()
    model:Destroy()
    if enemies.Parent then createDummy(position) end
   end)
  end)
 end
 for i=-2,2 do createDummy(Vector3.new(i*12,4,-10)) end
 return enemies
end
return World

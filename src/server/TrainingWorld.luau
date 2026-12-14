--!strict
local Workspace = game:GetService("Workspace")
local World = {}
function World.start(): Folder
 local folder = Workspace:WaitForChild("AscensionTraining") :: Folder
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
  hum.BreakJointsOnDeath = false
  hum.MaxHealth = 200
  hum.Health = 200
  hum.Parent = model
  model.PrimaryPart = root
  model.Parent = enemies
  hum.Died:Connect(function()
   for _, part in model:GetDescendants() do
    if part:IsA("BasePart") then part.Transparency=1; part.CanCollide=false; part.CanQuery=false end
   end
   hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
   task.delay(10,function()
    model:Destroy()
    if enemies.Parent then createDummy(position) end
   end)
  end)
 end
 for i=-2,2 do createDummy(Vector3.new(i*12,4,-10)) end
 return enemies
end
return World

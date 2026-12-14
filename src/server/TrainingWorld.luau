--!strict
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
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
  task.spawn(function()
   local nextAttack=0
   while model.Parent and hum.Health>0 do
    task.wait(0.1)
    if not model.Parent or hum.Health<=0 then break end
    if os.clock()<(model:GetAttribute("StunUntil") or 0) then continue end
    local id=model:GetAttribute("AggroUserId")
    local player=if type(id)=="number" then Players:GetPlayerByUserId(id) else nil
    local char=player and player.Character
    local target=char and char:FindFirstChild("HumanoidRootPart")
    local victim=char and char:FindFirstChildOfClass("Humanoid")
    local goal=position
    if target and target:IsA("BasePart") and victim and victim.Health>0 and (target.Position-position).Magnitude<45 then
     goal=Vector3.new(target.Position.X,position.Y,target.Position.Z)
     if (target.Position-root.Position).Magnitude<6 then
      if os.clock()>=nextAttack then
       nextAttack=os.clock()+1.5
       victim:TakeDamage(if char:GetAttribute("Reinforced") then 7.76 else 8)
      end
      continue
     end
    else
     model:SetAttribute("AggroUserId",nil)
    end
    local delta=goal-root.Position
    if delta.Magnitude>0.2 then
     local step=delta.Unit*math.min(0.7,delta.Magnitude)
     model:PivotTo(model:GetPivot()+step)
    end
   end
  end)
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

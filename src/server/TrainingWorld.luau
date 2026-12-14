--!strict
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Art=require(game:GetService("ReplicatedStorage").Shared.ArtDirection)
local World = {}
local Debris=game:GetService("Debris")
function World.start(): Folder
 local folder = Workspace:WaitForChild("AscensionTraining") :: Folder
 local arena=folder:FindFirstChild("Arena")
 if arena and arena:IsA("BasePart") then Art.apply(arena,"Grass") end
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
  Art.apply(root,"Golem")
  root.Parent = model
  local head = Instance.new("Part")
  head.Name = "Head"
  head.Size = Vector3.new(2,2,2)
  head.Position = position + Vector3.new(0,3.5,0)
  head.Anchored = true
  Art.apply(head,"Golem")
  head.Parent = model
  local arms:{Part}={}
  for _,x in {-2.1,2.1} do
   local arm=Instance.new("Part");arm.Size=Vector3.new(1.2,3.5,1.4);arm.Position=position+Vector3.new(x,0,0);arm.Anchored=true;arm.CanCollide=false;Art.apply(arm,"Golem");arm.Parent=model;table.insert(arms,arm)
  end
  local function detail(name:string,offset:Vector3,size:Vector3,key:string)
   local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=position+offset;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;Art.apply(p,key);p.Parent=model
  end
  detail("Core",Vector3.new(0,0.5,-1.56),Vector3.new(1.1,1.1,0.2),"Spirit")
  for _,x in {-0.45,0.45} do detail("Eye",Vector3.new(x,3.6,-1.03),Vector3.new(0.35,0.2,0.12),"Spirit") end
  for _,x in {-0.9,0.9} do detail("Foot",Vector3.new(x,-2.3,-0.2),Vector3.new(1.3,0.9,2),"Stone") end
  local hum = Instance.new("Humanoid")
  hum.RequiresNeck = false
  hum.BreakJointsOnDeath = false
  hum.MaxHealth = 120
  hum.Health = 120
  hum.Parent = model
  model.PrimaryPart = root
  model:PivotTo(root.CFrame * CFrame.Angles(0, math.pi, 0))
  model.Parent = enemies
  task.spawn(function()
   local nextAttack=0
   local windup=0
   while model.Parent and hum.Health>0 do
    task.wait(0.1)
    if not model.Parent or hum.Health<=0 then break end
    for i,arm in arms do arm.CFrame=root.CFrame*CFrame.new(if i==1 then -2.1 else 2.1,0,0) end
    if os.clock()<(model:GetAttribute("StunUntil") or 0) then windup=0; continue end
    local id=model:GetAttribute("AggroUserId")
    local player=if type(id)=="number" then Players:GetPlayerByUserId(id) else nil
    local char=player and player.Character
    local target=char and char:FindFirstChild("HumanoidRootPart")
    local victim=char and char:FindFirstChildOfClass("Humanoid")
    local goal=position
    if target and target:IsA("BasePart") and victim and victim.Health>0 and (target.Position-position).Magnitude<45 and (target.Position-Vector3.new(0,4,25)).Magnitude>12 then
     goal=Vector3.new(target.Position.X,position.Y,target.Position.Z)
     if (target.Position-root.Position).Magnitude<6 then
      local flat=Vector3.new(target.Position.X,root.Position.Y,target.Position.Z)
      if (flat-root.Position).Magnitude>0.1 then model:PivotTo(CFrame.lookAt(root.Position,flat)) end
      if windup>0 then
       for i,arm in arms do arm.CFrame=root.CFrame*CFrame.new(if i==1 then -2.1 else 2.1,0,0)*CFrame.Angles(-1.3,0,0) end
      end
      if windup>0 and os.clock()>=windup then
       windup=0; nextAttack=os.clock()+1.5
       victim:TakeDamage(if char:GetAttribute("Reinforced") then 4.85 else 5)
       char:SetAttribute("LastCombat",os.clock())
      elseif windup==0 and os.clock()>=nextAttack then
       windup=os.clock()+0.55
       local warning=Instance.new("Highlight");warning.FillColor=Color3.fromRGB(255,60,30);warning.Parent=model;Debris:AddItem(warning,0.55)
      end
      continue
     end
    else
     model:SetAttribute("AggroUserId",nil)
    end
    windup=0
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

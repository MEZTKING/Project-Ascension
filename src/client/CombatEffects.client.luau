--!strict
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Run=game:GetService("RunService")
local remote=RS:WaitForChild("AscensionRemotes"):WaitForChild("CombatAction") :: RemoteEvent
local folder=Instance.new("Folder");folder.Name="LocalCombatEffects";folder.Parent=workspace
local palette={Power=Color3.fromRGB(255,95,20),Inferno=Color3.fromRGB(255,45,20),Solar=Color3.fromRGB(255,220,70),Lightning=Color3.fromRGB(90,180,255),Thunderstorm=Color3.fromRGB(100,120,255),ThunderGod=Color3.fromRGB(180,220,255),Plasma=Color3.fromRGB(205,75,255),Kitsune=Color3.fromRGB(80,255,220),Sword=Color3.fromRGB(160,220,255),Melee=Color3.fromRGB(255,220,160)}
local rng=Random.new()
local function part(cf:CFrame,size:Vector3,color:Color3,shape:Enum.PartType):Part
 local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Material=Enum.Material.Neon;p.Color=color;p.Shape=shape;p.Size=size;p.CFrame=cf;p.Parent=folder;Debris:AddItem(p,1.5);return p
end
local function fade(p:Part,duration:number,goal:any)
 goal.Transparency=1;Tween:Create(p,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goal):Play();Debris:AddItem(p,duration+0.05)
end
local function ring(pos:Vector3,color:Color3,radius:number)
 for i=0,11 do
  local a=i*math.pi/6
  local direction=Vector3.new(math.cos(a),0,math.sin(a))
  local p=part(CFrame.lookAt(pos+direction*2,pos+direction*3),Vector3.new(0.25,0.2,2),color,Enum.PartType.Block)
  fade(p,0.35,{Position=pos+direction*radius,Size=Vector3.new(0.1,0.1,3)})
 end
end
local function sparks(pos:Vector3,color:Color3,count:number)
 for i=1,count do
  local d=Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(0.1,1),rng:NextNumber(-1,1)).Unit
  local p=part(CFrame.lookAt(pos,pos+d),Vector3.new(0.13,0.13,1.1),color,Enum.PartType.Block)
  fade(p,0.3,{Position=pos+d*rng:NextNumber(3,8)})
 end
end
local function bolt(a:Vector3,b:Vector3,color:Color3)
 local last=a
 for i=1,7 do
  local nextPos=a:Lerp(b,i/7)
  if i<7 then nextPos+=Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1)) end
  local p=part(CFrame.lookAt((last+nextPos)/2,nextPos),Vector3.new(0.25,0.25,math.max(0.1,(nextPos-last).Magnitude)),color,Enum.PartType.Block)
  fade(p,0.18,{});last=nextPos
 end
end
local shake=0
local reduced=false
local gui=Instance.new("ScreenGui");gui.Name="CombatSettings";gui.ResetOnSpawn=false;gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local toggle=Instance.new("TextButton");toggle.Size=UDim2.fromOffset(145,30);toggle.Position=UDim2.new(1,-155,0,10);toggle.Text="Reduced effects: OFF";toggle.Parent=gui;require(RS:WaitForChild("Shared"):WaitForChild("UITheme")).button(toggle)
toggle.Activated:Connect(function() reduced=not reduced;Players.LocalPlayer:SetAttribute("ReducedEffects",reduced);toggle.Text="Reduced effects: "..(if reduced then "ON" else "OFF");shake=0 end)
Run:BindToRenderStep("AscensionImpact",Enum.RenderPriority.Camera.Value+1,function(dt)
 shake=math.max(0,shake-dt*3)
 local camera=workspace.CurrentCamera
 if camera and not reduced and shake>0 then camera.CFrame*=CFrame.new(rng:NextNumber(-1,1)*shake*0.25,rng:NextNumber(-1,1)*shake*0.25,0) end
end)
local function particles(pos:Vector3,color:Color3,count:number)
 if reduced then return end
 local anchor=part(CFrame.new(pos),Vector3.one*0.1,color,Enum.PartType.Ball);anchor.Transparency=1
 local emitter=Instance.new("ParticleEmitter");emitter.Enabled=false;emitter.Color=ColorSequence.new(color);emitter.LightEmission=0.8;emitter.Lifetime=NumberRange.new(0.2,0.55);emitter.Speed=NumberRange.new(5,16);emitter.SpreadAngle=Vector2.new(180,180);emitter.Size=NumberSequence.new(0.6,0);emitter.Parent=anchor;emitter:Emit(count)
end
local poses:{[Model]:{Start:number,Slot:string,Key:string}}={}
Run.PreSimulation:Connect(function()
 for char,data in pairs(poses) do
  local t=(os.clock()-data.Start)/0.32
  if t>=1 or not char.Parent then
   for _,joint in char:GetDescendants() do
    if joint:IsA("Motor6D") and (joint.Name=="RightShoulder" or joint.Name=="Right Shoulder" or joint.Name=="LeftShoulder" or joint.Name=="Left Shoulder" or joint.Name=="Waist" or joint.Name=="RootJoint") then joint.Transform=CFrame.identity end
   end
   poses[char]=nil;continue
  end
  local w=math.sin(t*math.pi)
  for _,joint in char:GetDescendants() do
   if not joint:IsA("Motor6D") then continue end
   local n=joint.Name
   if n=="RightShoulder" or n=="Right Shoulder" then
    joint.Transform=CFrame.Angles(-w*(if data.Key=="V" then 2.5 else 1.5),0,w*(if data.Slot=="Sword" then 1.3 else 0.3))
   elseif n=="LeftShoulder" or n=="Left Shoulder" then
    joint.Transform=CFrame.Angles(-w*(if data.Slot=="Power" then 1.3 else 0.4),0,-w*0.25)
   elseif n=="Waist" or n=="RootJoint" then joint.Transform=CFrame.Angles(w*0.12,w*0.45,0) end
  end
 end
end)
remote.OnClientEvent:Connect(function(kind,a,b,c,d,e,f)
 if kind=="VFXCast" then
  local char=a;local cf=b;local group=c;local key=d;local range=e;local area=f
  if typeof(cf)~="CFrame" then return end
  local localRoot=Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
  if localRoot and localRoot:IsA("BasePart") and (localRoot.Position-cf.Position).Magnitude>150 then return end
  local color=palette[group] or Color3.new(1,1,1)
  if typeof(char)=="Instance" and char:IsA("Model") then poses[char]={Start=os.clock(),Slot=group,Key=key} end
  local pos=cf.Position+cf.LookVector*3
  local finish=cf.Position+cf.LookVector*math.min(range,35)
  if key=="V" and not reduced then
   ring(cf.Position-Vector3.new(0,2,0),color,12);particles(pos,color,24)
   if char==Players.LocalPlayer.Character then shake=0.65 end
  end
  if group=="Sword" then
   for i=1,7 do
    local angle=(i-4)*0.35
    local p=part(cf*CFrame.Angles(0,angle,0)*CFrame.new(0,0,-4),Vector3.new(0.3,0.4,4),color,Enum.PartType.Block)
    fade(p,0.25,{Size=Vector3.new(0.1,0.2,7)})
   end
  elseif group=="Melee" then sparks(pos,color,6)
  elseif group=="Kitsune" then
   for i=1,3 do
    local p=part(CFrame.new(pos+cf.RightVector*(i-2)*2),Vector3.one*1.4,color,Enum.PartType.Ball)
    fade(p,0.35,{Position=finish+cf.RightVector*(i-2)*3,Size=Vector3.one*3})
   end
   if area then ring(cf.Position,color,range) end
  elseif group=="Plasma" and not area then
   bolt(pos,finish,color);particles(pos,color,12)
  elseif area then
   ring(cf.Position-Vector3.new(0,2,0),color,math.min(range,22))
   local p=part(CFrame.new(cf.Position),Vector3.new(2,2,2),color,Enum.PartType.Ball);p.Transparency=0.4
   fade(p,0.4,{Size=Vector3.one*math.min(range,18)})
  elseif group=="Lightning" or group=="Thunderstorm" or group=="ThunderGod" then bolt(pos,finish,color)
  else
   local p=part(CFrame.new(pos),Vector3.one*(if key=="V" then 5 else 2),color,Enum.PartType.Ball)
   fade(p,0.28,{Position=finish,Size=p.Size*1.6})
  end
 elseif kind=="VFXImpact" then
  if typeof(a)~="Vector3" then return end
  local root=Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
  if root and root:IsA("BasePart") and (root.Position-a).Magnitude>150 then return end
  local color=palette[b] or Color3.new(1,1,1)
  sparks(a,color,if reduced then 2 elseif c=="V" then 12 else 5)
  particles(a,color,if c=="V" then 22 else 8)
  if root and root:IsA("BasePart") and (root.Position-a).Magnitude<18 and not reduced then shake=math.max(shake,if c=="V" then 0.6 else 0.18) end
  local p=part(CFrame.new(a),Vector3.one,color,Enum.PartType.Ball);p.Transparency=0.2
  fade(p,0.25,{Size=Vector3.one*(if c=="V" then 10 else 4)})
 elseif kind=="VFXForm" and typeof(a)=="CFrame" then
  local root=Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
  if root and root:IsA("BasePart") and (root.Position-a.Position).Magnitude>150 then return end
  local color=palette[if b=="kitsune" then "Kitsune" elseif b=="plasma" then "Plasma" elseif b=="flame" then "Solar" else "ThunderGod"]
  ring(a.Position-Vector3.new(0,2,0),color,10);particles(a.Position,color,32)
  local p=part(a,Vector3.one*2,color,Enum.PartType.Ball);p.Transparency=0.5;fade(p,0.65,{Size=Vector3.one*12})
 elseif kind=="VFXDash" and typeof(a)=="CFrame" then
  local root=Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
  if root and root:IsA("BasePart") and (root.Position-a.Position).Magnitude>150 then return end
  for i=1,5 do
   local p=part(a*CFrame.new(rng:NextNumber(-2,2),rng:NextNumber(-1,1),i),Vector3.new(0.12,0.12,5),Color3.fromRGB(190,220,255),Enum.PartType.Block)
   fade(p,0.22,{Position=p.Position+a.LookVector*8})
  end
 end
end)

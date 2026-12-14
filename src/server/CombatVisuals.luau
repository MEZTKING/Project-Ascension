--!strict
local Debris=game:GetService("Debris")
local Tween=game:GetService("TweenService")
local Art=require(game:GetService("ReplicatedStorage").Shared.ArtDirection)
local Visuals={}
function Visuals.equip(char:Model,slot:string)
 local old=char:FindFirstChild("AscensionSword")
 if old then old:Destroy() end
 if slot~="Sword" then return end
 local hand=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
 if not hand or not hand:IsA("BasePart") then return end
 local blade=Instance.new("Part")
 blade.Name="AscensionSword"
 blade.Size=Vector3.new(0.18,3.6,0.62)
 blade.Material=Enum.Material.Metal
 blade.Color=Color3.fromRGB(180,195,220)
 blade.CanCollide=false
 blade.CanTouch=false
 blade.CanQuery=false
 blade.Massless=true
 blade.CFrame=hand.CFrame*CFrame.new(0,-2.35,0)
 blade.Parent=char
 local function detail(name:string,size:Vector3,offset:Vector3,color:Color3,angle:number?,wedge:boolean?)
  local p=if wedge then Instance.new("WedgePart") else Instance.new("Part");p.Name=name;p.Size=size;p.Color=color;p.Material=Enum.Material.Metal;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CFrame=blade.CFrame*CFrame.new(offset)*CFrame.Angles(0,0,angle or 0);p.Parent=blade
  local w=Instance.new("WeldConstraint");w.Part0=blade;w.Part1=p;w.Parent=p
 end
 detail("Guard",Vector3.new(1.3,0.2,0.65),Vector3.new(0,1.8,0),Color3.fromRGB(190,145,55))
 detail("Grip",Vector3.new(0.35,0.9,0.35),Vector3.new(0,2.3,0),Color3.fromRGB(35,35,45))
 detail("Pommel",Vector3.new(.45,.22,.45),Vector3.new(0,2.85,0),Color3.fromRGB(190,151,83))
 detail("Point",Vector3.new(.18,.65,.62),Vector3.new(0,-2.1,0),Color3.fromRGB(205,215,225),math.pi,true)
 for _,x in {-.105,.105} do
  detail("Fuller",Vector3.new(.035,2.9,.13),Vector3.new(x,0,0),Color3.fromRGB(65,90,105))
 end
 for i=0,4 do detail("GripBand",Vector3.new(.37,.055,.37),Vector3.new(0,1.95+i*.17,0),Color3.fromRGB(190,151,83)) end
 Art.apply(blade,"Steel")
 local a=Instance.new("Attachment");a.Position=Vector3.new(0,-2,0);a.Parent=blade
 local b=Instance.new("Attachment");b.Position=Vector3.new(0,1.5,0);b.Parent=blade
 local trail=Instance.new("Trail");trail.Attachment0=a;trail.Attachment1=b;trail.Lifetime=0.12;trail.Color=ColorSequence.new(Color3.fromRGB(150,220,255));trail.Transparency=NumberSequence.new(0.3,1);trail.Parent=blade
 local weld=Instance.new("WeldConstraint")
 weld.Part0=hand
 weld.Part1=blade
 weld.Parent=blade
end
function Visuals.cast(root:BasePart,slot:string,key:string,powerId:string?)
 local p=Instance.new("Part")
 p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
 p.Material=Enum.Material.Neon
 p.Color=if slot=="Power" then (if powerId=="lightning" then Color3.fromRGB(90,180,255) else Color3.fromRGB(255,95,20)) elseif slot=="Sword" then Color3.fromRGB(110,200,255) else Color3.fromRGB(255,220,150)
 p.Shape=if slot=="Power" then Enum.PartType.Ball else Enum.PartType.Block
 p.Size=if slot=="Sword" then Vector3.new(5,0.3,1) else Vector3.new(2,2,2)
 p.CFrame=root.CFrame*CFrame.new(0,0,-3)
 p.Parent=workspace
 local distance=if slot=="Power" then 15 else 4
 Tween:Create(p,TweenInfo.new(0.25),{CFrame=p.CFrame*CFrame.new(0,0,-distance),Transparency=1,Size=p.Size*2}):Play()
 Debris:AddItem(p,0.3)
end
function Visuals.aura(char:Model,on:boolean)
 local old=char:FindFirstChild("AscensionAura")
 if old then old:Destroy() end
 if not on then return end
 local h=Instance.new("Highlight")
 h.Name="AscensionAura"
 h.FillColor=Color3.fromRGB(40,40,65)
 h.FillTransparency=0.65
 h.OutlineColor=Color3.fromRGB(160,150,255)
 h.DepthMode=Enum.HighlightDepthMode.Occluded
 h.Parent=char
 local root=char:FindFirstChild("HumanoidRootPart")
 if root and root:IsA("BasePart") then
  local light=Instance.new("PointLight");light.Color=Color3.fromRGB(150,120,255);light.Range=8;light.Brightness=0.6;light.Parent=root
  h.Destroying:Connect(function() light:Destroy() end)
 end
end
return Visuals

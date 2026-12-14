--!strict
local Debris=game:GetService("Debris")
local Tween=game:GetService("TweenService")
local Visuals={}
function Visuals.equip(char:Model,slot:string)
 local old=char:FindFirstChild("AscensionSword")
 if old then old:Destroy() end
 if slot~="Sword" then return end
 local hand=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
 if not hand or not hand:IsA("BasePart") then return end
 local blade=Instance.new("Part")
 blade.Name="AscensionSword"
 blade.Size=Vector3.new(0.25,4,0.5)
 blade.Material=Enum.Material.Metal
 blade.Color=Color3.fromRGB(180,195,220)
 blade.CanCollide=false
 blade.CanTouch=false
 blade.CanQuery=false
 blade.Massless=true
 blade.CFrame=hand.CFrame*CFrame.new(0,-2,0)
 blade.Parent=char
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
end
return Visuals

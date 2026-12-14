--!strict
local Environment={}
function Environment.start()
 local parent=workspace:WaitForChild("AscensionTraining")
 local folder=Instance.new("Folder");folder.Name="Village";folder.Parent=parent
 local function part(name:string,size:Vector3,pos:Vector3,color:Color3,material:Enum.Material,collide:boolean):Part
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=collide;p.CanQuery=collide;p.TopSurface=Enum.SurfaceType.Smooth;p.Parent=folder;return p
 end
 local wood=Color3.fromRGB(105,72,45)
 local stone=Color3.fromRGB(155,150,135)
 part("VillagePath",Vector3.new(9,0.2,45),Vector3.new(0,1.1,37),stone,Enum.Material.Cobblestone,false)
 for _,x in {-23,23} do
  part("House",Vector3.new(12,9,12),Vector3.new(x,5.5,35),wood,Enum.Material.WoodPlanks,true)
  part("Roof",Vector3.new(14,2,14),Vector3.new(x,11,35),Color3.fromRGB(65,48,42),Enum.Material.WoodPlanks,true)
  part("Door",Vector3.new(3,5,0.3),Vector3.new(x,3.5,28.85),Color3.fromRGB(50,35,25),Enum.Material.Wood,false)
 end
 for _,x in {-62,-45,45,62} do
  for _,z in {-55,5,60} do
   part("Trunk",Vector3.new(2,8,2),Vector3.new(x,5,z),wood,Enum.Material.Wood,true)
   local crown=part("Canopy",Vector3.new(10,9,10),Vector3.new(x,12,z),Color3.fromRGB(47,105,56),Enum.Material.Grass,false);crown.Shape=Enum.PartType.Ball
  end
 end
 local altar=part("SpiritShrine",Vector3.new(8,3,6),Vector3.new(0,2.5,60),Color3.fromRGB(130,100,180),Enum.Material.Slate,true)
 local prompt=Instance.new("BillboardGui");prompt.Size=UDim2.fromOffset(220,60);prompt.StudsOffset=Vector3.new(0,4,0);prompt.AlwaysOnTop=true;prompt.Parent=altar
 local hint=Instance.new("TextLabel");hint.Size=UDim2.fromScale(1,1);hint.BackgroundTransparency=1;hint.Text="Spirit Shrine | Kitsune\nUse Build / Powers nearby";hint.TextColor3=Color3.new(1,1,1);hint.TextScaled=true;hint.Parent=prompt
 local safe=part("SafeZone",Vector3.new(0.15,24,24),Vector3.new(0,1.2,25),Color3.fromRGB(90,200,130),Enum.Material.Neon,false)
 safe.Shape=Enum.PartType.Cylinder;safe.CFrame=CFrame.new(safe.Position)*CFrame.Angles(0,0,math.pi/2);safe.Transparency=0.8
 local sign=part("TrainingSign",Vector3.new(6,3,0.4),Vector3.new(9,4,25),wood,Enum.Material.Wood,false)
 local gui=Instance.new("BillboardGui");gui.Size=UDim2.fromOffset(180,55);gui.AlwaysOnTop=true;gui.Parent=sign
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="VERDANT VILLAGE\nSafe zone";label.TextColor3=Color3.new(1,1,1);label.TextStrokeTransparency=0.3;label.TextScaled=true;label.Parent=gui
end
return Environment

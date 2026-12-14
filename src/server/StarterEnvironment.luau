--!strict
local Art=require(game:GetService("ReplicatedStorage").Shared.ArtDirection)
local Environment={}
function Environment.start()
 local parent=workspace:WaitForChild("AscensionTraining")
 local folder=Instance.new("Folder");folder.Name="Village";folder.Parent=parent
 local function part(name:string,size:Vector3,pos:Vector3,color:Color3,material:Enum.Material,collide:boolean):Part
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=collide;p.CanQuery=collide;p.TopSurface=Enum.SurfaceType.Smooth;p.Parent=folder;return p
 end
 local function styled(name:string,size:Vector3,pos:Vector3,key:string,collide:boolean):Part
  local p=part(name,size,pos,Color3.new(1,1,1),Enum.Material.SmoothPlastic,collide);Art.apply(p,key);return p
 end
 local wood=Color3.fromRGB(105,72,45)
 local stone=Color3.fromRGB(155,150,135)
 part("VillagePath",Vector3.new(9,0.2,45),Vector3.new(0,1.1,37),stone,Enum.Material.Cobblestone,false)
 for _,x in {-23,23} do
  styled("Foundation",Vector3.new(13,1,13),Vector3.new(x,1.5,35),"Stone",true)
  styled("House",Vector3.new(12,8,12),Vector3.new(x,6,35),"Plaster",true)
  for _,dx in {-5.8,5.8} do
   for _,dz in {-5.8,5.8} do styled("CornerBeam",Vector3.new(0.65,8.5,0.65),Vector3.new(x+dx,6,dz+35),"Timber",false) end
  end
  for _,side in {-1,1} do
   local roof=styled("RoofSlope",Vector3.new(8.3,0.65,14),Vector3.new(x+side*3.5,11.6,35),"Roof",true)
   roof.CFrame*=CFrame.Angles(0,0,-side*math.rad(28))
   for j=0,5 do
    local seam=styled("RoofSeam",Vector3.new(8.4,0.12,0.16),roof.Position,"Timber",false)
    seam.CFrame=roof.CFrame*CFrame.new(0,0.39,-6+j*2.4)
   end
  end
  styled("Ridge",Vector3.new(0.8,0.8,14.4),Vector3.new(x,13.4,35),"Timber",false)
  styled("Door",Vector3.new(3,5,0.3),Vector3.new(x,4.5,28.85),"Timber",false)
  for _,dx in {-3.8,3.8} do
   styled("WindowFrame",Vector3.new(2.5,2.8,0.35),Vector3.new(x+dx,6.8,28.8),"Timber",false)
   local pane=styled("Window",Vector3.new(1.9,2.2,0.1),Vector3.new(x+dx,6.8,28.55),"Brass",false)
   pane.Material=Enum.Material.Glass;pane.Color=Color3.fromRGB(255,215,145)
   styled("WindowCross",Vector3.new(0.16,2.2,0.2),pane.Position-Vector3.new(0,0,0.1),"Timber",false)
  end
 end
 for _,x in {-62,-45,45,62} do
  for _,z in {-55,5,60} do
   part("Trunk",Vector3.new(2,8,2),Vector3.new(x,5,z),wood,Enum.Material.Wood,true)
   for i=1,5 do
   local a=i*math.pi*2/5
   local crown=styled("Canopy",Vector3.new(7,6,7),Vector3.new(x+math.cos(a)*2.4,12+(i%2),z+math.sin(a)*2.4),if i%2==0 then "LeafLight" else "Leaf",false);crown.Shape=Enum.PartType.Ball
  end
  end
 end
 local altar=part("SpiritShrine",Vector3.new(8,3,6),Vector3.new(0,2.5,60),Color3.fromRGB(130,100,180),Enum.Material.Slate,true)
 Art.apply(altar,"Stone")
 for _,x in {-3,3} do
  styled("ShrinePillar",Vector3.new(0.8,6,0.8),Vector3.new(x,5,60),"Timber",true)
 end
 styled("ShrineLintel",Vector3.new(8,0.7,1.2),Vector3.new(0,8,60),"Roof",true)
 local gem=styled("SpiritCore",Vector3.new(1.4,1.4,1.4),Vector3.new(0,5,60),"Spirit",false);gem.CFrame*=CFrame.Angles(0,0,math.rad(45))
 local prompt=Instance.new("BillboardGui");prompt.Size=UDim2.fromOffset(220,60);prompt.StudsOffset=Vector3.new(0,4,0);prompt.AlwaysOnTop=true;prompt.Parent=altar
 local hint=Instance.new("TextLabel");hint.Size=UDim2.fromScale(1,1);hint.BackgroundTransparency=1;hint.Text="Spirit Shrine | Kitsune\nUse Build / Powers nearby";hint.TextColor3=Color3.new(1,1,1);hint.TextScaled=true;hint.Parent=prompt
 local safe=part("SafeZone",Vector3.new(0.15,24,24),Vector3.new(0,1.2,25),Color3.fromRGB(90,200,130),Enum.Material.Neon,false)
 safe.Shape=Enum.PartType.Cylinder;safe.CFrame=CFrame.new(safe.Position)*CFrame.Angles(0,0,math.pi/2);safe.Transparency=0.8
 local sign=part("TrainingSign",Vector3.new(6,3,0.4),Vector3.new(9,4,25),wood,Enum.Material.Wood,false)
 local gui=Instance.new("BillboardGui");gui.Size=UDim2.fromOffset(180,55);gui.AlwaysOnTop=true;gui.Parent=sign
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="VERDANT VILLAGE\nSafe zone";label.TextColor3=Color3.new(1,1,1);label.TextStrokeTransparency=0.3;label.TextScaled=true;label.Parent=gui
end
return Environment

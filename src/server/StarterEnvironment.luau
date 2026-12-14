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

 local spawnPad=parent:WaitForChild("Spawn") :: SpawnLocation
 spawnPad.Transparency=1
 spawnPad.Size=Vector3.new(8,.2,8)
 spawnPad.Position=Vector3.new(0,.9,25)
 spawnPad.CanCollide=true
 spawnPad.Duration=0
 local rng=Random.new(327)
 -- Keep the combat floor level and put the rocky shore beyond the leash.
 local sea=part("Sea",Vector3.new(1800,1,1800),Vector3.new(0,-8,0),Color3.fromRGB(43,137,156),Enum.Material.SmoothPlastic,false)
 sea.CastShadow=false
 sea.Reflectance=.13
 styled("Bedrock",Vector3.new(159,12,159),Vector3.new(0,-6,0),"Stone",true)
 for edge=0,3 do
  local turn=CFrame.Angles(0,edge*math.pi/2,0)
  for i=-5,5 do
   local radius=86+9*math.cos(i*.47)+rng:NextNumber(-2,2)
   local x=i*15
   local function shore(name:string,size:Vector3,y:number,z:number,key:string)
    local block=styled(name,size,Vector3.zero,key,true)
    block.CFrame=turn*CFrame.new(x,y,-z)*CFrame.Angles(0,rng:NextNumber(-.16,.16),0)
    return block
   end
   shore("Cliff",Vector3.new(21,13,28),-6,radius-8,"Stone")
   shore("Turf",Vector3.new(20,1,24),.4,radius-8,"Grass")
   local beach=shore("Beach",Vector3.new(22,4,22),-7,radius+6,"Path")
   beach.Material=Enum.Material.Sand
   beach.Color=Color3.fromRGB(223,196,143)
   local foam=shore("Surf",Vector3.new(18,.12,2),-7.48,radius+17,"Plaster")
   foam.CanCollide=false
   foam.Transparency=.38
   if i%2==0 then
    local h=rng:NextNumber(28,94)
    local base=turn*Vector3.new(x*4,-12,-rng:NextNumber(295,425))
    for j=-1,1 do
     local height=h*(1-math.abs(j)*.42)
     local peak=styled("SeaStack",Vector3.new(43,height,52),base+turn*Vector3.new(j*30,height/2,0),"Stone",true)
     peak.CFrame*=CFrame.Angles(.08,edge*.7+i*.36,j*.18)
     peak.Color=Color3.fromRGB(71,104,116)
     local cap=styled("Crown",Vector3.new(44,4,53),Vector3.zero,"Leaf",false)
     cap.CFrame=peak.CFrame*CFrame.new(0,height/2,0)
    end
   end
  end
 end
 for i=0,23 do
  local tile=styled("PilgrimWay",Vector3.new(9,.12,2.85),Vector3.new(0,1.05,58-i*3),"Path",false)
  tile.CFrame*=CFrame.Angles(0,rng:NextNumber(-.025,.025),0)
 end
 for _,side in {-1,1} do
  styled("Lane",Vector3.new(22,.13,5),Vector3.new(side*15.5,1.05,24),"Path",false)
  for _,z in {12,30,46,55} do
   local base=Vector3.new(side*6,1,z)
   styled("Plinth",Vector3.new(1.7,.8,1.7),base+Vector3.yAxis*.4,"Stone",false)
   styled("LanternPost",Vector3.new(.45,3,.45),base+Vector3.yAxis*2,"Timber",false)
   local lamp=part("Amber",Vector3.one*1.1,base+Vector3.yAxis*4,Color3.fromRGB(255,187,94),Enum.Material.Neon,false)
   styled("LanternRoof",Vector3.new(1.7,.3,1.7),base+Vector3.yAxis*4.7,"Roof",false)
   styled("Finial",Vector3.one*.46,base+Vector3.yAxis*5,"Brass",false)
   local light=Instance.new("PointLight",lamp)
   light.Color=lamp.Color
   light.Range=10
   light.Brightness=.8
  end
  for i=1,28 do
   local pos=Vector3.new(side*rng:NextNumber(32,74),1,rng:NextNumber(16,71))
   local bush=styled("Hedge",Vector3.new(4,3,4),pos,"Leaf",false)
   bush.Shape=Enum.PartType.Ball
   if i%3==0 then
    for j=1,5 do
     local angle=j*math.pi*.4
     local offset=Vector3.new(math.cos(angle),1.25,math.sin(angle))
     local bloom=part("Bloom",Vector3.one*.46,pos+offset,Color3.fromRGB(250,158,121),Enum.Material.SmoothPlastic,false)
     bloom.Shape=Enum.PartType.Ball
    end
   end
  end
 end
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
 local prompt=Instance.new("BillboardGui");prompt.Size=UDim2.fromOffset(220,60);prompt.StudsOffset=Vector3.new(0,4,0);prompt.MaxDistance=36;prompt.AlwaysOnTop=true;prompt.Parent=altar
 local hint=Instance.new("TextLabel");hint.Size=UDim2.fromScale(1,1);hint.BackgroundTransparency=1;hint.Text="Spirit Shrine | Kitsune\nInventory > Powers nearby";hint.TextColor3=Color3.new(1,1,1);hint.TextScaled=true;hint.Parent=prompt
 local safe=part("SafeZone",Vector3.new(0.15,24,24),Vector3.new(0,1.2,25),Color3.fromRGB(90,200,130),Enum.Material.Neon,false)
 safe.Shape=Enum.PartType.Cylinder;safe.CFrame=CFrame.new(safe.Position)*CFrame.Angles(0,0,math.pi/2);safe.Transparency=0.8
 local sign=part("TrainingSign",Vector3.new(6,3,0.4),Vector3.new(9,4,25),wood,Enum.Material.Wood,false)
 local gui=Instance.new("BillboardGui");gui.Size=UDim2.fromOffset(180,55);gui.MaxDistance=23;gui.AlwaysOnTop=true;gui.Parent=sign
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="VERDANT VILLAGE\nSafe zone";label.TextColor3=Color3.new(1,1,1);label.TextStrokeTransparency=0.3;label.TextScaled=true;label.Parent=gui
end
return Environment

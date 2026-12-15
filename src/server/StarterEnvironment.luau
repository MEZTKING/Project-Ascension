--!strict
local Art=require(game:GetService("ReplicatedStorage").Shared.ArtDirection)
local Environment={}
function Environment.start()
 local parent=workspace:WaitForChild("AscensionTraining")
 local folder=Instance.new("Folder");folder.Name="Village";folder.Parent=parent
 local function part(name:string,size:Vector3,pos:Vector3,color:Color3,material:Enum.Material,collide:boolean):Part
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=collide;p.CanQuery=collide;p.CanTouch=false;p.TopSurface=Enum.SurfaceType.Smooth;p.Parent=folder;return p
 end
 local function styled(name:string,size:Vector3,pos:Vector3,key:string,collide:boolean):Part
  local p=part(name,size,pos,Color3.new(1,1,1),Enum.Material.SmoothPlastic,collide)
  Art.apply(p,key)
  if size.Magnitude<2 or name=="Reed" or name=="Slat" then p.CastShadow=false end
  return p
 end


 local spawnPad=parent:WaitForChild("Spawn") :: SpawnLocation
 spawnPad.Transparency=1
 spawnPad.Size=Vector3.new(8,.2,8)
 spawnPad.Position=Vector3.new(0,.9,25)
 spawnPad.CanCollide=true
 spawnPad.Duration=0
 local rng=Random.new(327)
 -- Keep the combat floor level and put the rocky shore beyond the leash.
 local sea=part("Sea",Vector3.new(1800,1,1800),Vector3.new(0,-9,0),Color3.fromRGB(40,126,151),Enum.Material.SmoothPlastic,false)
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
   local cliff=shore("Cliff",Vector3.new(21,13,28),-6,radius-8,"Stone")
   local turf=shore("Turf",Vector3.new(20,1,24),.4,radius-8,"Grass")
   -- Reserve the east stair corridor without changing the seeded coastline elsewhere.
   if edge==3 and math.abs(i)<=1 then
    local depth=if i==0 then 20 else 30
    local width=if i==0 then 10 else 20
    local center=if i==0 then 73 else 85
    for _,block in {cliff,turf} do
     block.Size=Vector3.new(width,block.Size.Y,depth)
     block.CFrame=turn*CFrame.new(x,block.Position.Y,-center)
     block:SetAttribute("Cape",true)
    end
   end
   local beach=shore("Beach",Vector3.new(22,4,22),-7,radius+6,"Path")
   beach.Material=Enum.Material.Sand
   beach.CanCollide=false
   beach.CanQuery=false
   beach.Color=Color3.fromRGB(223,196,143)
   local foam=shore("Surf",Vector3.new(18,.12,2),-7.48,radius+17,"Plaster")
   foam.CanCollide=false
   foam.CanQuery=false
   foam.Transparency=.38
   -- Staggered basalt spires, leaving open stretches of horizon.
   if i==-4 or i==1 or (i==4 and edge%2==1) then
    local h=rng:NextNumber(45,105)
    local base=turn*Vector3.new(x*5,-14,-rng:NextNumber(340,520))
    for j=-2,2 do
     local height=h*(1-.28*math.abs(j))*rng:NextNumber(.72,1.15)
     local pos=base+turn*Vector3.new(j*18,0,rng:NextNumber(-24,24))
     for layer=0,2 do
      local width=46-layer*13
      local peak=styled("Basalt",Vector3.new(width,height*.45,width*.86),Vector3.zero,"Stone",false)
      peak.CFrame=CFrame.new(pos+Vector3.new(layer*2,height*(.18+layer*.31),0))*CFrame.Angles(.08,i+j*.54,-.12)
      if layer==0 then
      peak:SetAttribute("KarstRoot",CFrame.new(pos)*CFrame.Angles(0,i+j*.54,0))
      peak:SetAttribute("KarstSize",Vector3.new(51,height+9,53))
     end
     peak.Color=Color3.fromRGB(84+layer*10,121+layer*8,137+layer*6)
     end
    end
   end
  end
 end
 local trail=require(game.ReplicatedStorage.Shared.CapeTrail)
 for i=1,#trail-1 do
  local a,b=trail[i],trail[i+1]
  local slab=styled("TrailPaving",Vector3.new(4.65,.095,(b-a).Magnitude+.45),(a+b)*.5,"Path",false)
  slab.CFrame=CFrame.lookAt((a+b)*.5+Vector3.yAxis*(.032+i%2*.005),b+Vector3.yAxis*(.032+i%2*.005))
  slab.CastShadow=false
 end
 for _,site in {{34,16},{44,24},{56,10},{65,17},{72,-4}} do
  local foot=Vector3.new(site[1],1,site[2])
  styled("Waystone",Vector3.new(1.46,.55,1.46),foot+Vector3.yAxis*.26,"Stone",false)
  styled("Waypost",Vector3.new(.64,1.95,.64),foot+Vector3.yAxis*1.48,"Timber",false)
  local lamp=part("Amber",Vector3.new(.95,1.05,.95),foot+Vector3.yAxis*2.83,Color3.fromRGB(255,172,78),Enum.Material.Neon,false)
  for _,dy in {-.57,.57} do
   styled("LampCap",Vector3.new(1.28,.14,1.28),lamp.Position+Vector3.yAxis*dy,"Roof",false)
  end
  styled("Finial",Vector3.one*.36,lamp.Position+Vector3.yAxis*.8,"Brass",false)
  local light=Instance.new("PointLight")
  light.Range=12
  light.Brightness=.72
  light.Color=lamp.Color
  light.Parent=lamp
 end
 -- Aligned to tools/art/cape.py. Collision stays live without the optional mesh.
 for i=0,12 do
  local surface=1-(i+1)*.45
  local step=styled("CapeStep",Vector3.new(1.2,.65,8),Vector3.new(83.6+i*1.2,surface-.325,0),"Stone",true)
  if i==0 then step:SetAttribute("CapeOrigin",CFrame.new(83,1,0)) end
 end
 for _,side in {-1,1} do
  local rail=styled("CapeRail",Vector3.new(16.55,1.9,.26),Vector3.new(90.8,-1.2,side*3.86),"Timber",true)
  rail.CFrame*=CFrame.Angles(0,0,-math.atan(.45/1.2))
  for _,x in {81.5,101} do
   local ground=if x==81.5 then 1 else -4.95
   local post=Vector3.new(x,ground+1.6,side*3.85)
   styled("CapeBeacon",Vector3.new(.42,3.2,.42),post,"Timber",false)
   local lamp=part("Amber",Vector3.new(.94,1.14,.94),post+Vector3.yAxis*1.92,Color3.fromRGB(255,172,78),Enum.Material.Neon,false)
   styled("BeaconCap",Vector3.new(1.24,.23,1.24),post+Vector3.yAxis*2.6,"Roof",false)
   local light=Instance.new("PointLight")
   light.Brightness=.6
   light.Range=10
   light.Color=lamp.Color
   light.Parent=lamp
  end
 end
 -- Support the full painted sand shelf even where the old rectangular beach ends.
 for i=0,95 do
  local a=(i+.5)*math.pi/48
  local x,z=math.cos(a),math.sin(a)
  local major=math.max(math.abs(x),math.abs(z))
  local lateral=math.min(math.abs(x),math.abs(z))/major
  local coast=102+9*math.cos(lateral*2.7)+1.4*math.sin(11*a)+.85*math.cos(21*a)-5.8*lateral^12
  -- Match the extended dry sand at East Cape in tools/art/coast.py.
  coast+=3.8*math.max(0,(x-.91)/.09)^2
  local normal=Vector3.new(x,0,z)
  local center=normal*((coast-16)/major)-Vector3.yAxis*5.53
  local shelf=styled("SandShelf",Vector3.new(12,1,25/major),center,"Path",true)
  shelf.CFrame=CFrame.lookAt(center,center+normal)
  shelf.Transparency=1
 end
 local function disk(name:string,pos:Vector3,width:number,depth:number,thickness:number,key:string)
  local p=styled(name,Vector3.new(thickness,width,depth),pos,key,false)
  p.Shape=Enum.PartType.Cylinder
  p.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2)
  return p
 end
 -- Hand-laid flagstones, with broken joints and a brass compass at the crossroads.
 for row=0,23 do
  local z=58-row*3
  local split=rng:NextNumber(-2,2)
  for _,side in {-1,1} do
   local width=4.5-side*split
   local tile=styled("PilgrimWay",Vector3.new(width-.09,.12,2.88),Vector3.new(split+side*width/2,1.04,z),"Path",false)
   tile.Color=tile.Color:Lerp(Color3.fromRGB(149,136,115),rng:NextNumber(0,.35))
  end
 end
 local hub=Vector3.new(0,1.13,25)
 disk("Piazza",hub,21,21,.11,"Stone")
 disk("Inlay",hub+Vector3.yAxis*.07,19,19,.08,"Brass")
 disk("Court",hub+Vector3.yAxis*.12,18.55,18.55,.07,"Path")
 for i=0,7 do
  local angle=i*math.pi/4
  local ray=styled("Compass",Vector3.new(.42,.05,if i%2==0 then 3 else 1.5),Vector3.zero,"Roof",false)
  ray.CFrame=CFrame.new(hub)*CFrame.Angles(0,angle,0)*CFrame.new(0,.17,-6.8)
 end
 for _,side in {-1,1} do
  styled("Lane",Vector3.new(14,.12,4),Vector3.new(side*15,1.04,24),"Path",false)
  styled("DoorPath",Vector3.new(4,.12,6),Vector3.new(side*24,1.04,25),"Path",false)
  for i=0,3 do
   styled("GardenStep",Vector3.new(2.9,.13,1.7),Vector3.new(side*13,1.04,27.3+i*1.95),"Path",false)
  end
  for _,z in {12,38,53} do
   local base=Vector3.new(side*(if z==12 then 12 else 6),1,z)
   styled("Plinth",Vector3.new(1.7,.8,1.7),base+Vector3.yAxis*.4,"Stone",false)
   styled("LanternPost",Vector3.new(.45,3,.45),base+Vector3.yAxis*2,"Timber",false)
   local lamp=part("Amber",Vector3.new(1.05,1.4,1.05),base+Vector3.yAxis*4,Color3.fromRGB(206,116,52),Enum.Material.Neon,false)
   styled("LanternRoof",Vector3.new(1.7,.3,1.7),base+Vector3.yAxis*4.7,"Roof",false)
   styled("Finial",Vector3.one*.46,base+Vector3.yAxis*5,"Brass",false)
   for _,dx in {-.54,.54} do
    for _,dz in {-.54,.54} do
     styled("LanternFrame",Vector3.new(.09,1.45,.09),base+Vector3.new(dx,4,dz),"Timber",false)
    end
   end
   styled("LanternBase",Vector3.new(1.4,.2,1.4),base+Vector3.yAxis*3.3,"Timber",false)
   styled("LampRail",Vector3.new(1.13,.08,1.13),lamp.Position,"Timber",false)
   local light=Instance.new("PointLight",lamp)
   light.Color=lamp.Color
   light.Range=10
   light.Brightness=.8
  end
  for i=1,14 do
   local pos=Vector3.new(side*rng:NextNumber(32,74),1,rng:NextNumber(16,71))
   if side==1 and pos.Z<29 then pos+=Vector3.zAxis*15 end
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
  local house=styled("House",Vector3.new(12,8,12),Vector3.new(x,6,35),"Plaster",false)
  house.Transparency=1
  for _,side in {-1,1} do
   styled("ShopWall",Vector3.new(.3,8,12),Vector3.new(x+side*5.85,6,35),"Plaster",true)
   styled("DoorSide",Vector3.new(4,8,.35),Vector3.new(x+side*4,6,29),"Plaster",true)
  end
  styled("BackWall",Vector3.new(12,8,.3),Vector3.new(x,6,40.86),"Plaster",true)
  styled("Transom",Vector3.new(4,1.4,.35),Vector3.new(x,9.3,29),"Timber",true)
  styled("Ceiling",Vector3.new(12,.25,12),Vector3.new(x,10,35),"Timber",true)
  require(script.Parent.VillageLife).furnish(folder,x)
  -- Deep timber gallery and slatted shutters on the two courtyard elevations.
  local inward=if x<0 then 1 else -1
  local function facade(name:string,size:Vector3,dx:number,y:number,dz:number,key:string)
   return styled(name,size,Vector3.new(x+inward*dx,y,35+dz),key,false)
  end
  facade("Veranda",Vector3.new(3,.38,13),7.4,1.85,0,"Timber")
  facade("Step",Vector3.new(1,.4,5),9.2,1.29,0,"Stone")
  facade("Canopy",Vector3.new(4,.46,14),7.55,8.8,0,"Roof").CFrame*=CFrame.Angles(0,0,-inward*.19)
  for _,dz in {-5.7,0,5.7} do
   facade("Column",Vector3.new(.45,6.65,.45),8.65,5.18,dz,"Timber")
   facade("Foot",Vector3.new(.65,.6,.65),8.65,2.38,dz,"Stone")
  end
  for _,dz in {-3,3} do
   facade("Shutter",Vector3.new(.24,3.8,4.2),6.05,5.65,dz,"Timber")
   local paper=facade("Paper",Vector3.new(.16,3.2,3.6),6.21,5.65,dz,"Plaster")
   paper.Color=Color3.fromRGB(247,195,120)
   for i=-1,1 do
    facade("Slat",Vector3.new(.12,3.3,.09),6.34,5.65,dz+i*.93,"Timber")
   end
   facade("Rail",Vector3.new(.12,.16,3.8),6.35,5.9,dz,"Timber")
  end
  for _,height in {8.7,9.85} do
   facade("Beam",Vector3.new(12.5,.32,.4),0,height,-6,"Timber")
  end
  for i=0,6 do
   facade("Gable",Vector3.new(12-i*1.7,.5,.36),0,10.15+i*.45,-5.95,"Timber")
  end
  styled("Porch",Vector3.new(12.5,.85,2.4),Vector3.new(x,1.45,27.8),"Stone",true)
  styled("Doorstep",Vector3.new(5,.36,.88),Vector3.new(x,1.23,26.18),"Stone",true)
  for _,offset in {-4.65,4.65} do
   local hanger=Vector3.new(x+offset,8.85,27.75)
   styled("LanternHook",Vector3.new(.14,.86,.14),hanger,"Brass",false)
   local lantern=part("PaperLamp",Vector3.one*1.22,hanger-Vector3.yAxis*1.03,Color3.fromRGB(213,105,50),Enum.Material.Neon,false)
   lantern.Shape=Enum.PartType.Ball
   for _,dy in {-.57,.57} do
    disk("LampCap",lantern.Position+Vector3.yAxis*dy,.72,.72,.14,"Timber")
   end
  end
  local cloth=facade("Awning",Vector3.new(5,.22,2.8),0,8.35,-7.2,"Roof")
  cloth.CFrame*=CFrame.Angles(-.18,0,0)
  for i=-2,2 do
   local flap=facade("Valance",Vector3.new(.95,.83,.11),i,7.75,-8.5,"Roof")
   flap.Material=Enum.Material.Fabric
   flap.Color=if inward==1 then Color3.fromRGB(165,69,46) else Color3.fromRGB(40,101,110)
  end
  for _,dx in {-5.8,5.8} do
   for _,dz in {-5.8,5.8} do styled("CornerBeam",Vector3.new(0.65,8.5,0.65),Vector3.new(x+dx,6,dz+35),"Timber",false) end
  end
  for _,side in {-1,1} do
   local roof=styled("RoofSlope",Vector3.new(8.3,0.65,14),Vector3.new(x+side*3.5,11.6,35),"Roof",true)
   roof.CFrame*=CFrame.Angles(0,0,-side*math.rad(28))
   for _,endZ in {-7,7} do
    local trim=styled("Bargeboard",Vector3.new(8.65,.85,.32),roof.Position,"Timber",false)
    trim.CFrame=roof.CFrame*CFrame.new(0,0,endZ)
   end
   for j=0,5 do
    local seam=styled("RoofSeam",Vector3.new(8.4,0.12,0.16),roof.Position,"Timber",false)
    seam.CFrame=roof.CFrame*CFrame.new(0,0.39,-6+j*2.4)
   end
  end
  styled("Ridge",Vector3.new(0.8,0.8,14.4),Vector3.new(x,13.4,35),"Timber",false)
  for _,dx in {-3.8,3.8} do
   styled("WindowFrame",Vector3.new(2.5,2.8,0.35),Vector3.new(x+dx,6.8,28.8),"Timber",false)
   local pane=styled("Window",Vector3.new(1.9,2.2,0.1),Vector3.new(x+dx,6.8,28.55),"Brass",false)
   pane.Material=Enum.Material.Glass;pane.Color=Color3.fromRGB(255,215,145)
   styled("WindowCross",Vector3.new(0.16,2.2,0.2),pane.Position-Vector3.new(0,0,0.1),"Timber",false)
  end
 end
 -- Windswept pines with offset boughs and layered, two-tone crowns.
 local function pine(x:number,z:number,scale:number)
  local origin=Vector3.new(x,1,z)
  local yaw=rng:NextNumber(0,6)
  local tree=Instance.new("Model")
  tree.Name="GroveTree"
  tree:SetAttribute("Root",CFrame.new(origin)*CFrame.Angles(0,yaw,0))
  tree:SetAttribute("Scale",scale)
  tree:SetAttribute("Species",if (z>53 and math.abs(x)<20) or x==-48 or x==36 or x==-33 or x==32 then "Cherry" else "Pine")
  tree.Parent=folder
  local function limb(a:Vector3,b:Vector3,w:number)
   local branch=styled("Bark",Vector3.new(w,w,(b-a).Magnitude),origin+(a+b)/2,"Timber",false)
   branch.Parent=tree
   branch.CFrame=CFrame.lookAt(branch.Position,origin+b)
  end
  local bend=Vector3.new(math.cos(yaw),0,math.sin(yaw))*scale
  local fork=Vector3.yAxis*6*scale+bend
  limb(Vector3.zero,fork,1.65*scale)
  local top=fork+Vector3.yAxis*6*scale-bend*2
  limb(fork,top,1.08*scale)
  for i=1,5 do
   local a=yaw+i*2.4
   local reach=if i==5 then 0 else (6-i*.65)*scale
   local endPos=fork:Lerp(top,i/5)+Vector3.new(math.cos(a)*reach,scale*2,math.sin(a)*reach)
   limb(fork:Lerp(top,(i-1)/5),endPos,.54*scale)
   local width=rng:NextNumber(7,11)*scale
   for layer=0,1 do
    local crown=styled("Bough",Vector3.new(width-layer*scale,3.8*scale,width*.82),origin+endPos+Vector3.yAxis*layer*1.35*scale,if layer==0 then "Leaf" else "LeafLight",false)
    local mesh=Instance.new("SpecialMesh")
    mesh.MeshType=Enum.MeshType.Sphere
    mesh.Scale=Vector3.new(1.17,1.14,1.18)
    mesh.VertexColor=if layer==0 then Vector3.new(.78,.93,.87) else Vector3.new(1.13,1.08,.9)
    crown.Parent=tree
    mesh.Parent=crown
    crown.Material=Enum.Material.SmoothPlastic
    crown.Color=crown.Color:Lerp(Color3.fromRGB(48,127,99),rng:NextNumber(.1,.65))
    crown.CFrame*=CFrame.Angles(.08,a,.13)
   end
  end
 end
 for _,spot in {{-61,-54,1.6},{-48,-47,.86},{-32,-64,1.15},{36,-51,1.45},{50,-58,1},{64,-34,1.7},{-55,4,1.45},{49,9,1.2},{-41,54,1.6},{-30,65,1},{35,63,1.7},{53,49,.92},{-13,61,1.35},{15,57,1.05}} do
  pine(spot[1],spot[2],spot[3])
 end
 pine(-33,23,1.08)
 pine(32,30,.94)
 -- Garden channel and crossing collision stay available without editable meshes.
 local channel=part("Canal",Vector3.new(72,.14,6.6),Vector3.new(0,1.12,48),Color3.fromRGB(54,149,154),Enum.Material.Glass,false)
 channel.Reflectance=.22
 channel.CastShadow=false
 for _,s in {-1,1} do
  for i=-6,6 do
   local stone=styled("Bank",Vector3.new(5.5,.44,.84),Vector3.new(i*5.5,1.18,48+s*3.65),"Stone",i%4~=0)
   if i%4==0 then stone.Transparency=1 end
  end
  for _,dx in {-3.87,3.87} do
   local lantern=part("MarketLight",Vector3.new(.78,1.15,.78),Vector3.new(s*21+dx,5.49,18.48),Color3.fromRGB(255,163,76),Enum.Material.Neon,false)
   local glow=Instance.new("PointLight")
   glow.Color=Color3.fromRGB(255,177,99)
   glow.Range=6
   glow.Brightness=.38
   glow.Parent=lantern
   for _,dy in {-.61,.61} do
    styled("LampCap",Vector3.new(.86,.1,.86),lantern.Position+Vector3.yAxis*dy,"Roof",false)
   end
   for i=-1,1 do
    styled("LampRing",Vector3.new(.8,.05,.8),lantern.Position+Vector3.yAxis*(i*.29),"Timber",false)
   end
  end
  styled("MarketCounter",Vector3.new(7.78,2.58,1.42),Vector3.new(s*21,2.29,17),"Timber",true)
  styled("MarketShade",Vector3.new(8.7,.22,4.2),Vector3.new(s*21,7.36,16),"Roof",true)
  for _,dx in {-4,4} do
   styled("MarketPost",Vector3.new(.23,6,.23),Vector3.new(s*21+dx,4,14.4),"Timber",false)
  end
 end
 for _,x in {-22,0,22} do
  for i=-6,6 do
   local y=1.18+.88*(1-(i/6)^2)
   styled("BridgeDeck",Vector3.new(8,.23,1),Vector3.new(x,y-.13,48+i),"Timber",true)
  end
  for _,s in {-1,1} do
   styled("BridgeRail",Vector3.new(.23,1.92,12),Vector3.new(x+s*3.86,2.49,48),"Timber",true)
  end
 end
 -- A few windblown petals gather along the shrine walk.
 local petalRng=Random.new(154)
 for i=1,54 do
  local x=petalRng:NextNumber(-11,11)
  local z=petalRng:NextNumber(40,56)
  local y=if math.abs(x)<4.5 then 1.13 else 1.03
  local petal=part("Petal",Vector3.new(.16,.045,.32),Vector3.new(x,y,z),Color3.fromRGB(255,169,170),Enum.Material.SmoothPlastic,false)
  petal.CFrame*=CFrame.Angles(0,petalRng:NextNumber(0,6),.1)
  petal.CastShadow=false
 end
 -- Cluster detail around landmarks so sight lines stay open across the arena.
 for _,side in {-1,1} do
  for _,site in {{21,10,4},{34,-31,10},{56,-42,14},{37,48,7},{9,67,6},{48,24,9}} do
   local center=Vector3.new(side*site[1],1,site[2])
   if side==1 and site[1]==48 then center+=Vector3.zAxis*10 end
   local r=site[3]
   local bed=disk("Moss",center,r*2.7,r*1.6,.09,"Leaf")
   bed.Color=Color3.fromRGB(100,147,82)
   for i=1,5 do
    local h=r*rng:NextNumber(.23,.82)
    local pos=center+Vector3.new(rng:NextNumber(-.75,.75)*r,h*.24,rng:NextNumber(-.42,.42)*r)
    local rock=styled("Outcrop",Vector3.new(h*1.27,h,h*.9),pos,"Stone",false)
    rock.Color=Color3.fromRGB(100,117,112)
    rock.CFrame*=CFrame.Angles(.21,i*1.37,.22)
    if i%2==0 then
     local moss=styled("Lichen",Vector3.new(h*1.28,.24,h*.91),pos,"LeafLight",false)
     moss.CFrame=rock.CFrame*CFrame.new(0,h*.49,0)
    end
   end
   for i=1,4 do
    local angle=i*2.4
    local pos=center+Vector3.new(math.cos(angle)*r,.42,math.sin(angle)*r*.78)
    for j=-1,1 do
     local blade=styled("Reed",Vector3.new(.19,if j==0 then 1.65 else 1.15,.22),pos,"LeafLight",false)
     blade.CFrame=CFrame.new(pos)*CFrame.Angles(0,angle,0)*CFrame.new(j*.28,0,0)*CFrame.Angles(0,0,-j*.53)
     blade.Color=if i%3==0 then Color3.fromRGB(209,187,94) else Color3.fromRGB(71,128,76)
    end
   end
  end
 end
 local altar=part("SpiritShrine",Vector3.new(8,3,6),Vector3.new(0,2.5,60),Color3.fromRGB(130,100,180),Enum.Material.Slate,true)
 Art.apply(altar,"Stone")
 for _,x in {-3,3} do
  local pillar=styled("ShrinePillar",Vector3.new(.86,6,.86),Vector3.new(x,5,60),"Timber",true)
  pillar.Color=Color3.fromRGB(151,57,38)
  for _,h in {4.25,7.44} do
   styled("Sleeve",Vector3.new(1.06,.36,1.06),Vector3.new(x,h,60),"Brass",false)
  end
  local brace=styled("Bracket",Vector3.new(.38,2.4,.42),Vector3.new(x*.76,7.06,60),"Timber",false)
  brace.CFrame*=CFrame.Angles(0,0,-math.sign(x)*.79)
  styled("Rafter",Vector3.new(.72,1.08,6.6),Vector3.new(x,8.74,60),"Timber",false)
  local base=Vector3.new(x*1.52,1,53.8)
  styled("OfferingBase",Vector3.new(1.8,.62,1.8),base+Vector3.yAxis*.31,"Stone",false)
  styled("OfferingPost",Vector3.new(.83,1.68,.83),base+Vector3.yAxis*1.25,"Stone",false)
  styled("OfferingTray",Vector3.new(1.65,.23,1.65),base+Vector3.yAxis*2.08,"Brass",false)
  for j=-1,1 do
   local h=1-math.abs(j)*.42
   local center=base+Vector3.new(j*.44,2.2,j*.17)
   styled("Wax",Vector3.new(.29,h,.29),center+Vector3.yAxis*h*.5,"Plaster",false)
   local flame=part("Wick",Vector3.one*.21,center+Vector3.yAxis*(h+.16),Color3.fromRGB(246,145,54),Enum.Material.Neon,false)
   flame.Shape=Enum.PartType.Ball
  end
 end
 for row=1,5 do
  styled("ShrineGable",Vector3.new(10.3-row*1.72,.4,.32),Vector3.new(0,8.16+row*.39,57.58),"Timber",false)
 end
 styled("ShrineLintel",Vector3.new(8,0.7,1.2),Vector3.new(0,8,60),"Roof",true)
 for _,side in {-1,1} do
  local roof=styled("ShrineEave",Vector3.new(6.6,.7,6),Vector3.new(side*2.9,9.6,60),"Roof",false)
  roof.CFrame*=CFrame.Angles(0,0,-side*.36)
  local tip=styled("ShrineTip",Vector3.new(2.6,.5,6.4),Vector3.new(side*6.5,8.8,60),"Roof",false)
  tip.CFrame*=CFrame.Angles(0,0,side*.18)
  styled("Votive",Vector3.new(.2,2,.2),Vector3.new(side*6.28,7.6,58),"Brass",false)
  styled("Bell",Vector3.new(.68,.75,.68),Vector3.new(side*6.28,6.45,58),"Brass",false)
 end
 styled("Crest",Vector3.new(.65,.7,7),Vector3.new(0,10.87,60),"Brass",false)
 for i=1,3 do
  styled("AltarStep",Vector3.new(8+i,.64,1.25),Vector3.new(0,3.65-i*.75,57.5-i),"Stone",true)
 end
 for i=0,15 do
  local angle=i*math.pi/8
  local bead=styled("Halo",Vector3.new(.52,.11,.14),Vector3.zero,"Brass",false)
  bead.CFrame=CFrame.new(0,5.91,60.9)*CFrame.Angles(0,0,angle)*CFrame.new(0,1.52,0)
 end
 styled("Reliquary",Vector3.new(3.2,.36,2.65),Vector3.new(0,4.18,60),"Roof",false)
 styled("GiltRim",Vector3.new(2.85,.13,2.4),Vector3.new(0,4.42,60),"Brass",false)
 local gem=styled("SpiritCore",Vector3.new(1.4,1.4,1.4),Vector3.new(0,5.91,60),"Spirit",false);gem.CFrame*=CFrame.Angles(0,0,math.rad(45))
 local seal=styled("ShrineSeal",Vector3.new(1.7,1.7,.25),Vector3.new(0,9.3,57.22),"Roof",false)
 for _,x in {-1,1} do
  local flag=styled("Pennant",Vector3.new(1.8,3.8,.12),Vector3.new(x*4.85,6.14,60),"Roof",false)
  flag.Color=Color3.fromRGB(146,46,35)
  flag.Material=Enum.Material.SmoothPlastic
  styled("Flagstaff",Vector3.new(2.4,.15,.18),flag.Position+Vector3.yAxis*1.9,"Brass",false)
  styled("Hem",Vector3.new(1.82,.11,.14),flag.Position-Vector3.yAxis*1.66,"Brass",false)
 end
 local glow=Instance.new("PointLight",gem)
 glow.Color=gem.Color
 glow.Range=7
 glow.Brightness=1.4
 local prompt=Instance.new("BillboardGui");prompt.Size=UDim2.fromOffset(220,60);prompt.StudsOffset=Vector3.new(0,10,0);prompt.MaxDistance=19;prompt.AlwaysOnTop=true;prompt.Parent=altar
 local hint=Instance.new("TextLabel");hint.Size=UDim2.fromScale(1,1);hint.BackgroundTransparency=1;hint.Text="Spirit Shrine | Kitsune\nInventory > Powers nearby";hint.TextColor3=Color3.new(1,1,1);hint.TextStrokeTransparency=.25;hint.Font=Enum.Font.GothamMedium;hint.TextScaled=true;hint.Parent=prompt
 for _,side in {-1,1} do
  local post=Vector3.new(side*9,1,13)
  styled("GateFoot",Vector3.new(2.2,1.2,2.2),post+Vector3.yAxis*.6,"Stone",false)
  styled("GatePost",Vector3.new(1.25,12,1.25),post+Vector3.yAxis*6,"Timber",false)
  for _,height in {1.4,8.5,10.6} do
   styled("Collar",Vector3.new(1.4,.26,1.4),post+Vector3.yAxis*height,"Brass",false)
  end
  local wing=styled("Eave",Vector3.new(5,.68,3.4),post+Vector3.new(side*2,12.45,0),"Roof",false)
  wing.CFrame*=CFrame.Angles(0,0,side*.18)
  local banner=styled("Pennant",Vector3.new(2.4,5,.12),post+Vector3.new(-side*2.1,6.1,0),"Roof",false)
  banner.Material=Enum.Material.SmoothPlastic
  banner.Color=Color3.fromRGB(29,69,82)
  for _,h in {-2.32,-2.08,2.24} do
   styled("Hem",Vector3.new(2.42,.075,.15),banner.Position+Vector3.yAxis*h,"Brass",false)
  end
  for _,face in {-1,1} do
   local emblem=styled("Sun",Vector3.new(.96,.96,.08),banner.Position+Vector3.zAxis*.08*face,"Brass",false)
   emblem.Parent=banner
   emblem.CFrame*=CFrame.Angles(0,0,math.pi/4)
  end
 end
 styled("Crossbeam",Vector3.new(23,.65,1),Vector3.new(0,10,13),"Timber",false)
 styled("GateLintel",Vector3.new(24,1.2,2),Vector3.new(0,12.2,13),"Timber",false)
 styled("GateRoof",Vector3.new(18,.7,3.4),Vector3.new(0,13,13),"Roof",false)
 styled("Crest",Vector3.new(3,3,.6),Vector3.new(0,11.3,13),"Brass",false)
 local plaque=styled("GatePlaque",Vector3.new(2.6,2.6,2.14),Vector3.new(0,11.3,13),"Roof",false)
 for _,face in {-1,1} do
  local jewel=styled("WindRose",Vector3.new(1.15,1.15,.12),plaque.Position+Vector3.zAxis*1.1*face,"Brass",false)
  jewel.Parent=plaque
  jewel.CFrame*=CFrame.Angles(0,0,math.pi/4)
 end
end
return Environment

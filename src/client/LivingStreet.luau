--!strict
-- All moving decorations are local and non-queryable. Fixed support lives on the server.
local Street={}
local player=game.Players.LocalPlayer
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
type Mount=(Instance,string,CFrame,Vector3)->MeshPart

function Street.install(village:Instance,mount:Mount,riverReady:boolean)
 local folder=Instance.new("Folder")
 folder.Name="DawnMarket"
 folder.Parent=village
 local function place(name:string,x:number,y:number,z:number,yaw:number?,scale:Vector3?)
  return mount(folder,name,cf(x,y,z)*rot(0,yaw or 0,0),scale or Vector3.one)
 end
 local doors={}
 local reeds={}
 local boats={}
 local random=Random.new(327)
 local function plant(name:string,x:number,z:number)
  local scale=random:NextNumber(.72,1.12)
  local root=cf(x,1,z)*rot(0,random:NextNumber(0,6.28),0)
  local part=mount(folder,name,root,Vector3.one*scale)
  part.CastShadow=name=="Bamboo"
  part.Color=if name=="Bamboo" then Color3.fromRGB(166,230,187) else Color3.fromRGB(223,243,172)
  table.insert(reeds,{part=part,root=root,offset=root:ToObjectSpace(part.CFrame),amp=if name=="Bamboo" then .028 else .16})
 end
 for _,s in {-1,1} do
  local x=s*23
  place("Crown",x,9.94,35)
  for _,side in {-1,1} do
   local flowers=place("Wisteria",x+side*4.68,9.75,27.56)
   flowers.Transparency=1
   flowers.CastShadow=false
  end
  place(if s<0 then "Citrus" else "Ceramics",s*21,1,16)
  for _,side in {-1,1} do
   local part=place("Shoji",x+side,2,28.19)
   table.insert(doors,{part=part,base=part.CFrame,x=x,side=side,open=0})
  end
  for _,spot in {{31,32},{33,37},{30,54},{11,54},{27,12},{36,if s==1 then 14 else 20},{41,55}} do
   plant("Bamboo",s*spot[1],spot[2])
  end
  for _,spot in {{8,36},{11,40},{15,44},{29,43},{33,53},{9,54},{29,18},{13,17},{35,29},{42,52},{54,11},{47,67}} do
   for i=-1,1 do plant("Sedge",s*(spot[1]+i*1.72),spot[2]+random:NextNumber(-.75,.75)) end
  end
  for i=1,3 do
   local boat=place("Skiff",s*(125+i*10),-7,15+i*19,s*(.42+i*.53))
   table.insert(boats,{part=boat,base=boat.CFrame})
  end
 end
 for _,spot in {{41,13},{49,23},{59,21},{63,2},{73,9},{79,-7}} do
  plant("Sedge",spot[1],spot[2])
  plant("Sedge",spot[1]+1.5,spot[2]+.5)
 end
 for _,x in {-22,0,22} do place("Bridge",x,1,48) end
 if riverReady then
  place("Riverbank",0,1,48)
  for _,spot in {{-31,1.1},{-16,-.6},{-9,1},{-6,-1.2},{7,.94},{12,-1.1},{16,.4},{29,-.9},{33,.84}} do
   local patch=place("WaterLily",spot[1],1.24,48+spot[2],spot[1]*.83)
   patch.CastShadow=false
  end
 end
 local ripples={}
 for i=1,24 do
  local p=Instance.new("Part")
  p.Name="WaterGlint"
  p.Anchored=true
  p.CanCollide=false
  p.CanTouch=false
  p.CanQuery=false
  p.CastShadow=false
  p.Size=v(random:NextNumber(.6,2.9),.034,.095)
  p.Color=Color3.fromRGB(202,249,221)
  p.Position=v(random:NextNumber(-34,34),1.21,random:NextNumber(46,50))
  p.Parent=folder
  table.insert(ripples,p)
 end
 local wake=place("Wake",0,0,0)
 wake.CastShadow=false
 local base=wake.CFrame
 local hidden={Bank=riverReady,BridgeDeck=true,BridgeRail=true,MarketCounter=true,MarketPost=true,MarketShade=true}
 -- Non-colliding roof trim can pass between the camera and the avatar.
 local trim: {BasePart}={}
 local overhead={Crown=true,Tile=true,Bargeboard=true,Canopy=true,Eave=true,Awning=true,
  Citrus=true,Ceramics=true,MarketLight=true,LampCap=true,LampRing=true}
 local function track(obj:Instance)
  if obj:IsA("BasePart") and overhead[obj.Name] then table.insert(trim,obj) end
 end
 village.DescendantAdded:Connect(track)
 for _,obj in village:GetDescendants() do track(obj) end
 local function cover(obj:Instance)
  if obj:IsA("BasePart") and hidden[obj.Name] then obj.LocalTransparencyModifier=1 end
 end
 village.ChildAdded:Connect(cover)
 for _,obj in village:GetChildren() do cover(obj) end
 local petals={}
 for i=1,32 do
  local p=Instance.new("Part")
  p.Name="Blossom"
  p.Transparency=1
  p.Anchored=true
  p.CanCollide=false
  p.CanTouch=false
  p.CanQuery=false
  p.CastShadow=false
  p.Size=v(.19,.046,.33)
  p.Shape=Enum.PartType.Ball
  p.Color=Color3.fromRGB(255,random:NextInteger(158,211),185)
  p.Parent=folder
  local s=if i%2==0 then 1 else -1
  table.insert(petals,{part=p,origin=v(s*13+random:NextNumber(-6,4),1.3,random:NextNumber(51,63))})
 end
 local elapsed=0
 local paused=false
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  elapsed+=dt
  if elapsed<1/24 then return end
  local step=elapsed
  elapsed=0
  local reduced=player:GetAttribute("ReducedEffects")==true
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root or not root:IsA("BasePart") then return end
  local pos=root.Position
  for _,door in doors do
   local near=math.abs(pos.X-door.x)<5 and math.abs(pos.Z-29)<8 and pos.Y<10
   local goal=if near or reduced then 1 else 0
   if door.open~=goal then
    door.open=if reduced then 1 else math.clamp(door.open+math.sign(goal-door.open)*step*3.7,0,1)
    door.part.CFrame=door.base+v(door.side*door.open*2.15,0,0)
   end
  end
  local camera=workspace.CurrentCamera
  if camera then
   local lens=camera.CFrame.Position
   for i=#trim,1,-1 do
    local part=trim[i]
    if not part.Parent then table.remove(trim,i) continue end
    local inside=false
    if (part.Position-lens).Magnitude<16 then
     local point=part.CFrame:PointToObjectSpace(lens):Abs()
     local half=part.Size*.5+Vector3.one*.55
     inside=point.X<half.X and point.Y<half.Y and point.Z<half.Z
    end
    if inside~=(part.LocalTransparencyModifier==1) then part.LocalTransparencyModifier=if inside then 1 else 0 end
   end
  end
  if paused and reduced then return end
  paused=reduced
  local t=os.clock()
  for _,r in reeds do
   local point=r.root.Position
   if reduced or (point-pos).Magnitude<68 then
    local sway=if reduced then 0 else r.amp*(math.sin(t*1.74-point.X*.12+point.Z*.05)+.26*math.sin(4*t))
    r.part.CFrame=r.root*rot(0,0,sway)*r.offset
   end
  end
  if reduced or (pos-v(0,1,48)).Magnitude<80 then
   for i,p in ripples do
    p.Transparency=if reduced then .65 else .65+.32*math.sin(t*1.83+i*3.2)
   end
  end
  for i,b in boats do
   local h=if reduced then 0 else math.sin(t*1.36+i)
   b.part.CFrame=b.base*cf(0,.19*h,0)*rot(.046*h,0,.026*h)
  end
  wake.CFrame=base+v(0,0,if reduced then 0 else .44*math.sin(t*1.32))
  for i,p in petals do
   local visible=not reduced and (pos-p.origin).Magnitude<68
   if visible~=(p.part.Transparency==0) then p.part.Transparency=if visible then 0 else 1 end
   if visible then
    local phase=(t/(6+i%4)+i*.618)%1
    p.part.CFrame=cf(p.origin+v(phase*6+math.sin(t+i),11*(1-phase),math.sin(t*1.46+i)*1.3))*rot(t+i,i,t*2)
   end
  end
 end)
 print("[Village] Dawn Market ready")
end
return Street

--!strict
local Life = {}
local rgb = Color3.fromRGB
local wood, ink, gold = rgb(91,52,36),rgb(38,31,42),rgb(230,176,77)
local cream = rgb(249,231,184)

function Life.furnish(parent: Instance,x: number)
 local tea = x<0
 local room = Instance.new("Model")
 room.Name = if tea then "TeaRoom" else "DyeRoom"
 room.Parent = parent
 local dye = if tea then rgb(162,57,38) else rgb(42,75,117)
 local function make(holder: Instance,name: string,pos: Vector3,size: Vector3,color: Color3,solid: boolean?)
  local part=Instance.new("Part")
  part.Name=name
  part.Anchored=true
  part.Size=size
  part.Position=Vector3.new(x,0,35)+pos
  part.Color=color
  part.Material=Enum.Material.SmoothPlastic
  part.CanCollide=solid==true
  part.CanQuery=part.CanCollide
  part.CanTouch=false
  part.CastShadow=part.CanCollide
  part.Parent=holder
  return part
 end
 local v=Vector3.new
 local function round(holder: Instance,name: string,pos: Vector3,size: Vector3,color: Color3)
  local p=make(holder,name,pos,size,color)
  local mesh=Instance.new("SpecialMesh")
  mesh.MeshType=Enum.MeshType.Sphere
  mesh.Parent=p
  return p
 end
 local counter=make(room,"Counter",v(0,3.15,1.15),v(9.1,2.3,1.34),wood,true)
 counter.Material=Enum.Material.Wood
 for _,side in {-1,1} do
  local surface=make(room,"Workspace",if tea then v(side*3.9,2.58,-2.5) else v(side*4.74,4.9,-2.4),
   if tea then v(2.31,1.16,1.54) else v(.11,5.75,5.2),if tea then wood else dye,true)
  surface.Material=Enum.Material.Wood
  local lamp=make(room,"Washi",v(side*2.9,8.48,-.9),v(1.05,1.36,1.05),rgb(255,172,87))
  lamp.Material=Enum.Material.Neon
  for _,dy in {-.7,.7} do
   make(room,"Rim",v(side*2.9,8.48+dy,-.9),v(1.15,.1,1.15),wood)
  end
  make(room,"Cord",v(side*2.9,9.52,-.9),v(.06,.9,.06),wood)
  local light=Instance.new("PointLight")
  light.Color=rgb(255,209,152)
  light.Range=12
  light.Brightness=.38
  light.Parent=lamp
  if tea then
   for _,dx in {-.35,.35} do
    round(room,"Cup",v(side*3.9+dx,3.49,-2.5),v(.49,.39,.49),cream)
    round(room,"Tea",v(side*3.9+dx,3.63,-2.5),v(.37,.04,.37),rgb(113,131,45))
   end
  else
   for i=0,3 do
    local spool=make(room,"Spool",v(side*(2+i*.64),4.98,1.1),v(.91,.48,.48),({gold,dye,cream,rgb(177,65,41)})[i+1])
    spool.Shape=Enum.PartType.Cylinder
    spool.CFrame*=CFrame.Angles(0,0,math.pi/2)
   end
  end
 end
 if tea then
  round(room,"Kettle",v(2.7,5.01,1),v(1.24,1,1.24),ink)
  round(room,"Lid",v(2.7,5.46,1),v(.88,.18,.88),gold)
  make(room,"Spout",v(2.03,5.16,1),v(.37,.78,.38),ink).CFrame*=CFrame.Angles(0,0,.82)
  for i=1,3 do
   round(room,"Dango",v(-2.2+i*.43,4.73,1),v(.44,.44,.44),({rgb(150,185,98),cream,rgb(247,157,157)})[i])
  end
 end
 local npc=Instance.new("Model")
 npc.Name=if tea then "Koharu" else "Ren"
 npc.Parent=room
 local skin=if tea then rgb(245,190,144) else rgb(194,130,91)
 local hair=if tea then ink else rgb(52,47,58)
 local function detail(name:string,a:number,b:number,c:number,w:number,h:number,d:number,color:Color3)
  return make(npc,name,v(a,b,3+c),v(w,h,d),color)
 end
 detail("Kimono",0,3.83,0,1.94,3.49,1.12,dye)
 detail("Obi",0,4.02,0,2,.56,1.17,gold)
 for _,s in {-1,1} do
  detail("Sleeve",s*1.16,4.95,-.13,.63,1.42,1.08,dye).CFrame*=CFrame.Angles(0,0,s*.22)
  round(npc,"Hand",v(s*1.14,4.58,2.24),v(.54,.55,.56),skin)
  detail("Collar",s*.32,5.08,-.59,.23,1.4,.09,cream).CFrame*=CFrame.Angles(0,0,-s*.55)
 end
 round(npc,"Head",v(0,6.42,3),v(2.04,1.91,1.85),skin)
 round(npc,"Hair",v(0,6.88,3.19),v(2.27,1.76,2.05),hair)
 for _,s in {-1,1} do
  round(npc,"Eye",v(s*.39,6.4,2.14),v(.21,.36,.1),ink)
  round(npc,"Glint",v(s*.39-.026,6.49,2.09),v(.068,.068,.04),cream)
  detail("Brow",s*.39,6.7,-.85,.32,.052,.065,hair).CFrame*=CFrame.Angles(0,0,s*.1)
  detail("Smile",s*.082,6.03,-.86,.19,.042,.044,rgb(115,55,49)).CFrame*=CFrame.Angles(0,0,s*.27)
  round(npc,"Lock",v(s*.91,6.55,2.75),v(.36,if tea then 1.94 else 1.09,.75),hair)
 end
 for i=-2,2 do
  round(npc,"Fringe",v(i*.37,7.14-.045*i*i,2.39),v(.65,.92,.59),hair).CFrame*=CFrame.Angles(0,0,-.52)
 end
 if tea then
  round(npc,"Bun",v(.55,7.72,3.19),v(1.17,1.09,1.12),hair)
  for i=1,5 do
   local a=i*math.pi*.4
   round(npc,"Petal",v(.88+.21*math.cos(a),7.15+.21*math.sin(a),2.29),v(.29,.29,.2),rgb(254,157,158))
  end
  round(npc,"Pin",v(.88,7.15,2.15),v(.2,.2,.12),gold)
 else
  detail("Headband",0,7.08,-.93,2.01,.26,.1,dye)
  detail("Badge",0,7.08,-1,.21,.21,.05,gold).CFrame*=CFrame.Angles(0,0,math.pi/4)
 end
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="VillageTalk"
 prompt.Style=Enum.ProximityPromptStyle.Custom
 prompt.ActionText="Talk"
 prompt.ObjectText=if tea then "Koharu • Tea keeper" else "Ren • Dyer"
 prompt.MaxActivationDistance=6
 prompt.RequiresLineOfSight=false
 local anchor=Instance.new("Attachment")
 anchor.Position=v(0,1.1,-.5)
 anchor.Parent=counter
 prompt.Parent=anchor
end
return Life

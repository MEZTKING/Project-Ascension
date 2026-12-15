--!strict
-- Build each decorative mesh once. Never modify server collision or query geometry.
local paintCycle=require(script.Parent:WaitForChild("SeasonPaint"))
local assets = game:GetService("AssetService")
local encoding = game:GetService("EncodingService")
local data = script.Parent:WaitForChild("VillageData")
local village = workspace:WaitForChild("AscensionTraining"):WaitForChild("Village")

local function unpackAsset(name: string): buffer
 local chunks = {}
 local count=require(data:WaitForChild("ChunkCounts"))[name]
 for i=1,count do
  local module = assert(data:WaitForChild(name..i,10))
  table.insert(chunks,require(module :: ModuleScript))
 end
 local compressed = encoding:Base64Decode(buffer.fromstring(table.concat(chunks)))
 return encoding:DecompressBuffer(compressed,Enum.CompressionAlgorithm.Zstd)
end

local function build(name: string, model: any, image: EditableImage)
 local mesh = assert(assets:CreateEditableMesh(),"Mesh memory budget at "..name)
 local verts, uv = {}, {}
 local positions,coordinates = {},{}
 local low,high=Vector3.one*math.huge,-Vector3.one*math.huge
 for _,p in model.vertices do
  local point=Vector3.new(p[1],p[2],p[3])
  low=low:Min(point)
  high=high:Max(point)
 end
 -- Center in mesh space once, preserving the Blender origin at placement.
 local center=(low+high)*.5
 for i,p in model.vertices do
  local point=Vector3.new(p[1],p[2],p[3])-center
  positions[point]=positions[point] or mesh:AddVertex(point)
  verts[i]=positions[point]
 end
 for i,t in model.uv do
  local coord=Vector2.new(t[1],t[2])
  coordinates[coord]=coordinates[coord] or mesh:AddUV(coord)
  uv[i]=coordinates[coord]
 end
 for i,f in model.triangles do
  local face=mesh:AddTriangle(verts[f[1]],verts[f[2]],verts[f[3]])
  mesh:SetFaceUVs(face,{uv[f[4]],uv[f[5]],uv[f[6]]})
  if i%600==0 then task.wait() end
 end
 -- Freeze topology before building the next mesh to lower mobile memory use.
 local fixed=assert(assets:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true}),"Compact "..name)
 mesh:Destroy()
 local part=assets:CreateMeshPartAsync(Content.fromObject(fixed),{CollisionFidelity=Enum.CollisionFidelity.Box})
 part.Name=name
 part.TextureContent=Content.fromObject(image)
 part.Anchored=true
 part.CanCollide=false
 part.CanTouch=false
 part.CanQuery=false
 part.DoubleSided=true
 part.Color=Color3.new(1,1,1)
 return {part=part,center=center}
end

local function coast(geometry: any,trees: any)
 local size=Vector2.new(512,512)
 local paint=assert(assets:CreateEditableImage({Size=size}),"Tidework memory budget")
 paint:WritePixelsBuffer(Vector2.zero,size,unpackAsset("Tidework"))
 task.spawn(paintCycle.ground,paint)
 local kit={}
 for _,name in {"Sea","Meadow","Karst","Bluff","Strand","TeaHouse","Weaver"} do
  kit[name]=build(name,geometry[name],paint)
 end
 local function mount(parent: Instance,name: string,pivot: CFrame,scale: Vector3)
  local entry=kit[name]
  local part=entry.part:Clone()
  part.Size*=scale
  part.CFrame=pivot*CFrame.new(entry.center*scale)
  part.CastShadow=name~="Sea" and name~="Meadow"
  part.Parent=parent
  return part
 end
 local oldFacade={Window=true,WindowCross=true,WindowFrame=true,Door=true,Valance=true}
 local function install(source: Instance)
  if not source:IsA("BasePart") then return end
  local name=source.Name
  if name=="Sea" then
   local water=mount(source,"Sea",CFrame.new(0,-7.42,0),Vector3.one)
   water.Material=Enum.Material.SmoothPlastic
   water.Reflectance=.14
   water.Color=Color3.fromRGB(211,233,238)
   local tween=game:GetService("TweenService"):Create(water,TweenInfo.new(4.5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
    {Position=water.Position+Vector3.new(1.7,.14,.6)})
   tween:Play()
   mount(source,"Meadow",CFrame.new(0,1,0),Vector3.one)
   mount(source,"Strand",CFrame.identity,Vector3.one)
  elseif name=="Basalt" then
   local cf=source:GetAttribute("KarstRoot")
   if cf then mount(source,"Karst",cf,source:GetAttribute("KarstSize")) end
   source.LocalTransparencyModifier=1
  elseif name=="Beach" or name=="Surf" then
   source.LocalTransparencyModifier=1
  elseif name=="Cliff" then
   local size=if source:GetAttribute("Cape") then Vector3.new(source.Size.X*.92,11.78,source.Size.Z*.96) else Vector3.new(34,11.78,39)
   mount(source,"Bluff",source.CFrame*CFrame.new(0,-5,0),size)
  elseif name=="Outcrop" then
   mount(source,"Bluff",source.CFrame*CFrame.new(0,-source.Size.Y*.5,0),source.Size*1.14)
   source.LocalTransparencyModifier=1
  elseif name=="House" then
   local style=if source.Position.X<0 then "TeaHouse" else "Weaver"
   mount(source,style,source.CFrame*CFrame.new(0,0,-6),Vector3.one)
  elseif oldFacade[name] or name=="Lichen" then
   source.LocalTransparencyModifier=1
  end
 end
 village.ChildAdded:Connect(install)
 for _,source in village:GetChildren() do install(source) end
 print("[Village] Tidework ready")
 for _,name in {"Shoji","Crown","Citrus","Ceramics","Bridge","Bamboo","Sedge","Skiff","Wake","Wisteria"} do
  kit[name]=build(name,geometry[name],paint)
 end
 local riverReady,reason=pcall(function()
  for _,name in {"WaterLily","Riverbank"} do
   kit[name]=build(name,geometry[name],paint)
  end
 end)
 if not riverReady then warn("[Village] Native banks retained",reason) end
 require(script.Parent:WaitForChild("LivingStreet")).install(village,mount,riverReady)
 -- Keep the supported route available if decorative geometry cannot load.
 local capeReady,cape=pcall(build,"TideSteps",geometry.TideSteps,paint)
 if capeReady then kit.TideSteps=cape else warn("[Village] Native cape steps retained",cape) end
 local trailReady,trail=pcall(build,"CapeTrail",geometry.CapeTrail,paint)
 if trailReady then
  kit.CapeTrail=trail
  local path=mount(village,"CapeTrail",CFrame.new(0,1,0),Vector3.one)
  path.CastShadow=false
 else
  warn("[Village] Native trail retained",trail)
 end
 -- Add the headlands after the playable route. All shoreline art is client-only.
 local dressed=false
 local function coverBluff(source:Instance)
  if not dressed or not source:IsA("BasePart") or source.Name~="Cliff" then return end
  if source:GetAttribute("Cape") and math.abs(source.Position.Z)>5 then
   local old=source:FindFirstChild("Bluff")
   if old and old:IsA("MeshPart") then old.LocalTransparencyModifier=1 end
  end
 end
 local function dressSteps(source:Instance)
  coverBluff(source)
  if not source:IsA("BasePart") then return end
  if trailReady and source.Name=="TrailPaving" then source.LocalTransparencyModifier=1 end
  if not capeReady or (source.Name~="CapeStep" and source.Name~="CapeRail") then return end
  local origin=source:GetAttribute("CapeOrigin")
  if origin then mount(source,"TideSteps",origin,Vector3.one) end
  source.LocalTransparencyModifier=1
 end
 village.ChildAdded:Connect(dressSteps)
 for _,source in village:GetChildren() do dressSteps(source) end
 for _,name in {"Headland","Reef"} do
  local ok,entry=pcall(build,name,geometry[name],paint)
  if ok then
   kit[name]=entry
   mount(village,name,CFrame.identity,Vector3.one)
   if name=="Headland" then
    dressed=true
    for _,source in village:GetChildren() do coverBluff(source) end
   end
  else
   warn("[Village] Skipped "..name,entry)
  end
 end
 kit.Cherry=trees.Cherry
 kit.Pine=trees.Pine
 local function grove(name:string,x:number,y:number,z:number,scale:number)
  mount(village,name,CFrame.new(x,y,z),Vector3.one*scale)
 end
 grove("Cherry",94,.9,13,1.08)
 grove("Cherry",91,.9,-17,.94)
 grove("Pine",81,.9,-12,.87)
 -- Roots follow the offset crown of the karst mesh.
 for _,stack in {{170,-56,28,46,32,.86},{201,104,44,61,41,1.2}} do
  local x,z,w,h,d,scale=table.unpack(stack)
  mount(village,"Karst",CFrame.new(x,-14,z),Vector3.new(w,h,d))
  grove("Cherry",x+.11*w,-14+1.032*h,z,scale)
 end
end

local function start()
 local geometry=game:GetService("HttpService"):JSONDecode(buffer.tostring(unpackAsset("Geometry")))
 local pixels=unpackAsset("Paint")
 local size=Vector2.new(512,512)
 local image=assert(assets:CreateEditableImage({Size=size}),"Texture memory budget")
 image:WritePixelsBuffer(Vector2.zero,size,pixels)
 task.spawn(paintCycle.trees,image)
 local library={}
 for _,name in {"Pine","Cherry","Tile"} do
  library[name]=build(name,geometry[name],image)
 end
 local crest=assert(assets:CreateEditableImage({Size=Vector2.new(256,256)}))
 crest:WritePixelsBuffer(Vector2.zero,Vector2.new(256,256),unpackAsset("Dawnleaf"))
 local function decorate(source: BasePart)
  for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do
   local gui=Instance.new("SurfaceGui")
   gui.Name="Dawnleaf"
   gui.Face=face
   gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
   gui.CanvasSize=Vector2.new(256,256*source.Size.Y/source.Size.X)
   gui.LightInfluence=.32
   gui.MaxDistance=125
   local mark=Instance.new("ImageLabel")
   mark.Size=UDim2.fromOffset(244,244)
   mark.AnchorPoint=Vector2.new(.5,.5)
   mark.Position=UDim2.fromScale(.5,.5)
   mark.BackgroundTransparency=1
   mark.ImageContent=Content.fromObject(crest)
   mark.Parent=gui
   gui.Parent=source
  end
  for _,child in source:GetChildren() do
   if child:IsA("BasePart") then child.LocalTransparencyModifier=1 end
  end
 end
 local function place(source: Instance)
  if source.Name=="GatePlaque" or source.Name=="Pennant" or source.Name=="ShrineSeal" then
   decorate(source :: BasePart)
   return
  end
  local tree=source.Name=="GroveTree"
  local shrine=source.Name=="ShrineEave"
  if not tree and not shrine and source.Name~="RoofSlope" then return end
  local entry=library[if tree then source:GetAttribute("Species") else "Tile"]
  local scale=source:GetAttribute("Scale") or 1
  local pivot=source:GetAttribute("Root") or (source :: BasePart).CFrame
  if not tree and pivot.RightVector.Y>0 then pivot*=CFrame.Angles(0,math.pi,0) end
  local part=entry.part:Clone()
  if shrine then
   part.Size*=Vector3.new(6.6/8.3,1,6/14)
  else
   part.Size*=scale
  end
  if not tree then part.Color=Color3.fromRGB(180,204,205) end
  part.CFrame=pivot*CFrame.new(entry.center*scale+Vector3.yAxis*(if tree then 0 else .13))
  part.Parent=source
  if tree then
   for _,old in source:GetChildren() do
    if old:IsA("BasePart") and old~=part then old.LocalTransparencyModifier=1 end
   end
  end
 end
 village.ChildAdded:Connect(place)
 for _,source in village:GetChildren() do place(source) end
 print("[Village] Blender meshes ready")
 local loaded,reason=pcall(coast,geometry,library)
 if not loaded then warn("[Village] Tidework fallback",reason) end
end
local ok,why=pcall(start)
if not ok then warn("[Village] Native scenery fallback",why) end

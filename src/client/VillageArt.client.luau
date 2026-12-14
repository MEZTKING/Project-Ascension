--!strict
-- Build each decorative mesh once. Never modify server collision or query geometry.
local assets = game:GetService("AssetService")
local encoding = game:GetService("EncodingService")
local data = script.Parent:WaitForChild("VillageData")
local village = workspace:WaitForChild("AscensionTraining"):WaitForChild("Village")

local function unpackAsset(name: string): buffer
 local chunks = {}
 for i=1,if name=="Paint" then 3 else 1 do
  local module = assert(data:WaitForChild(name..i,10))
  table.insert(chunks,require(module :: ModuleScript))
 end
 local compressed = encoding:Base64Decode(buffer.fromstring(table.concat(chunks)))
 return encoding:DecompressBuffer(compressed,Enum.CompressionAlgorithm.Zstd)
end

local function build(name: string, model: any, image: EditableImage)
 local mesh = assert(assets:CreateEditableMesh(),"Mesh memory budget")
 local verts, uv = {}, {}
 local low,high=Vector3.one*math.huge,-Vector3.one*math.huge
 for _,p in model.vertices do
  local point=Vector3.new(p[1],p[2],p[3])
  low=low:Min(point)
  high=high:Max(point)
 end
 -- Center in mesh space once, preserving the Blender origin at placement.
 local center=(low+high)*.5
 for i,p in model.vertices do
  verts[i]=mesh:AddVertex(Vector3.new(p[1],p[2],p[3])-center)
 end
 for i,t in model.uv do uv[i]=mesh:AddUV(Vector2.new(t[1],t[2])) end
 for i,f in model.triangles do
  local face=mesh:AddTriangle(verts[f[1]],verts[f[2]],verts[f[3]])
  mesh:SetFaceUVs(face,{uv[f[4]],uv[f[5]],uv[f[6]]})
  if i%600==0 then task.wait() end
 end
 local part=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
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

local function start()
 local geometry=game:GetService("HttpService"):JSONDecode(buffer.tostring(unpackAsset("Geometry")))
 local pixels=unpackAsset("Paint")
 local size=Vector2.new(512,512)
 local image=assert(assets:CreateEditableImage({Size=size}),"Texture memory budget")
 image:WritePixelsBuffer(Vector2.zero,size,pixels)
 local library={}
 for _,name in {"Pine","Cherry","Tile"} do
  library[name]=build(name,geometry[name],image)
 end
 local function place(source: Instance)
  local tree=source.Name=="GroveTree"
  if not tree and source.Name~="RoofSlope" then return end
  local entry=library[if tree then source:GetAttribute("Species") else "Tile"]
  local scale=source:GetAttribute("Scale") or 1
  local pivot=source:GetAttribute("Root") or (source :: BasePart).CFrame
  if not tree and pivot.RightVector.Y>0 then pivot*=CFrame.Angles(0,math.pi,0) end
  local part=entry.part:Clone()
  part.Size*=scale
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
end
local ok,why=pcall(start)
if not ok then warn("[Village] Native scenery fallback",why) end

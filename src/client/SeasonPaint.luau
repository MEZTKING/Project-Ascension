--!strict
-- Editable textures can ignore MeshPart.Color. Repaint shared UV islands from
-- immutable tone maps, yielding between strips to keep the mobile frame responsive.
local Paint={}
local rgb=Color3.fromRGB
type Patch={image:EditableImage,origin:Vector2,tone:buffer,shade:Color3,light:Color3,revision:number}
local patches:{[string]:Patch}={}
local size=Vector2.new(256,256)
local function register(name:string,image:EditableImage,x:number,y:number,low:number,high:number)
 local origin=Vector2.new(x,y)
 local src=image:ReadPixelsBuffer(origin,size)
 local tone=buffer.create(65536)
 for i=0,65535 do
  local k=i*4
  local value=(buffer.readu8(src,k)*2+buffer.readu8(src,k+1)*5+buffer.readu8(src,k+2))/8
  buffer.writeu8(tone,i,math.clamp((value-low)*255/(high-low),0,255))
  if i%8192==8191 then task.wait() end
 end
 patches[name]={image=image,origin=origin,tone=tone,shade=Color3.new(),light=Color3.new(),revision=0}
end

function Paint.trees(image:EditableImage)
 register("cherry",image,256,0,85,245)
 register("leaf",image,0,0,32,196)
 register("tiles",image,256,256,22,148)
end
function Paint.ground(image:EditableImage)
 register("grass",image,256,0,80,209)
end

local function redraw(patch:Patch)
 local revision=patch.revision
 local ink=buffer.create(1024)
 for i=0,255 do
  local c=patch.shade:Lerp(patch.light,i/255)
  buffer.writeu8(ink,i*4,c.R*255)
  buffer.writeu8(ink,i*4+1,c.G*255)
  buffer.writeu8(ink,i*4+2,c.B*255)
  buffer.writeu8(ink,i*4+3,255)
 end
 local output=buffer.create(262144)
 for i=0,65535 do
  buffer.writeu32(output,i*4,buffer.readu32(ink,buffer.readu8(patch.tone,i)*4))
  if i%16384==16383 then
   task.wait()
   if revision~=patch.revision then return end
  end
 end
 patch.image:WritePixelsBuffer(patch.origin,size,output)
end

local function shade(name:string,dark:Color3,bright:Color3)
 local patch=patches[name]
 if not patch then return end
 local function near(a:Color3,b:Color3)
  return math.max(math.abs(a.R-b.R),math.abs(a.G-b.G),math.abs(a.B-b.B))<.012
 end
 if near(patch.shade,dark) and near(patch.light,bright) then return end
 patch.shade=dark
 patch.light=bright
 patch.revision+=1
 task.defer(redraw,patch)
end
function Paint.update(colors:{[string]:Color3},night:number,autumn:number,winter:number)
 local ember=night*(1-autumn*.9)
 shade("cherry",colors.cherryShade:Lerp(rgb(135,25,24),ember),colors.cherry:Lerp(rgb(245,157,76),ember))
 shade("leaf",rgb(16,66,61):Lerp(rgb(47,54,104),autumn):Lerp(rgb(91,124,153),winter),colors.leaf)
 shade("grass",rgb(70,113,70):Lerp(rgb(41,83,115),autumn):Lerp(rgb(114,158,183),winter),colors.grass)
 shade("tiles",rgb(12,65,84):Lerp(rgb(27,30,65),autumn),colors.roof)
end
return Paint

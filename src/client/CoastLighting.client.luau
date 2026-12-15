--!strict
-- The server owns the epoch. Each client shades streamed and local decorations.
local paint=require(script.Parent:WaitForChild("SeasonPaint"))
local lighting=game:GetService("Lighting")
local studio=game:GetService("RunService"):IsStudio()
local cycle=require(game.ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CoastCycle"))
local village=workspace:WaitForChild("AscensionTraining"):WaitForChild("Village")
local sky=lighting:WaitForChild("AscensionAtmosphere") :: Atmosphere
local grade=lighting:WaitForChild("AscensionGrade") :: ColorCorrectionEffect
local bloom=lighting:WaitForChild("AscensionBloom") :: BloomEffect
local rgb=Color3.fromRGB
type Palette={[string]:Color3}
local palettes:{[string]:Palette}={
 Spring={cherryShade=rgb(174,65,106),sky=rgb(187,231,255),ambient=rgb(160,166,183),cherry=rgb(255,206,227),leaf=rgb(136,198,92),
  grass=rgb(185,210,110),water=rgb(156,248,255),petal=rgb(255,169,196),roof=rgb(115,243,255)},
 Summer={cherryShade=rgb(36,113,69),sky=rgb(139,214,254),ambient=rgb(158,172,174),cherry=rgb(167,234,106),leaf=rgb(150,236,155),
  grass=rgb(187,238,161),water=rgb(118,241,225),petal=rgb(230,246,128),roof=rgb(125,215,221)},
 Autumn={cherryShade=rgb(70,46,158),sky=rgb(147,154,255),ambient=rgb(147,145,204),cherry=rgb(200,154,255),leaf=rgb(126,161,219),
  grass=rgb(127,169,186),water=rgb(134,157,255),petal=rgb(199,156,255),roof=rgb(144,152,247)},
 Winter={cherryShade=rgb(116,156,202),sky=rgb(206,225,247),ambient=rgb(174,184,210),cherry=rgb(226,242,253),leaf=rgb(160,197,225),
  grass=rgb(196,219,239),water=rgb(174,215,248),petal=rgb(239,249,255),roof=rgb(181,215,242)},
}
local roles:{[string]:string}={Cherry="cherry",Pine="leaf",Bamboo="leaf",Sedge="grass",Meadow="grass",
 Tile="roof",Crown="roof",Blossom="petal",Bloom="petal",Wisteria="flower",Canal="stream",
 Amber="lamp",MarketLight="lamp",PaperLamp="lamp",Washi="lamp",Turf="turf",Hedge="hedge"}
local parts:{[BasePart]:string}={}
local lights:{[PointLight]:number}={}
local function register(obj:Instance)
 if obj:IsA("BasePart") then
  local role=roles[obj.Name]
  if obj.Name=="Sea" then role=if obj:IsA("MeshPart") then "water" else "stream" end
  if obj.Name=="Petal" and obj.Parent==village then role="petal" end
  if obj.Name=="Bough" then
   role=if obj.Parent and obj.Parent:GetAttribute("Species")=="Cherry" then "cherry" else "hedge"
  end
  if role then parts[obj]=role end
 elseif obj:IsA("PointLight") and obj.Parent and roles[obj.Parent.Name]=="lamp" then
  lights[obj]=obj.Brightness
 end
end
village.DescendantAdded:Connect(register)
village.DescendantRemoving:Connect(function(obj)
 if obj:IsA("BasePart") then parts[obj]=nil elseif obj:IsA("PointLight") then lights[obj]=nil end
end)
for _,obj in village:GetDescendants() do register(obj) end

local function apply(seconds:number)
 local s=cycle.sample(seconds)
 local night=s.night
 local violet=(if s.previous=="Autumn" then 1-s.mix else 0)+(if s.season=="Autumn" then s.mix else 0)
 local colors:Palette={}
 for role,color in palettes[s.season] do
  colors[role]=palettes[s.previous][role]:Lerp(color,s.mix)
 end
 lighting.ClockTime=s.hour
 lighting.Brightness=2.1-night*.7-violet*.68
 lighting.OutdoorAmbient=colors.ambient:Lerp(rgb(154,131,166),night)
 lighting.Ambient=rgb(121,117,146):Lerp(rgb(130,101,117),night)
 sky.Color=colors.sky:Lerp(rgb(233,148,138),night*(1-.55*violet))
 sky.Decay=rgb(148,185,221):Lerp(rgb(120,98,217),violet):Lerp(rgb(164,74,89),night*.8)
 sky.Density=.29+.072*violet+.06*night
 sky.Haze=1.48+violet*.78+night*.72
 grade.TintColor=rgb(255,251,246):Lerp(rgb(222,222,255),violet):Lerp(rgb(255,220,192),night*(1-.52*violet))
 grade.Saturation=.015+.025*night
 bloom.Intensity=.13+.22*night+.06*violet
 local winter=(if s.previous=="Winter" then 1-s.mix else 0)+(if s.season=="Winter" then s.mix else 0)
 lighting.ExposureCompensation=.29*night-.12*(1-night)
 colors.petal=colors.petal:Lerp(rgb(255,142,58),night*(1-.8*violet))
 colors.roof=colors.roof:Lerp(rgb(110,121,174),night*.72)
 paint.update(colors,night,violet,winter)
 colors.lamp=rgb(255,183,94):Lerp(rgb(255,141,69),night)
 colors.flower=rgb(178,132,255)
 colors.stream=colors.water:Lerp(rgb(19,111,144),.6)
 colors.turf=colors.grass:Lerp(rgb(102,143,89),.72)
 colors.hedge=colors.leaf:Lerp(rgb(43,103,84),.76)
 for part,role in parts do
  if not part:IsA("MeshPart") or role=="water" then part.Color=colors[role] end
  if role=="flower" then part.Transparency=1-violet end
 end
 for light,base in lights do light.Brightness=base*(.63+night*1.07+violet*.39) end
end
while true do
 local epoch=lighting:GetAttribute("CoastEpoch")
 local preview=if studio then lighting:GetAttribute("PreviewCoastSeconds") else nil
 if epoch then apply(preview or workspace:GetServerTimeNow()-epoch) end
 task.wait(.5)
end

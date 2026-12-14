--!strict
local A={}
local Registry=require(script.Parent.ArtAssetRegistry) :: any
local Materials=game:GetService("MaterialService")
A.Materials={
 Grass={Color=Color3.fromRGB(119,151,91),Material=Enum.Material.SmoothPlastic},
 Stone={Color=Color3.fromRGB(133,140,132),Material=Enum.Material.Limestone},
 Path={Color=Color3.fromRGB(203,181,143),Material=Enum.Material.Sandstone},
 Timber={Color=Color3.fromRGB(92,61,42),Material=Enum.Material.Wood},
 Plaster={Color=Color3.fromRGB(230,211,172),Material=Enum.Material.SmoothPlastic},
 Roof={Color=Color3.fromRGB(36,76,80),Material=Enum.Material.Limestone},
 Leaf={Color=Color3.fromRGB(43,103,84),Material=Enum.Material.SmoothPlastic},
 LeafLight={Color=Color3.fromRGB(122,170,87),Material=Enum.Material.SmoothPlastic},
 Steel={Color=Color3.fromRGB(180,195,220),Material=Enum.Material.Metal},
 Brass={Color=Color3.fromRGB(190,151,83),Material=Enum.Material.Metal},
 Spirit={Color=Color3.fromRGB(94,235,203),Material=Enum.Material.Neon},
 Golem={Color=Color3.fromRGB(112,123,117),Material=Enum.Material.Limestone},
}
function A.apply(p:BasePart,key:string)
 local m=(A.Materials :: any)[key]
 assert(m,"Unknown art material: "..key)
 p.Color=m.Color;p.Material=m.Material;p:SetAttribute("ArtMaterial",key)
 local asset=Registry[key]
 if asset then
  local name="Ascension_"..key
  local variant=Materials:FindFirstChild(name)
  if not variant then
   local v=Instance.new("MaterialVariant");v.Name=name;v.BaseMaterial=m.Material;v.ColorMap=asset.albedo;v.NormalMap=asset.normal;v.RoughnessMap=asset.roughness;v.MetalnessMap=asset.metalness;v.StudsPerTile=asset.studsPerTile;v.Parent=Materials
  end
  p.Color=Color3.new(1,1,1);p.MaterialVariant=name
 end
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
end
return A

--!strict
local A={}
A.Materials={
 Grass={Color=Color3.fromRGB(105,143,82),Material=Enum.Material.Grass},
 Stone={Color=Color3.fromRGB(133,140,132),Material=Enum.Material.Slate},
 Path={Color=Color3.fromRGB(177,163,135),Material=Enum.Material.Cobblestone},
 Timber={Color=Color3.fromRGB(92,61,42),Material=Enum.Material.Wood},
 Plaster={Color=Color3.fromRGB(230,211,172),Material=Enum.Material.SmoothPlastic},
 Roof={Color=Color3.fromRGB(52,79,79),Material=Enum.Material.Slate},
 Leaf={Color=Color3.fromRGB(66,119,76),Material=Enum.Material.Grass},
 LeafLight={Color=Color3.fromRGB(107,151,82),Material=Enum.Material.Grass},
 Brass={Color=Color3.fromRGB(190,151,83),Material=Enum.Material.Metal},
 Spirit={Color=Color3.fromRGB(94,235,203),Material=Enum.Material.Neon},
 Golem={Color=Color3.fromRGB(112,123,117),Material=Enum.Material.Slate},
}
function A.apply(p:BasePart,key:string)
 local m=(A.Materials :: any)[key]
 assert(m,"Unknown art material: "..key)
 p.Color=m.Color;p.Material=m.Material;p:SetAttribute("ArtMaterial",key)
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
end
return A

--!strict
local Lighting=game:GetService("Lighting")
local Art={}
function Art.start()
 Lighting.ClockTime=14
 Lighting.Brightness=2
 Lighting.Ambient=Color3.fromRGB(112,119,128)
 Lighting.OutdoorAmbient=Color3.fromRGB(145,150,155)
 Lighting.EnvironmentDiffuseScale=0.65
 Lighting.EnvironmentSpecularScale=0.35
 local atmosphere=Instance.new("Atmosphere");atmosphere.Name="AscensionAtmosphere";atmosphere.Density=0.22;atmosphere.Haze=0.8;atmosphere.Color=Color3.fromRGB(210,226,240);atmosphere.Decay=Color3.fromRGB(145,160,180);atmosphere.Parent=Lighting
 local bloom=Instance.new("BloomEffect");bloom.Name="AscensionBloom";bloom.Intensity=0.18;bloom.Size=24;bloom.Threshold=1.5;bloom.Parent=Lighting
 local grade=Instance.new("ColorCorrectionEffect");grade.Name="AscensionGrade";grade.Contrast=0.07;grade.Saturation=0.04;grade.TintColor=Color3.fromRGB(255,249,239);grade.Parent=Lighting
end
return Art

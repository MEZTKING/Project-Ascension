--!strict
local Lighting=game:GetService("Lighting")
local Art={}
function Art.start()
 Lighting.ClockTime=require(game.ReplicatedStorage.Shared.CoastCycle).StartHour
 Lighting.GlobalShadows=true
 Lighting.ShadowSoftness=.48
 Lighting.Brightness=2
 Lighting.Ambient=Color3.fromRGB(102,109,137)
 Lighting.OutdoorAmbient=Color3.fromRGB(145,150,155)
 Lighting.EnvironmentDiffuseScale=0.65
 Lighting.EnvironmentSpecularScale=0.54
 local atmosphere=Instance.new("Atmosphere");atmosphere.Name="AscensionAtmosphere";atmosphere.Density=0.34;atmosphere.Haze=1.95;atmosphere.Color=Color3.fromRGB(210,226,240);atmosphere.Decay=Color3.fromRGB(145,160,180);atmosphere.Parent=Lighting
 local bloom=Instance.new("BloomEffect");bloom.Name="AscensionBloom";bloom.Intensity=0.18;bloom.Size=24;bloom.Threshold=1.5;bloom.Parent=Lighting
 local grade=Instance.new("ColorCorrectionEffect");grade.Name="AscensionGrade";grade.Contrast=0.025;grade.Saturation=-0.02;grade.TintColor=Color3.fromRGB(255,249,239);grade.Parent=Lighting
 Lighting:SetAttribute("CoastEpoch",workspace:GetServerTimeNow())
end
return Art

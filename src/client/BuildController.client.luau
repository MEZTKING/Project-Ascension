--!strict
local Theme=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UITheme"))
local player=game:GetService("Players").LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AscensionRemotes"):WaitForChild("ProgressionAction") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="AscensionBuild";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local toggle=Instance.new("TextButton");toggle.Size=UDim2.fromOffset(130,34);toggle.Position=UDim2.new(0.5,-65,0,10);toggle.Text="Build / Powers";toggle.Parent=gui;Theme.button(toggle)
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(340,510);panel.Position=UDim2.fromScale(0.5,0.5);panel.AnchorPoint=Vector2.new(0.5,0.5);panel.BackgroundColor3=Color3.fromRGB(25,30,40);panel.Visible=false;panel.Parent=gui;Theme.surface(panel)
local layout=Instance.new("UIListLayout");layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=panel
local order=0
local function button(action:string):TextButton
 order+=1
 local b=Instance.new("TextButton");b.LayoutOrder=order;b.Size=UDim2.new(1,0,0,32);b.TextSize=16;b.Parent=panel;Theme.button(b)
 b.Activated:Connect(function() remote:FireServer(action) end)
 return b
end
local points=Instance.new("TextLabel");points.Size=UDim2.new(1,0,0,32);points.Parent=panel;points.BackgroundTransparency=1;points.TextColor3=Color3.fromRGB(244,194,88);points.Font=Enum.Font.GothamBold;points.TextSize=16
local stats:{[string]:TextButton}={}
for _,key in {"Vitality","Melee","Sword","Power"} do stats[key]=button("Stat:"..key) end
local buy=button("BuyLightning");local flame=button("EquipFlame");local lightning=button("EquipLightning")
local ef=button("EvolveFlame");local el=button("EvolveLightning");local fusion=button("FusePlasma");local plasma=button("EquipPlasma")
ef.Text="Evolve Flame";el.Text="Evolve Lightning";fusion.Text="Fuse final forms — 200 Gold";plasma.Text="Equip Plasma"
local shrine=button("UnlockKitsune");local fox=button("EquipKitsune")
shrine.Text="Unlock Kitsune at shrine";fox.Text="Equip Kitsune"
toggle.Activated:Connect(function() panel.Visible=not panel.Visible end)
while gui.Parent do
 points.Text="Available points: "..tostring(player:GetAttribute("StatPoints") or 0)
 for key,b in pairs(stats) do b.Text=key.."  "..tostring(player:GetAttribute("Stat"..key) or 0).."  [+]" end
 buy.Text=if player:GetAttribute("LightningOwned") then "Lightning owned" else "Unlock Lightning — 100 Gold"
 flame.Text="Equip Flame"..(if player:GetAttribute("EquippedPower")=="flame" then " (active)" else "")
 lightning.Text="Equip Lightning | Mastery "..tostring(player:GetAttribute("LightningMastery") or 0)..(if player:GetAttribute("EquippedPower")=="lightning" then " (active)" else "")
 ef.Text="Evolve Flame | Stage "..tostring(player:GetAttribute("FlameEvolution") or 1)
 el.Text="Evolve Lightning | Stage "..tostring(player:GetAttribute("LightningEvolution") or 0)
 plasma.Text=if player:GetAttribute("PlasmaOwned") then "Equip Plasma" else "Plasma locked"
 shrine.Text="Shrine: Lv 5 + fragments "..tostring(player:GetAttribute("SpiritFragments") or 0).."/9"
 fox.Text=if player:GetAttribute("KitsuneOwned") then "Equip Kitsune" else "Kitsune locked"
 task.wait(0.2)
end

--!strict
local Theme=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UITheme"))
local player=game:GetService("Players").LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AscensionRemotes"):WaitForChild("ProgressionAction") :: RemoteEvent
local A = require(script.Parent:WaitForChild("Archive"))
local statsPage = A.scroll(A.pages.Stats,"Points")
local powersPage = A.scroll(A.pages.Powers,"Abilities")
A.list(statsPage)
A.list(powersPage)
local panel = statsPage
local order = 0
local function button(action:string):TextButton
 order+=1
 local b = A.button(panel,action,"")
 b.LayoutOrder = order
 b.Activated:Connect(function() remote:FireServer(action) end)
 return b
end
local points = A.label(panel,"",16,Theme.Archive.Gold,true)
points.Size = UDim2.new(1,0,0,36)
local stats:{[string]:TextButton}={}
for _,key in {"Vitality","Melee","Sword","Power"} do stats[key]=button("Stat:"..key) end
panel = powersPage
local buy=button("BuyLightning");local flame=button("EquipFlame");local lightning=button("EquipLightning")
local ef=button("EvolveFlame");local el=button("EvolveLightning");local fusion=button("FusePlasma");local plasma=button("EquipPlasma")
ef.Text="Evolve Flame";el.Text="Evolve Lightning";fusion.Text="Fuse final forms — 200 Gold";plasma.Text="Equip Plasma"
local shrine=button("UnlockKitsune");local fox=button("EquipKitsune")
shrine.Text="Unlock Kitsune at shrine";fox.Text="Equip Kitsune"
local function refresh()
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
end
player.AttributeChanged:Connect(refresh)
refresh()

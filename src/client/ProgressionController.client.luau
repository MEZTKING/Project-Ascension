--!strict
local Theme=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UITheme"))
local Rules=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PowerRules"))
local player=game:GetService("Players").LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AscensionRemotes"):WaitForChild("ProgressionAction") :: RemoteEvent
local gui=Instance.new("ScreenGui")
gui.Name="AscensionProgression";gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.AnchorPoint=Vector2.new(0,1)
panel.Position=UDim2.new(0,12,1,-20);panel.Size=UDim2.fromOffset(290,190)
panel.BackgroundColor3=Color3.fromRGB(22,25,32);panel.Parent=gui;Theme.surface(panel)
require(script.Parent:WaitForChild("Archive")).hud(panel,"Progress",false)
local layout=Instance.new("UIListLayout");layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=panel
local order=0
local function line():TextLabel
 local l=Instance.new("TextLabel")
 order+=1;l.LayoutOrder=order
 l.Size=UDim2.new(1,0,0,26);l.BackgroundTransparency=1;l.TextColor3=Color3.new(1,1,1);l.TextSize=16;l.Parent=panel;l.Font=Enum.Font.Gotham;l.TextColor3=Color3.fromRGB(235,226,207)
 return l
end
local level=line();local hp=line();local mastery=line();local quest=line()
local function button(name:string,action:string):TextButton
 local b=Instance.new("TextButton")
 order+=1;b.LayoutOrder=order
 b.Size=UDim2.new(1,0,0,35);b.Text=name;b.TextSize=15;b.Parent=panel;Theme.button(b)
 b.Activated:Connect(function() remote:FireServer(action) end)
 return b
end
local claim=button("Claim training quest","ClaimQuest")
local evolve=button("Evolve Flame (20 mastery + crystal)","EvolveFlame")
while gui.Parent do
 local function n(key:string):number return tonumber(player:GetAttribute(key)) or 0 end
 level.Text=string.format("Lv %d | XP %d/%d | Gold %d",n("Level"),n("XP"),n("XPNeeded"),n("Gold"))
 local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 hp.Text=if hum then string.format("HP %.0f / %.0f",hum.Health,hum.MaxHealth) else "HP —"
 local id=tostring(player:GetAttribute("EquippedPower") or "flame")
 mastery.Text=string.format("%s | Mastery %d",Rules.name(id,math.max(1,n("PowerStage"))),n("PowerMastery"))
 quest.Text=string.format("Training quest: %d/5 golems",n("QuestKills"))
 claim.Text=if player:GetAttribute("QuestClaimed") then "Quest completed" else "Claim quest: 50 gold + crystal"
 evolve.Visible=id=="flame" and n("FlameEvolution")==1
 evolve.Text="Flame II: 20 mastery + crystal"
 claim.Active=n("QuestKills")>=5 and not player:GetAttribute("QuestClaimed");claim.AutoButtonColor=claim.Active
 evolve.Active=n("FlameEvolution")==1 and n("FlameMastery")>=20 and n("SolarCrystals")>=1;evolve.AutoButtonColor=evolve.Active
 claim.BackgroundColor3=if claim.Active then Color3.fromRGB(70,150,90) else Color3.fromRGB(100,100,100)
 evolve.BackgroundColor3=if evolve.Active then Color3.fromRGB(230,150,65) else Color3.fromRGB(100,100,100)
 task.wait(0.2)
end

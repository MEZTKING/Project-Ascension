--!strict
local player=game:GetService("Players").LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AscensionRemotes"):WaitForChild("ProgressionAction") :: RemoteEvent
local gui=Instance.new("ScreenGui")
gui.Name="AscensionProgression";gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Position=UDim2.fromOffset(12,135);panel.Size=UDim2.fromOffset(250,190)
panel.BackgroundColor3=Color3.fromRGB(22,25,32);panel.Parent=gui
local layout=Instance.new("UIListLayout");layout.Parent=panel
local function line():TextLabel
 local l=Instance.new("TextLabel")
 l.Size=UDim2.new(1,0,0,26);l.BackgroundTransparency=1;l.TextColor3=Color3.new(1,1,1);l.TextSize=16;l.Parent=panel
 return l
end
local level=line();local hp=line();local mastery=line();local quest=line()
local function button(name:string,action:string):TextButton
 local b=Instance.new("TextButton")
 b.Size=UDim2.new(1,0,0,35);b.Text=name;b.TextSize=15;b.Parent=panel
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
 mastery.Text=string.format("Flame %s | Mastery %d",if n("FlameEvolution")>=2 then "II" else "I",n("FlameMastery"))
 quest.Text=string.format("Training quest: %d/5 golems",n("QuestKills"))
 claim.Text=if player:GetAttribute("QuestClaimed") then "Quest completed" else "Claim quest: 50 gold + crystal"
 evolve.Text=if n("FlameEvolution")>=2 then "Flame II unlocked" else "Evolve: 20 mastery + crystal"
 task.wait(0.2)
end

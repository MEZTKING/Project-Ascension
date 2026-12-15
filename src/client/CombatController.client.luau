--!strict
local Theme=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UITheme"))
local Archive=require(script.Parent:WaitForChild("Archive"))
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Debris=game:GetService("Debris")
local TweenService=game:GetService("TweenService")
local CAS=game:GetService("ContextActionService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Definitions=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CombatDefinitions") :: ModuleScript)
local remote=ReplicatedStorage:WaitForChild("AscensionRemotes"):WaitForChild("CombatAction") :: RemoteEvent
local gui=Instance.new("ScreenGui")
gui.Name="AscensionCombat"
gui.ResetOnSpawn=false
gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Size=UDim2.fromOffset(320,300)
panel.Position=UDim2.new(1,-330,1,-310)
panel.BackgroundColor3=Color3.fromRGB(22,25,32)
panel.Parent=gui;Theme.surface(panel)
local touch = Archive.box(gui,"Touch",Theme.Archive.Content)
touch.BackgroundTransparency = 1
touch.Size = UDim2.fromScale(1,1)
local function arrange()
 local mobile = UIS.TouchEnabled or gui.AbsoluteSize.X<800 or gui.AbsoluteSize.Y<500
 touch.Visible = mobile
 panel.Visible = not mobile
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
UIS:GetPropertyChangedSignal("TouchEnabled"):Connect(arrange)
arrange()
local layout=Instance.new("UIListLayout")
layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=panel
local order=0
local function label(text: string): TextLabel
 local l=Instance.new("TextLabel");order+=1;l.LayoutOrder=order
 l.Size=UDim2.new(1,0,0,28)
 l.BackgroundTransparency=1
 l.TextColor3=Color3.new(1,1,1)
 l.TextSize=16
 l.Text=text
 l.Parent=panel;l.Font=Enum.Font.Gotham;l.TextColor3=Color3.fromRGB(235,226,207)
 return l
end
local title=label("")
local info=label("Face a golem to attack")
local combo=label("Combo: 0")
local comboUntil=0
local loot=label("Loot: none yet")
local reinforcement=label("J: Reinforcement OFF | Q: Dash")
local dashUntil=0
local dashButton=Instance.new("TextButton")
dashButton.Size=UDim2.fromOffset(100,40)
dashButton.Position=UDim2.new(1,-420,1,-55)
dashButton.Text="Dash [Q]"
dashButton.Parent=gui;Theme.button(dashButton)
dashButton.Activated:Connect(function() remote:FireServer("Utility","Q") end)
CAS:BindActionAtPriority("AscensionDash",function(_,state)
 if Archive.isOpen() or Players.LocalPlayer:GetAttribute("InsideShop") or UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
 if state==Enum.UserInputState.Begin then remote:FireServer("Utility","Q") end
 return Enum.ContextActionResult.Sink
end,false,Enum.ContextActionPriority.High.Value,Enum.KeyCode.Q)
local slots=label("1 Melee | 2 Sword | 3 Power | G Form")
local slot="Melee"
local buttons: {[string]:TextButton}={}
local cooldowns: {[string]:number}={}
local function attack(key: string)
 remote:FireServer(slot,key)
end
for _,key in {"M1","Z","X","C","V"} do
 local b=Instance.new("TextButton");order+=1;b.LayoutOrder=order
 b.Size=UDim2.new(1,0,0,20)
 b.TextSize=15
 b.TextColor3=Color3.new(1,1,1)
 b.BackgroundColor3=Color3.fromRGB(45,50,62)
 b.Parent=panel;Theme.button(b)
 buttons[key]=b
 b.Activated:Connect(function() attack(key) end)
end
local actions = {} :: {[string]: TextButton}
local function control(key: string, caption: string, callback: () -> ())
 local b = Archive.button(touch,key,caption)
 b.TextSize = 13
 b.Activated:Connect(function()
  if not Archive.isOpen() then callback() end
 end)
 actions[key] = b
 return b
end
for i,name in {"Melee","Sword","Power"} do
 local b = control(name,name,function()
  slot=name
  remote:FireServer("Equip",slot)
 end)
 b.Size=UDim2.fromOffset(64,44)

end
for i,key in {"M1","Z","X","C","V"} do
 local b=control(key,if key=="M1" then "Hit" else key,function() attack(key) end)
 b.Size=UDim2.fromOffset(48,48)

end
for i,key in {"J","G"} do
 local b=control(key,if key=="J" then "Reinf." else "Form",function() remote:FireServer("Utility",key) end)
 b.Size=UDim2.fromOffset(66,44)
 b.Position=UDim2.new(1,-78-(i-1)*70,0,56)
end
local function placeControls()
 local narrow=gui.AbsoluteSize.X<510
 for i,name in {"Melee","Sword","Power"} do
  actions[name].Position=UDim2.new(.5,-100+(i-1)*68,0,if narrow then 112 else 6)
 end
 local short=gui.AbsoluteSize.Y<306
 for i,key in {"M1","Z","X","C","V"} do
  actions[key].Position=UDim2.new(1,-58-(i-1)*52,1,if short then -119 else -166)
 end
 dashButton.Size=UDim2.fromOffset(88,44)
 dashButton.Position=if touch.Visible then UDim2.new(1,-240,0,56) else UDim2.new(1,-430,1,-55)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeControls)
touch:GetPropertyChangedSignal("Visible"):Connect(placeControls)
placeControls()
local function refresh()
 if os.clock()>comboUntil then combo.Text="Combo: 0" end
 local remaining=math.max(0,dashUntil-os.clock())
 dashButton.Text=if remaining>0 then string.format("Dash %.1fs",remaining) elseif touch.Visible then "Dash" else "Dash [Q]"
 title.Text="TRAINING | "..slot
 local id=tostring(Players.LocalPlayer:GetAttribute("EquippedPower") or "flame")
 local stage=tonumber(Players.LocalPlayer:GetAttribute("PowerStage")) or 1
 local name=slot
 if slot=="Power" then
  name=if id=="kitsune" then "Kitsune" elseif id=="plasma" then "Plasma" elseif id=="lightning" then (if stage>=5 then "ThunderGod" elseif stage==4 then "Thunderstorm" else "Lightning") else (if stage>=5 then "Solar" elseif stage==4 then "Inferno" else "Power")
  title.Text="TRAINING | "..require(ReplicatedStorage.Shared.PowerRules).name(id,stage)
 end
 local group=(Definitions :: any)[name]
 for _,mode in {"Melee","Sword","Power"} do
  actions[mode].BackgroundColor3=if slot==mode then Theme.Archive.Active else Theme.Archive.Tab
  actions[mode].TextColor3=if slot==mode then Theme.Archive.Gold else Theme.Archive.Ink
 end
 for key,b in pairs(buttons) do
  local a=group[key]
  b.Visible=a~=nil
  actions[key].Visible=a~=nil
  if a then
   local left=math.max(0,(cooldowns[slot..":"..key] or 0)-os.clock())
   b.BackgroundColor3=if left>0 then Color3.fromRGB(35,39,45) else Color3.fromRGB(43,57,62)
   actions[key].Text=if left>0 then string.format("%.1f",left) elseif key=="M1" then "Hit" else key
   actions[key].TextColor3=if left>0 then Theme.Archive.Muted else Theme.Archive.Gold
   b.Text=key.."  "..a.Name..(if left>0 then string.format(" (%.1fs)",left) else "")
  end
 end
end
UIS.InputBegan:Connect(function(input,processed)
 if processed or Archive.isOpen() or Players.LocalPlayer:GetAttribute("InsideShop") or UIS:GetFocusedTextBox() then return end
 local k=input.KeyCode
 if k==Enum.KeyCode.One then slot="Melee"; remote:FireServer("Equip",slot)
 elseif k==Enum.KeyCode.Two then slot="Sword"; remote:FireServer("Equip",slot)
 elseif k==Enum.KeyCode.Three then slot="Power"; remote:FireServer("Equip",slot)
 elseif k==Enum.KeyCode.G then remote:FireServer("Utility","G")
 elseif k==Enum.KeyCode.J then remote:FireServer("Utility",k.Name)
 elseif input.UserInputType==Enum.UserInputType.MouseButton1 then attack("M1")
 elseif k==Enum.KeyCode.Z or k==Enum.KeyCode.X or k==Enum.KeyCode.C or k==Enum.KeyCode.V then attack(k.Name)
 end
 refresh()
end)
remote.OnClientEvent:Connect(function(kind,a,b,c)
 if kind=="Dash" then dashUntil=os.clock()+a
 elseif kind=="Cooldown" then cooldowns[a..":"..b]=os.clock()+c
 elseif kind=="Hit" then
  info.Text=string.format("Hit: %.1f damage",a)
  combo.Text="Combo: "..tostring(b)
  comboUntil=os.clock()+2.5
  if typeof(c)=="Vector3" then
   local anchor=Instance.new("Part")
   anchor.Anchored=true
   anchor.CanCollide=false
   anchor.CanQuery=false
   anchor.CanTouch=false
   anchor.Transparency=1
   anchor.Position=c+Vector3.new(0,4,0)
   anchor.Parent=workspace
   local billboard=Instance.new("BillboardGui")
   billboard.Size=UDim2.fromOffset(100,50)
   billboard.AlwaysOnTop=true
   billboard.Parent=anchor
   local number=Instance.new("TextLabel")
   number.Size=UDim2.fromScale(1,1)
   number.BackgroundTransparency=1
   number.TextColor3=Color3.fromRGB(255,190,80)
   number.TextStrokeTransparency=0.3
   number.TextSize=24
   number.Text=string.format("%.1f",a)
   number.Parent=billboard
   TweenService:Create(anchor,TweenInfo.new(0.7),{Position=anchor.Position+Vector3.new(0,3,0)}):Play()
   TweenService:Create(number,TweenInfo.new(0.7),{TextTransparency=1,TextStrokeTransparency=1}):Play()
   Debris:AddItem(anchor,0.8)
  end
 elseif kind=="Loot" then loot.Text=string.format("+%d ore | Gold %d | XP %d",a,b,c)
 elseif kind=="Reinforcement" then actions.J.TextColor3=if a then Theme.Archive.Gold else Theme.Archive.Ink; reinforcement.Text="J: Reinforcement "..(if a then "ON" else "OFF").." | Q: Dash"
 end
 refresh()
end)
refresh()
task.spawn(function() while gui.Parent do task.wait(0.1); refresh() end end)

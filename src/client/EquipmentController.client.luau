--!strict
local Theme=require(game:GetService("ReplicatedStorage").Shared.UITheme)
local player=game:GetService("Players").LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AscensionRemotes"):WaitForChild("ProgressionAction") :: RemoteEvent
local gui=Instance.new("ScreenGui");gui.Name="AscensionEquipment";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local toggle=Instance.new("TextButton");toggle.Size=UDim2.fromOffset(120,32);toggle.Position=UDim2.new(0.5,75,0,10);toggle.Text="Equipment";toggle.Parent=gui;Theme.button(toggle)
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(360,400);panel.AnchorPoint=Vector2.new(0.5,0.5);panel.Position=UDim2.fromScale(0.5,0.5);panel.BackgroundColor3=Color3.fromRGB(25,30,40);panel.Visible=false;panel.Parent=gui;Theme.surface(panel)
local function button(parent:Instance,label:string,action:string):TextButton
 local b=Instance.new("TextButton");b.Size=UDim2.new(1,0,0,32);b.Text=label;b.TextSize=15;b.Parent=parent;Theme.button(b);b.Activated:Connect(function() remote:FireServer(action) end);return b
end
local a=button(panel,"Roll cloak — 50 Gold","RollAccessory")
local b=button(panel,"Roll ring — 50 Gold","RollTrinket");b.Position=UDim2.fromOffset(0,34)
local odds=Instance.new("TextLabel");odds.Size=UDim2.new(1,0,0,44);odds.Position=UDim2.fromOffset(0,68);odds.Text="Common 60% | Rare 25% | Epic 12% | Legendary 3%\nEach stat: 25%";odds.TextSize=13;odds.Parent=panel;odds.BackgroundTransparency=1;odds.TextColor3=Color3.fromRGB(220,210,190);odds.Font=Enum.Font.Gotham
local list=Instance.new("ScrollingFrame");list.Position=UDim2.fromOffset(0,114);list.Size=UDim2.new(1,0,1,-114);list.CanvasSize=UDim2.fromOffset(0,0);list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.Parent=panel;list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=5
local layout=Instance.new("UIListLayout");layout.Parent=list
local function refresh()
 for _,child in list:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
 local raw=tostring(player:GetAttribute("GearList") or "")
 if raw=="" then return end
 local rev=tostring(player:GetAttribute("GearRevision") or 0)
 for i,label in string.split(raw,"\n") do
  local row=Instance.new("Frame");row.Size=UDim2.new(1,-8,0,66);row.LayoutOrder=i;row.Parent=list;Theme.surface(row)
  local equip=button(row,label,"Gear:"..rev..":"..i)
  local rarity=string.match(label,"^%a+");if rarity then equip.TextColor3=(Theme.Rarity :: any)[rarity] or equip.TextColor3 end
  for j,op in {"Lock","Unequip","Salvage"} do
   local action=button(row,op,"Manage:"..op..":"..rev..":"..i);action.Size=UDim2.new(1/3,-2,0,30);action.Position=UDim2.new((j-1)/3,0,0,34)
   if op=="Salvage" then
    action.Text="Salvage"
    action.Active=false
    action:Destroy()
    local confirm=Instance.new("TextButton");confirm.Size=UDim2.new(1/3,-2,0,30);confirm.Position=UDim2.new(2/3,0,0,34);confirm.Text="Salvage";confirm.Parent=row;Theme.button(confirm)
    local armed=false
    confirm.Activated:Connect(function() if armed then remote:FireServer("Manage:Salvage:"..rev..":"..i);armed=false;confirm.Text="Salvage" else armed=true;confirm.Text="Confirm?" end end)
   end
  end
 end
end
toggle.Activated:Connect(function() panel.Visible=not panel.Visible;if panel.Visible then refresh() end end)
player:GetAttributeChangedSignal("GearList"):Connect(refresh)
player:GetAttributeChangedSignal("GearRevision"):Connect(refresh)

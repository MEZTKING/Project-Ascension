--!strict
local Theme=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UITheme"))
local player=game:GetService("Players").LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AscensionRemotes"):WaitForChild("ProgressionAction") :: RemoteEvent
local A = require(script.Parent:WaitForChild("Archive"))
local panel = A.scroll(A.pages.Equipment,"EquipmentList")
A.list(panel)
local function button(parent:Instance,label:string,action:string):TextButton
 local b = A.button(parent,action,label)
 b.TextTruncate = Enum.TextTruncate.AtEnd
 b.Activated:Connect(function() remote:FireServer(action) end)
 return b
end
button(panel,"Roll cloak — 50 Gold","RollAccessory").LayoutOrder = 1
button(panel,"Roll ring — 50 Gold","RollTrinket").LayoutOrder = 2
local odds = A.label(panel,"Common 60%   Rare 25%   Epic 12%   Legendary 3%\nEach stat has a 25% chance",13,Theme.Archive.Muted)
odds.Size = UDim2.new(1,-8,0,60)
odds.TextWrapped = true
odds.LayoutOrder = 3
local list = Instance.new("Frame")
list.BackgroundTransparency = 1
list.Size = UDim2.new(1,-8,0,0)
list.AutomaticSize = Enum.AutomaticSize.Y
list.LayoutOrder = 4
list.Parent = panel
A.list(list)
local function refresh()
 for _,child in list:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
 local raw=tostring(player:GetAttribute("GearList") or "")
 if raw=="" then return end
 local rev=tostring(player:GetAttribute("GearRevision") or 0)
 for i,label in string.split(raw,"\n") do
  local row=Instance.new("Frame");row.Size=UDim2.new(1,0,0,94);row.LayoutOrder=i;row.Parent=list;Theme.surface(row)
  local equip=button(row,label,"Gear:"..rev..":"..i)
  local rarity=string.match(label,"^%a+");if rarity then equip.TextColor3=(Theme.Rarity :: any)[rarity] or equip.TextColor3 end
  for j,op in {"Lock","Unequip"} do
   local action=button(row,op,"Manage:"..op..":"..rev..":"..i);action.Size=UDim2.new(1/3,-2,0,42);action.Position=UDim2.new((j-1)/3,0,0,50)
   if op=="Lock" and label:find("[Locked]",1,true) then action.Text="Unlock" end
  end
  local confirm = A.button(row,"Salvage","Salvage")
  confirm.Size = UDim2.new(1/3,-2,0,42)
  confirm.Position = UDim2.new(2/3,0,0,50)
  local armed = false
  confirm.Activated:Connect(function()
   if armed then
    remote:FireServer("Manage:Salvage:"..rev..":"..i)
    armed=false
    confirm.Text="Salvage"
   else
    armed=true
    confirm.Text="Confirm?"
   end
  end)
 end
end
A.pages.Equipment:GetPropertyChangedSignal("Visible"):Connect(refresh)
player:GetAttributeChangedSignal("GearList"):Connect(refresh)
player:GetAttributeChangedSignal("GearRevision"):Connect(refresh)

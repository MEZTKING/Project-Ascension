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
local cloak=button(panel,"Roll cloak — 50 Gold","RollAccessory")
local ring=button(panel,"Roll ring — 50 Gold","RollTrinket")
local balance=A.label(panel,"",14,Theme.Archive.Gold)
balance.Size=UDim2.new(1,-8,0,24)
balance.LayoutOrder=0
local newest=A.label(panel,"",14,Theme.Archive.Muted)
newest.Size=UDim2.new(1,-8,0,22)
newest.LayoutOrder=1
newest.TextTruncate=Enum.TextTruncate.AtEnd
cloak.LayoutOrder=2
ring.LayoutOrder=3
local function updateBalance()
 local gold=player:GetAttribute("Gold") or 0
 local raw=player:GetAttribute("GearList") or ""
 local count=if raw=="" then 0 else #string.split(raw,"\n")
 newest.Visible=count>0
 newest.Text="Newest   "..(raw:match("[^\n]+$") or "")
 local message=if count>=100 then "Gear full" elseif gold<50 then ("%d more to roll"):format(50-gold) else ("%d/100 gear"):format(count)
 balance.Text=("%d Gold   •   %s"):format(gold,message)
 for _,b in {cloak,ring} do
  b.Interactable=gold>=50 and count<100
  b.TextTransparency=if b.Interactable then 0 else .35
 end
end
player:GetAttributeChangedSignal("Gold"):Connect(updateBalance)
player:GetAttributeChangedSignal("GearList"):Connect(updateBalance)
updateBalance()
local odds = A.label(panel,"Common 60%   Rare 25%   Epic 12%   Legendary 3%\nEach stat has a 25% chance",13,Theme.Archive.Muted)
odds.Size = UDim2.new(1,-8,0,48)
odds.TextWrapped = true
odds.LayoutOrder = 4
local list = Instance.new("Frame")
list.BackgroundTransparency = 1
list.Size = UDim2.new(1,-8,0,0)
list.AutomaticSize = Enum.AutomaticSize.Y
list.LayoutOrder = 5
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

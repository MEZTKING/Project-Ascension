--!strict
local Theme=require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UITheme"))
-- Minimal read-only inventory prototype. Press B or tap Inventory.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local player = Players.LocalPlayer
local items = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ItemDatabase") :: ModuleScript)
local remote = ReplicatedStorage:WaitForChild("AscensionRemotes"):WaitForChild("GetInventory") :: RemoteFunction
local gui = Instance.new("ScreenGui")
gui.Name = "AscensionInventory"
gui.ResetOnSpawn = false
 gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.fromOffset(120,40)
toggle.Position = UDim2.fromOffset(12,80)
toggle.Text = "Inventory [B]"
toggle.TextSize = 18
toggle.Parent=gui;Theme.button(toggle)
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5,0.5)
panel.Position = UDim2.fromScale(0.5,0.5)
panel.Size = UDim2.fromScale(0.7,0.65)
panel.BackgroundColor3 = Color3.fromRGB(24,27,34)
panel.Visible = false
panel.Parent=gui;Theme.surface(panel)
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1,0,0,40)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.new(1,1,1)
status.Text = "Inventory"
status.TextSize = 22
status.Parent = panel;status.Font=Enum.Font.GothamBold
local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.fromOffset(0,40)
scroll.Size = UDim2.new(1,0,1,-40)
scroll.BackgroundTransparency = 1
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.fromOffset(0,0)
scroll.Parent=panel
local search = Instance.new("TextBox")
search.Size = UDim2.new(1,-24,0,40)
search.Position = UDim2.fromOffset(12,44)
search.PlaceholderText = "Search inventory..."
search.Text = ""
search.ClearTextOnFocus = false
search.TextColor3 = Color3.fromRGB(235,226,207)
search.Font = Enum.Font.Gotham
search.TextSize = 16
Theme.surface(search)
search.Parent = panel
scroll.Position = UDim2.fromOffset(12,94)
scroll.Size = UDim2.new(1,-24,1,-106)
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,6)
layout.Parent = scroll
local function filter()
 local query = string.lower(search.Text)
 for _, child in scroll:GetChildren() do
  if child:IsA("TextLabel") then child.Visible = string.find(string.lower(child.Text),query,1,true) ~= nil end
 end
end
search:GetPropertyChangedSignal("Text"):Connect(filter)
local busy = false
local function refresh()
 if busy then return end
 busy = true
 status.Text = "Loading..."
 local ok, response = pcall(function() return remote:InvokeServer() end)
 busy = false
 if not ok or type(response) ~= "table" or not response.Ok or type(response.Items) ~= "table" then
  status.Text = "Inventory unavailable; reopen to retry"
  return
 end
 for _, child in scroll:GetChildren() do if child:IsA("TextLabel") then child:Destroy() end end
 local ids = {}
 for id in pairs(response.Items) do table.insert(ids,id) end
 table.sort(ids)
 for _, id in ids do
  local definition = items[id]
  local row = Instance.new("TextLabel")
  row.Size = UDim2.new(1,-12,0,32)
  row.BackgroundTransparency = 1
  row.TextColor3 = Color3.new(1,1,1)
  row.TextSize = 18
  row.Text = (if definition then definition.Name else id) .. "  x" .. tostring(response.Items[id])
  row.Parent = scroll;Theme.surface(row);row.Font=Enum.Font.Gotham;row.TextColor3=Color3.fromRGB(235,226,207)
 end
 filter()
 status.Text = if #ids == 0 then "Inventory — empty" else "Inventory — "..tostring(#ids).." item types"
end
local function togglePanel()
 panel.Visible = not panel.Visible
 print("[Inventory] Panel visible:", panel.Visible)
 toggle.Text = if panel.Visible then "Close [B]" else "Inventory [B]"
 if panel.Visible then task.spawn(refresh) end
end
toggle.Activated:Connect(togglePanel)
ContextActionService:BindActionAtPriority("AscensionInventoryToggle", function(_, state)
 if UserInputService:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
 if state == Enum.UserInputState.Begin then togglePanel() end
 return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.B)
print("[Inventory] Controller ready")

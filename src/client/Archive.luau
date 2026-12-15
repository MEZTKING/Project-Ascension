--!strict
-- One shared menu for the client controllers. Figma 1:10 at 1440 x 900.
local player = game:GetService("Players").LocalPlayer
local Theme = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UITheme"))
local C = Theme.Archive
local A = {}
local px = UDim2.fromOffset

function A.box(parent: Instance, name: string, color: Color3)
 local frame = Instance.new("Frame")
 frame.Name = name
 frame.BorderSizePixel = 0
 frame.BackgroundColor3 = color
 Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
 frame.Parent = parent
 return frame
end

function A.label(parent: Instance, value: string, size: number, color: Color3, bold: boolean?)
 local label = Instance.new("TextLabel")
 label.BackgroundTransparency = 1
 label.Text = value
 label.Font = if bold then Enum.Font.GothamBold else Enum.Font.Gotham
 label.TextSize = size
 label.TextColor3 = color
 label.TextXAlignment = Enum.TextXAlignment.Left
 label.TextTruncate = Enum.TextTruncate.AtEnd
 label.Parent = parent
 return label
end

function A.button(parent: Instance, name: string, caption: string)
 local button = Instance.new("TextButton")
 button.Name = name
 button.Text = caption
 Theme.button(button)
 button.BackgroundColor3 = C.Tab
 button.Size = UDim2.new(1,-8,0,44)
 button.Parent = parent
 return button
end

function A.scroll(parent: Instance, name: string, horizontal: boolean?)
 local sc = Instance.new("ScrollingFrame")
 sc.Name = name
 sc.BackgroundTransparency = 1
 sc.BorderSizePixel = 0
 sc.CanvasSize = px(0,0)
 sc.AutomaticCanvasSize = if horizontal then Enum.AutomaticSize.X else Enum.AutomaticSize.Y
 sc.ScrollingDirection = if horizontal then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y
 sc.ScrollBarThickness = 4
 sc.ScrollBarImageColor3 = C.Mint
 sc.Size = UDim2.fromScale(1,1)
 sc.Parent = parent
 return sc
end

function A.list(parent: Instance, horizontal: boolean?, gap: number?)
 local list = Instance.new("UIListLayout")
 list.SortOrder = Enum.SortOrder.LayoutOrder
 list.FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
 list.Padding = UDim.new(0,gap or 8)
 list.Parent = parent
 return list
end

local gui = Instance.new("ScreenGui")
gui.Name = "AscensionInventory"
gui.DisplayOrder = 20
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local open = A.button(gui,"Open","Inventory [B]")
open.Position = px(12,80)
open.Size = px(120,42)
local root = A.box(gui,"Archive",C.Canvas)
root.Visible = false
root.Active = true
root.Size = UDim2.fromScale(1,1)
local sidebar = A.box(root,"Sidebar",C.Sidebar)
local brand = A.label(sidebar,"ASCENSION",24,C.Gold,true)
brand.Position = px(24,22)
brand.Size = UDim2.new(1,-28,0,32)
local subtitle = A.label(sidebar,"THE ARCHIVE",12,C.Mint,true)
subtitle.Position = px(25,60)
subtitle.Size = px(150,18)
local nav = A.scroll(sidebar,"Navigation",true)
local layout = A.list(nav)
local content = A.box(root,"Content",C.Content)
local title = A.label(content,"",32,C.Ink,true)
local hint = A.label(content,"",15,C.Muted)
local close = A.button(content,"Close","×")
close.Modal = true
close.TextSize = 24
close.Size = px(42,42)
local body = Instance.new("Frame")
body.Name = "Body"
body.BackgroundTransparency = 1
body.Parent = content
local names = {"Inventory","Equipment","Powers","Stats","Collection"}
local descriptions = {
 Inventory="All your treasures, materials and abilities",
 Equipment="Roll and manage cloaks and rings",
 Powers="Unlock, equip and evolve your powers",
 Stats="Spend points earned by levelling up",
 Collection="Items discovered, including consumed stacks",
}
local buttons: {[string]: TextButton} = {}
A.pages = {} :: {[string]: Frame}

function A.show(name: string?)
 open.Visible = name == nil
 root.Visible = name ~= nil
 for key,page in A.pages do
  page.Visible = key == name
  buttons[key].TextColor3 = if page.Visible then C.Gold else C.Muted
  buttons[key].Font = if page.Visible then Enum.Font.GothamBold else Enum.Font.Gotham
 end
 if name then
  title.Text = string.upper(name)
  hint.Text = descriptions[name]
 end
end

for i,name in names do
 local page = Instance.new("Frame")
 page.Name = name
 page.Size = UDim2.fromScale(1,1)
 page.BackgroundTransparency = 1
 page.Visible = false
 page.Parent = body
 A.pages[name] = page
 local b = A.button(nav,name,name)
 b.LayoutOrder = i
 b.BackgroundTransparency = 1
 local stroke = b:FindFirstChildOfClass("UIStroke")
 if stroke then stroke:Destroy() end
 b.Activated:Connect(function() A.show(name) end)
 buttons[name] = b
end

local function resize()
 local size = root.AbsoluteSize
 local compact = size.X < 900 or size.Y < 575
 local margin = if compact then 6 else math.min(40,math.floor(size.Y*.045))
 local left = if compact then 6 else math.floor(size.X*.02)
 local width = math.clamp(math.floor(size.X/6),205,240)
 local pad = if compact then 10 else math.min(36,math.floor(size.X*.025))
 sidebar.Position = px(left,margin)
 sidebar.Size = if compact then UDim2.new(1,-2*left,0,48) else UDim2.new(0,width,1,-2*margin)
 brand.Visible = not compact
 subtitle.Visible = not compact
 nav.Position = if compact then px(0,0) else px(24,116)
 nav.Size = if compact then UDim2.fromScale(1,1) else UDim2.new(1,-24,1,-116)
 layout.FillDirection = if compact then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
 layout.Padding = UDim.new(0,if compact then 0 else 22)
 for _,b in buttons do
  b.Size = if compact then px(math.max(96,math.floor((size.X-12)/5)),44) else UDim2.new(1,0,0,44)
  b.TextSize = if compact then 14 else 17
  b.TextXAlignment = if compact then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
 end
 local x = if compact then left else left+width+20
 local y = if compact then 58 else margin
 content.Position = px(x,y)
 content.Size = UDim2.new(1,-x-left,1,-y-margin)
 title.TextSize = if compact then 20 else 32
 title.Position = px(pad,if compact then 2 else 28)
 title.Size = UDim2.new(1,-pad-64,0,42)
 hint.Visible = not compact
 hint.Position = px(pad,76)
 hint.Size = UDim2.new(1,-2*pad,0,22)
 close.Position = UDim2.new(1,-pad-42,0,if compact then 2 else 28)
 local top = if compact then 48 else 130
 body.Position = px(pad,top)
 body.Size = UDim2.new(1,-2*pad,1,-top-pad)
end

root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
open.Activated:Connect(function() A.show("Inventory") end)
close.Activated:Connect(function() A.show(nil) end)
-- Keep the world visible on short phone viewports. Expand one HUD at a time.
local huds: {[string]: Frame} = {}
function A.hud(panel: Frame, name: string, right: boolean)
 huds[name] = panel
 local toggle = A.button(gui,name,name)
 toggle.Size = px(106,40)
 local position = panel.Position
 local anchor = panel.AnchorPoint
 local scale = Instance.new("UIScale",panel)
 local function update()
  local size = root.AbsoluteSize
  local compact = size.X<800 or size.Y<500
  toggle.Visible = compact and not root.Visible
  toggle.Position = if right then UDim2.new(1,-116,0,56) else px(12,56)
  open.Position = if compact then px(12,8) else px(12,80)
  panel.Visible = not compact
  panel.AnchorPoint = if compact then Vector2.new(.5,.5) else anchor
  panel.Position = if compact then UDim2.fromScale(.5,.5) else position
  scale.Scale = if compact then math.min(1,(size.Y-12)/panel.Size.Y.Offset,(size.X-12)/panel.Size.X.Offset) else 1
 end
 toggle.Activated:Connect(function()
  local show = not panel.Visible
  for _,other in huds do other.Visible = false end
  panel.Visible = show
 end)
 root:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
 root:GetPropertyChangedSignal("Visible"):Connect(update)
 update()
end
function A.isOpen()
 return root.Visible
end
return A

--!strict
local A = require(script.Parent:WaitForChild("Archive"))
local mark = require(script.Parent:WaitForChild("ArchiveMark"))
local player = game:GetService("Players").LocalPlayer
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local items = require(shared:WaitForChild("ItemDatabase"))
local rules = require(shared:WaitForChild("PowerRules"))
local C = require(shared:WaitForChild("UITheme")).Archive
local remote = shared.Parent:WaitForChild("AscensionRemotes"):WaitForChild("GetInventory") :: RemoteFunction
local px = UDim2.fromOffset
-- Draft marks and display rarities from Figma, independent of combat tuning.
local styles: {[string]: {string}} = {
 flame={"e98d52","COMMON"}, lightning={"68bafa","RARE"},
 iron_ore={"9caeaa","COMMON"}, solar_crystal={"ac85e8","EPIC"},
 training_sword={"d0c0a3","COMMON"}, spirit_fragment={"79d9c8","EPIC"},
 fusion_stone={"829de0","RARE"}, solar_ring={"f1bd61","LEGENDARY"},
}
local order = {"flame","lightning","iron_ore","solar_crystal","training_sword","spirit_fragment","fusion_stone","solar_ring"}
local tabs = {"All","Powers","Materials","Weapons","Trinkets"}
local categories = {Power="Powers", Material="Materials", Sword="Weapons", Trinket="Trinkets"}
local page = A.pages.Inventory
local toolbar = A.box(page,"Field",C.Field)
local search = Instance.new("TextBox")
search.Name = "Search"
search.Text = ""
search.PlaceholderText = "Search items..."
search.ClearTextOnFocus = false
search.BackgroundTransparency = 1
search.TextColor3 = C.Ink
search.PlaceholderColor3 = C.Muted
search.Font = Enum.Font.Gotham
search.TextSize = 16
search.TextXAlignment = Enum.TextXAlignment.Left
search.Position = px(14,0)
search.Size = UDim2.new(1,-28,1,0)
search.Parent = toolbar
local purse = A.box(page,"Purse",C.Purse)
local gold = A.label(purse,"",16,C.Gold,true)
gold.Size = UDim2.new(1,-22,1,0)
gold.Position = px(20,0)
mark(purse,"gold",C.Gold,.38).Position = UDim2.new(0,16,.5,0)
gold.TextXAlignment = Enum.TextXAlignment.Center
local function balance()
 local value = tostring(player:GetAttribute("Gold") or 0)
 local formatted = value:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
 gold.Text = formatted.." GOLD"
end
player:GetAttributeChangedSignal("Gold"):Connect(balance)
balance()

local filters = A.scroll(page,"Filters",true)
local layout = A.list(filters,true,15)
local list = A.scroll(page,"Cards")
local grid = Instance.new("UIGridLayout")
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = list
local status = A.label(page,"",15,C.Muted)
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Center
local selected = "All"
local buttons: {[string]: TextButton} = {}
local snapshot: any = nil
local message = ""
local function card(id: string, name: string, category: string, detail: string, index: number)
 local style = styles[id] or {"74ada8",""}
 local accent = Color3.fromHex(style[1])
 local frame = A.box(list,id,C.Card)
 frame.LayoutOrder = index
 local short = page.AbsoluteSize.Y<260
 local art = A.box(frame,"Artwork",C.Art)
 art.Position = UDim2.new(.09,0,0,12)
 art.Size = UDim2.new(.82,0,1,-96)
 if short then
  art.Position = px(8,8)
  art.Size = UDim2.new(.28,0,1,-16)
 end
 mark(art,id,accent,if short then .75 else 1)
 local function line(value: string, offset: number, size: number, color: Color3, bold: boolean?)
  local label = A.label(frame,value,size,color,bold)
  label.Position = UDim2.new(.07,0,1,offset)
  label.Size = UDim2.new(.86,0,0,20)
  if short then
   label.Position = UDim2.new(.28,16,1,offset)
   label.Size = UDim2.new(.72,-20,0,20)
   label.TextSize = size-1
  end
 end
 line(name:upper(),-78,14,C.Ink,true)
 local kind = if category=="Sword" then "WEAPON" else category:upper()
 line(kind..(if style[2]=="" then "" else " · "..style[2]),-53,12,accent)
 line(detail,-30,12,C.Muted)
end

local function render()
 for _,child in list:GetChildren() do
  if child:IsA("Frame") then child:Destroy() end
 end
 list.CanvasPosition = Vector2.zero
 for name,b in buttons do
  b.BackgroundColor3 = if name==selected then C.Active else C.Tab
  b.TextColor3 = if name==selected then C.Gold else C.Ink
 end
 status.Text = message
 if not snapshot then return end
 local collection = page == A.pages.Collection
 local source = if collection then snapshot.Collection else snapshot.Items
 local ids = table.clone(order)
 local extra = {}
 for id in source do
  if not table.find(order,id) then table.insert(extra,id) end
 end
 if not collection then
  for id in snapshot.Powers do
   if not source[id] and not table.find(order,id) then table.insert(extra,id) end
  end
 end
 table.sort(extra)
 for _,id in extra do table.insert(ids,id) end
 local query = search.Text:lower()
 local count = 0
 for _,id in ids do
  local power = if collection then nil else snapshot.Powers[id]
  if not source[id] and not power then continue end
  local def = items[id]
  local category = if power then "Power" elseif def then def.Category else "Other"
  local name = if def then def.Name else id
  if power then name = rules.name(id,power.Evolution) end
  if selected~="All" and categories[category]~=selected then continue end
  if not string.find((name.." "..id.." "..category):lower(),query,1,true) then continue end
  local quantity = snapshot.Items[id]
  local detail = if collection then "DISCOVERED" elseif power then "MASTERY "..power.Mastery else "OWNED"
  if quantity then detail ..= "   ×"..quantity end
  count += 1
  card(id,name,category,detail,count)
 end
 if count==0 then
  status.Text = if query~="" or selected~="All" then "No matching items" else "Nothing collected yet"
 end
end

for i,name in tabs do
 local b = A.button(filters,name,name:upper())
 b.LayoutOrder = i
 b.TextSize = 12
 b.Activated:Connect(function() selected=name; render() end)
 buttons[name] = b
end
search:GetPropertyChangedSignal("Text"):Connect(render)
local shortCards = false
local function resize()
 local size = page.AbsoluteSize
 if shortCards ~= (size.Y<260) then
  shortCards = size.Y<260
  render()
 end
 local compact = size.Y<420 or size.X<720
 local width = math.clamp(math.floor(size.X*.26),112,218)
 toolbar.Size = px(math.min(640,math.max(1,size.X-width-10)),44)
 purse.Size = px(width,44)
 purse.Position = UDim2.new(1,-width,0,0)
 gold.TextSize = if width<160 then 12 else 16
 filters.Position = px(0,if compact then 48 else 69)
 filters.Size = UDim2.new(1,0,0,48)
 layout.Padding = UDim.new(0,if compact then 6 else 15)
 for name,b in buttons do
  b.Size = px(if name=="All" then 70 elseif compact then 100 else 130,42)
 end
 local top = if compact then 98 else 147
 list.Position = px(0,top)
 list.Size = UDim2.new(1,0,1,-top)
 status.Position = list.Position
 status.Size = list.Size
 local columns = math.clamp(math.floor(size.X/(if size.Y<260 then 218 else 175)),1,4)
 local gap = if compact then 10 else 20
 grid.CellPadding = px(gap,gap)
 grid.CellSize = px(math.max(1,math.floor((size.X-8-gap*(columns-1))/columns)),if size.Y<260 then 90 elseif compact then 162 else 206)
end

local generation = 0
local nextRead = 0
local function load()
 generation += 1
 local request = generation
 snapshot = nil
 message = "Loading…"
 render()
 for _=1,3 do
  if nextRead>os.clock() then task.wait(nextRead-os.clock()) end
  if request~=generation or not page.Visible then return end
  nextRead = os.clock()+1.1
  local ok,data = pcall(function() return remote:InvokeServer() end)
  if request~=generation or not page.Visible then return end
  if not ok or type(data)~="table" then break end
  if data.Ok then
   snapshot = data
   message = ""
   render()
   return
  end
  if data.Reason~="RateLimited" and data.Reason~="NotReady" then break end
 end
 message = "Inventory unavailable. Reopen to retry."
 render()
end
for _,target in {A.pages.Inventory,A.pages.Collection} do
 target:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 target:GetPropertyChangedSignal("Visible"):Connect(function()
  if not target.Visible then search:ReleaseFocus(); return end
  page = target
  for _,object in {toolbar,purse,filters,list,status} do object.Parent = page end
  resize()
  load()
 end)
end
game:GetService("ContextActionService"):BindActionAtPriority("AscensionInventoryToggle",function(_,state)
 if game:GetService("UserInputService"):GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
 if state==Enum.UserInputState.Begin then
  A.show(if A.isOpen() then nil else "Inventory")
 end
 return Enum.ContextActionResult.Sink
end,false,Enum.ContextActionPriority.High.Value,Enum.KeyCode.B)
if page.Visible then resize(); load() end

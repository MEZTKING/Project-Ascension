--!strict
local Schema = require(script.Parent.PlayerSchema)
local Validator = {}
local function integer(v: any, min: number, max: number): boolean
 return type(v) == "number" and v >= min and v <= max and v % 1 == 0
end
local function id(v: any): boolean
 return type(v) == "string" and #v <= 80 and #v > 0 and string.match(v, "^[%w_]+$") ~= nil
end
function Validator.valid(p: any): boolean
 if type(p) ~= "table" or p.SchemaVersion ~= 1 then return false end
 if not integer(p.Level,1,1000000) or not integer(p.Experience,0,1e12) or not integer(p.Gold,0,1e12) then return false end
 if type(p.Inventory) ~= "table" or type(p.Collection) ~= "table" or type(p.Powers) ~= "table" then return false end
 if p.Stats~=nil then
  if type(p.Stats)~="table" then return false end
  local total=0
  for k,v in pairs(p.Stats) do
   if not (k=="Vitality" or k=="Melee" or k=="Sword" or k=="Power") or not integer(v,0,300) then return false end
   total+=v
  end
  if total>(p.Level-1)*3 then return false end
 end
 if p.Gear~=nil then
  if type(p.Gear)~="table" or #p.Gear>100 then return false end
  local n=0
  for k,v in pairs(p.Gear) do
   n+=1
   if not integer(k,1,#p.Gear) or type(v)~="table" or (v.Slot~="Accessory" and v.Slot~="Trinket") or not integer(v.Tier,1,4) or (v.Locked~=nil and type(v.Locked)~="boolean") or v.Value~=v.Tier*2 or (v.Stat~="Vitality" and v.Stat~="Melee" and v.Stat~="Sword" and v.Stat~="Power") then return false end
  end
  if n~=#p.Gear then return false end
 end
 if p.EquippedGear~=nil then
  if type(p.EquippedGear)~="table" then return false end
  for slot,index in pairs(p.EquippedGear) do
   if (slot~="Accessory" and slot~="Trinket") or not integer(index,1,#(p.Gear or {})) or p.Gear[index].Slot~=slot then return false end
  end
 end
 local count = 0
 for k,v in pairs(p.Inventory) do
  count += 1
  if count > 5000 or not id(k) or not integer(v,1,999999) then return false end
 end
 count = 0
 for k,v in pairs(p.Collection) do
  count += 1
  if count > 20000 or not id(k) or v ~= true then return false end
 end
 count = 0
 for k,v in pairs(p.Powers) do
  count += 1
  if count > 5000 or not id(k) or type(v) ~= "table" or not integer(v.Mastery,0,1e9) or not integer(v.Evolution,1,100) then return false end
 end
 return p.EquippedPower == nil or (id(p.EquippedPower) and p.Powers[p.EquippedPower] ~= nil)
end
-- Explicit copy strips unexpected fields and isolates snapshots.
function Validator.copy(p: Schema.Profile): Schema.Profile
 local result = Schema.new()
 result.Gear={}
 for _,item in p.Gear or {} do table.insert(result.Gear,table.clone(item)) end
 result.EquippedGear=table.clone(p.EquippedGear or {})
 result.Stats = table.clone(p.Stats or {})
 result.Level = p.Level
 result.Experience = p.Experience
 result.Gold = p.Gold
 result.Inventory = table.clone(p.Inventory)
 result.Collection = table.clone(p.Collection)
 for k,v in pairs(p.Powers) do result.Powers[k] = {Mastery=v.Mastery,Evolution=v.Evolution} end
 result.EquippedPower = p.EquippedPower
 return result
end
return table.freeze(Validator)

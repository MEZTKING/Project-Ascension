--!strict
-- Pure server-side inventory operations. No yielding or client remotes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Items = require(ReplicatedStorage.Shared.ItemDatabase)
local Schema = require(script.Parent.PlayerSchema)
type Profile = Schema.Profile
type ItemDefinition = {Name:string, Category:string, Tradeable:boolean, StackLimit:number}
local definitions = Items :: {[string]: ItemDefinition}
local Inventory = {}
local MAX_DISTINCT = 5000
local function validAmount(amount: number): boolean
 return typeof(amount) == "number" and amount > 0 and amount <= 999999 and amount % 1 == 0
end
function Inventory.add(profile: Profile, id: string, amount: number): (boolean, string?)
 local item = definitions[id]
 if not item or not validAmount(amount) then return false, "InvalidItemOrAmount" end
 local current = profile.Inventory[id] or 0
 if current + amount > item.StackLimit then return false, "StackLimit" end
 if current == 0 then
  local count = 0
  for _ in pairs(profile.Inventory) do count += 1 end
  if count >= MAX_DISTINCT then return false, "InventoryFull" end
 end
 profile.Inventory[id] = current + amount
 profile.Collection[id] = true
 return true, nil
end
function Inventory.remove(profile: Profile, id: string, amount: number): (boolean, string?)
 if not definitions[id] or not validAmount(amount) then return false, "InvalidItemOrAmount" end
 local current = profile.Inventory[id] or 0
 if current < amount then return false, "InsufficientItems" end
 if current == amount then profile.Inventory[id] = nil else profile.Inventory[id] = current - amount end
 return true, nil
end
function Inventory.canTrade(id: string): boolean
 local item = definitions[id]
 return item ~= nil and item.Tradeable and (item.Category == "Power" or item.Category == "Material")
end
function Inventory.snapshot(profile: Profile): {[string]: number}
 return table.clone(profile.Inventory)
end
return table.freeze(Inventory)

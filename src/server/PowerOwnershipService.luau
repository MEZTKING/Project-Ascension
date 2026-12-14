--!strict
-- Unlock base powers from inventory; special acquisition is deliberately not exposed.
local Schema = require(script.Parent.PlayerSchema)
local Inventory = require(script.Parent.InventoryService)
type Profile = Schema.Profile
local Powers = {}
local basePowers: {[string]: boolean} = {flame=true, lightning=true}
function Powers.unlockBase(profile: Profile, id: string): (boolean, string?)
 if not basePowers[id] then return false, "NotBasePower" end
 if profile.Powers[id] then return false, "AlreadyOwned" end
 local ok, reason = Inventory.remove(profile, id, 1)
 if not ok then return false, reason end
 profile.Powers[id] = {Mastery=0, Evolution=1}
 return true, nil
end
function Powers.equip(profile: Profile, id: string): boolean
 if not profile.Powers[id] then return false end
 profile.EquippedPower = id
 return true
end
return table.freeze(Powers)

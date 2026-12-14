--!strict
local Schema = require(script.Parent.Parent.PlayerSchema)
local Validator = require(script.Parent.Parent.ProfileValidator)
return function()
 local p = Schema.new()
 assert(Validator.valid(p))
 p.Inventory.flame = 1
 p.Powers.flame = {Mastery=5, Evolution=1}
 p.EquippedPower = "flame"
 assert(Validator.valid(p))
 local copy = Validator.copy(p)
 copy.Powers.flame.Mastery = 9
 assert(p.Powers.flame.Mastery == 5)
 p.Inventory.flame = -1
 assert(not Validator.valid(p))
 p.Inventory.flame = 1
 p.EquippedPower = "missing"
 assert(not Validator.valid(p))
 p.EquippedPower = nil
 p.SchemaVersion = 2
 assert(not Validator.valid(p))
 print("ProfileValidatorSpec passed")
end

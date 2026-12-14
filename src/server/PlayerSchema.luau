--!strict
-- Fresh profiles must never share mutable tables.
local Schema = {}
export type PowerRecord = {Mastery: number, Evolution: number}
export type Profile = {
 SchemaVersion: number, Level: number, Experience: number, Gold: number,
 Inventory: {[string]: number}, Collection: {[string]: boolean},
 Powers: {[string]: PowerRecord}, EquippedPower: string?,
}
function Schema.new(): Profile
 return {SchemaVersion=1, Level=1, Experience=0, Gold=0,
 Inventory={}, Collection={}, Powers={}, EquippedPower=nil}
end
return table.freeze(Schema)

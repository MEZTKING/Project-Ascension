--!strict
-- Stable IDs are persisted; never reuse an ID for a different item.
local items = {
 flame = {Name="Flame", Category="Power", Tradeable=true, StackLimit=999999},
 lightning = {Name="Lightning", Category="Power", Tradeable=true, StackLimit=999999},
 spirit_fragment = {Name="Spirit Fragment", Category="Material", Tradeable=true, StackLimit=999999},
 iron_ore = {Name="Iron Ore", Category="Material", Tradeable=true, StackLimit=999999},
 solar_crystal = {Name="Solar Crystal", Category="Material", Tradeable=true, StackLimit=999999},
 thunder_crystal = {Name="Thunder Crystal", Category="Material", Tradeable=true, StackLimit=999999},
 fusion_stone = {Name="Fusion Stone", Category="Material", Tradeable=true, StackLimit=999999},
 training_sword = {Name="Training Sword", Category="Sword", Tradeable=false, StackLimit=1},
 solar_ring = {Name="Solar Ring", Category="Trinket", Tradeable=false, StackLimit=1},
 void_cloak = {Name="Void Cloak", Category="Accessory", Tradeable=false, StackLimit=1},
 health_potion = {Name="Health Potion", Category="Consumable", Tradeable=false, StackLimit=999999},
}
for _, item in pairs(items) do table.freeze(item) end
return table.freeze(items)

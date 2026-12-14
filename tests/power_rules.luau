local R=require("../src/shared/PowerRules")
local p={Powers={flame={Mastery=150,Evolution=1},lightning={Mastery=150,Evolution=1}},Inventory={solar_crystal=1,iron_ore=100},Gold=200}
assert(not R.fuse(p))
for i=1,4 do assert(R.evolve(p,"flame"));assert(R.evolve(p,"lightning")) end
assert(p.Powers.flame.Evolution==5 and p.Powers.lightning.Evolution==5)
assert(not R.evolve(p,"flame"))
assert(p.Inventory.solar_crystal==nil)
assert(R.fuse(p))
assert(p.Gold==0 and p.Powers.plasma and p.Powers.flame and p.Powers.lightning)
assert(not R.fuse(p) and not R.evolve(p,"plasma"))
local q={Powers={flame={Mastery=19,Evolution=1}},Inventory={solar_crystal=1},Gold=0}
assert(not R.evolve(q,"flame") and q.Inventory.solar_crystal==1)
q.Powers.flame.Mastery=20;q.Inventory.solar_crystal=nil
assert(not R.evolve(q,"flame"))
print("Power rules tests passed")

local k={Level=4,Powers={},Inventory={spirit_fragment=9}}
assert(not R.unlockKitsune(k));k.Level=5
assert(R.unlockKitsune(k) and k.Powers.kitsune and not k.Inventory.spirit_fragment)
assert(not R.unlockKitsune(k) and not R.evolve(k,"kitsune"))

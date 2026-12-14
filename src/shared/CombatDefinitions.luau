--!strict
-- Prototype tuning; all damage is computed on the server.
local definitions = {
 Melee = {
  M1={Name="Punch",Damage=9,Range=7,Cooldown=0.45,Stun=0.15},
  Z={Name="Dragon Rush",Damage=15,Range=17,Cooldown=4,Stun=0.7},
  X={Name="Dragon Barrage",Damage=22,Range=9,Cooldown=6,Stun=1},
  C={Name="Dragon Impact",Damage=30,Range=10,Cooldown=9,Knockback=30},
 },
 Sword = {
  M1={Name="Slash",Damage=12,Range=9,Cooldown=0.55,Stun=0.15},
  Z={Name="Phantom Slash",Damage=20,Range=15,Cooldown=5,Stun=0.8},
  X={Name="Abyssal Cleave",Damage=35,Range=12,Cooldown=8,Knockback=35},
 },
 Kitsune = {
  M1={Name="Spirit Claw",Damage=10,Range=12,Cooldown=0.5},
  Z={Name="Foxfire Barrage",Damage=26,Range=35,Cooldown=4,Stun=0.7},
  X={Name="Phantom Pursuit",Damage=29,Range=25,Cooldown=6,Stun=0.8},
  C={Name="Spirit Step",Damage=30,Range=22,Cooldown=8,Area=true},
  V={Name="Nine-Tailed Cataclysm",Damage=50,Range=24,Cooldown=12,Area=true,Knockback=30},
 },
 Plasma = {
  M1={Name="Ion Pulse",Damage=9,Range=23,Cooldown=0.6},
  Z={Name="Plasma Lance",Damage=27,Range=38,Cooldown=4,Stun=0.6},
  X={Name="Ion Burst",Damage=30,Range=19,Cooldown=6,Area=true},
  C={Name="Magnetic Collapse",Damage=31,Range=25,Cooldown=8,Stun=1.1},
  V={Name="Plasma Nova",Damage=50,Range=23,Cooldown=12,Area=true,Knockback=30},
 },
 Lightning = {
  M1={Name="Spark",Damage=8,Range=22,Cooldown=0.6},
  Z={Name="Thunder Bolt",Damage=19,Range=38,Cooldown=4,Stun=0.8},
  X={Name="Static Field",Damage=22,Range=17,Cooldown=6,Area=true,Stun=0.5},
  C={Name="Lightning Strike",Damage=24,Range=28,Cooldown=8,Stun=1.3},
  V={Name="Thunderstorm",Damage=40,Range=22,Cooldown=12,Area=true,Knockback=25},
 },
 Power = {
  M1={Name="Ember",Damage=8,Range=20,Cooldown=0.6},
  Z={Name="Fire Fist",Damage=20,Range=35,Cooldown=4,Stun=0.6},
  X={Name="Flame Burst",Damage=25,Range=18,Cooldown=6,Area=true},
  C={Name="Flame Pillar",Damage=24,Range=25,Cooldown=8,Stun=1.1},
  V={Name="Firestorm",Damage=42,Range=22,Cooldown=12,Area=true,Knockback=25},
 },
}

local D=definitions :: any
local function variant(base:any,names:{string},mult:number):any
 local result={}
 for i,key in {"M1","Z","X","C","V"} do
  local a=table.clone(base[key]);a.Name=names[i];a.Damage*=mult;result[key]=a
 end
 return result
end
D.Inferno=variant(D.Power,{"Cinder","Inferno Fist","Infernal Burst","Inferno Pillar","Infernal Storm"},1.2)
D.Solar=variant(D.Power,{"Solar Spark","Solar Flare","Solar Eruption","Corona Collapse","Supernova"},1.3)
D.Thunderstorm=variant(D.Lightning,{"Arc","Storm Bolt","Storm Field","Storm Strike","Tempest"},1.2)
D.ThunderGod=variant(D.Lightning,{"Divine Spark","Heavenly Bolt","Raijin Field","Divine Strike","Heaven's Wrath"},1.3)
return D

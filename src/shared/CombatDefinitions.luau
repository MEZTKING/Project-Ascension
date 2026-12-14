--!strict
-- Prototype tuning; all damage is computed on the server.
return {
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

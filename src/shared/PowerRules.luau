--!strict
local Rules={}
local names={flame={"Flame","Flame II","Flame III","Inferno","Solar Emperor"},lightning={"Lightning","Lightning II","Lightning III","Thunderstorm","Thunder God"},plasma={"Plasma"},kitsune={"Kitsune"}}
local thresholds={20,50,100,150}
function Rules.name(id:string,stage:number):string
 local list=names[id]
 return if list then list[stage] or id else id
end
function Rules.evolve(p:any,id:string):boolean
 if id~="flame" and id~="lightning" then return false end
 local power=p.Powers[id]
 if not power then return false end
 local need=thresholds[power.Evolution]
 if not need or power.Mastery<need then return false end
 local material=if power.Evolution==1 and id=="flame" then "solar_crystal" else "iron_ore"
 local cost=if material=="solar_crystal" then 1 else power.Evolution*3
 local count=p.Inventory[material] or 0
 if count<cost then return false end
 p.Inventory[material]=if count==cost then nil else count-cost
 power.Evolution+=1
 return true
end
function Rules.fuse(p:any):boolean
 if p.Powers.plasma or not p.Powers.flame or not p.Powers.lightning then return false end
 if p.Powers.flame.Evolution~=5 or p.Powers.lightning.Evolution~=5 or p.Gold<200 then return false end
 p.Gold-=200
 p.Powers.plasma={Mastery=0,Evolution=1}
 return true
end
function Rules.unlockKitsune(p:any):boolean
 if p.Powers.kitsune or p.Level<5 or (p.Inventory.spirit_fragment or 0)<9 then return false end
 local count=p.Inventory.spirit_fragment-9
 p.Inventory.spirit_fragment=if count==0 then nil else count
 p.Powers.kitsune={Mastery=0,Evolution=1}
 return true
end
return Rules

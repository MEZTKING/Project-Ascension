--!strict
local E={}
local tiers={"Common","Rare","Epic","Legendary"}
local limits={2,4,6,8}
function E.roll(p:any,slot:string,roll:number,statRoll:number):boolean
 if slot~="Accessory" and slot~="Trinket" then return false end
 if p.Gold<50 or roll%1~=0 or roll<1 or roll>100 or statRoll%1~=0 or statRoll<1 or statRoll>4 then return false end
 local tier=if roll<=60 then 1 elseif roll<=85 then 2 elseif roll<=97 then 3 else 4
 local stats={"Vitality","Melee","Sword","Power"}
 p.Gear=p.Gear or {}
 if #p.Gear>=100 then return false end
 p.Gold-=50
 table.insert(p.Gear,{Slot=slot,Tier=tier,Stat=stats[statRoll],Value=limits[tier]})
 return true
end
function E.equip(p:any,index:number):boolean
 if index%1~=0 or not p.Gear or not p.Gear[index] then return false end
 p.EquippedGear=p.EquippedGear or {}
 p.EquippedGear[p.Gear[index].Slot]=index
 return true
end
function E.bonus(p:any,stat:string):number
 local total=0
 for _,slot in {"Accessory","Trinket"} do
  local index=(p.EquippedGear or {})[slot]
  local item=index and (p.Gear or {})[index]
  if item and item.Slot==slot and item.Stat==stat then total+=item.Value end
 end
 return total
end
function E.label(item:any):string
 return tiers[item.Tier].." "..(if item.Slot=="Accessory" then "Cloak" else "Ring").." | +"..item.Value.." "..item.Stat
end
function E.manage(p:any,index:number,action:string):boolean
 if index%1~=0 or not p.Gear or not p.Gear[index] then return false end
 local item=p.Gear[index]
 p.EquippedGear=p.EquippedGear or {}
 if action=="Lock" then item.Locked=not item.Locked;return true end
 if action=="Unequip" then
  if p.EquippedGear[item.Slot]~=index then return false end
  p.EquippedGear[item.Slot]=nil;return true
 end
 if action~="Salvage" or item.Locked or p.EquippedGear[item.Slot]==index then return false end
 table.remove(p.Gear,index)
 for slot,i in pairs(p.EquippedGear) do if i>index then p.EquippedGear[slot]=i-1 end end
 p.Gold+=item.Tier*5
 return true
end
return E

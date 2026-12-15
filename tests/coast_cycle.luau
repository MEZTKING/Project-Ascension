local cycle=require("../src/shared/CoastCycle")
local function at(hour)
 return cycle.sample((hour-cycle.StartHour)*cycle.DaySeconds/24)
end
for i,name in {"Spring","Summer","Autumn","Winter","Spring"} do
 local dawn=5+(i-1)*24
 local morning=at(dawn+5)
 assert(morning.season==name and morning.night==0 and morning.mix==1)
 assert(at(dawn).mix==0 and at(dawn+1).mix==.5)
 assert(at(dawn).previous==at(dawn-.01).season)
 assert(at(dawn+15).night==1 and at(dawn+19).hour==0)
 assert(at(dawn+20).season==name)
end
for i=0,5760 do
 local s=cycle.sample(i)
 assert(s.mix>=0 and s.mix<=1 and s.night>=0 and s.night<=1)
 assert(math.abs(s.night-cycle.sample(i+1).night)<.011)
end
print("Coast clock, season rollover and twilight passed")

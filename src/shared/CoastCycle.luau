--!strict
-- The first season begins at dawn. Elapsed time is shared by everyone on this server.
local Cycle={DaySeconds=1440,DaysPerSeason=1,StartHour=10}
local names={"Spring","Summer","Autumn","Winter"}
local function smooth(x:number):number
 local t=math.clamp(x,0,1)
 return t*t*(3-2*t)
end
function Cycle.sample(seconds:number)
 local hours=Cycle.StartHour+seconds*24/Cycle.DaySeconds
 local hour=hours%24
 local span=24*Cycle.DaysPerSeason
 local seasonHours=hours-5
 local i=math.floor(seasonHours/span)%4+1
 local mix=smooth((seasonHours%span)/2)
 local night=1-smooth((hour-4.5)/2.5)+smooth((hour-16.5)/2.5)
 return {hour=hour,season=names[i],previous=names[(i-2)%4+1],mix=mix,night=night}
end
return table.freeze(Cycle)

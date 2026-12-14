--!strict
-- Temporary in-memory sessions. Never use as a persistent production store.
local Players = game:GetService("Players")
local Schema = require(script.Parent.PlayerSchema)
type Profile = Schema.Profile
local profiles: {[Player]: Profile} = {}
local started = false
local Session = {}
function Session.get(player: Player): Profile?
 return profiles[player]
end
function Session.start()
 if started then return end
 started = true
 local function join(player: Player)
  if not profiles[player] then profiles[player] = Schema.new() end
 end
 Players.PlayerAdded:Connect(join)
 Players.PlayerRemoving:Connect(function(player) profiles[player] = nil end)
 for _, player in Players:GetPlayers() do join(player) end
end
return table.freeze(Session)

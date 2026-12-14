--!strict
-- Read-only remote; never accepts item grants or mutations.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Session = require(script.Parent.SessionService)
local Inventory = require(script.Parent.InventoryService)
local Read = {}
local last: {[Player]: number} = {}
function Read.start()
 local folder = Instance.new("Folder")
 folder.Name = "AscensionRemotes"
 local remote = Instance.new("RemoteFunction")
 remote.Name = "GetInventory"
 remote.OnServerInvoke = function(player: Player)
  local now = os.clock()
  if last[player] and now-last[player] < 1 then return {Ok=false, Reason="RateLimited"} end
  last[player] = now
  local profile = Session.get(player)
  if not profile then return {Ok=false, Reason="NotReady"} end
  local powers = {}
  for id, record in profile.Powers do
   powers[id] = {Evolution=record.Evolution, Mastery=record.Mastery}
  end
  return {
   Ok=true, Items=Inventory.snapshot(profile),
   Collection=table.clone(profile.Collection), Powers=powers,
  }
 end
 remote.Parent = folder
 folder.Parent = ReplicatedStorage
 Players.PlayerRemoving:Connect(function(player) last[player] = nil end)
end
return table.freeze(Read)

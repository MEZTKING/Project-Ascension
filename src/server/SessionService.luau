--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Schema = require(script.Parent.PlayerSchema)
local Store = require(script.Parent.ProfileStore)
type Profile = Schema.Profile
type State = {Profile:Profile, Handle:Store.Handle?, Busy:boolean, Closing:boolean}
local sessions: {[Player]: State} = {}
local loading: {[Player]: boolean} = {}
local started = false
local shuttingDown = false
-- Explicit opt-in; never enable on the public experience without validation.
local persistent = RunService:IsStudio() and script:GetAttribute("EnableDevelopmentPersistence") == true
local Session = {}
function Session.get(player: Player): Profile?
 local s = sessions[player]
 if not s or s.Closing or (s.Handle and s.Handle.Expires <= os.time()) then return nil end
 return s.Profile
end
local function close(player: Player)
 local s = sessions[player]
 if not s or s.Closing then return end
 s.Closing = true
 while s.Busy do task.wait(0.1) end
 if s.Handle then
  local ok, reason = Store.save(s.Handle, true)
  if not ok then warn("Profile release failed", player.UserId, reason) end
 end
 sessions[player] = nil
end
local function join(player: Player)
 if shuttingDown or loading[player] or sessions[player] then return end
 loading[player] = true
 local handle: Store.Handle? = nil
 if persistent then
  local reason
  handle, reason = Store.load(player.UserId)
  if not handle then
   loading[player] = nil
   warn("Profile load rejected", player.UserId, reason)
   if player.Parent == Players then player:Kick("Unable to safely load your data. Please rejoin later.") end
   return
  end
 end
 if shuttingDown or player.Parent ~= Players then
  if handle then Store.save(handle, true) end
  loading[player] = nil
  return
 end
 sessions[player] = {Profile=if handle then handle.Profile else Schema.new(), Handle=handle, Busy=false, Closing=false}
 loading[player] = nil
end
function Session.start()
 if started then return end
 started = true
 if not persistent then warn("Ascension: temporary profiles; saving disabled") end
 Players.PlayerAdded:Connect(join)
 Players.PlayerRemoving:Connect(close)
 for _, player in Players:GetPlayers() do task.spawn(join, player) end
 task.spawn(function()
  while not shuttingDown do
   task.wait(45)
   if shuttingDown then break end
   for player,s in pairs(sessions) do
    local handle = s.Handle
    if handle and not s.Busy and not s.Closing then
     s.Busy = true
     task.spawn(function()
      local ok, reason = Store.save(handle, false)
      s.Busy = false
      if not ok then
       warn("Autosave failed", player.UserId, reason)
       if reason ~= "DataStoreUnavailable" or handle.Expires - os.time() < 60 then
        task.spawn(close, player)
        if player.Parent == Players then player:Kick("Data session unavailable. Please rejoin.") end
       end
      end
     end)
    end
   end
  end
 end)
 game:BindToClose(function()
  shuttingDown = true
  for player in pairs(sessions) do task.spawn(close, player) end
  local deadline = os.clock()+25
  while (next(sessions) or next(loading)) and os.clock() < deadline do task.wait(0.1) end
 end)
end
return table.freeze(Session)

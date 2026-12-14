--!strict
-- Development datastore only. Atomic lease acquisition and fenced writes.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Schema = require(script.Parent.PlayerSchema)
local Validator = require(script.Parent.ProfileValidator)
-- Resolve the datastore only inside a protected persistence operation.
local LEASE = 180
local Store = {}
export type Handle = {Key:string, Token:string, Profile:Schema.Profile, Expires:number}
local function update(key: string, transform: (any)->any): (boolean, any)
 for attempt=1,3 do
  local ok, value = pcall(function()
   local store = DataStoreService:GetDataStore("Ascension_Development_v1")
   return store:UpdateAsync(key, transform)
  end)
  if ok then return true, value end
  if attempt < 3 then task.wait(2 ^ (attempt-1)) end
 end
 return false, nil
end
local function validEnvelope(old: any): boolean
 return type(old) == "table" and old.Format == 1 and Validator.valid(old.Profile)
  and type(old.Expires) == "number" and old.Expires >= 0 and old.Expires < math.huge
  and (old.Token == nil or type(old.Token) == "string")
end
function Store.load(userId: number): (Handle?, string?)
 local key = "player_" .. tostring(userId)
 local token = HttpService:GenerateGUID(false)
 local ok, result = update(key, function(old)
  local now = os.time()
  if old == nil then old = {Format=1, Profile=Schema.new(), Expires=0} end
  if not validEnvelope(old) then return nil end
  if old.Token and old.Token ~= token and old.Expires > now then return nil end
  return {Format=1, Profile=Validator.copy(old.Profile), Token=token, Expires=now+LEASE}
 end)
 if not ok then return nil, "DataStoreUnavailable" end
 if not validEnvelope(result) or result.Token ~= token then return nil, "LockedOrInvalidProfile" end
 return {Key=key, Token=token, Profile=Validator.copy(result.Profile), Expires=result.Expires}, nil
end
function Store.save(handle: Handle, release: boolean): (boolean, string?)
 if not Validator.valid(handle.Profile) then return false, "InvalidProfile" end
 local snapshot = Validator.copy(handle.Profile)
 local ok, result = update(handle.Key, function(old)
  local now = os.time()
  if not validEnvelope(old) or old.Token ~= handle.Token or old.Expires <= now then return nil end
  if release then return {Format=1, Profile=snapshot, Expires=0} end
  return {Format=1, Profile=snapshot, Token=handle.Token, Expires=now+LEASE}
 end)
 if not ok then return false, "DataStoreUnavailable" end
 if not validEnvelope(result) then return false, "LeaseLost" end
 if release then
  if result.Token ~= nil then return false, "LeaseLost" end
  handle.Expires = 0
 else
  if result.Token ~= handle.Token then return false, "LeaseLost" end
  handle.Expires = result.Expires
 end
 return true, nil
end
return table.freeze(Store)

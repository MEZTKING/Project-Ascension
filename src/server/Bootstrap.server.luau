--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProjectConfig") :: ModuleScript)
local enemies = require(script.Parent.TrainingWorld).start()
require(script.Parent.SessionService).start()
require(script.Parent.InventoryReadService).start()
require(script.Parent.ProgressionService).start()
require(script.Parent.CombatService).start(enemies)
print(("[Server] %s v%s initialized"):format(Config.Name, Config.Version))

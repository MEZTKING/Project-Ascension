--!strict
-- Client initialization smoke check.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProjectConfig") :: ModuleScript)
print(("[Client] %s v%s initialized"):format(Config.Name, Config.Version))

--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProjectConfig") :: ModuleScript)
require(script.Parent.SessionService).start()
print(("[Server] %s v%s initialized"):format(Config.Name, Config.Version))

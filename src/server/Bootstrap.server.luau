--!strict
-- Initialization smoke check; no gameplay or persistence yet.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProjectConfig") :: ModuleScript)
print(("[Server] %s v%s initialized"):format(Config.Name, Config.Version))

-- Development-only profiles; persistence is not implemented.
require(script.Parent.SessionService).start()

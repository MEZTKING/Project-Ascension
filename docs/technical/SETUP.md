# Local setup (Windows)
Install Git, VS Code, Roblox Studio, Rojo CLI and its Studio plugin. Authenticate Git for the private repository.
```powershell
git clone https://github.com/MEZTKING/Project-Ascension.git
cd Project-Ascension
rojo build default.project.json -o Ascension.rbxlx
rojo serve default.project.json
```
Open the built place in Studio, connect the Rojo plugin, then press Play. Output should show server and client initialization for v0.0.1. Stop play and verify sync after a harmless edit. Do not publish a public experience yet. Pull changes with git pull before editing. Local build and Studio smoke tests remain unexecuted.

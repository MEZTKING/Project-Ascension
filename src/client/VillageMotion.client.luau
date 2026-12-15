--!strict
local player=game:GetService("Players").LocalPlayer
local chat=game:GetService("TextChatService")
local village=workspace:WaitForChild("AscensionTraining"):WaitForChild("Village")
local trees: {[BasePart]: {base:CFrame,root:CFrame,phase:number}}={}
local bows: {[Model]: {base:CFrame,start:number}}={}
local lastTalk=-math.huge
local Archive=require(script.Parent:WaitForChild("Archive"))
local screen=Instance.new("ScreenGui")
screen.Name="VillageDialogue"
screen.ResetOnSpawn=false
screen.Parent=player:WaitForChild("PlayerGui")
local talk=Archive.button(screen,"Talk","Talk")
talk.Size=UDim2.fromOffset(202,48)
talk.AnchorPoint=Vector2.new(.5,1)
talk.Position=UDim2.new(.5,0,1,-18)
talk.BackgroundColor3=Color3.fromHex("446b69")
talk.Font=Enum.Font.GothamBold
talk.Visible=false
local nearby: ProximityPrompt? = nil
local remote=game.ReplicatedStorage:WaitForChild("AscensionRemotes"):WaitForChild("ProgressionAction") :: RemoteEvent
local followUp: string? = nil
local function label()
 local prompt=nearby
 if not prompt then return end
 local action=followUp or ("Talk to "..prompt.ObjectText:split(" ")[1])
 talk.Text=action..(if game:GetService("UserInputService").TouchEnabled then "" else " [E]")
end
local function reset()
 followUp=nil
 label()
end
player:GetAttributeChangedSignal("QuestClaimed"):Connect(function()
 if followUp=="Claim reward" and player:GetAttribute("QuestClaimed") then
  followUp="View powers"
  label()
  local room=village:FindFirstChild("TeaRoom")
  local npc=room and room:FindFirstChild("Koharu")
  local head=npc and npc:FindFirstChild("Head")
  if head then chat:DisplayBubble(head,"Here’s your Solar Crystal and 50 Gold. Keep the crystal for Flame II.") end
 end
end)
local prompts=game:GetService("ProximityPromptService")
prompts.PromptShown:Connect(function(prompt)
 if prompt.Name=="VillageTalk" and prompt:IsDescendantOf(village) then
  nearby=prompt
  reset()
 end
end)
prompts.PromptHidden:Connect(function(prompt)
 if nearby==prompt then nearby=nil reset() end
end)
talk.Activated:Connect(function()
 local prompt=nearby
 if prompt then
  prompt:InputHoldBegin()
  prompt:InputHoldEnd()
 end
end)
local distance=0
local previousMode: Enum.CameraMode? = nil
local function updateRoom()
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local indoors=false
 local inLane=false
 if root and root:IsA("BasePart") then
  local pos=root.Position
  inLane=math.abs(math.abs(pos.X)-22)<7.8 and pos.Z>18 and pos.Z<=28.3 and pos.Y<9
  indoors=math.abs(math.abs(pos.X)-23)<5.9 and pos.Z>28.3 and pos.Z<41 and pos.Y<10
 end
 -- Hide only our local silhouette when the shop camera is inside the avatar.
 local closeView=indoors or inLane
 local aura=player.Character and player.Character:FindFirstChild("AscensionAura")
 if aura and aura:IsA("Highlight") and aura.Enabled==closeView then aura.Enabled=not closeView end
 talk.Visible=indoors and nearby~=nil and not Archive.isOpen()
 if not talk.Visible and followUp then reset() end
 if player:GetAttribute("InsideShop")~=indoors then
  player:SetAttribute("InsideShop",indoors)
  local combat=player.PlayerGui:FindFirstChild("AscensionCombat")
  if combat and combat:IsA("ScreenGui") then combat.Enabled=not indoors end
 end
 if closeView==(previousMode~=nil) then return end
 if closeView then
  local camera=workspace.CurrentCamera
  distance=if camera then (camera.Focus.Position-camera.CFrame.Position).Magnitude else 0
  previousMode=player.CameraMode
  player.CameraMode=Enum.CameraMode.LockFirstPerson
 elseif previousMode then
  player.CameraMode=previousMode
  if previousMode==Enum.CameraMode.Classic and distance>1 then
   local minimum=player.CameraMinZoomDistance
   player.CameraMinZoomDistance=math.min(distance,player.CameraMaxZoomDistance)
   task.delay(.1,function() player.CameraMinZoomDistance=minimum end)
  end
  previousMode=nil
 end
end
local function remember(obj:Instance)
 if not obj:IsA("MeshPart") or not obj.Parent or obj.Parent.Name~="GroveTree" then return end
 local root=obj.Parent:GetAttribute("Root")
 if typeof(root)=="CFrame" then
  trees[obj]={base=obj.CFrame,root=root,phase=root.X*.079+root.Z*.043}
 end
end
village.DescendantAdded:Connect(remember)
village.DescendantRemoving:Connect(function(obj)
 if obj:IsA("BasePart") then trees[obj]=nil end
end)
for _,obj in village:GetDescendants() do remember(obj) end

-- Static local dialogue reads replicated progress and never mutates a profile.
local function dialogue(name:string):string
 if name=="Ren" then
  if (player:GetAttribute("GearList") or "")~="" then
   return "Keep a favourite? Lock it in Equipment so it can't be salvaged."
  end
  return "I dye the cloaks with indigo. A cloak or ring roll costs 50 Gold in Equipment."
 end
 if player:GetAttribute("QuestClaimed") then
  if (player:GetAttribute("FlameEvolution") or 1)>1 then
   return "Your flame burns brighter now. Come back for tea after your next spar."
  end
  return "That crystal holds sunlight. With 20 Flame mastery, you can awaken Flame II."
 end
 local left=5-(player:GetAttribute("QuestKills") or 0)
 if left<=0 then return "Five down! Your Solar Crystal and 50 Gold are ready." end
 return ("Tea’s steeping. You’ve got %d more golem%s to beat beyond the gate."):format(left,if left==1 then "" else "s")
end
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt,who)
 if who~=player or prompt.Name~="VillageTalk" or not prompt:IsDescendantOf(village) then return end
 local room=prompt:FindFirstAncestorOfClass("Model")
 local npc=room and room:FindFirstChildOfClass("Model")
 local head=npc and npc:FindFirstChild("Head")
 if Archive.isOpen() or not player:GetAttribute("InsideShop") or not head or not npc or not npc:IsA("Model") or prompt~=nearby or os.clock()-lastTalk<(if followUp then .45 else 1.6) then return end
 lastTalk=os.clock()
 if followUp=="Claim reward" then
  remote:FireServer("ClaimQuest")
  return
 elseif followUp then
  Archive.show(if followUp=="View powers" then "Powers" else "Equipment")
  reset()
  return
 end
 chat:DisplayBubble(head,dialogue(npc.Name))
 if npc.Name=="Ren" then
  followUp="View equipment"
 elseif player:GetAttribute("QuestClaimed") then
  followUp="View powers"
 elseif (player:GetAttribute("QuestKills") or 0)>=5 then
  followUp="Claim reward"
 end
 label()
 if not player:GetAttribute("ReducedEffects") then
  bows[npc]={base=npc:GetPivot(),start=lastTalk}
 end
end)
-- Keep ambient effects local. Stagger blinks so the shopkeepers never move in sync.
local function watchRoom(room:Instance)
 if room.Name~="TeaRoom" and room.Name~="DyeRoom" then return end
 local npc=room:WaitForChild(if room.Name=="TeaRoom" then "Koharu" else "Ren",10)
 if not npc then return end
 local head=npc:WaitForChild("Head",10)
 if not head or not head:IsA("BasePart") then return end
 local rng=Random.new(if room.Name=="TeaRoom" then 221 else 107)
 while room.Parent do
  task.wait(rng:NextNumber(2.6,5.7))
  local camera=workspace.CurrentCamera
  if not camera or (camera.CFrame.Position-head.Position).Magnitude>30 or player:GetAttribute("ReducedEffects") then continue end
  for _,obj in npc:GetChildren() do
   if obj:IsA("BasePart") and (obj.Name=="Eye" or obj.Name=="Glint") then
    local size=obj.Size
    obj.Size=Vector3.new(size.X,.05,size.Z)
    if obj.Name=="Glint" then obj.LocalTransparencyModifier=1 end
    task.delay(.13,function()
     if obj.Parent then obj.Size=size; obj.LocalTransparencyModifier=0 end
    end)
   end
  end
 end
end
village.ChildAdded:Connect(function(room) if room:IsA("Model") then task.spawn(watchRoom,room) end end)
for _,room in village:GetChildren() do
 if room:IsA("Model") then task.spawn(watchRoom,room) end
end

local elapsed=0
local paused=false
game:GetService("RunService").Heartbeat:Connect(function(dt)
 elapsed+=dt
 if elapsed<1/30 then return end
 elapsed=0
 updateRoom()
 local now=os.clock()
 local reduced=player:GetAttribute("ReducedEffects")==true
 if reduced and paused then return end
 paused=reduced
 local camera=workspace.CurrentCamera
 for part,state in trees do
  local root=state.root
  if reduced or not camera or (camera.CFrame.Position-root.Position).Magnitude>115 then
   if part.CFrame~=state.base then part.CFrame=state.base end
  else
   local sway=.014*math.sin(now*1.35+state.phase)+.006*math.sin(now*2.4+state.phase)
   part.CFrame=root*CFrame.Angles(sway*.45,0,sway)*root:ToObjectSpace(state.base)
  end
 end
 for npc,bow in bows do
  local t=(now-bow.start)/.95
  if not npc.Parent or t>=1 or reduced then
   if npc.Parent then npc:PivotTo(bow.base) end
   bows[npc]=nil
  else
   npc:PivotTo(bow.base*CFrame.Angles(-.24*math.sin(t*math.pi),0,0))
  end
 end
end)

--!strict
-- Ambient neighbours never modify quests or player state.
local player=game.Players.LocalPlayer
local village=workspace:WaitForChild("AscensionTraining"):WaitForChild("Village")
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local Archive=require(script.Parent:WaitForChild("Archive"))
local colors=require(game.ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UITheme")).Archive
local screen=player:WaitForChild("PlayerGui"):WaitForChild("VillageDialogue") :: ScreenGui
local caption=Archive.box(screen,"MarketCaption",colors.Content)
caption.AnchorPoint=Vector2.new(.5,1)
caption.Position=UDim2.new(.5,0,1,-10)
caption.Visible=false
local speaker=Archive.label(caption,"",13,colors.Gold,true)
speaker.Position=UDim2.fromOffset(12,5)
speaker.Size=UDim2.new(1,-24,0,17)
local message=Archive.label(caption,"",14,colors.Ink)
message.Position=UDim2.fromOffset(12,23)
message.Size=UDim2.new(1,-24,1,-28)
message.TextWrapped=true
message.TextTruncate=Enum.TextTruncate.None
local function layout()
 local width=math.clamp(screen.AbsoluteSize.X-260,180,360)
 caption.Size=UDim2.fromOffset(width,if width<260 then 85 else 68)
end
layout()
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
local expires=0
local function neighbour(side:number)
 local west=side<0
 local room=village:WaitForChild(if west then "TeaRoom" else "DyeRoom")
 local source=room:WaitForChild(if west then "Koharu" else "Ren") :: Model
 source:WaitForChild(if west then "Pin" else "Badge")
 local npc=source:Clone()
 npc.Name=if west then "Yuzu" else "Sora"
 local dye=if west then Color3.fromRGB(71,118,92) else Color3.fromRGB(145,73,53)
 local head=npc:FindFirstChild("Head") :: BasePart
 local origin=cf(head.Position-v(0,4.42,0))
 local limbs={}
 for _,p in npc:GetChildren() do
  if not p:IsA("BasePart") then continue end
  if p.Name=="Kimono" then
   p.Size-=v(0,1.08,0)
   p.Position+=v(0,.54,0)
   p.Color=dye
  elseif p.Name=="Sleeve" or p.Name=="Headband" then
   p.Color=dye
  elseif p.Name=="Hair" or p.Name=="Fringe" or p.Name=="Lock" or p.Name=="Bun" then
   p.Color=if west then Color3.fromRGB(101,58,43) else Color3.fromRGB(32,43,61)
  end
  if p.Name=="Sleeve" or p.Name=="Hand" then
   table.insert(limbs,{part=p,offset=origin:ToObjectSpace(p.CFrame),sign=math.sign(p.Position.X-origin.X),arm=true})
  end
 end
 for _,s in {-1,1} do
  for i=1,2 do
   local p=Instance.new("Part")
   p.Name=if i==1 then "Leg" else "Geta"
   p.Anchored=true
   p.CanCollide=false
   p.CanQuery=false
   p.CanTouch=false
   p.Color=if i==1 then Color3.fromRGB(42,44,58) else Color3.fromRGB(99,59,38)
   p.Size=if i==1 then v(.65,1.23,.7) else v(.7,.19,1)
   local offset=cf(.43*s,if i==1 then .78 else .1,if i==1 then 0 else -.12)
   p.CFrame=origin*offset
   p.Parent=npc
   table.insert(limbs,{part=p,offset=offset,sign=s,arm=false})
  end
 end
 -- Yuzu wears a folded apron. Sora carries a straw travelling hat.
 local function trim(name:string,size:Vector3,offset:CFrame,color:Color3)
  local part=Instance.new("Part")
  part.Name=name
  part.Size=size
  part.Anchored=true
  part.CanCollide=false
  part.CanQuery=false
  part.CanTouch=false
  part.CFrame=origin*offset
  part.Color=color
  part.Parent=npc
  return part
 end
 if west then
  trim("Apron",v(1.48,1.19,.07),cf(0,1.64,-.6),Color3.fromRGB(246,219,169))
  for _,y in {1.15,1.27} do trim("ApronHem",v(1.5,.052,.04),cf(0,y,-.65),dye) end
 else
  for i=0,4 do
   local radius=3.15-i*.48
   trim("Straw",v(.15,radius,radius),cf(0,5.16+i*.14,0)*rot(0,0,math.pi/2),Color3.fromRGB(210+i*6,151+i*7,74+i*6)).Shape=Enum.PartType.Cylinder
  end
  trim("Hatband",v(.12,2.25,2.25),cf(0,5.46,0)*rot(0,0,math.pi/2),dye).Shape=Enum.PartType.Cylinder
 end
 local pivot=origin:ToObjectSpace(npc:GetPivot())
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="MarketTalk"
 prompt.ActionText="Talk"
 prompt.ObjectText=npc.Name
 prompt.MaxActivationDistance=7
 prompt.RequiresLineOfSight=false
 prompt.Parent=head
 local greeting=-10
 prompt.Triggered:Connect(function(who)
  if who~=player or Archive.isOpen() or player:GetAttribute("InsideShop") or os.clock()-greeting<8 then return end
  prompt.Enabled=false
  task.delay(8,function()
   if prompt.Parent then prompt.Enabled=true end
  end)
  greeting=os.clock()
  local line=if west then
   (if player:GetAttribute("QuestClaimed") then "Afternoon tea? Look for the red curtains." else "Beat five golems. See Koharu under the red curtains.")
   else (if (player:GetAttribute("Gold") or 0)>=50 then "Ren rolls cloaks for 50 Gold. Look for indigo." else "Spar past the gate. Ren’s rolls cost 50 Gold.")
  speaker.Text=npc.Name
  message.Text=line
  expires=greeting+5
  caption.Visible=true
 end)
 local t=if west then 0 else 6
 local elapsed=0
 local frozen=false
 local function update(dt:number)
  elapsed+=dt
  if elapsed<1/24 then return end
  local reduced=player:GetAttribute("ReducedEffects")==true
  local since=os.clock()-greeting
  if reduced and frozen and since>3 then elapsed=0 return end
  frozen=reduced and since>3
  if since>3 and not reduced then t=(t+elapsed)%16 end
  elapsed=0
  local phase=t%8
  local dir=if t<8 then 1 else -1
  local progress=math.min(phase/4,1)
  local x=side*(22+dir*(progress-.5)*12)
  local turn=math.clamp((phase-4)*1.6,0,1)+math.clamp((phase-7.35)*1.6,0,1)
  local yaw=side*dir*(turn-1)*math.pi/2
  if since<3 and player.Character then
   local delta=player.Character:GetPivot().Position-v(x,1,20.6)
   yaw=math.atan2(-delta.X,-delta.Z)
  end
  local stride=if phase<4 and since>3 and not reduced then math.sin(t*math.pi*2) else 0
  local bow=if reduced then 0 else -.22*math.sin(math.min(since,1)*math.pi)
  local pose=cf(x,1.1+math.abs(stride)*.075,20.6)*rot(bow,yaw,0)
  npc:PivotTo(pose*pivot)
  for _,limb in limbs do
   local h=if limb.arm then 3.5 else 1.32
   local angle=stride*limb.sign*(if limb.arm then -.31 else .37)
   if limb.arm and limb.sign==1 and phase>4.7 and phase<7 and not reduced then
    angle=.92+.13*math.sin(t*6)
   end
   limb.part.CFrame=pose*cf(0,h,0)*rot(angle,0,0)*cf(0,-h,0)*limb.offset
  end
 end
 update(0.1)
 npc.Parent=village
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  local camera=workspace.CurrentCamera
  if camera and (camera.CFrame.Position-head.Position).Magnitude<90 then update(dt) end
 end)
end
task.spawn(neighbour,-1)
task.spawn(neighbour,1)

-- Shape the engine's bundled wind and water sounds into quiet local ambience.
local function ambience(name:string,file:string,speed:number)
 local sound=Instance.new("Sound")
 sound.Name=name
 sound.SoundId="rbxasset://sounds/"..file
 sound.Volume=0
 sound.PlaybackSpeed=speed
 sound.Looped=true
 local eq=Instance.new("EqualizerSoundEffect")
 eq.HighGain=-15
 eq.MidGain=-6
 eq.LowGain=-2
 eq.Parent=sound
 sound.Parent=game:GetService("SoundService")
 sound:Play()
 return sound
end
local wind=ambience("GroveWind","action_falling.ogg",.64)
local surf=ambience("LappingWater","action_swim.mp3",.54)
while task.wait(.25) do
 if caption.Visible and (os.clock()>expires or Archive.isOpen() or player:GetAttribute("InsideShop")) then
  caption.Visible=false
 end
 local camera=workspace.CurrentCamera
 if not camera then continue end
 local pos=camera.CFrame.Position
 local coast=math.clamp((math.max(math.abs(pos.X),math.abs(pos.Z))-65)/32,0,1)
 local stream=math.clamp(1-(math.abs(pos.Z-48)+math.max(0,math.abs(pos.X)-36))/16,0,1)
 local indoor=player:GetAttribute("InsideShop")
 wind.Volume=if indoor then .008 else .033+.009*math.sin(os.clock()*.48)
 surf.Volume=.088*coast+.041*stream
end

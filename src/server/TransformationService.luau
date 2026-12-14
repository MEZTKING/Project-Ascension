--!strict
local Forms={}
function Forms.clear(char:Model)
 local old=char:FindFirstChild("AscensionForm")
 if old then old:Destroy() end
 char:SetAttribute("AscensionFormId",nil)
end
function Forms.toggle(char:Model,id:string?,stage:number):boolean
 if char:GetAttribute("AscensionFormId") then Forms.clear(char);return false end
 if not id or not (id=="kitsune" or id=="plasma" or ((id=="flame" or id=="lightning") and stage==5)) then return false end
 local root=char:FindFirstChild("HumanoidRootPart")
 if not root or not root:IsA("BasePart") then return false end
 local folder=Instance.new("Folder");folder.Name="AscensionForm";folder.Parent=char
 local color=if id=="kitsune" then Color3.fromRGB(80,255,220) elseif id=="flame" then Color3.fromRGB(255,200,50) elseif id=="plasma" then Color3.fromRGB(200,80,255) else Color3.fromRGB(120,190,255)
 local function ornament(cf:CFrame,size:Vector3)
  local p=Instance.new("Part");p.Size=size;p.Shape=Enum.PartType.Ball;p.Material=Enum.Material.Neon;p.Color=color;p.Transparency=0.25;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.CFrame=root.CFrame*cf;p.Parent=folder
  local w=Instance.new("WeldConstraint");w.Part0=root;w.Part1=p;w.Parent=p
 end
 if id=="kitsune" then
  for i=1,9 do local a=(i-5)*0.27;ornament(CFrame.new(math.sin(a)*3,math.cos(a)*2-0.8,2.4)*CFrame.Angles(0,0,-a),Vector3.new(0.65,3.8,0.65)) end
 else
  for i=1,8 do local a=i*math.pi/4;ornament(CFrame.new(math.cos(a)*2.8,math.sin(a)*2.8+1,1.8),Vector3.one*0.65) end
 end
 local light=Instance.new("PointLight");light.Color=color;light.Range=10;light.Brightness=1
 local attachment=Instance.new("Attachment");attachment.Parent=root;light.Parent=attachment
 folder.Destroying:Connect(function() attachment:Destroy() end)
 char:SetAttribute("AscensionFormId",id)
 return true
end
return Forms

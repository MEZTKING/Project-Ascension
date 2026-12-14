--!strict
-- Native draft marks for fonts without the Figma symbol glyphs.
return function(parent: Instance, id: string, color: Color3, scale: number?)
 local holder = Instance.new("Frame")
 holder.Name = "Mark"
 holder.BackgroundTransparency = 1
 holder.AnchorPoint = Vector2.new(.5,.5)
 holder.Position = UDim2.fromScale(.5,.5)
 holder.Size = UDim2.fromOffset(48,48)
 holder.Parent = parent
 Instance.new("UIScale",holder).Scale = scale or 1
 local function shape(x: number,y: number,w: number,h: number,angle: number,outline: boolean?)
  local f = Instance.new("Frame")
  f.AnchorPoint = Vector2.new(.5,.5)
  f.Position = UDim2.fromOffset(24+x,24+y)
  f.Size = UDim2.fromOffset(w,h)
  f.BorderSizePixel = 0
  f.BackgroundColor3 = color
  f.Rotation = angle
  if outline then
   f.BackgroundTransparency = 1
   local stroke = Instance.new("UIStroke")
   stroke.Color = color
   stroke.Thickness = 4
   stroke.Parent = f
  end
  f.Parent = holder
 end
 if id=="lightning" or id=="thunder_crystal" then
  shape(-5,-10,8,24,28)
  shape(0,0,24,7,0)
  shape(5,10,8,24,28)
 elseif id=="spirit_fragment" then
  for i=0,7 do shape(0,0,2,42,i*22.5) end
 elseif id=="training_sword" then
  for _,side in {-1,1} do
   shape(0,0,5,50,45*side)
   shape(-10*side,10,17,4,45*side)
  end
 elseif id=="flame" or id=="solar_crystal" or id=="gold" then
  for i=-10,10 do
   local w = 3+40*(1-math.abs(i)/10)^3
   if id=="solar_crystal" and w>6 then
    for _,side in {-1,1} do shape(side*(w-3)/2,i*2,3,2,0) end
   else
    shape(0,i*2,w,2,0)
   end
  end
 else
  shape(0,0,30,30,45,id=="fusion_stone" or id=="solar_ring")
  if id=="solar_ring" then shape(0,0,13,13,45) end
 end
 return holder
end

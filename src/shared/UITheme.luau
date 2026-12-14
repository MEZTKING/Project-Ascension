--!strict
local T={}
T.Rarity={Common=Color3.fromRGB(180,188,192),Rare=Color3.fromRGB(100,166,245),Epic=Color3.fromRGB(184,126,244),Legendary=Color3.fromRGB(244,194,88)}
function T.surface(p:GuiObject)
 p.BackgroundColor3=Color3.fromRGB(22,28,34);p.BorderSizePixel=0
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=p
 local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(81,99,102);stroke.Transparency=.4;stroke.Parent=p
end
function T.button(b:TextButton)
 T.surface(b);b.BackgroundColor3=Color3.fromRGB(43,57,62);b.TextColor3=Color3.fromRGB(235,226,207);b.Font=Enum.Font.GothamMedium;b.TextSize=14
end
return T

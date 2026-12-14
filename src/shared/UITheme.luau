--!strict
local T={}
T.Archive = table.freeze({
 Canvas=Color3.fromHex("111923"), Sidebar=Color3.fromHex("1b2b30"),
 Content=Color3.fromHex("19252c"), Field=Color3.fromHex("293941"),
 Card=Color3.fromHex("293b43"), Art=Color3.fromHex("172a32"),
 Gold=Color3.fromHex("f1c775"), Purse=Color3.fromHex("35403a"),
 Ink=Color3.fromHex("eee3cb"), Muted=Color3.fromHex("a4b9b7"),
 Active=Color3.fromHex("446362"), Tab=Color3.fromHex("2d4248"),
 Mint=Color3.fromHex("74ada8"),
})
T.Rarity={Common=Color3.fromRGB(180,188,192),Rare=Color3.fromRGB(100,166,245),Epic=Color3.fromRGB(184,126,244),Legendary=Color3.fromRGB(244,194,88)}
function T.surface(p:GuiObject)
 p.BackgroundColor3=Color3.fromRGB(22,28,34);p.BorderSizePixel=0
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=p
 local stroke=Instance.new("UIStroke");stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;stroke.Color=Color3.fromRGB(81,99,102);stroke.Transparency=.4;stroke.Parent=p
end
function T.button(b:TextButton)
 T.surface(b);b.BackgroundColor3=Color3.fromRGB(43,57,62);b.TextColor3=Color3.fromRGB(235,226,207);b.Font=Enum.Font.GothamMedium;b.TextSize=14
end
return T

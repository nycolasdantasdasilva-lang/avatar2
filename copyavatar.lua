local function aviso(texto)
warn("[CopyAvatar] " .. texto)
pcall(function()
game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Copy Avatar", Text = texto, Duration = 15})
end)
end
aviso("Iniciando...")
local ok, erro = pcall(function()
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Http = game:GetService("HttpService")
local Market = game:GetService("MarketplaceService")
local lp = Players.LocalPlayer
local RED = Color3.fromRGB(200, 20, 35)
local BLACK = Color3.fromRGB(14, 14, 14)
local DARK = Color3.fromRGB(32, 32, 32)
local WHITE = Color3.new(1, 1, 1)
local parentGui = lp:WaitForChild("PlayerGui")
local old = parentGui:FindFirstChild("CopyAvatarGui")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "CopyAvatarGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = parentGui
local function make(class, props, parent)
local o = Instance.new(class)
for k, v in pairs(props) do o[k] = v end
o.Parent = parent
return o
end
local function box(class, parent, x, y, w, h, color, text)
local props = {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
BackgroundColor3 = color, BorderSizePixel = 0}
if class ~= "Frame" and class ~= "ScrollingFrame" and class ~= "ImageLabel" then
props.Text = text or ""
props.TextColor3 = WHITE
props.Font = Enum.Font.GothamBold
props.TextSize = 13
props.TextWrapped = true
end
local o = make(class, props, parent)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, o)
return o
end
local function stroke(o)
make("UIStroke", {Color = RED, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
end
local function drag(handle, target, onTap)
local input, start, origin, moved
handle.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
input, start, origin, moved = i, i.Position, target.Position, false
local c
c = i.Changed:Connect(function()
if i.UserInputState == Enum.UserInputState.End then
c:Disconnect()
input = nil
if not moved and onTap then onTap() end
end
end)
end
end)
UIS.InputChanged:Connect(function(i)
if input and (i == input or i.UserInputType == Enum.UserInputType.MouseMovement) then
local d = i.Position - start
if d.Magnitude > 8 then moved = true end
if moved then
target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
end
end
end)
end
local idBtn = box("TextButton", gui, 20, 120, 46, 46, BLACK, "ID")
idBtn.TextSize = 19
stroke(idBtn)
local main = box("Frame", gui, 90, 30, 420, 300, BLACK)
stroke(main)
main.Visible = false
local camera = workspace.CurrentCamera
make("UIScale", {Scale = math.min(1, (camera.ViewportSize.Y - 60) / 310, (camera.ViewportSize.X - 20) / 430)}, main)
local title = box("TextLabel", main, 8, 8, 368, 30, RED, "COPY AVATAR")
title.TextSize = 16
local close = box("TextButton", main, 382, 8, 30, 30, RED, "X")
drag(title, main)
drag(idBtn, idBtn, function() main.Visible = not main.Visible end)
close.Activated:Connect(function() main.Visible = false end)
local side = box("Frame", main, 8, 44, 100, 248, DARK)
local status = box("TextLabel", main, 114, 44, 298, 28, BLACK, "Escolha uma aba")
status.TextSize = 11
local list = box("ScrollingFrame", main, 114, 74, 298, 218, BLACK)
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = RED
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.ScrollingDirection = Enum.ScrollingDirection.Y
make("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, list)
local order, page = 0, 0
local function row(class, text, h, color)
order += 1
local o = box(class, list, 0, 0, 288, h or 32, color or DARK, text)
o.LayoutOrder = order
return o
end
local function button(text, color, fn, h)
local b = row("TextButton", text, h, color)
b.Activated:Connect(fn)
return b
end
local function field(hint)
local t = row("TextBox", "", 32)
t.PlaceholderText = hint
t.ClearTextOnFocus = false
return t
end
local function clear()
page += 1
for _, c in ipairs(list:GetChildren()) do
if c:IsA("GuiObject") then c:Destroy() end
end
list.CanvasPosition = Vector2.zero
end
local function copy(text)
if setclipboard then
setclipboard(text)
status.Text = "Copiado!"
else
status.Text = "Seu executor não copia. Texto: " .. text
end
end
local function getJson(url)
local req = request or http_request or (syn and syn.request)
local ok, body = pcall(function()
if req then
local r = req({Url = url, Method = "GET"})
assert(r.StatusCode == 200)
return r.Body
end
return game:HttpGet(url)
end)
if not ok then return nil end
local ok2, data = pcall(Http.JSONDecode, Http, body)
return ok2 and data or nil
end
local function search(q)
local results, seen = {}, {}
local function add(id, name, display)
if id and not seen[id] and #results < 5 then
seen[id] = true
table.insert(results, {id = id, name = name, display = display or name})
end
end
local ok, exact = pcall(Players.GetUserIdFromNameAsync, Players, q)
if ok then
local ok2, real = pcall(Players.GetNameFromUserIdAsync, Players, exact)
add(exact, ok2 and real or q)
end
local enc = Http:UrlEncode(q)
for _, host in ipairs({"users.roblox.com", "users.roproxy.com"}) do
local data = getJson("https://" .. host .. "/v1/users/search?keyword=" .. enc .. "&limit=10")
if data and data.data then
for _, u in ipairs(data.data) do add(u.id, u.name, u.displayName) end
break
end
end
if #results < 5 then
local data = getJson("https://apis.roblox.com/search-api/omni-search?verticalType=user&searchQuery=" .. enc .. "&sessionId=1")
for _, group in ipairs(data and data.searchResults or {}) do
for _, u in ipairs(group.contents or {}) do add(u.contentId, u.username, u.displayName) end
end
end
for _, p in ipairs(Players:GetPlayers()) do
if (p.Name .. " " .. p.DisplayName):lower():find(q:lower(), 1, true) then
add(p.UserId, p.Name, p.DisplayName)
end
end
return results
end
local BODY = {"Torso", "RightArm", "LeftArm", "RightLeg", "LeftLeg", "Head"}
local ANIMS = {"ClimbAnimation", "FallAnimation", "IdleAnimation", "JumpAnimation",
"RunAnimation", "SwimAnimation", "WalkAnimation"}
local function itemsOf(desc)
local items = {}
local function add(id, cat)
if id and tonumber(id) and tonumber(id) > 0 then
table.insert(items, {id = tonumber(id), cat = cat})
end
end
for _, a in ipairs(desc:GetAccessories(true)) do add(a.AssetId, a.AccessoryType.Name) end
for _, p in ipairs({"Shirt", "Pants", "GraphicTShirt", "Face"}) do add(desc[p], p) end
for _, p in ipairs(BODY) do add(desc[p], p) end
for _, p in ipairs(ANIMS) do add(desc[p], p) end
return items
end
local active
local function weld(char, acc)
local handle = acc:FindFirstChild("Handle")
if not handle then return end
for _, w in ipairs(handle:GetChildren()) do
if w:IsA("Weld") then w:Destroy() end
end
local att = handle:FindFirstChildOfClass("Attachment")
local target
if att then
for _, d in ipairs(char:GetDescendants()) do
if d:IsA("Attachment") and d.Name == att.Name and d.Parent.Parent == char then
target = d
break
end
end
end
local part = target and target.Parent or char:FindFirstChild("Head")
if not part then return end
handle.CanCollide, handle.Massless, handle.Anchored = false, true, false
acc.Parent = char
make("Weld", {Part0 = part, Part1 = handle,
C0 = target and target.CFrame or CFrame.new(),
C1 = att and att.CFrame or CFrame.new()}, handle)
end
local function applyVisual(desc)
local char = lp.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hum then return end
local ok, model = pcall(Players.CreateHumanoidModelFromDescription, Players, desc, hum.RigType)
if not ok then status.Text = "Não consegui montar essa skin" return end
for _, c in ipairs(char:GetChildren()) do
if c:IsA("Accessory") or c:IsA("Shirt") or c:IsA("Pants") or c:IsA("ShirtGraphic")
or c:IsA("BodyColors") or c:IsA("CharacterMesh") then
c:Destroy()
end
end
for _, src in ipairs(model:GetChildren()) do
local dst = char:FindFirstChild(src.Name)
if dst and dst:IsA("BasePart") and src:IsA("BasePart") and src.Name ~= "HumanoidRootPart" then
dst.Color = src.Color
if dst:IsA("MeshPart") and src:IsA("MeshPart") then
pcall(function()
dst:ApplyMesh(src)
dst.Size = src.Size
dst.TextureID = src.TextureID
end)
end
for _, o in ipairs(src:GetChildren()) do
local mine = dst:FindFirstChild(o.Name)
if o:IsA("Motor6D") and mine then
mine.C0, mine.C1 = o.C0, o.C1
elseif o:IsA("Attachment") and mine then
mine.CFrame = o.CFrame
elseif o:IsA("Decal") or o:IsA("SurfaceAppearance") or o:IsA("SpecialMesh") then
for _, e in ipairs(dst:GetChildren()) do
if e.ClassName == o.ClassName then e:Destroy() end
end
o:Clone().Parent = dst
end
end
end
end
for _, c in ipairs(model:GetChildren()) do
if c:IsA("Shirt") or c:IsA("Pants") or c:IsA("ShirtGraphic") or c:IsA("BodyColors") then
c:Clone().Parent = char
elseif c:IsA("Accessory") then
weld(char, c:Clone())
end
end
local mine, theirs = char:FindFirstChild("Animate"), model:FindFirstChild("Animate")
if mine and theirs then
for _, folder in ipairs(theirs:GetChildren()) do
local f = mine:FindFirstChild(folder.Name)
if f then
for _, a in ipairs(folder:GetChildren()) do
local b = f:FindFirstChild(a.Name)
if a:IsA("Animation") and b then b.AnimationId = a.AnimationId end
end
end
end
mine.Disabled = true
for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
task.wait()
mine.Disabled = false
end
model:Destroy()
status.Text = "Skin aplicada (só você vê)"
end
lp.CharacterAdded:Connect(function(c)
if active then
c:WaitForChild("Humanoid")
task.wait(1.5)
if active then applyVisual(active) end
end
end)
local function respawn()
local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
if hum then
hum.Health = 0
lp.Character:BreakJoints()
end
end
local function useBrookhaven(desc)
local r = RS:FindFirstChild("Remotes")
local wear = r and r:FindFirstChild("Wear")
if not wear then status.Text = "Isso só funciona no Brookhaven (ou o jogo mudou)" return end
active = nil
status.Text = "Limpando seu avatar..."
local reset = r:FindFirstChild("ResetCharacterAppearance")
if reset then reset:FireServer() task.wait(1.5) end
local body = r:FindFirstChild("ChangeCharacterBody")
if body then
local ids = {}
for i, p in ipairs(BODY) do ids[i] = desc[p] end
task.spawn(function() pcall(function() body:InvokeServer(ids) end) end)
task.wait(1)
end
local n = 0
for _, it in ipairs(itemsOf(desc)) do
if not table.find(BODY, it.cat) and not table.find(ANIMS, it.cat) then
n += 1
status.Text = "Vestindo item " .. n .. " (ID " .. it.id .. ")"
task.spawn(function() pcall(function() wear:InvokeServer(it.id) end) end)
task.wait(0.7)
end
end
local color = r:FindFirstChild("ChangeBodyColor")
if color then color:FireServer(BrickColor.new(desc.TorsoColor).Name) end
status.Text = "Pronto! " .. n .. " itens enviados"
end
local FILE = "CopyAvatarBunker.json"
local COLORS = {"HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor"}
local NUMS = {"Shirt", "Pants", "GraphicTShirt", "Face", "HeightScale", "WidthScale",
"DepthScale", "HeadScale", "BodyTypeScale", "ProportionScale"}
for _, l in ipairs({BODY, ANIMS}) do
for _, p in ipairs(l) do table.insert(NUMS, p) end
end
local bunker = {}
pcall(function()
if isfile and isfile(FILE) then bunker = Http:JSONDecode(readfile(FILE)) end
end)
local function saveFile()
local ok = writefile and pcall(function() writefile(FILE, Http:JSONEncode(bunker)) end)
return ok
end
local function pack_(desc)
local t = {n = {}, c = {}, a = {}}
for _, p in ipairs(NUMS) do t.n[p] = desc[p] end
for _, p in ipairs(COLORS) do t.c[p] = desc[p]:ToHex() end
for _, a in ipairs(desc:GetAccessories(true)) do
table.insert(t.a, {id = a.AssetId, type = a.AccessoryType.Name, layered = a.IsLayered, order = a.Order})
end
return t
end
local function unpack_(t)
local d = Instance.new("HumanoidDescription")
for p, v in pairs(t.n) do d[p] = v end
for p, v in pairs(t.c) do d[p] = Color3.fromHex(v) end
local acc = {}
for _, a in ipairs(t.a) do
table.insert(acc, {AssetId = a.id, AccessoryType = Enum.AccessoryType[a.type], IsLayered = a.layered, Order = a.order})
end
d:SetAccessories(acc, true)
return d
end
local overlay = box("Frame", main, 70, 90, 280, 120, DARK)
stroke(overlay)
overlay.Visible, overlay.ZIndex = false, 10
local nameBox = box("TextBox", overlay, 12, 14, 256, 36, BLACK)
nameBox.PlaceholderText = "Nome da skin"
nameBox.ClearTextOnFocus = false
local okBtn = box("TextButton", overlay, 12, 66, 122, 36, RED, "Salvar")
local noBtn = box("TextButton", overlay, 146, 66, 122, 36, BLACK, "Cancelar")
for _, o in ipairs({nameBox, okBtn, noBtn}) do o.ZIndex = 11 end
local pending
local function askSave(desc)
pending, nameBox.Text, overlay.Visible = desc, "", true
end
noBtn.Activated:Connect(function() overlay.Visible = false end)
okBtn.Activated:Connect(function()
local name = nameBox.Text:match("^%s*(.-)%s*$")
if name == "" then return end
if typeof(pending) == "Instance" then
table.insert(bunker, {name = name, skin = pack_(pending)})
else
table.insert(bunker, {name = name, emote = pending.emote, anim = pending.anim})
end
overlay.Visible = false
status.Text = saveFile() and (name .. " está no Bunker") or "Salvo só até fechar o jogo"
end)
local function wearVisual(desc)
active = desc
status.Text = "Reiniciando..."
respawn()
end
local function useButtons(getDesc)
button("Botar visualmente", RED, function()
local d = getDesc()
if d then wearVisual(d) end
end)
button("Botar no Brookhaven", RED, function()
local d = getDesc()
if d then useBrookhaven(d) end
end)
end
local function showSkin(userId, name, desc)
clear()
local myPage = page
status.Text = name
local img = row("ImageLabel", nil, 140)
img.Image = "rbxthumb://type=Avatar&id=" .. userId .. "&w=420&h=420"
img.ScaleType = Enum.ScaleType.Fit
useButtons(function() return desc end)
button("Adicionar para Bunker", RED, function() askSave(desc) end)
button("Voltar ao meu avatar", DARK, function() active = nil respawn() end)
local items = itemsOf(desc)
button("Copiar todos os IDs (" .. #items .. ")", DARK, function()
local t = {}
for i, it in ipairs(items) do t[i] = it.id end
copy(table.concat(t, ", "))
end)
for _, it in ipairs(items) do
local b = button(it.cat .. "\nID " .. it.id, DARK, function() copy(tostring(it.id)) end, 38)
if not table.find(ANIMS, it.cat) then
task.spawn(function()
local ok, info = pcall(Market.GetProductInfo, Market, it.id)
if ok and myPage == page then b.Text = info.Name .. "\n" .. it.cat .. " • " .. it.id end
end)
end
end
end
local function playerRow(userId, name, display, player)
local b = button(display .. "\n@" .. name, DARK, function()
status.Text = "Carregando skin..."
local desc
local hum = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
if hum then pcall(function() desc = hum:GetAppliedDescription() end) end
if not desc then
local ok, d = pcall(Players.GetHumanoidDescriptionFromUserId, Players, userId)
if ok then desc = d end
end
if desc then showSkin(userId, display .. " (@" .. name .. ")", desc)
else status.Text = "Não consegui carregar. Tente de novo." end
end, 44)
local pic = box("ImageLabel", b, 4, 4, 36, 36, BLACK)
pic.Image = "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150"
end
local function tabGlobal()
clear()
status.Text = "Copy Global"
local input = field("Nome ou username")
local busy = false
button("Buscar", RED, function()
local q = input.Text:match("^%s*@?(.-)%s*$")
if busy or #q < 3 then status.Text = "Digite pelo menos 3 letras" return end
busy = true
status.Text = "Procurando..."
local myPage = page
local found = search(q)
busy = false
if myPage ~= page then return end
status.Text = #found > 0 and "Escolha o jogador" or "Ninguém encontrado"
for _, u in ipairs(found) do playerRow(u.id, u.name, u.display) end
end)
end
local function tabServer()
clear()
status.Text = "Jogadores do servidor"
button("Atualizar lista", RED, tabServer)
for _, p in ipairs(Players:GetPlayers()) do
if p ~= lp then playerRow(p.UserId, p.Name, p.DisplayName, p) end
end
end
local track, moveConn
local function stopEmote()
if moveConn then moveConn:Disconnect() moveConn = nil end
if track then track:Stop() track = nil end
end
local function getObj(id)
local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
return ok and objs and objs[1]
end
local function playEmote(id, name)
local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
if not hum then return end
if hum.RigType ~= Enum.HumanoidRigType.R15 then status.Text = "Emote precisa de avatar R15" return end
stopEmote()
local obj = getObj(id)
local anim = obj and (obj:IsA("Animation") and obj or obj:FindFirstChildWhichIsA("Animation", true))
if not anim then status.Text = "Não consegui carregar esse emote" return end
local animator = hum:FindFirstChildOfClass("Animator") or hum
local ok, t = pcall(function() return animator:LoadAnimation(anim) end)
if not ok then status.Text = "O jogo bloqueou esse emote" return end
track = t
track.Priority = Enum.AnimationPriority.Action
track.Looped = true
track:Play()
moveConn = hum:GetPropertyChangedSignal("MoveDirection"):Connect(function()
if hum.MoveDirection.Magnitude > 0 then stopEmote() end
end)
status.Text = "Tocando: " .. name .. " (ID " .. id .. ")"
end
local function playPack(ids, name)
local char = lp.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local animate = char and char:FindFirstChild("Animate")
if not hum or not animate then status.Text = "Esse jogo não deixa trocar animação" return end
stopEmote()
local n = 0
for _, id in ipairs(ids) do
local obj = getObj(id)
if obj then
local all = obj:GetDescendants()
table.insert(all, obj)
for _, sv in ipairs(all) do
local mine = sv:IsA("StringValue") and animate:FindFirstChild(sv.Name)
if mine then
local first = sv:FindFirstChildWhichIsA("Animation")
for _, a in ipairs(mine:GetChildren()) do
local src = sv:FindFirstChild(a.Name) or first
if a:IsA("Animation") and src then a.AnimationId = src.AnimationId n += 1 end
end
end
end
end
end
animate.Disabled = true
for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
task.wait()
animate.Disabled = false
status.Text = n > 0 and ("Animação: " .. name) or "Não consegui carregar essa animação"
end
local function useSaved(e)
if e.emote then playEmote(e.emote, e.name) else playPack(e.anim, e.name) end
end

local function searchCatalog(q, sub)
local path = "/v1/search/items/details?Category=12&Subcategory=" .. sub .. "&Limit=10&Keyword=" .. Http:UrlEncode(q)
local data = getJson("https://catalog.roblox.com" .. path) or getJson("https://catalog.roproxy.com" .. path)
return data and data.data
end
local function showMotion(item, isEmote)
clear()
local entry
if isEmote then
entry = {emote = item.id}
else
local ids = {}
for _, b in ipairs(item.bundledItems or {}) do
if b.type == "Asset" then table.insert(ids, b.id) end
end
entry = {anim = ids}
end
entry.name = item.name
status.Text = item.name
row("TextLabel", item.name .. "\nID " .. item.id, 44)
button("Usar", RED, function() useSaved(entry) end)
button("Parar emote", DARK, stopEmote)
button("Copiar ID", DARK, function() copy(tostring(item.id)) end)
button("Adicionar para Bunker", RED, function() askSave(entry) end)
useSaved(entry)
end
local function tabEmote()
clear()
status.Text = "Escreva o nome (em inglês acha mais)"
local input = field("Nome do emote ou animação")
local results = {}
local function doSearch(isEmote)
local q = input.Text
if #q < 2 then status.Text = "Digite o nome" return end
status.Text = "Procurando..."
local myPage = page
local found = searchCatalog(q, isEmote and 39 or 38)
if myPage ~= page then return end
for _, b in ipairs(results) do b:Destroy() end
results = {}
if not found then status.Text = "A busca falhou, tente em alguns segundos" return end
status.Text = #found > 0 and "Toque para usar" or "Nada encontrado"
for i, item in ipairs(found) do
if i > 10 then break end
table.insert(results, button(item.name .. "\nID " .. item.id, DARK, function() showMotion(item, isEmote) end, 38))
end
end
button("Buscar Emote", RED, function() doSearch(true) end)
button("Buscar Animação", RED, function() doSearch(false) end)
button("Parar emote", DARK, stopEmote)
end

local function tabBunker()
clear()
status.Text = #bunker > 0 and "Toque numa skin" or "Bunker vazio"
for i, s in ipairs(bunker) do
if s.emote or s.anim then
local b = button(s.name .. (s.emote and " (emote)" or " (animação)"), DARK, function() useSaved(s) end, 36)
local x = box("TextButton", b, 254, 4, 28, 28, RED, "X")
x.Activated:Connect(function()
table.remove(bunker, i)
saveFile()
tabBunker()
end)
else
button(s.name, DARK, function()
clear()
status.Text = s.name
useButtons(function() return unpack_(s.skin) end)
button("Apagar do Bunker", DARK, function()
table.remove(bunker, i)
saveFile()
tabBunker()
end)
button("Voltar", DARK, tabBunker)
end, 36)
end
end
end
local SLOT = {[2] = "GraphicTShirt", [11] = "Shirt", [12] = "Pants", [17] = "Head", [79] = "Head",
[18] = "Face", [27] = "Torso", [28] = "RightArm", [29] = "LeftArm", [30] = "LeftLeg", [31] = "RightLeg"}
local ACC = {[8] = "Hat", [41] = "Hair", [42] = "Face", [43] = "Neck", [44] = "Shoulder", [45] = "Front",
[46] = "Back", [47] = "Waist", [64] = "TShirt", [65] = "Shirt", [66] = "Pants", [67] = "Jacket",
[68] = "Sweater", [69] = "Shorts", [70] = "LeftShoe", [71] = "RightShoe", [72] = "DressSkirt",
[76] = "Eyebrow", [77] = "Eyelash"}
local typed = {}
local function tabBuild()
clear()
status.Text = "Digite os IDs (deixe vazio o que não mudar)"
local fields = {
{"Head", "Cabeça"}, {"Torso", "Tronco"}, {"LeftArm", "Braço esquerdo"}, {"RightArm", "Braço direito"},
{"LeftLeg", "Perna esquerda"}, {"RightLeg", "Perna direita"},
{"acc", "Acessórios (separe por vírgula)"}, {"clothes", "Roupas (separe por vírgula)"},
{"roblox", "Itens do Roblox (separe por vírgula)"},
}
local boxes = {}
for _, f in ipairs(fields) do
local t = field(f[2])
t.Text = typed[f[1]] or ""
t:GetPropertyChangedSignal("Text"):Connect(function() typed[f[1]] = t.Text end)
boxes[f[1]] = t
end
local function build()
local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
if not hum then return end
local d = (active or hum:GetAppliedDescription()):Clone()
local acc, failed = d:GetAccessories(true), {}
status.Text = "Montando..."
for key, t in pairs(boxes) do
for id in t.Text:gmatch("%d+") do
id = tonumber(id)
if table.find(BODY, key) then
d[key] = id
else
local ok, info = pcall(Market.GetProductInfo, Market, id)
local kind = ok and info.AssetTypeId
if SLOT[kind] then
d[SLOT[kind]] = id
elseif ACC[kind] then
local layered = kind >= 64
table.insert(acc, {AssetId = id, AccessoryType = Enum.AccessoryType[ACC[kind]],
IsLayered = layered, Order = layered and #acc + 1 or nil})
else
table.insert(failed, id)
end
end
end
end
d:SetAccessories(acc, true)
if #failed > 0 then status.Text = "ID não reconhecido: " .. table.concat(failed, ", ") end
return d
end
useButtons(build)
button("Adicionar para Bunker", RED, function()
local d = build()
if d then askSave(d) end
end)
button("Limpar campos", DARK, function() typed = {} tabBuild() end)
end
local function tabMine()
clear()
status.Text = "Carregando sua skin..."
local desc = active
local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
if not desc and hum then pcall(function() desc = hum:GetAppliedDescription() end) end
if not desc then pcall(function() desc = Players:GetHumanoidDescriptionFromUserId(lp.UserId) end) end
if desc then showSkin(lp.UserId, lp.DisplayName .. " (@" .. lp.Name .. ")", desc)
else status.Text = "Não consegui carregar. Tente de novo." end
end
for i, t in ipairs({{"Minha Skin", tabMine}, {"Copy Global", tabGlobal}, {"Copy Avatar", tabServer},
{"Bunker", tabBunker}, {"Montar Skin", tabBuild}, {"Emotes", tabEmote}}) do
local b = box("TextButton", side, 6, 6 + (i - 1) * 40, 88, 36, BLACK, t[1])
stroke(b)
b.Activated:Connect(function()
overlay.Visible = false
t[2]()
end)
end
tabGlobal()
end)
if ok then
aviso("Carregado! Toque no botão ID")
else
aviso("Erro: " .. tostring(erro))
end

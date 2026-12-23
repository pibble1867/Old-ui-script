--[[ Old UI 67  |  Made by :pibble1867
     Borrar "para siempre": elimina el archivo pibble67_oldui.json de la carpeta
     workspace de tu executor, o ejecuta antes: getgenv().PIBBLE_RESET = true ]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

if not game:IsLoaded() then game.Loaded:Wait() end
local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

-- evita duplicados si se ejecuta dos veces
if env.PIBBLE_CLEANUP then pcall(env.PIBBLE_CLEANUP) end

---------------- guardado ----------------
local FILE = "pibble67_oldui.json"
local cfg = { mode = nil, hidden = false, light = false, x = 0.6, y = 0.45 }
if env.PIBBLE_RESET then
	pcall(function() delfile(FILE) end)
	env.PIBBLE_RESET = nil
elseif env.PIBBLE_CFG then
	cfg = env.PIBBLE_CFG
end
pcall(function()
	if isfile(FILE) then
		for k, v in pairs(HttpService:JSONDecode(readfile(FILE))) do cfg[k] = v end
	end
end)
local function save()
	env.PIBBLE_CFG = cfg
	return (pcall(function() writefile(FILE, HttpService:JSONEncode(cfg)) end))
end

---------------- utilidades ----------------
local connections, alive = {}, true
local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end

local guiParent
pcall(function() guiParent = gethui() end)
if not guiParent then
	local ok = pcall(function() new("Folder", {}, CoreGui):Destroy() end)
	guiParent = ok and CoreGui or player:WaitForChild("PlayerGui")
end

local function screen(name, order)
	return new("ScreenGui", {
		Name = name, ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, guiParent)
end

local function notify(text)
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = "Old Roblox UI", Text = text, Duration = 5 })
	end)
end

---------------- iluminacion antigua ----------------
-- "Compatibility" ahora es el tonemapper Retro; todo es solo visual (tu pantalla)
local Lighting = game:GetService("Lighting")
local lightOn, retro = false, nil
local saved = {} -- [objeto] = { propiedad = valor original }
local atmospheres = {}

local function override(obj, prop, value)
	pcall(function()
		local old = obj[prop]
		if old == value then return end
		saved[obj] = saved[obj] or {}
		if saved[obj][prop] == nil then saved[obj][prop] = old end
		obj[prop] = value
	end)
end

local function applyLighting()
	if not retro or not retro.Parent then
		pcall(function()
			retro = new("ColorGradingEffect", { Name = "PibbleRetro", TonemapperPreset = Enum.TonemapperPreset.Retro }, Lighting)
		end)
	end
	override(Lighting, "EnvironmentDiffuseScale", 0)
	override(Lighting, "EnvironmentSpecularScale", 0)
	override(Lighting, "ExposureCompensation", 0)
	for _, parent in ipairs({ Lighting, workspace.CurrentCamera }) do
		for _, e in ipairs(parent:GetChildren()) do
			if e:IsA("BloomEffect") or e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect")
				or (e:IsA("ColorGradingEffect") and e ~= retro) then
				override(e, "Enabled", false)
			elseif e:IsA("Atmosphere") then
				atmospheres[e] = parent
				e.Parent = nil
			end
		end
	end
end

local function setLighting(on)
	lightOn = on
	if on then
		-- solo algunos executors permiten cambiar Technology
		pcall(function() sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility) end)
		applyLighting()
		return
	end
	if retro then retro:Destroy() retro = nil end
	for obj, props in pairs(saved) do
		for prop, value in pairs(props) do pcall(function() obj[prop] = value end) end
	end
	for e, parent in pairs(atmospheres) do pcall(function() e.Parent = parent end) end
	saved, atmospheres = {}, {}
end

---------------- barra nueva de Roblox ----------------
local hiddenBars = {}
local showRealUntil = 0

local function hideTopBar()
	if os.clock() < showRealUntil then return end
	pcall(function()
		local app = CoreGui:FindFirstChild("TopBarApp")
		if not app then return end
		local list = app:GetDescendants()
		table.insert(list, app)
		for _, g in ipairs(list) do
			if g:IsA("ScreenGui") and g.Enabled then
				hiddenBars[g] = true
				g.Enabled = false
			end
		end
	end)
end
local function showTopBar()
	for g in pairs(hiddenBars) do pcall(function() g.Enabled = true end) end
end

---------------- chat ----------------
local chatConfig = {}
pcall(function()
	chatConfig.window = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	chatConfig.input = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	chatConfig.windowWas = chatConfig.window.Enabled
	chatConfig.inputWas = chatConfig.input.Enabled
end)
local function defaultChat(on)
	pcall(function() chatConfig.window.Enabled = on end)
	pcall(function() chatConfig.input.Enabled = on end)
end

local hud = screen("PibbleOldHud", 50)

local chatFrame = new("Frame", {
	Position = UDim2.fromOffset(8, 46), Size = UDim2.new(0.3, 0, 0.3, 0),
	BackgroundColor3 = Color3.fromRGB(30, 30, 30), BackgroundTransparency = 0.5,
	BorderSizePixel = 0, Visible = false, Active = false,
}, hud)
new("UISizeConstraint", { MinSize = Vector2.new(240, 120), MaxSize = Vector2.new(400, 200) }, chatFrame)

local log = new("ScrollingFrame", {
	Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 1, -36),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	-- no atrapa toques, asi el joystick sigue funcionando
	Active = false, ScrollingEnabled = false, Selectable = false,
}, chatFrame)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, log)

local box = new("TextBox", {
	Position = UDim2.new(0, 4, 1, -30), Size = UDim2.new(1, -8, 0, 26),
	BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.4, BorderSizePixel = 0,
	PlaceholderText = 'To chat click here or press "/" key', Text = "",
	PlaceholderColor3 = Color3.fromRGB(40, 40, 40), TextColor3 = Color3.new(0, 0, 0),
	Font = Enum.Font.SourceSansBold, TextSize = 15, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, chatFrame)
new("UIPadding", { PaddingLeft = UDim.new(0, 5) }, box)

local count = 0
local function addLine(text)
	count += 1
	new("TextLabel", {
		Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, RichText = true, TextWrapped = true,
		Font = Enum.Font.SourceSansBold, TextSize = 15, Text = text,
		TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.6,
		TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = count,
	}, log)
	local labels = {}
	for _, c in ipairs(log:GetChildren()) do
		if c:IsA("TextLabel") then table.insert(labels, c) end
	end
	if #labels > 60 then
		table.sort(labels, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		labels[1]:Destroy()
	end
	task.defer(function() log.CanvasPosition = Vector2.new(0, 1e6) end)
end
addLine("Roblox automatically translates supported languages in chat")

-- colores de nombre del chat clasico
local nameColors = { "#FD2943", "#01A2FF", "#02B857", "#6B327C", "#DA8541", "#F5CD30", "#E8BAC8", "#D7C59A" }
local function nameColor(name)
	local value = 0
	for i = 1, #name do
		local c, r = string.byte(name, i), #name - i + 1
		if #name % 2 == 1 then r -= 1 end
		if r % 4 >= 2 then c = -c end
		value += c
	end
	return nameColors[(value % #nameColors) + 1]
end

connect(TextChatService.MessageReceived, function(msg)
	local prefix = msg.PrefixText or ""
	local src = msg.TextSource
	if src and not prefix:find("<font") then
		local p = Players:GetPlayerByUserId(src.UserId)
		prefix = ('<font color="%s">%s</font>'):format(nameColor(p and p.Name or src.Name), prefix)
	end
	addLine(prefix ~= "" and (prefix .. " " .. msg.Text) or msg.Text)
end)

connect(box.FocusLost, function(enter)
	local text = box.Text
	if not enter or text:match("^%s*$") then return end
	box.Text = ""
	task.spawn(function()
		local ok = pcall(function()
			local bar = chatConfig.input
			local channel = bar and bar.TargetTextChannel
			channel = channel or TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			channel:SendAsync(text)
		end)
		if not ok then addLine("No se pudo enviar el mensaje en este juego.") end
	end)
end)

connect(UIS.InputBegan, function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.Slash and chatFrame.Visible then
		task.defer(function() box:CaptureFocus() end)
	end
end)

---------------- botones de arriba ----------------
local function topButton(x, text)
	return new("TextButton", {
		Position = UDim2.fromOffset(x, 4), Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0,
		Text = text, TextColor3 = Color3.new(1, 1, 1), TextSize = 20,
		Font = Enum.Font.GothamBold, Visible = false,
	}, hud)
end
local menuBtn = topButton(8, "≡")
local chatBtn = topButton(48, "💬")
local menuCorner = new("UICorner", {}, menuBtn)
local chatCorner = new("UICorner", {}, chatBtn)

local mode, chatOpen = nil, true

-- usa las imagenes que trae Roblox; si no cargan, se queda el simbolo de texto
local function setIcon(button, asset, size)
	local image = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit, Image = asset, Visible = false,
	}, button)
	local fallback = button.Text
	task.spawn(function()
		local loaded = false
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync({ image }, function(_, status)
				loaded = status == Enum.AssetFetchStatus.Success
			end)
		end)
		if loaded then
			image.Visible = true
			button.Text = ""
		else
			button.Text = fallback
			warn("[OldUI] no cargo el icono " .. asset)
		end
	end)
	return image
end
setIcon(menuBtn, "rbxasset://textures/ui/TopBar/coloredlogo.png", 24)
local chatIcon = setIcon(chatBtn, "rbxasset://textures/ui/TopBar/chatOn.png", 24)

local function refreshChat()
	chatFrame.Visible = mode ~= nil and chatOpen
	if not chatOpen then box:ReleaseFocus() end
	chatIcon.ImageTransparency = chatOpen and 0 or 0.5
	if mode then defaultChat(false) end
end

-- 2023-2024 usa el mismo chat con esquinas redondas y fondo mas oscuro
local frameCorner = new("UICorner", { CornerRadius = UDim.new(0, 0) }, chatFrame)
local boxCorner = new("UICorner", { CornerRadius = UDim.new(0, 0) }, box)
local function styleChat(old)
	chatFrame.BackgroundColor3 = old and Color3.fromRGB(30, 30, 30) or Color3.fromRGB(25, 27, 29)
	chatFrame.BackgroundTransparency = old and 0.5 or 0.3
	box.BackgroundColor3 = old and Color3.new(1, 1, 1) or Color3.fromRGB(25, 27, 29)
	box.BackgroundTransparency = old and 0.4 or 0.1
	box.TextColor3 = old and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
	box.PlaceholderColor3 = old and Color3.fromRGB(40, 40, 40) or Color3.fromRGB(180, 180, 180)
	frameCorner.CornerRadius = UDim.new(0, old and 0 or 10)
	boxCorner.CornerRadius = UDim.new(0, old and 0 or 8)
end

local function applyMode(m)
	mode, chatOpen = m, true
	local old = m == "2020"
	for _, b in ipairs({ menuBtn, chatBtn }) do
		b.Visible = true
		b.BackgroundTransparency = old and 0.5 or 0.3
	end
	-- 2020-2022 cuadrados, 2023-2024 redondos
	menuCorner.CornerRadius = UDim.new(0, old and 8 or 17)
	chatCorner.CornerRadius = UDim.new(0, old and 8 or 17)
	styleChat(old)
	hideTopBar()
	refreshChat()
	notify("Barra nueva oculta. UI " .. (old and "2020-2022" or "2023-2024") .. " activada.")
end

connect(chatBtn.Activated, function()
	chatOpen = not chatOpen
	refreshChat()
end)

connect(menuBtn.Activated, function()
	-- en tactil NO se simulan teclas: Roblox creeria que usas teclado/mouse
	-- y quitaria el joystick
	if not UIS.TouchEnabled then
		pcall(function()
			local vim = game:GetService("VirtualInputManager")
			vim:SendKeyEvent(true, Enum.KeyCode.Escape, false, game)
			vim:SendKeyEvent(false, Enum.KeyCode.Escape, false, game)
		end)
		task.wait(0.3)
		if GuiService.MenuIsOpen then return end
	end
	-- muestra la barra real 6 s para tocar el menu de Roblox
	showRealUntil = os.clock() + 6
	menuBtn.Visible, chatBtn.Visible = false, false
	showTopBar()
	task.delay(6, function()
		if alive then menuBtn.Visible, chatBtn.Visible = true, true end
	end)
end)

task.spawn(function()
	while alive do
		if mode then
			hideTopBar()
			defaultChat(false)
		end
		if lightOn then pcall(applyLighting) end
		task.wait(1)
	end
end)

---------------- limpieza ----------------
local panelGui
env.PIBBLE_CLEANUP = function()
	alive = false
	for _, c in ipairs(connections) do c:Disconnect() end
	showTopBar()
	setLighting(false)
	if mode then
		pcall(function() chatConfig.window.Enabled = chatConfig.windowWas end)
		pcall(function() chatConfig.input.Enabled = chatConfig.inputWas end)
	end
	hud:Destroy()
	if panelGui then panelGui:Destroy() end
end

---------------- oculto para siempre ----------------
if cfg.light then setLighting(true) end

if cfg.hidden then
	applyMode(cfg.mode or "2020")
	return
end

---------------- icono 67 y panel ----------------
panelGui = screen("PibblePanel", 100)

local icon = new("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(cfg.x, cfg.y),
	Size = UDim2.fromOffset(46, 46), BackgroundColor3 = Color3.fromRGB(20, 20, 20),
	Text = "67", Font = Enum.Font.FredokaOne, TextSize = 26, AutoButtonColor = false,
}, panelGui)
round(icon, 23)
local stroke = new("UIStroke", { Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, icon)

local panel = new("Frame", {
	Size = UDim2.fromOffset(190, 218), BackgroundColor3 = Color3.fromRGB(255, 209, 223),
	Visible = false, Active = true,
}, panelGui)
round(panel, 14)

new("TextLabel", {
	Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 26), BackgroundTransparency = 1,
	Text = "Old UI", Font = Enum.Font.GothamBold, TextSize = 15,
	TextColor3 = Color3.fromRGB(70, 25, 45), TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local PINK, LIGHT = Color3.fromRGB(245, 165, 190), Color3.fromRGB(255, 238, 243)
local function option(y, text)
	local b = new("TextButton", {
		Position = UDim2.fromOffset(10, y), Size = UDim2.new(1, -20, 0, 34),
		BackgroundColor3 = LIGHT, Text = text, Font = Enum.Font.GothamBold, TextSize = 13,
		TextColor3 = Color3.fromRGB(70, 25, 45), AutoButtonColor = false,
	}, panel)
	round(b, 9)
	return b
end
local b2020 = option(36, "2020-2022 old ui")
local b2023 = option(76, "2023-2024 old ui")
local bLight = option(116, "")
local bHide = option(156, "Ocultar script para siempre")
local function paintLight()
	bLight.Text = "Iluminacion antigua: " .. (lightOn and "ON" or "OFF")
	bLight.BackgroundColor3 = lightOn and PINK or LIGHT
end
paintLight()
connect(bLight.Activated, function()
	setLighting(not lightOn)
	cfg.light = lightOn
	save()
	paintLight()
end)

new("TextLabel", {
	Position = UDim2.new(0, 0, 1, -22), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
	Text = "Made by :pibble1867", Font = Enum.Font.GothamMedium, TextSize = 11,
	TextColor3 = Color3.fromRGB(170, 70, 110),
}, panel)

local function paint()
	b2020.BackgroundColor3 = mode == "2020" and PINK or LIGHT
	b2023.BackgroundColor3 = mode == "2023" and PINK or LIGHT
end
local function choose(m)
	cfg.mode = m
	save()
	applyMode(m)
	paint()
end
connect(b2020.Activated, function() choose("2020") end)
connect(b2023.Activated, function() choose("2023") end)

local confirming = false
connect(bHide.Activated, function()
	if not confirming then
		confirming = true
		bHide.Text = "Toca otra vez para confirmar"
		task.delay(3, function()
			confirming = false
			if bHide.Parent then bHide.Text = "Ocultar script para siempre" end
		end)
		return
	end
	cfg.mode, cfg.hidden = mode or "2020", true
	local saved = save()
	if not mode then applyMode(cfg.mode) end
	panelGui:Destroy()
	notify(saved and "Script oculto para siempre. Solo queda la old UI."
		or "Oculto por ahora: tu executor no permite guardar archivos.")
end)

local function placePanel()
	local view = panelGui.AbsoluteSize
	local c = icon.AbsolutePosition + icon.AbsoluteSize / 2
	local x = c.X + 32
	if x + 190 > view.X then x = c.X - 222 end
	panel.Position = UDim2.fromOffset(
		math.clamp(x, 0, math.max(0, view.X - 190)),
		math.clamp(c.Y - 109, 0, math.max(0, view.Y - 218)))
end

-- arrastrar (mouse y tactil); un toque corto abre el panel
local drag, startInput, startPos, moved
connect(icon.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		drag, startInput, startPos, moved = input, input.Position, icon.AbsolutePosition + icon.AbsoluteSize / 2, false
	end
end)
connect(UIS.InputChanged, function(input)
	if not drag then return end
	if input ~= drag and not (drag.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement) then return end
	local d = input.Position - startInput
	if d.Magnitude > 8 then moved = true end
	if moved then
		local view = panelGui.AbsoluteSize
		icon.Position = UDim2.fromScale(
			math.clamp((startPos.X + d.X) / view.X, 0.03, 0.97),
			math.clamp((startPos.Y + d.Y) / view.Y, 0.05, 0.95))
		if panel.Visible then placePanel() end
	end
end)
connect(UIS.InputEnded, function(input)
	if not drag then return end
	if input ~= drag and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	drag = nil
	if moved then
		cfg.x, cfg.y = icon.Position.X.Scale, icon.Position.Y.Scale
		save()
	else
		placePanel()
		panel.Visible = not panel.Visible
	end
end)

-- RGB
connect(RunService.RenderStepped, function()
	local color = Color3.fromHSV((os.clock() * 0.25) % 1, 0.9, 1)
	icon.TextColor3 = color
	stroke.Color = color
end)

if cfg.mode then
	applyMode(cfg.mode)
	paint()
end

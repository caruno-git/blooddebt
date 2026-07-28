local Players            = game:GetService("Players")
local RunService         = game:GetService("RunService")
local UserInputService   = game:GetService("UserInputService")
local Workspace          = game:GetService("Workspace")
local GuiService         = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if Workspace.CurrentCamera then Camera = Workspace.CurrentCamera end
end)

local CFG = {

	ESP            = true,
	ESPBox         = true,
	ESPName        = true,
	ESPDistance    = true,
	ESPHealth      = true,
	ESPTracer      = false,
	ESPSkeletonOff = true,
	ESPMaxDist     = 1200,
	ESPTeamCheck   = false,

	ESPMode        = "Model",

	ESPTextScale   = 1,

	DropESP        = true,
	DropHighlight  = true,
	DropMaxDist    = 250,
	DropMinDist    = 8,
	DropScanRate   = 1.5,

	TeamESP        = true,
	TeamColors     = true,
	TeamEnemyOnly  = true,

	RoleESP        = true,
	RoleAutoOff    = true,
	RoleJuggerOff  = true,
	RoleRemember   = true,
	RoleTrustPickups = false,
	RoleKeepFirst  = true,
	RoleFuzzy      = false,
	RoleWeaponLog  = false,
	RoleChatLog    = false,

	AimEnabled     = true,
	AimKey         = Enum.UserInputType.MouseButton2,
	AimToggleMode  = false,
	AimFOV         = 55,
	AimFOVRelative = true,
	AimShowFOV     = true,
	AimSmooth      = 0.12,
	AimBone        = "Head",
	AimMaxDist     = 350,
	AimWallCheck   = true,
	AimAliveOnly   = true,
	AimSticky      = true,
	AimOnlyArmed   = false,
	AimHumanize    = true,
	AimJitter      = 0.35,
	AimYOffset     = 0,
	AimFirstPerson = true,

	NoRecoil = false,
	RecoilScale = 0,
	NoRecoilPower = false,
	NoFireAnims = false,
	RecoilKey = Enum.KeyCode.B,
}

local KILLER_WEAPONS = {
	"JS2-Derringy","410BONDS-Derringy","WISP","Fleet-K51","Whizz","JS1-CYCLOPS","Jolibri","'Memories'",
	"Pol357","Cute JS2-Derringy","Sawn-off","JS","JS1-Competitor","Door'bler","Mandols-5","Sawed-THUMPA",
	"FT100","Lenitrovyak-23","Gild Sawn-off","Gild JS","Blaze Sawn-off","K1911","Mooser","K1911 Threaded",
	"Gisil-Pistole","HEARDBALLA","ZT-33","Bouquet","Gild K1911","H&W-K7","ZT-33 (Golden)",
	"Gild Gisil-Pistole","'Memorial'","JS-22","1895-Rosey","AGM22","RR-MarkII","J21a Meretta",
	"JS-22 Sealed","'Desperation'","Plastic JS-22","Steel 1895-Rosey","RR-LightCompactPistol",
	"RR-LightCompactPistolS","Bezzhumny","HWISSH-KP9","Kamatov","ChromeSlide Turqoise RR-LCP",
	"Camo RR-LCPS","Cute RR-LCPS","Rosen-Obrez","Daniqui-Obrez","ZOZ-106","Mares Leg","ZOZ-106SCOPED",
	"Skeleton Rosen-Obrez","JAVELIN-OBREZS","Gild Rosen-Obrez","Steel Mares Leg","Steel Rosen-Obrez",
	"SKORPION","ZZ-90","PPm-41","MAK-10","Dual Micro KZis","TEKE-9","ZZ-71","LUT-E 'PIP'","Cr7s",
	"OTz-02","PRIDE SKORPION","Unioned PPm-41","JTS225-Obrez","JSK-44","Kensington","RUZKH-12",
	"Gild JTS225-Obrez","Party Cannon JTS225-Obrez",
}

local VIGILANTE_WEAPONS = {
	"J9a1 Meretta","GG-17","Dual GG-17s","HWISSH-226 SHIELD","GG-26","Dual Merettas","KriegsHerr-9",
	"Gild GG-17","Gild J9a1 M","PRIDE H-226 SHIELD","R&E Snubby","R&E M10","IZVEKH-412","Beagle-50",
	"Beagle-44","'Paradise'","Steel R&E Snubby","ZKZ-Obrez","H&W-MPi5K","JS-5A-Obrez","SHOT-7",
	"Buxxberg-COMPACT","SAKURA ZKZ-Obrez","SWAG-7","ANKO46","Gild ZKZ-Obrez","Unioned ZKZ-Obrez",
}

local SKIN_PREFIXES = {
	"Gild ","Steel ","Cute ","Plastic ","Blaze ","Skeleton ","Camo ","Unioned ","PRIDE ",
	"SAKURA ","Party Cannon ","ChromeSlide Turqoise ","Dual ",
}

local function normalize(name)
	name = tostring(name or "")
	name = name:gsub("^%s+", ""):gsub("%s+$", "")
	return name:lower()
end

local WEAPON_ROLE = {}
local function register(list, role)
	for _, w in ipairs(list) do
		WEAPON_ROLE[normalize(w)] = role

		for _, p in ipairs(SKIN_PREFIXES) do
			if w:sub(1, #p) == p then
				WEAPON_ROLE[normalize(w:sub(#p + 1))] = role
			end
		end
	end
end
register(KILLER_WEAPONS, "KILLER")
register(VIGILANTE_WEAPONS, "VIGILANTE")

local WEAPON_OVERRIDE = {}
local OVERRIDE_FILE = "BloodDebt_weapon_overrides.txt"

local function saveOverrides()
	pcall(function()
		if typeof(writefile) ~= "function" then return end
		local lines = {}
		for name, role in pairs(WEAPON_OVERRIDE) do
			table.insert(lines, name .. "=" .. role)
		end
		writefile(OVERRIDE_FILE, table.concat(lines, "\n"))
	end)
end

local function loadOverrides()
	pcall(function()
		if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then return end
		if not isfile(OVERRIDE_FILE) then return end
		for line in tostring(readfile(OVERRIDE_FILE)):gmatch("[^\r\n]+") do
			local name, role = line:match("^(.-)=(%u+)$")
			if name and role then WEAPON_OVERRIDE[normalize(name)] = role end
		end
	end)
end
loadOverrides()

local function setOverride(name, role)
	local n = normalize(name)
	if n == "" then return false end
	if role == "AUTO" then WEAPON_OVERRIDE[n] = nil else WEAPON_OVERRIDE[n] = role end
	saveOverrides()
	return true
end

local function baseName(n)
	for _, p in ipairs(SKIN_PREFIXES) do
		local lp = normalize(p)
		if n:sub(1, #lp) == lp then return n:sub(#lp + 1) end
	end
	return n
end

local function weaponToRole(toolName)
	if not toolName then return nil end
	local n = normalize(toolName)
	local b = baseName(n)

	local ov = WEAPON_OVERRIDE[n] or WEAPON_OVERRIDE[b]
	if ov then
		if ov == "NEUTRAL" then return nil end
		return ov
	end

	if WEAPON_ROLE[n] then return WEAPON_ROLE[n] end
	if WEAPON_ROLE[b] then return WEAPON_ROLE[b] end

	if not CFG.RoleFuzzy then return nil end

	local best, bestLen = nil, 0
	for key, role in pairs(WEAPON_ROLE) do
		if #key > 4 and #key > bestLen and (n:find(key, 1, true) or key:find(n, 1, true)) then
			best, bestLen = role, #key
		end
	end
	return best
end

local teamModeLatch = 0

local function anyTeamAttribute()
	for _, plr in ipairs(Players:GetPlayers()) do
		local ch = plr.Character
		if ch then
			local t = ch:GetAttribute("Team")
			if type(t) == "string" and t ~= "" then return true end
		end
	end
	return false
end

local function isTeamMode()
	if anyTeamAttribute() then
		teamModeLatch = os.clock()
		return true
	end
	return (os.clock() - teamModeLatch) < 25
end

local function roleESPActive()
	if not CFG.RoleESP then return false end
	if CFG.RoleAutoOff and isTeamMode() then return false end
	if CFG.RoleJuggerOff and isTeamMode() then return false end
	return true
end

local RoleCache = {}
local RolePicked = {}
local LoggedWeapons = {}
local SeenDropped = setmetatable({}, { __mode = "k" })

local function clearRoles()
	RoleCache = {}
	RolePicked = {}
	SeenDropped = setmetatable({}, { __mode = "k" })
end

local NON_WEAPON_TOOLS = {
	["mop"] = true, ["kitchenknife"] = true, ["gardeningscissors"] = true,
	["toolbelt"] = true, ["ducttape"] = true,
}

local function getEquippedTool(char)
	if not char then return nil end
	for _, v in ipairs(char:GetChildren()) do
		if v:IsA("Tool") then return v end
	end
	return nil
end

local function isTaskTool(tool)
	return tool and NON_WEAPON_TOOLS[normalize(tool.Name):gsub("%s+", "")] == true
end

local function updateRole(plr)
	local char = plr.Character
	local tool = getEquippedTool(char)
	RolePicked[plr] = nil

	if tool and not isTaskTool(tool) then
		local role = weaponToRole(tool.Name)

		if CFG.RoleWeaponLog and not LoggedWeapons[tool.Name] then
			LoggedWeapons[tool.Name] = true
			print(("[WEAPON] %s holds \"%s\" -> %s")
				:format(plr.Name, tool.Name, role or "unknown / neutral"))
		end

		if role then
			local wasOnGround = SeenDropped[tool] == true

			if wasOnGround and not CFG.RoleTrustPickups then
				RolePicked[plr] = tool.Name
				if CFG.RoleChatLog then
					print(("[ROLE] %s holds a PICKED UP %s (%s gun) - role not assigned")
						:format(plr.Name, tool.Name, role))
				end
				if CFG.RoleRemember then return RoleCache[plr] end
				return nil
			end

			local known = RoleCache[plr]
			if known and known ~= role and CFG.RoleKeepFirst then
				RolePicked[plr] = tool.Name
				if CFG.RoleChatLog then
					print(("[ROLE] %s conflict: was %s, now holds %s (%s gun) - keeping %s")
						:format(plr.Name, known, tool.Name, role, known))
				end
				return known
			end

			if known ~= role then
				RoleCache[plr] = role
				if CFG.RoleChatLog then
					print(("[ROLE] %s -> %s (%s)"):format(plr.Name, role, tool.Name))
				end
			end
			return role
		end
	end
	if CFG.RoleRemember then return RoleCache[plr] end
	return nil
end

local function hookPlayer(plr)
	plr.CharacterAdded:Connect(function()
		RoleCache[plr] = nil
	end)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
Players.PlayerAdded:Connect(hookPlayer)
Players.PlayerRemoving:Connect(function(p) RoleCache[p] = nil end)
LocalPlayer.CharacterAdded:Connect(clearRoles)

local function S()
	return (Camera.ViewportSize.Y / 1080) * (CFG.ESPTextScale or 1)
end

local function fovPixels()
	return CFG.AimFOV * (Camera.ViewportSize.Y / 1080)
end

local function aimCenter()
	local vp = Camera.ViewportSize
	local off = (CFG.AimYOffset or 0) * (vp.Y / 1080)
	return Vector2.new(vp.X / 2, vp.Y / 2 + off)
end

local COLOR = {
	default   = Color3.fromRGB(255, 255, 255),
	killer    = Color3.fromRGB(255, 55, 55),
	vigilante = Color3.fromRGB(70, 160, 255),
	enemy     = Color3.fromRGB(255, 70, 70),
	ally      = Color3.fromRGB(90, 255, 130),
	attackers = Color3.fromRGB(255, 140, 40),
	defenders = Color3.fromRGB(60, 190, 255),
	detective = Color3.fromRGB(255, 230, 90),
	healthOk  = Color3.fromRGB(80, 255, 90),
	healthLow = Color3.fromRGB(255, 80, 80),
}

local GuiRoot = game:GetService("CoreGui")
pcall(function() if typeof(gethui) == "function" then GuiRoot = gethui() end end)

local Screen = Instance.new("ScreenGui")
Screen.Name = "BD_Overlay"

Screen.IgnoreGuiInset = true
Screen.ResetOnSpawn = false
Screen.DisplayOrder = 9999
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parented = pcall(function() Screen.Parent = GuiRoot end)
if not parented or not Screen.Parent then
	Screen.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function newFrame(parent, zindex)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ZIndex = zindex or 2
	f.Visible = false
	f.Parent = parent
	return f
end

local function newStroke(parent, color, thickness)
	local st = Instance.new("UIStroke")
	st.Color = color
	st.Thickness = thickness or 1
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = parent
	return st
end

local function newLabel(parent, bold, zindex)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	t.TextStrokeTransparency = 0.35
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.ZIndex = zindex or 3
	t.Visible = false
	t.Parent = parent
	return t
end

local function setLine(frame, from, to, thickness, color)
	local d = to - from
	local len = d.Magnitude
	frame.AnchorPoint = Vector2.new(0, 0.5)
	frame.Position = UDim2.fromOffset(from.X, from.Y)
	frame.Size = UDim2.fromOffset(len, math.max(1, thickness))
	frame.Rotation = math.deg(math.atan2(d.Y, d.X))
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 0
	frame.Visible = true
end

local ModelESP = {}

local function createModelESP(plr)
	local hl = Instance.new("Highlight")
	hl.Name = "BD_HL"
	hl.FillTransparency = 0.72
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Enabled = false
	hl.Parent = Screen

	local bb = Instance.new("BillboardGui")
	bb.Name = "BD_BB"
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.ClipsDescendants = false
	bb.Size = UDim2.fromOffset(240, 56)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 2.8, 0)
	bb.Enabled = false
	bb.Parent = Screen

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 20)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextStrokeTransparency = 0.35
	title.TextColor3 = COLOR.default
	title.Parent = bb

	local sub = title:Clone()
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 12
	sub.Position = UDim2.new(0, 0, 0, 20)
	sub.Parent = bb

	local barBg = Instance.new("Frame")
	barBg.AnchorPoint = Vector2.new(0.5, 0)
	barBg.Position = UDim2.new(0.5, 0, 0, 40)
	barBg.Size = UDim2.new(0, 90, 0, 4)
	barBg.BackgroundColor3 = Color3.new(0, 0, 0)
	barBg.BorderSizePixel = 0
	barBg.Parent = bb

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(1, 0, 1, 0)
	barFill.BackgroundColor3 = COLOR.healthOk
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg

	ModelESP[plr] = { hl = hl, bb = bb, title = title, sub = sub, barBg = barBg, barFill = barFill }
	return ModelESP[plr]
end

local function hideModelESP(plr)
	local m = ModelESP[plr]; if not m then return end
	m.hl.Enabled = false
	m.bb.Enabled = false
end

local function removeModelESP(plr)
	local m = ModelESP[plr]; if not m then return end
	pcall(function() m.hl:Destroy() end)
	pcall(function() m.bb:Destroy() end)
	ModelESP[plr] = nil
end

local function updateModelESP(plr, char, col, titleText, subText, hpPct)
	local m = ModelESP[plr] or createModelESP(plr)
	local head = char:FindFirstChild("Head")
		or char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
	if not head then hideModelESP(plr); return end
	local k = S()

	m.hl.Adornee = char
	m.hl.FillColor = col
	m.hl.OutlineColor = col
	m.hl.FillTransparency = CFG.ESPBox and 0.72 or 1
	m.hl.Enabled = true

	m.bb.Adornee = head
	m.bb.Size = UDim2.fromOffset(240 * k, 56 * k)
	m.bb.Enabled = true

	m.title.Size = UDim2.new(1, 0, 0, 20 * k)
	m.title.TextSize = 14 * k
	m.title.Text = CFG.ESPName and (titleText or "") or ""
	m.title.TextColor3 = col

	m.sub.Position = UDim2.new(0, 0, 0, 20 * k)
	m.sub.Size = UDim2.new(1, 0, 0, 18 * k)
	m.sub.TextSize = 12 * k
	m.sub.Text = subText or ""
	m.sub.TextColor3 = col

	m.barBg.Position = UDim2.new(0.5, 0, 0, 40 * k)
	m.barBg.Size = UDim2.new(0, 90 * k, 0, 4 * k)
	m.barBg.Visible = CFG.ESPHealth and hpPct ~= nil
	if hpPct then
		m.barFill.Size = UDim2.new(hpPct, 0, 1, 0)
		m.barFill.BackgroundColor3 = COLOR.healthLow:Lerp(COLOR.healthOk, hpPct)
	end
end

local DropObjects = {}
local dropClock = 0

local function dropAnchor(inst)
	if inst:IsA("BasePart") then return inst end
	if inst:IsA("Tool") or inst:IsA("Model") then
		return (inst:IsA("Model") and inst.PrimaryPart)
			or inst:FindFirstChild("Handle")
			or inst:FindFirstChildWhichIsA("BasePart")
	end
	return nil
end

local function insideCharacter(inst)
	local node = inst
	while node and node ~= Workspace do
		if node:FindFirstChildOfClass("Humanoid") then return true end
		node = node.Parent
	end
	return false
end

local function isLocalOrViewmodel(inst)
	if Camera and inst:IsDescendantOf(Camera) then return true end
	local ch = LocalPlayer.Character
	if ch and inst:IsDescendantOf(ch) then return true end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp and inst:IsDescendantOf(bp) then return true end
	for _, plr in ipairs(Players:GetPlayers()) do
		local other = plr.Character
		if other and inst:IsDescendantOf(other) then return true end
	end
	return false
end

local function createDropESP(inst, part, role)
	local hl = Instance.new("Highlight")
	hl.Name = "BD_DROP_HL"
	hl.FillTransparency = 0.6
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Enabled = false
	hl.Parent = Screen

	local bb = Instance.new("BillboardGui")
	bb.Name = "BD_DROP_BB"
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Size = UDim2.fromOffset(220, 34)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 1.2, 0)
	bb.Enabled = false
	bb.Parent = Screen

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 16)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextStrokeTransparency = 0.35
	label.Parent = bb

	local sub = label:Clone()
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 11
	sub.Position = UDim2.new(0, 0, 0, 16)
	sub.Parent = bb

	DropObjects[inst] = { hl = hl, bb = bb, label = label, sub = sub, part = part, role = role }
	return DropObjects[inst]
end

local function removeDropESP(inst)
	local d = DropObjects[inst]; if not d then return end
	pcall(function() d.hl:Destroy() end)
	pcall(function() d.bb:Destroy() end)
	DropObjects[inst] = nil
end

local function scanDrops()
	if not CFG.DropESP then
		for inst in pairs(DropObjects) do removeDropESP(inst) end
		return
	end

	local found = {}
	for _, inst in ipairs(Workspace:GetDescendants()) do
		if inst:IsA("Tool") or inst:IsA("Model") then
			local role = weaponToRole(inst.Name)
			if role and not insideCharacter(inst) and not isLocalOrViewmodel(inst) then
				local part = dropAnchor(inst)
				if part then
					found[inst] = { part = part, role = role }
					if inst:IsA("Tool") then SeenDropped[inst] = true end
				end
			end
		end
	end

	for inst in pairs(DropObjects) do
		if not found[inst] or not inst.Parent then removeDropESP(inst) end
	end
	for inst, data in pairs(found) do
		local d = DropObjects[inst] or createDropESP(inst, data.part, data.role)
		d.part = data.part
		d.role = data.role
	end
end

local function renderDrops()
	for inst, d in pairs(DropObjects) do
		if not inst.Parent or not d.part or not d.part.Parent then
			removeDropESP(inst)
		else
			local dist = (Camera.CFrame.Position - d.part.Position).Magnitude
			if not CFG.DropESP or dist > CFG.DropMaxDist or dist < (CFG.DropMinDist or 8) then
				d.bb.Enabled = false
				d.hl.Enabled = false
			else
				local col = (d.role == "KILLER") and COLOR.killer or COLOR.vigilante
				local k = S()

				d.bb.Adornee = d.part
				d.bb.Size = UDim2.fromOffset(220 * k, 34 * k)
				d.bb.Enabled = true

				d.label.Size = UDim2.new(1, 0, 0, 16 * k)
				d.label.TextSize = 13 * k
				d.label.Text = inst.Name .. "  [" .. d.role .. " GUN]"
				d.label.TextColor3 = col

				d.sub.Position = UDim2.new(0, 0, 0, 16 * k)
				d.sub.Size = UDim2.new(1, 0, 0, 14 * k)
				d.sub.TextSize = 11 * k
				d.sub.Text = math.floor(dist) .. "m  |  dropped"
				d.sub.TextColor3 = col

				d.hl.Adornee = inst:IsA("Model") and inst or d.part
				d.hl.OutlineColor = col
				d.hl.FillColor = col
				d.hl.Enabled = CFG.DropHighlight
			end
		end
	end
end

local ESPObjects = {}

local function createESP(plr)
	local box     = newFrame(Screen, 2)
	local boxOut  = newStroke(box, Color3.new(0, 0, 0), 3)
	local boxIn   = newStroke(box, COLOR.default, 1)
	boxIn.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	ESPObjects[plr] = {
		box      = box,
		boxOut   = boxOut,
		boxIn    = boxIn,
		name     = newLabel(Screen, true, 4),
		info     = newLabel(Screen, false, 4),
		healthBg = newFrame(Screen, 2),
		health   = newFrame(Screen, 3),
		tracer   = newFrame(Screen, 1),
	}
end

local function hideDrawings(o)
	if not o then return end
	for key, d in pairs(o) do
		if key ~= "boxOut" and key ~= "boxIn" then d.Visible = false end
	end
end

local function hideESP(plr)
	hideDrawings(ESPObjects[plr])
	hideModelESP(plr)
end

local function removeESP(plr)
	removeModelESP(plr)
	local o = ESPObjects[plr]; if not o then return end
	for key, d in pairs(o) do
		if key ~= "boxOut" and key ~= "boxIn" then pcall(function() d:Destroy() end) end
	end
	ESPObjects[plr] = nil
end

for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then createESP(p) end end
Players.PlayerAdded:Connect(function(p) if p ~= LocalPlayer then createESP(p) end end)
Players.PlayerRemoving:Connect(removeESP)

local function getHum(char)
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function isAlive(plr)
	local ch = plr.Character
	local hum = getHum(ch)
	local root = ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
	return ch and hum and root and hum.Health > 0, ch, hum, root
end

local TEAM_TAGS = {
	Attackers = { text = "ATTACKERS", color = COLOR.attackers },
	Defenders = { text = "DEFENDERS", color = COLOR.defenders },
	Detective = { text = "DETECTIVE", color = COLOR.detective },
}

local function getTeamAttr(plr)
	local ch = plr and plr.Character
	if not ch then return nil end
	local t = ch:GetAttribute("Team")
	if type(t) == "string" and t ~= "" then return t end
	return nil
end

local function myTeam()
	return getTeamAttr(LocalPlayer)
end

local function sameTeamAttr(plr)
	local a = getTeamAttr(plr)
	local b = myTeam()
	return a ~= nil and b ~= nil and a == b
end

local function isEnemy(plr)
	local a, b = getTeamAttr(plr), myTeam()
	if not a or not b then return true end
	return a ~= b
end

local function visibleFrom(originPart)
	if not originPart then return false end
	local ignore = { LocalPlayer.Character, Camera }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true
	local from = Camera.CFrame.Position
	local dir  = originPart.Position - from
	local hit  = Workspace:Raycast(from, dir, params)
	if not hit then return true end
	return hit.Instance:IsDescendantOf(originPart.Parent)
end

local function renderESP()
	local showRoles = roleESPActive()
	local modelMode = (CFG.ESPMode == "Model")
	local vp = Camera.ViewportSize
	local k  = S()

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local o = ESPObjects[plr]
			local ok, char, hum, root = isAlive(plr)
			local skip = (not CFG.ESP) or (not ok) or (CFG.ESPTeamCheck and sameTeamAttr(plr))

			if skip then
				hideESP(plr)
			else
				local head = char:FindFirstChild("Head") or root
				local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
				local dist = (Camera.CFrame.Position - root.Position).Magnitude

				if dist > CFG.ESPMaxDist or (not modelMode and not onScreen) then
					hideESP(plr)
				else

					local tag, col = nil, COLOR.default

					local teamAttr = CFG.TeamESP and getTeamAttr(plr) or nil
					if teamAttr then
						local info = TEAM_TAGS[teamAttr]
						tag = info and info.text or teamAttr:upper()
						if CFG.TeamColors then
							if myTeam() then
								col = sameTeamAttr(plr) and COLOR.ally or COLOR.enemy
							else
								col = info and info.color or COLOR.default
							end
						end
					end

					local role = (showRoles and not teamAttr) and updateRole(plr) or nil
					if role then
						tag = tag and (tag .. " / " .. role) or role
						if role == "KILLER" then col = COLOR.killer
						elseif role == "VIGILANTE" then col = COLOR.vigilante end
					end
					if showRoles and not teamAttr and RolePicked[plr] then
						local note = "picked up " .. RolePicked[plr]
						tag = tag and (tag .. " / " .. note) or note
						if not role then col = COLOR.default end
					end

					local label = plr.DisplayName ~= plr.Name
						and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name
					if tag then label = label .. "  [" .. tag .. "]" end

					local parts = {}
					if CFG.ESPDistance then table.insert(parts, math.floor(dist) .. "m") end
					if CFG.ESPHealth then table.insert(parts, math.floor(hum.Health) .. "hp") end
					local tool = getEquippedTool(char)
					if tool then table.insert(parts, tool.Name) end
					local infoText = table.concat(parts, " | ")
					local hpPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)

					if modelMode then
						hideDrawings(o)
						updateModelESP(plr, char, col, label, infoText, hpPct)

						if o and CFG.ESPTracer and onScreen then
							setLine(o.tracer,
								Vector2.new(vp.X / 2, vp.Y),
								Vector2.new(pos.X, pos.Y),
								1.5 * k, col)
						end

					elseif o then
						hideModelESP(plr)

						local topV    = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
						local bottomV = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
						local h = math.abs(bottomV.Y - topV.Y)
						local w = h * 0.52
						local x = pos.X - w / 2
						local y = topV.Y

						if CFG.ESPBox then
							o.box.Position = UDim2.fromOffset(x, y)
							o.box.Size = UDim2.fromOffset(w, h)
							o.boxOut.Thickness = math.max(1, 2.5 * k)
							o.boxIn.Thickness = math.max(1, 1.2 * k)
							o.boxIn.Color = col
							o.box.Visible = true
						else
							o.box.Visible = false
						end

						if CFG.ESPName then
							o.name.Text = label
							o.name.TextColor3 = col
							o.name.TextSize = 14 * k
							o.name.Size = UDim2.fromOffset(420 * k, 18 * k)
							o.name.Position = UDim2.fromOffset(pos.X, y - 11 * k)
							o.name.Visible = true
						else
							o.name.Visible = false
						end

						if #infoText > 0 then
							o.info.Text = infoText
							o.info.TextColor3 = col
							o.info.TextSize = 12 * k
							o.info.Size = UDim2.fromOffset(420 * k, 16 * k)
							o.info.Position = UDim2.fromOffset(pos.X, y + h + 10 * k)
							o.info.Visible = true
						else
							o.info.Visible = false
						end

						if CFG.ESPHealth then
							local barW = math.max(2, 3 * k)
							local bx = x - barW - 3 * k
							o.healthBg.Position = UDim2.fromOffset(bx, y)
							o.healthBg.Size = UDim2.fromOffset(barW, h)
							o.healthBg.BackgroundColor3 = Color3.new(0, 0, 0)
							o.healthBg.BackgroundTransparency = 0
							o.healthBg.Visible = true

							o.health.AnchorPoint = Vector2.new(0, 1)
							o.health.Position = UDim2.fromOffset(bx, y + h)
							o.health.Size = UDim2.fromOffset(barW, h * hpPct)
							o.health.BackgroundColor3 = COLOR.healthLow:Lerp(COLOR.healthOk, hpPct)
							o.health.BackgroundTransparency = 0
							o.health.Visible = true
						else
							o.healthBg.Visible = false
							o.health.Visible = false
						end

						if CFG.ESPTracer then
							setLine(o.tracer,
								Vector2.new(vp.X / 2, vp.Y),
								Vector2.new(pos.X, y + h),
								1.5 * k, col)
						else
							o.tracer.Visible = false
						end
					end
				end
			end
		end
	end
end

local FovFrame = newFrame(Screen, 5)
FovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
local FovCorner = Instance.new("UICorner")
FovCorner.CornerRadius = UDim.new(1, 0)
FovCorner.Parent = FovFrame
local FovStroke = newStroke(FovFrame, Color3.fromRGB(200, 200, 200), 1)

local function updateFovCircle(visible)
	if not visible then FovFrame.Visible = false; return end
	local vp = Camera.ViewportSize
	local r = fovPixels()
	local c = aimCenter()
	FovFrame.Position = UDim2.fromOffset(c.X, c.Y)
	FovFrame.Size = UDim2.fromOffset(r * 2, r * 2)
	FovStroke.Thickness = math.max(1, 1.2 * S())
	FovFrame.Visible = true
end

local aimHeld, aimToggled = false, false
local currentTarget = nil

local function aimActive()
	if not CFG.AimEnabled then return false end
	if CFG.AimOnlyArmed and not getEquippedTool(LocalPlayer.Character) then return false end
	if CFG.AimToggleMode then return aimToggled end
	return aimHeld
end

local function getBonePart(char)
	return char:FindFirstChild(CFG.AimBone)
		or char:FindFirstChild("Head")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("HumanoidRootPart")
		or char.PrimaryPart
end

local function findTarget()
	local center = aimCenter()
	local fov = fovPixels()
	local best, bestDelta = nil, fov

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local ok, char = isAlive(plr)
			local skip = (CFG.TeamEnemyOnly and not isEnemy(plr))
				or (CFG.ESPTeamCheck and sameTeamAttr(plr))
			if ok and not skip then
				if not CFG.AimAliveOnly or ok then
					local bone = getBonePart(char)
					if bone then
						local sp, on = Camera:WorldToViewportPoint(bone.Position)
						local dist3d = (Camera.CFrame.Position - bone.Position).Magnitude
						if on and dist3d <= CFG.AimMaxDist then
							local delta = (Vector2.new(sp.X, sp.Y) - Vector2.new(center.X, center.Y)).Magnitude
							if delta <= fov and delta < bestDelta then
								if (not CFG.AimWallCheck) or visibleFrom(bone) then
									best, bestDelta = plr, delta
								end
							end
						end
					end
				end
			end
		end
	end
	return best
end

local function targetStillValid(plr)
	if not plr or not plr.Parent then return false end
	local ok, char = isAlive(plr); if not ok then return false end
	local bone = getBonePart(char); if not bone then return false end
	local sp, on = Camera:WorldToViewportPoint(bone.Position)
	if not on then return false end
	local center = aimCenter()
	local delta = (Vector2.new(sp.X, sp.Y) - Vector2.new(center.X, center.Y)).Magnitude
	if delta > fovPixels() * 1.35 then return false end
	if CFG.AimWallCheck and not visibleFrom(bone) then return false end
	return true, bone
end

local rng = Random.new()
local function jitterCFrame(cf)
	if not CFG.AimHumanize or CFG.AimJitter <= 0 then return cf end
	local j = math.rad(CFG.AimJitter)
	return cf * CFrame.Angles(
		rng:NextNumber(-j, j),
		rng:NextNumber(-j, j),
		0
	)
end

local function stepAim(dt)
	updateFovCircle(CFG.AimShowFOV and aimActive())

	if not aimActive() then currentTarget = nil; return end

	local bone
	if CFG.AimSticky and currentTarget then
		local valid, b = targetStillValid(currentTarget)
		if valid then bone = b else currentTarget = nil end
	end
	if not currentTarget then
		currentTarget = findTarget()
		if currentTarget then
			local _, b = targetStillValid(currentTarget)
			bone = b
		end
	end
	if not currentTarget or not bone then return end

	local goal = CFrame.lookAt(Camera.CFrame.Position, bone.Position)
	goal = jitterCFrame(goal)

	local alpha = 1 - math.exp(-math.max(CFG.AimSmooth, 0.001) * 60 * dt)
	Camera.CFrame = Camera.CFrame:Lerp(goal, math.clamp(alpha, 0, 1))
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	local match = (input.UserInputType == CFG.AimKey) or (input.KeyCode == CFG.AimKey)
	if match then
		aimHeld = true
		if CFG.AimToggleMode then aimToggled = not aimToggled end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	local match = (input.UserInputType == CFG.AimKey) or (input.KeyCode == CFG.AimKey)
	if match then aimHeld = false end
end)

RunService.RenderStepped:Connect(function(dt)
	local ok, err = pcall(function()
		renderESP()
		renderDrops()
		dropClock = dropClock + dt
		if dropClock >= (CFG.DropScanRate or 1.5) then
			dropClock = 0
			scanDrops()
		end
		stepAim(dt)
	end)
	if not ok then warn("[BD] " .. tostring(err)) end
end)

local RECOIL_KEYS = { mult = true, recoilMult = true }
local ANIM_KEYS = { fire = true, adsFire = true, Stockedfire = true }

local recoilHooked = false
local recoilOriginal = nil

local function scaleValue(v, s)
	if type(v) == "number" then return v * s end
	if typeof(v) == "Vector3" then return v * s end
	if typeof(v) == "Vector2" then return v * s end
	return v
end

local function scalePower(t, s)
	if type(t) ~= "table" then return scaleValue(t, s) end
	local out = {}
	for k, v in pairs(t) do
		if type(v) == "table" then
			local inner = {}
			for k2, v2 in pairs(v) do inner[k2] = scaleValue(v2, s) end
			out[k] = inner
		else
			out[k] = scaleValue(v, s)
		end
	end
	return out
end

local function hookSharedLocal()
	if recoilHooked then return true end
	local ok, lib = pcall(function()
		local rs = game:GetService("ReplicatedStorage")
		local res = rs:WaitForChild("gun_res", 5)
		if not res then return nil end
		local libFolder = res:WaitForChild("lib", 5)
		if not libFolder then return nil end
		local mod = libFolder:WaitForChild("shared", 5)
		if not mod then return nil end
		return require(mod)
	end)
	if not ok or type(lib) ~= "table" or type(lib.getStat) ~= "function" then return false end

	recoilOriginal = lib.getStat
	lib.getStat = function(a, b, ...)
		local res = recoilOriginal(a, b, ...)
		local fine, patched = pcall(function()
			if CFG.NoRecoil and type(b) == "string" then
				if RECOIL_KEYS[b] and type(res) == "number" then
					return res * CFG.RecoilScale
				end
				if CFG.NoRecoilPower and b == "power" then
					return scalePower(res, CFG.RecoilScale)
				end
			end
			if CFG.NoFireAnims and type(b) == "string" and ANIM_KEYS[b] then
				return ""
			end
			return res
		end)
		if fine then return patched end
		return res
	end
	recoilHooked = true
	return true
end

local function weaponActors()
	local list, seen = {}, {}
	local function add(a)
		if a and not seen[a] then seen[a] = true; table.insert(list, a) end
	end
	local function scan(container)
		if not container then return end
		local ok, kids = pcall(function() return container:GetDescendants() end)
		if not ok then return end
		for _, obj in ipairs(kids) do
			if obj:IsA("Actor") then add(obj) end
		end
	end

	scan(LocalPlayer.Character)
	scan(LocalPlayer:FindFirstChildOfClass("Backpack"))

	if typeof(getactors) == "function" then
		local ok, actors = pcall(getactors)
		if ok and type(actors) == "table" then
			for _, a in ipairs(actors) do
				if typeof(a) == "Instance" and a:IsA("Actor") then add(a) end
			end
		end
	end

	if #list == 0 then scan(Workspace) end
	return list
end

local ACTOR_SOURCE = [==[
local RECOIL_SCALE = %f
local DISABLE_ANIMS = %s
local POWER_TOO = %s
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ok, lib = pcall(function()
	return require(ReplicatedStorage.gun_res.lib.shared)
end)
if ok and lib and lib.getStat then
	if not _G._BD_oldGetStat then
		_G._BD_oldGetStat = lib.getStat
		lib.getStat = function(a, b, ...)
			local res = _G._BD_oldGetStat(a, b, ...)
			if type(b) == "string" then
				if (b == "mult" or b == "recoilMult") and type(res) == "number" then
					return res * _G._BD_RECOIL
				end
				if _G._BD_POWER and b == "power" and type(res) == "number" then
					return res * _G._BD_RECOIL
				end
				if _G._BD_ANIMS and (b == "fire" or b == "adsFire" or b == "Stockedfire") then
					return ""
				end
			end
			return res
		end
	end
	_G._BD_RECOIL = RECOIL_SCALE
	_G._BD_ANIMS = DISABLE_ANIMS
	_G._BD_POWER = POWER_TOO
end
]==]

local function applyRecoil(silent)
	local localOk = hookSharedLocal()
	local scale = CFG.NoRecoil and CFG.RecoilScale or 1
	local injected = 0

	if typeof(runonactor) == "function" then
		local src = string.format(ACTOR_SOURCE, scale,
			tostring(CFG.NoRecoil and CFG.NoFireAnims or false),
			tostring(CFG.NoRecoil and CFG.NoRecoilPower or false))
		for _, actor in ipairs(weaponActors()) do
			if actor.Parent then
				local ok = pcall(runonactor, actor, src)
				if ok then injected = injected + 1 end
			end
		end
	end

	if not silent then
		print(("[BD] recoil %s | scale %.2f | local hook: %s | actors: %d")
			:format(CFG.NoRecoil and "OFF" or "ON", scale, tostring(localOk), injected))
		if not localOk and injected == 0 then
			warn("[BD] gun_res.lib.shared not reachable and no actors patched - equip a weapon and retry")
		end
	end
	return localOk, injected
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == CFG.RecoilKey then
		CFG.NoRecoil = not CFG.NoRecoil
		applyRecoil(false)
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	if CFG.NoRecoil then applyRecoil(true) end
end)

task.defer(function()
	task.wait(1)
	if CFG.NoRecoil then applyRecoil(true) end
end)

local LOCALE = "en"
do
	local ok, id = pcall(function()
		return game:GetService("LocalizationService").RobloxLocaleId
	end)
	if ok and type(id) == "string" and id:sub(1, 2):lower() == "es" then LOCALE = "es" end
	pcall(function()
		if typeof(isfile) == "function" and typeof(readfile) == "function" and isfile("BloodDebt_lang.txt") then
			local v = tostring(readfile("BloodDebt_lang.txt")):gsub("%s", ""):lower()
			if v == "en" or v == "es" then LOCALE = v end
		end
	end)
end

local LANG_PAIRS = {}
local LANG_ORDER = {}

local function T(en, es)
	if LANG_PAIRS[en] == nil then
		LANG_PAIRS[en] = es
		table.insert(LANG_ORDER, en)
	end
	if LOCALE == "es" then return es end
	return en
end

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = T("Blood Debt \u{2014} ESP / Roles / Legit Aim", "Blood Debt \u{2014} ESP / Roles / Aim Legit"),
	LoadingTitle = "Blood Debt Suite  |  by carunodev",
	LoadingSubtitle = T("ESP + role detection + legit aim  -  by carunodev",
		"ESP + deteccion de roles + aim legit  -  by carunodev"),
	ConfigurationSaving = { Enabled = true, FolderName = "BloodDebt", FileName = "BD_Config" },
	KeySystem = false,
})

local function guiRoots()
	local roots = {}
	pcall(function()
		if typeof(gethui) == "function" then table.insert(roots, gethui()) end
	end)
	pcall(function() table.insert(roots, game:GetService("CoreGui")) end)
	pcall(function()
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pg then table.insert(roots, pg) end
	end)
	return roots
end

local function rayfieldGui()
	for _, root in ipairs(guiRoots()) do
		local ok, g = pcall(function() return root:FindFirstChild("Rayfield") end)
		if ok and g then return g end
	end
	for _, root in ipairs(guiRoots()) do
		local ok, kids = pcall(function() return root:GetChildren() end)
		if ok and kids then
			for _, k in ipairs(kids) do
				local main = k:IsA("ScreenGui") and k:FindFirstChild("Main")
				if main and main:FindFirstChild("Elements") then return k end
			end
		end
	end
	return nil
end

local function retranslate()
	local gui = rayfieldGui()
	if not gui then return 0 end
	local swap = {}
	for _, en in ipairs(LANG_ORDER) do
		local es = LANG_PAIRS[en]
		if type(es) == "string" and es ~= en then
			if LOCALE == "es" then swap[en] = es else swap[es] = en end
		end
	end
	local changed = 0
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local repl = swap[d.Text]
			if repl then
				d.Text = repl
				changed = changed + 1
			end
		end
	end
	return changed
end

local function setLanguage(code)
	if code ~= "en" and code ~= "es" then return end
	if code == LOCALE then return end
	LOCALE = code
	pcall(function()
		if typeof(writefile) == "function" then writefile("BloodDebt_lang.txt", code) end
	end)
	local changed = retranslate()
	Rayfield:Notify({
		Title = T("Language", "Idioma"),
		Content = T("Interface switched to English.", "Interfaz cambiada a espanol.")
			.. (" (%d)"):format(changed),
		Duration = 4,
	})
end

local TabESP = Window:CreateTab("ESP", 4483362458)
TabESP:CreateToggle({ Name = T("ESP Enabled", "ESP activado"), CurrentValue = CFG.ESP, Flag = "esp",
	Callback = function(v) CFG.ESP = v end })
TabESP:CreateToggle({ Name = T("Boxes", "Cajas"), CurrentValue = CFG.ESPBox, Flag = "espbox",
	Callback = function(v) CFG.ESPBox = v end })
TabESP:CreateToggle({ Name = T("Names", "Nombres"), CurrentValue = CFG.ESPName, Flag = "espname",
	Callback = function(v) CFG.ESPName = v end })
TabESP:CreateToggle({ Name = T("Distance", "Distancia"), CurrentValue = CFG.ESPDistance, Flag = "espdist",
	Callback = function(v) CFG.ESPDistance = v end })
TabESP:CreateToggle({ Name = T("Health bar", "Barra de vida"), CurrentValue = CFG.ESPHealth, Flag = "esphp",
	Callback = function(v) CFG.ESPHealth = v end })
TabESP:CreateToggle({ Name = T("Tracers", "Trazadores"), CurrentValue = CFG.ESPTracer, Flag = "esptracer",
	Callback = function(v) CFG.ESPTracer = v end })
TabESP:CreateToggle({ Name = T("Hide teammates (TeamWar)", "Ocultar companeros (TeamWar)"),
	CurrentValue = CFG.ESPTeamCheck, Flag = "espteam",
	Callback = function(v) CFG.ESPTeamCheck = v end })
TabESP:CreateSlider({ Name = T("Max distance", "Distancia maxima"), Range = {100, 2000}, Increment = 50, Suffix = "m",
	CurrentValue = CFG.ESPMaxDist, Flag = "espmaxdist",
	Callback = function(v) CFG.ESPMaxDist = v end })

TabESP:CreateSection(T("Dropped weapons", "Armas en el suelo"))
TabESP:CreateParagraph({ Title = T("Ground guns", "Armas tiradas"), Content = T(
	"Scans Workspace for weapon models that are not parented to a character and " ..
	"tags them with the role that weapon belongs to. A dropped Killer gun means a " ..
	"Killer died or was disarmed there.",
	"Busca en Workspace modelos de armas que no pertenecen a ningun personaje y les " ..
	"pone el rol al que pertenece esa arma. Un arma de Killer tirada significa que un " ..
	"Killer murio o fue desarmado ahi.") })
TabESP:CreateToggle({ Name = T("Dropped weapon ESP", "ESP de armas tiradas"), CurrentValue = CFG.DropESP, Flag = "dropesp",
	Callback = function(v)
		CFG.DropESP = v
		if not v then for inst in pairs(DropObjects) do removeDropESP(inst) end end
	end })
TabESP:CreateToggle({ Name = T("Highlight dropped guns", "Resaltar armas tiradas"), CurrentValue = CFG.DropHighlight, Flag = "drophl",
	Callback = function(v) CFG.DropHighlight = v end })
TabESP:CreateSlider({ Name = T("Dropped: max distance", "Tiradas: distancia maxima"), Range = {50, 800}, Increment = 25, Suffix = "m",
	CurrentValue = CFG.DropMaxDist, Flag = "dropdist",
	Callback = function(v) CFG.DropMaxDist = v end })
TabESP:CreateSlider({ Name = T("Dropped: ignore closer than", "Tiradas: ignorar mas cerca de"), Range = {0, 30}, Increment = 1, Suffix = "m",
	CurrentValue = CFG.DropMinDist, Flag = "dropmindist",
	Callback = function(v) CFG.DropMinDist = v end })
TabESP:CreateSlider({ Name = T("Dropped: rescan interval", "Tiradas: intervalo de escaneo"), Range = {0.5, 5}, Increment = 0.5, Suffix = "s",
	CurrentValue = CFG.DropScanRate, Flag = "droprate",
	Callback = function(v) CFG.DropScanRate = v end })

TabESP:CreateSection(T("Display / Resolution", "Pantalla / Resolucion"))
TabESP:CreateParagraph({ Title = T("Resolution handling", "Manejo de resolucion"), Content = T(
	"Every size is written in 1080p pixels and multiplied by ViewportSize.Y / 1080, " ..
	"so the overlay covers the same share of the screen at 640x480 and at 4K. " ..
	"Model = highlight + nameplate welded to the rig. Screen = 2D boxes drawn with " ..
	"a ScreenGui, which shares the coordinate space of WorldToViewportPoint, so it " ..
	"cannot drift either. Use the scale slider only if you want it bigger/smaller.",
	"Todos los tamanos estan en pixeles de 1080p y se multiplican por ViewportSize.Y / 1080, " ..
	"asi que el overlay ocupa la misma parte de la pantalla en 640x480 y en 4K. " ..
	"Model = resaltado + placa pegada al personaje. Screen = cajas 2D dibujadas con " ..
	"ScreenGui, que usa el mismo espacio de coordenadas que WorldToViewportPoint, asi que " ..
	"tampoco se desplaza. Usa el slider solo si lo quieres mas grande o mas pequeno.") })
TabESP:CreateDropdown({ Name = T("ESP render mode", "Modo de render del ESP"), Options = {"Model", "Screen"},
	CurrentOption = { CFG.ESPMode }, Flag = "espmode",
	Callback = function(opt)
		CFG.ESPMode = (typeof(opt) == "table") and opt[1] or opt
		for _, p in ipairs(Players:GetPlayers()) do hideESP(p) end
	end })
TabESP:CreateSlider({ Name = T("Global scale (1 = reference)", "Escala global (1 = referencia)"), Range = {0.5, 2.5}, Increment = 0.05,
	CurrentValue = CFG.ESPTextScale, Flag = "esptextscale",
	Callback = function(v) CFG.ESPTextScale = v end })
TabESP:CreateButton({ Name = T("Print screen metrics to console", "Mostrar metricas de pantalla en consola"), Callback = function()
	local vp = Camera.ViewportSize
	print(("[BD] viewport %dx%d | scale factor %.3f | aim FOV %.1f px")
		:format(vp.X, vp.Y, vp.Y / 1080, fovPixels()))
end })

TabESP:CreateSection(T("Language", "Idioma"))
TabESP:CreateDropdown({ Name = T("Language", "Idioma"), Options = {"English", "Espanol"},
	CurrentOption = { LOCALE == "es" and "Espanol" or "English" }, Flag = "lang",
	Callback = function(opt)
		local pick = (typeof(opt) == "table") and opt[1] or opt
		setLanguage((pick == "Espanol") and "es" or "en")
	end })

local TabRole = Window:CreateTab(T("Roles", "Roles"), 4483362458)
TabRole:CreateParagraph({ Title = T("How it works", "Como funciona"), Content = T(
	"Killer and Vigilante weapon pools do not overlap in ShopData. "
	.. "As soon as a player draws a gun, the tool name reveals the role. "
	.. "78 Killer guns / 27 Vigilante guns are mapped.",
	"Las listas de armas de Killer y Vigilante no se cruzan en ShopData. "
	.. "En cuanto un jugador saca un arma, el nombre del Tool revela el rol. "
	.. "Hay 78 armas de Killer y 27 de Vigilante mapeadas.") })
TabRole:CreateToggle({ Name = T("Role ESP", "ESP de roles"), CurrentValue = CFG.RoleESP, Flag = "roleesp",
	Callback = function(v) CFG.RoleESP = v end })
TabRole:CreateToggle({ Name = T("Auto-off in TeamWar / Shooter", "Apagar solo en TeamWar / Shooter"), CurrentValue = CFG.RoleAutoOff, Flag = "roleauto",
	Callback = function(v) CFG.RoleAutoOff = v end })
TabRole:CreateToggle({ Name = T("Off in Juggernaut rounds", "Apagado en rondas Juggernaut"), CurrentValue = CFG.RoleJuggerOff, Flag = "rolejug",
	Callback = function(v) CFG.RoleJuggerOff = v end })
TabRole:CreateToggle({ Name = T("Remember role after holster", "Recordar rol al guardar el arma"), CurrentValue = CFG.RoleRemember, Flag = "rolemem",
	Callback = function(v) CFG.RoleRemember = v end })
TabRole:CreateToggle({ Name = T("Log role to console", "Registrar rol en consola"), CurrentValue = CFG.RoleChatLog, Flag = "rolelog",
	Callback = function(v) CFG.RoleChatLog = v end })
TabRole:CreateToggle({ Name = T("Ignore picked-up guns", "Ignorar armas recogidas"), CurrentValue = not CFG.RoleTrustPickups, Flag = "rolepick",
	Callback = function(v) CFG.RoleTrustPickups = not v end })
TabRole:CreateToggle({ Name = T("Keep first detected role on conflict", "Mantener el primer rol detectado"), CurrentValue = CFG.RoleKeepFirst, Flag = "rolefirst",
	Callback = function(v) CFG.RoleKeepFirst = v end })
TabRole:CreateButton({ Name = T("Clear role cache (new round)", "Limpiar cache de roles (ronda nueva)"), Callback = clearRoles })

TabRole:CreateSection(T("Weapon table fixes", "Correcciones de la tabla de armas"))
TabRole:CreateParagraph({ Title = T("Manual overrides", "Correcciones manuales"), Content = T(
	"The weapon lists come from the game's ShopData (Weapons.Killer / Weapons.Vigilante). " ..
	"If a gun is classified wrong in practice, type its exact in-game name, pick what it " ..
	"really is, and press Apply. NEUTRAL means the gun proves nothing about the role. " ..
	"Overrides are saved to a file and reloaded on next run.",
	"Las listas salen del ShopData del juego (Weapons.Killer / Weapons.Vigilante). " ..
	"Si un arma sale mal clasificada, escribe su nombre exacto del juego, elige lo que " ..
	"realmente es y pulsa Aplicar. NEUTRAL significa que el arma no dice nada del rol. " ..
	"Las correcciones se guardan en un archivo y se cargan la proxima vez.") })
local overrideName = ""
local overrideRole = "NEUTRAL"
TabRole:CreateInput({ Name = T("Weapon name", "Nombre del arma"), CurrentValue = "", PlaceholderText = "K1911 Threaded",
	RemoveTextAfterFocusLost = false, Flag = "ovname",
	Callback = function(txt) overrideName = txt or "" end })
TabRole:CreateDropdown({ Name = T("Classify as", "Clasificar como"), Options = {"KILLER", "VIGILANTE", "NEUTRAL", "AUTO"},
	CurrentOption = { "NEUTRAL" }, Flag = "ovrole",
	Callback = function(opt) overrideRole = (typeof(opt) == "table") and opt[1] or opt end })
TabRole:CreateButton({ Name = T("Apply override", "Aplicar correccion"), Callback = function()
	if setOverride(overrideName, overrideRole) then
		clearRoles()
		print(("[BD] override: %s -> %s"):format(overrideName, overrideRole))
	else
		warn("[BD] enter a weapon name first")
	end
end })
TabRole:CreateButton({ Name = T("Print overrides + weapon log", "Mostrar correcciones + registro de armas"), Callback = function()
	print("[BD] active overrides:")
	local any = false
	for name, role in pairs(WEAPON_OVERRIDE) do
		any = true
		print(("   %s = %s"):format(name, role))
	end
	if not any then print("   (none)") end
	print("[BD] weapons seen this session:")
	for name in pairs(LoggedWeapons) do
		print(("   %s -> %s"):format(name, weaponToRole(name) or "unknown / neutral"))
	end
end })
TabRole:CreateButton({ Name = T("Reset all overrides", "Borrar todas las correcciones"), Callback = function()
	for k in pairs(WEAPON_OVERRIDE) do WEAPON_OVERRIDE[k] = nil end
	saveOverrides()
	clearRoles()
	print("[BD] overrides cleared")
end })
TabRole:CreateToggle({ Name = T("Log every weapon seen", "Registrar cada arma vista"), CurrentValue = CFG.RoleWeaponLog, Flag = "rolewlog",
	Callback = function(v)
		CFG.RoleWeaponLog = v
		if v then LoggedWeapons = {} end
	end })
TabRole:CreateToggle({ Name = T("Fuzzy name matching (risky)", "Coincidencia aproximada (arriesgado)"), CurrentValue = CFG.RoleFuzzy, Flag = "rolefuzzy",
	Callback = function(v) CFG.RoleFuzzy = v end })

TabRole:CreateSection("TeamWar / Shooter")
TabRole:CreateParagraph({ Title = T("Team detection", "Deteccion de equipos"), Content = T(
	"In TeamWar / Shooter rounds the server writes a \"Team\" attribute onto each "
	.. "character (Attackers / Defenders / Detective). Roblox replicates attributes to "
	.. "every client, so this reads straight off other players' characters \u{2014} no remotes needed.",
	"En rondas TeamWar / Shooter el servidor escribe un atributo \"Team\" en cada "
	.. "personaje (Attackers / Defenders / Detective). Roblox replica los atributos a "
	.. "todos los clientes, asi que esto se lee directo de los personajes \u{2014} sin remotes.") })
TabRole:CreateToggle({ Name = T("Team ESP (Attackers/Defenders/Detective)", "ESP de equipos (Attackers/Defenders/Detective)"),
	CurrentValue = CFG.TeamESP, Flag = "teamesp", Callback = function(v) CFG.TeamESP = v end })
TabRole:CreateToggle({ Name = T("Color by team (ally green / enemy red)", "Color por equipo (aliado verde / enemigo rojo)"),
	CurrentValue = CFG.TeamColors, Flag = "teamcolors", Callback = function(v) CFG.TeamColors = v end })
TabRole:CreateToggle({ Name = T("Aim: enemy team only", "Aim: solo equipo enemigo"),
	CurrentValue = CFG.TeamEnemyOnly, Flag = "teamenemyonly", Callback = function(v) CFG.TeamEnemyOnly = v end })
TabRole:CreateButton({ Name = T("Dump teams to console", "Volcar equipos en consola"), Callback = function()
	local mine = myTeam() or "unknown"
	print(("[TEAM] you = %s"):format(mine))
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			print(("[TEAM] %s = %s%s"):format(
				p.Name,
				getTeamAttr(p) or "unknown",
				RoleCache[p] and (" | " .. RoleCache[p]) or ""))
		end
	end
end })

local TabAim = Window:CreateTab(T("Legit Aim", "Aim Legit"), 4483362458)
TabAim:CreateToggle({ Name = T("Aim Enabled", "Aim activado"), CurrentValue = CFG.AimEnabled, Flag = "aim",
	Callback = function(v) CFG.AimEnabled = v end })
TabAim:CreateToggle({ Name = T("Toggle mode (instead of hold)", "Modo interruptor (en vez de mantener)"), CurrentValue = CFG.AimToggleMode, Flag = "aimtoggle",
	Callback = function(v) CFG.AimToggleMode = v; aimToggled = false end })
TabAim:CreateSlider({ Name = T("FOV (px @1080p, auto-scaled)", "FOV (px @1080p, autoescalado)"), Range = {10, 300}, Increment = 5, Suffix = "px",
	CurrentValue = CFG.AimFOV, Flag = "aimfov",
	Callback = function(v) CFG.AimFOV = v end })
TabAim:CreateToggle({ Name = T("Show FOV circle", "Mostrar circulo de FOV"), CurrentValue = CFG.AimShowFOV, Flag = "aimfovshow",
	Callback = function(v) CFG.AimShowFOV = v end })
TabAim:CreateSlider({ Name = T("Smoothing (lower = slower)", "Suavizado (menor = mas lento)"), Range = {0.02, 1}, Increment = 0.02,
	CurrentValue = CFG.AimSmooth, Flag = "aimsmooth",
	Callback = function(v) CFG.AimSmooth = v end })
TabAim:CreateDropdown({ Name = T("Hitbox", "Hitbox"), Options = {"Head", "Torso", "HumanoidRootPart"},
	CurrentOption = { CFG.AimBone }, Flag = "aimbone",
	Callback = function(opt) CFG.AimBone = (typeof(opt) == "table") and opt[1] or opt end })
TabAim:CreateSlider({ Name = T("Max distance", "Distancia maxima"), Range = {50, 1000}, Increment = 25, Suffix = "m",
	CurrentValue = CFG.AimMaxDist, Flag = "aimdist",
	Callback = function(v) CFG.AimMaxDist = v end })
TabAim:CreateToggle({ Name = T("Wall check (visible only)", "Chequeo de paredes (solo visibles)"), CurrentValue = CFG.AimWallCheck, Flag = "aimwall",
	Callback = function(v) CFG.AimWallCheck = v end })
TabAim:CreateToggle({ Name = T("Sticky target", "Objetivo pegajoso"), CurrentValue = CFG.AimSticky, Flag = "aimsticky",
	Callback = function(v) CFG.AimSticky = v end })
TabAim:CreateToggle({ Name = T("Only while holding a weapon", "Solo con un arma en mano"), CurrentValue = CFG.AimOnlyArmed, Flag = "aimarmed",
	Callback = function(v) CFG.AimOnlyArmed = v end })
TabAim:CreateToggle({ Name = T("Humanize (micro jitter)", "Humanizar (micro temblor)"), CurrentValue = CFG.AimHumanize, Flag = "aimhum",
	Callback = function(v) CFG.AimHumanize = v end })
TabAim:CreateSlider({ Name = T("Jitter (deg)", "Temblor (grados)"), Range = {0, 2}, Increment = 0.05,
	CurrentValue = CFG.AimJitter, Flag = "aimjit",
	Callback = function(v) CFG.AimJitter = v end })
TabAim:CreateSlider({ Name = T("Crosshair Y offset (- = higher)", "Desfase Y de la mira (- = mas arriba)"), Range = {-60, 60}, Increment = 1, Suffix = "px",
	CurrentValue = CFG.AimYOffset, Flag = "aimyoff",
	Callback = function(v) CFG.AimYOffset = v end })
TabAim:CreateKeybind({ Name = T("Aim key", "Tecla de aim"), CurrentKeybind = "MouseButton2", HoldToInteract = false,
	Flag = "aimkey",
	Callback = function(key)
		local kc = Enum.KeyCode[key]
		if kc then CFG.AimKey = kc end
	end })

local TabWeap = Window:CreateTab(T("Weapons", "Armas"), 4483362458)
TabWeap:CreateParagraph({ Title = T("No recoil", "Sin retroceso"), Content = T(
	"Blood Debt guns read their stats through ReplicatedStorage.gun_res.lib.shared.getStat. " ..
	"Recoil comes from recoil.mult and ads.recoilMult, so the hook multiplies those by the " ..
	"scale below. The hook is applied in this VM and, if the executor exposes runonactor / " ..
	"getactors, also inside every weapon Actor. Equip a weapon before pressing Apply.",
	"Las armas de Blood Debt leen sus stats con ReplicatedStorage.gun_res.lib.shared.getStat. " ..
	"El retroceso viene de recoil.mult y ads.recoilMult, asi que el hook los multiplica por la " ..
	"escala de abajo. Se aplica en esta VM y, si el ejecutor tiene runonactor / getactors, " ..
	"tambien dentro de cada Actor de arma. Equipa un arma antes de pulsar Aplicar.") })
TabWeap:CreateToggle({ Name = T("No recoil", "Sin retroceso"), CurrentValue = CFG.NoRecoil, Flag = "norecoil",
	Callback = function(v) CFG.NoRecoil = v; applyRecoil(false) end })
TabWeap:CreateSlider({ Name = T("Recoil scale (0 = none, 1 = normal)", "Escala de retroceso (0 = nada, 1 = normal)"),
	Range = {0, 1}, Increment = 0.05, CurrentValue = CFG.RecoilScale, Flag = "recoilscale",
	Callback = function(v) CFG.RecoilScale = v; if CFG.NoRecoil then applyRecoil(true) end end })
TabWeap:CreateToggle({ Name = T("Also scale recoil.power (risky)", "Tambien escalar recoil.power (arriesgado)"),
	CurrentValue = CFG.NoRecoilPower, Flag = "norecoilpow",
	Callback = function(v) CFG.NoRecoilPower = v; if CFG.NoRecoil then applyRecoil(true) end end })
TabWeap:CreateToggle({ Name = T("Disable fire animations", "Desactivar animaciones de disparo"),
	CurrentValue = CFG.NoFireAnims, Flag = "nofireanim",
	Callback = function(v) CFG.NoFireAnims = v; if CFG.NoRecoil then applyRecoil(false) end end })
TabWeap:CreateButton({ Name = T("Apply now", "Aplicar ahora"), Callback = function() applyRecoil(false) end })
TabWeap:CreateKeybind({ Name = T("No recoil toggle key", "Tecla de sin retroceso"), CurrentKeybind = "B",
	HoldToInteract = false, Flag = "recoilkey",
	Callback = function(key)
		local kc = Enum.KeyCode[key]
		if kc then CFG.RecoilKey = kc end
	end })
TabWeap:CreateButton({ Name = T("Print weapon actors found", "Mostrar actores de armas encontrados"), Callback = function()
	local list = weaponActors()
	print(("[BD] actors found: %d | runonactor: %s | getactors: %s")
		:format(#list, tostring(typeof(runonactor) == "function"), tostring(typeof(getactors) == "function")))
	for _, a in ipairs(list) do print("   " .. a:GetFullName()) end
end })

Rayfield:Notify({
	Title = "Blood Debt Suite loaded  |  by carunodev",
	Content = T("Hold RMB to aim. B toggles no recoil. Debt roles resolve on weapon draw; TeamWar teams read instantly.",
		"Manten el clic derecho para apuntar. B activa el sin retroceso. Los roles se detectan al sacar el arma; los equipos de TeamWar se leen al instante."),
	Image = nil,
	Duration = 6,
})

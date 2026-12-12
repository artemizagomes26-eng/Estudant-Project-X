local DRPlayers = game:GetService("Players")
local DRPlayer = DRPlayers.LocalPlayer
local DRRun = game:GetService("RunService")
local DRUIS = game:GetService("UserInputService")
local DRWorkspace = workspace
local DRTeleport = game:GetService("TeleportService")
local DRRS = game:GetService("ReplicatedStorage")

local DRConns = {}
local function bind(signal, fn)
	local conn = signal:Connect(fn)
	table.insert(DRConns, conn)
	return conn
end

local function drChar()
	return DRPlayer.Character
end

local function drHum()
	local c = drChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function drHRP()
	local c = drChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end

local DRState = {
	speed = 32,
	speedOn = false,
	jump = 100,
	jumpOn = false,
	infJump = false,
	fly = false,
	flySpeed = 120,
	flyVertical = 0,
	noclip = false,
	aimbot = false,
	aimFov = 220,
	aimSmooth = 0.35,
	aimPart = "Head",
	killAura = false,
	auraRange = 15,
	weaponAura = false,
	weaponRange = 20,
	espPlayers = false,
	espNpcs = false,
	espItems = false,
	itemMagnet = false,
	magnetRange = 30,
	autoPrompts = false,
	autoBond = false,
	bringAuto = false,
	bringDistance = 30,
	bringHeight = 3,
	spawnItem = "bond",
	spawnLoop = false,
	tpName = "",
}

local DRRemotes = {}

local function resolveRemotes()
	local shared = DRRS:FindFirstChild("Shared")
	local universe = shared and shared:FindFirstChild("Universe")
	local network = universe and universe:FindFirstChild("Network")
	local remoteEvent = network and network:FindFirstChild("RemoteEvent")
	if remoteEvent then
		DRRemotes.Actionable = remoteEvent:FindFirstChild("Actionable")
		DRRemotes.Store = remoteEvent:FindFirstChild("Store")
		DRRemotes.Pickup = remoteEvent:FindFirstChild("Pickup")
		DRRemotes.SwingMelee = remoteEvent:FindFirstChild("SwingMelee")
	end
	local sharedNetwork = shared and shared:FindFirstChild("Network")
	local promise = sharedNetwork and sharedNetwork:FindFirstChild("RemotePromise")
	local oldRemotes = promise and promise:FindFirstChild("Remotes")
	if oldRemotes then
		DRRemotes.C_ActivateObject = oldRemotes:FindFirstChild("C_ActivateObject")
	end
	local sharedRemotes = shared and shared:FindFirstChild("Remotes")
	if sharedRemotes then
		DRRemotes.RequestStartDrag = sharedRemotes:FindFirstChild("RequestStartDrag")
	end
	local rootRemotes = DRRS:FindFirstChild("Remotes")
	local weapon = rootRemotes and rootRemotes:FindFirstChild("Weapon")
	if weapon then
		DRRemotes.Shoot = weapon:FindFirstChild("Shoot")
		DRRemotes.Reload = weapon:FindFirstChild("Reload")
	end
end
resolveRemotes()

local ITEM_FOLDERS = { "RuntimeItems", "ObjectModels" }

local function itemModels()
	local list = {}
	local seen = {}
	for _, folderName in ipairs(ITEM_FOLDERS) do
		local folder = DRWorkspace:FindFirstChild(folderName)
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if (m:IsA("Model") or m:IsA("BasePart")) and not seen[m] then
					seen[m] = true
					table.insert(list, m)
				end
			end
		end
	end
	return list
end

local function itemRoot(m)
	if m:IsA("BasePart") then
		return m
	end
	return m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true) or m:FindFirstChild("Handle")
end

local function entityId(m)
	local id = m:GetAttribute("serverEntity")
	if id == nil then
		local root = itemRoot(m)
		if root then
			id = root:GetAttribute("serverEntity")
		end
	end
	if id == nil and m.PrimaryPart then
		id = m.PrimaryPart:GetAttribute("serverEntity")
	end
	return id
end

local function findSack()
	local char = drChar()
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") and t.Name:lower():find("sack", 1, true) then
				return t
			end
		end
	end
	local backpack = DRPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, t in ipairs(backpack:GetChildren()) do
			if t:IsA("Tool") and t.Name:lower():find("sack", 1, true) then
				return t
			end
		end
	end
	return nil
end

local function equipSack()
	local sack = findSack()
	local hum = drHum()
	if sack and hum and sack.Parent ~= drChar() then
		pcall(function()
			hum:EquipTool(sack)
		end)
	end
	return sack
end

local function bondList()
	local list = {}
	for _, m in ipairs(itemModels()) do
		local name = m.Name:lower()
		if name == "bond" or name:find("bond", 1, true) then
			table.insert(list, m)
		end
	end
	return list
end

local function touchPart(part)
	local hrp0 = drHRP()
	if part and hrp0 and type(firetouchinterest) == "function" then
		pcall(firetouchinterest, hrp0, part, 0)
		pcall(firetouchinterest, hrp0, part, 1)
	end
end

local function storeEntity(id)
	if id == nil then
		return 0
	end
	local fired = 0
	if DRRemotes.Store then
		pcall(function()
			DRRemotes.Store:FireServer(id)
		end)
		fired = fired + 1
	end
	if DRRemotes.Pickup then
		pcall(function()
			DRRemotes.Pickup:FireServer(id)
		end)
		fired = fired + 1
	end
	if DRRemotes.Actionable then
		pcall(function()
			DRRemotes.Actionable:FireServer(id)
		end)
		fired = fired + 1
	end
	if DRRemotes.C_ActivateObject then
		pcall(function()
			DRRemotes.C_ActivateObject:FireServer(id)
		end)
		fired = fired + 1
	end
	return fired
end

local function collectBondItem(m)
	local hrp0 = drHRP()
	local root = itemRoot(m)
	if not hrp0 or not root then
		return false
	end
	hrp0.CFrame = root.CFrame + Vector3.new(0, 3, 0)
	task.wait(0.12)
	touchPart(root)
	storeEntity(entityId(m))
	return true
end

local function collectBondsOnce()
	local sack = equipSack()
	local n = 0
	for _, m in ipairs(bondList()) do
		if collectBondItem(m) then
			n = n + 1
		end
	end
	return n, sack ~= nil
end

local function bondLoop()
	while DRState.autoBond and MultiHub.Alive do
		local bonds = bondList()
		if #bonds == 0 then
			task.wait(1)
		else
			equipSack()
			for _, m in ipairs(bonds) do
				if not DRState.autoBond or not MultiHub.Alive then
					break
				end
				collectBondItem(m)
			end
			task.wait(0.3)
		end
	end
end

local npcCache = {}

local function isNPC(model)
	if not model:IsA("Model") then
		return false
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return false
	end
	if DRPlayers:GetPlayerFromCharacter(model) then
		return false
	end
	return model:FindFirstChild("HumanoidRootPart") ~= nil or model:FindFirstChild("Head") ~= nil
end

local function targetPart(model, partName)
	if partName == "Head" then
		return model:FindFirstChild("Head")
	elseif partName == "Torso" then
		return model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	end
	return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
end

task.spawn(function()
	while MultiHub.Alive do
		task.wait(0.5)
		local ok, list = pcall(function()
			local found = {}
			for _, m in ipairs(DRWorkspace:GetDescendants()) do
				if m:IsA("Model") and isNPC(m) then
					table.insert(found, m)
				end
			end
			return found
		end)
		if ok then
			npcCache = list
		end
	end
end)

local function closestNPCByDistance(maxDist)
	local hrp0 = drHRP()
	if not hrp0 then
		return nil
	end
	local best, bestDist
	for _, m in ipairs(npcCache) do
		if m.Parent then
			local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
			if root then
				local d = (root.Position - hrp0.Position).Magnitude
				if d <= maxDist and (not bestDist or d < bestDist) then
					bestDist = d
					best = m
				end
			end
		end
	end
	return best
end

local function closestNPCOnScreen(fov, partName)
	local hrp0 = drHRP()
	local cam = DRWorkspace.CurrentCamera
	if not hrp0 or not cam then
		return nil
	end
	local center = cam.ViewportSize / 2
	local best, bestDist
	for _, m in ipairs(npcCache) do
		if m.Parent then
			local p = targetPart(m, partName)
			if p then
				local sp, onScreen = cam:WorldToViewportPoint(p.Position)
				if onScreen then
					local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if sd <= fov and (not bestDist or sd < bestDist) then
						bestDist = sd
						best = m
					end
				end
			end
		end
	end
	return best
end

local function killAllNPCs()
	local n = 0
	for _, m in ipairs(npcCache) do
		if m.Parent then
			pcall(function()
				m:BreakJoints()
			end)
			n = n + 1
		end
	end
	return n
end

local function equippedTool()
	local char = drChar()
	if not char then
		return nil
	end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then
		return nil
	end
	if not tool:FindFirstChild("Handle") then
		return nil
	end
	return tool
end

local function aimAtPosition(position)
	local cam = DRWorkspace.CurrentCamera
	if cam then
		cam.CFrame = CFrame.lookAt(cam.CFrame.Position, position)
	end
end

local function swingTool(tool)
	pcall(function()
		tool:Activate()
	end)
	if DRRemotes.SwingMelee then
		local cam = DRWorkspace.CurrentCamera
		if cam then
			pcall(function()
				DRRemotes.SwingMelee:FireServer(tool, os.clock(), cam.CFrame.LookVector)
			end)
		end
	end
end

task.spawn(function()
	while MultiHub.Alive do
		task.wait(0.05)
		if DRState.weaponAura then
			local tool = equippedTool()
			if tool then
				local npc = closestNPCByDistance(DRState.weaponRange)
				if npc then
					local target = targetPart(npc, "HumanoidRootPart") or targetPart(npc, "Head")
					if target then
						aimAtPosition(target.Position)
					end
					for _ = 1, 5 do
						if not DRState.weaponAura or not MultiHub.Alive then
							break
						end
						swingTool(tool)
					end
				end
			end
		end
	end
end)

local TRAIN_NAMES = { "Train", "ghost", "presidential", "default", "yeat", "christmas_event_2025", "dracula", "frost", "wooden", "armor", "passenger", "cattle", "locomotive" }

local function isTrainModel(m)
	if not m:IsA("Model") then
		return false
	end
	return m:FindFirstChild("ConductorSeat", true) ~= nil or m:FindFirstChild("TrainControls", true) ~= nil
end

local function findTrain()
	local direct = DRWorkspace:FindFirstChild("Train")
	if direct and direct:IsA("Model") then
		return direct
	end
	for _, name in ipairs(TRAIN_NAMES) do
		local m = DRWorkspace:FindFirstChild(name)
		if m and isTrainModel(m) then
			return m
		end
	end
	for _, m in ipairs(DRWorkspace:GetChildren()) do
		if isTrainModel(m) then
			return m
		end
	end
	return nil
end

local function modelCFrame(m)
	local ok, cf = pcall(function()
		return m:GetPivot()
	end)
	if ok and cf then
		return cf
	end
	local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
	return part and part.CFrame
end

local function moveItemTo(m, cf)
	if m:IsA("BasePart") then
		m.CFrame = cf
		return true
	end
	local ok = pcall(function()
		m:PivotTo(cf)
	end)
	if ok then
		return true
	end
	local root = itemRoot(m)
	if root then
		root.CFrame = cf
		return true
	end
	return false
end

local function bringItemsToTrain()
	local train = findTrain()
	if not train then
		return 0, false
	end
	local base = modelCFrame(train)
	if not base then
		return 0, false
	end
	local target = base * CFrame.new(0, DRState.bringHeight, DRState.bringDistance)
	local moved = 0
	local index = 0
	for _, m in ipairs(itemModels()) do
		local root = itemRoot(m)
		if root and m.Name:lower() ~= "chair" then
			index = index + 1
			local offset = CFrame.new(((index - 1) % 8) * 3, 0, math.floor((index - 1) / 8) * 3)
			local dest = target * offset
			if (root.Position - dest.Position).Magnitude > 25 then
				local id = entityId(m)
				if DRRemotes.RequestStartDrag and id ~= nil then
					pcall(function()
						DRRemotes.RequestStartDrag:FireServer(id)
					end)
				end
				if moveItemTo(m, dest) then
					moved = moved + 1
				end
			end
		end
	end
	return moved, true
end

local function bringLoop()
	while DRState.bringAuto and MultiHub.Alive do
		bringItemsToTrain()
		task.wait(5)
	end
end

local KNOWN_ITEMS = {
	"bond", "money_bag", "coal", "bandage", "snake_oil", "gold_bar", "silver_bar",
	"mauser", "crossbow", "elephant_rifle", "shotgun", "bolt_action_rifle", "blunderbuss",
	"firework_gun", "revolver", "flintlock", "springfield", "sawed_off_shotgun",
	"revolver_rifle", "rifle", "navy_revolver",
}

local function findItemEntity(name)
	name = tostring(name):lower()
	for _, m in ipairs(itemModels()) do
		local n = m.Name:lower()
		if n == name or n:find(name, 1, true) then
			local id = entityId(m)
			if id ~= nil then
				return m, id
			end
		end
	end
end

local function spawnAttempt(name)
	local model, id = findItemEntity(name)
	if not id then
		return 0, false
	end
	local fires = 0
	if DRRemotes.Store then
		for _ = 1, 5 do
			pcall(function()
				DRRemotes.Store:FireServer(id)
			end)
			fires = fires + 1
		end
	end
	if DRRemotes.Pickup then
		pcall(function()
			DRRemotes.Pickup:FireServer(id)
		end)
		fires = fires + 1
	end
	if DRRemotes.Actionable then
		pcall(function()
			DRRemotes.Actionable:FireServer(id)
		end)
		fires = fires + 1
	end
	return fires, model ~= nil
end

local function spawnLoop()
	while DRState.spawnLoop and MultiHub.Alive do
		spawnAttempt(DRState.spawnItem)
		task.wait(0.35)
	end
end

local espScale = 1
local EspStore = { npcs = {}, players = {}, items = {} }
local EspGui

local function getEspGui()
	if EspGui and EspGui.Parent then
		return EspGui
	end
	EspGui = Instance.new("ScreenGui")
	EspGui.Name = "EstudantXESP"
	EspGui.ResetOnSpawn = false
	EspGui.IgnoreGuiInset = true
	EspGui.DisplayOrder = 10
	EspGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	return EspGui
end

local function calcEspScale()
	local cam = DRWorkspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if DRUIS.TouchEnabled and not DRUIS.KeyboardEnabled then
		return math.clamp(vp.Y / 720, 1, 1.6)
	end
	return 1
end

local function makeTag(adornee, color)
	local bb = Instance.new("BillboardGui")
	bb.Name = "EstudantXTag"
	bb.Adornee = adornee
	bb.AlwaysOnTop = true
	bb.MaxDistance = 400
	bb.Size = UDim2.fromOffset(math.floor(190 * espScale), math.floor(34 * espScale))
	bb.StudsOffset = Vector3.new(0, 2.5, 0)
	local label = Instance.new("TextLabel")
	label.Name = "Info"
	label.BackgroundTransparency = 0.35
	label.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = math.floor(12 * espScale)
	label.TextColor3 = color
	label.Text = ""
	label.Parent = bb
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = label
	bb.Parent = getEspGui()
	return bb
end

local function updateGroup(store, enabled, color, prefix, includePlayers)
	local hrp0 = drHRP()
	local seen = {}
	local function handle(model)
		local part = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not part or not hum then
			return
		end
		seen[part] = true
		local bb = store[part]
		if not bb or not bb.Parent then
			bb = makeTag(part, color)
			store[part] = bb
		end
		local label = bb:FindFirstChild("Info")
		if label then
			local dist = hrp0 and math.floor((part.Position - hrp0.Position).Magnitude) or 0
			label.Text = prefix .. model.Name .. " • " .. math.floor(hum.Health) .. "hp • " .. dist .. "m"
		end
	end
	if enabled then
		for _, m in ipairs(npcCache) do
			if m.Parent then
				handle(m)
			end
		end
		if includePlayers then
			for _, plr in ipairs(DRPlayers:GetPlayers()) do
				if plr ~= DRPlayer and plr.Character then
					handle(plr.Character)
				end
			end
		end
	end
	for part, bb in pairs(store) do
		if not seen[part] then
			bb:Destroy()
			store[part] = nil
		end
	end
end

local function updateItemESP()
	local hrp0 = drHRP()
	local seen = {}
	if DRState.espItems then
		for _, m in ipairs(itemModels()) do
			local part = itemRoot(m)
			if part then
				seen[part] = true
				local bb = EspStore.items[part]
				if not bb or not bb.Parent then
					bb = makeTag(part, Color3.fromRGB(255, 200, 80))
					EspStore.items[part] = bb
				end
				local label = bb:FindFirstChild("Info")
				if label then
					local dist = hrp0 and math.floor((part.Position - hrp0.Position).Magnitude) or 0
					label.Text = "[Item] " .. m.Name .. " • " .. dist .. "m"
				end
			end
		end
	end
	for part, bb in pairs(EspStore.items) do
		if not seen[part] then
			bb:Destroy()
			EspStore.items[part] = nil
		end
	end
end

task.spawn(function()
	while MultiHub.Alive do
		task.wait(0.35)
		pcall(function()
			espScale = calcEspScale()
			updateGroup(EspStore.npcs, DRState.espNpcs, Color3.fromRGB(255, 80, 120), "", false)
			updateGroup(EspStore.players, DRState.espPlayers, Color3.fromRGB(80, 200, 255), "[P] ", true)
			updateItemESP()
		end)
	end
end)

local function applyMovement()
	local hum = drHum()
	if not hum then
		return
	end
	hum.UseJumpPower = true
	hum.WalkSpeed = DRState.speedOn and DRState.speed or 16
	hum.JumpPower = DRState.jumpOn and DRState.jump or 50
end

local function setFly(on)
	DRState.fly = on
	if DRState.flyBV then
		DRState.flyBV:Destroy()
		DRState.flyBV = nil
	end
	if DRState.flyBG then
		DRState.flyBG:Destroy()
		DRState.flyBG = nil
	end
	local hrp0 = drHRP()
	if on and hrp0 then
		local bv = Instance.new("BodyVelocity")
		bv.Name = "EstudantFly"
		bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
		bv.Velocity = Vector3.new(0, 0, 0)
		bv.Parent = hrp0
		local bg = Instance.new("BodyGyro")
		bg.Name = "EstudantFlyGyro"
		bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
		bg.P = 9000
		bg.Parent = hrp0
		DRState.flyBV = bv
		DRState.flyBG = bg
	end
end

local function flyVertical(dir)
	DRState.flyVertical = dir
	task.delay(0.8, function()
		if DRState.flyVertical == dir then
			DRState.flyVertical = 0
		end
	end)
end

bind(DRRun.RenderStepped, function()
	if not DRState.fly then
		return
	end
	local hrp0 = drHRP()
	if not hrp0 then
		return
	end
	if not DRState.flyBV or DRState.flyBV.Parent ~= hrp0 then
		setFly(true)
	end
	local cam = DRWorkspace.CurrentCamera
	if not cam or not DRState.flyBV then
		return
	end
	local mv = DRUIS:GetMoveVector()
	local dir = Vector3.new(0, 0, 0)
	if mv.Magnitude > 0 then
		dir = cam.CFrame.LookVector * -mv.Z + cam.CFrame.RightVector * mv.X
	end
	local vertical = DRState.flyVertical or 0
	if DRUIS:IsKeyDown(Enum.KeyCode.Space) then
		vertical = 1
	end
	if DRUIS:IsKeyDown(Enum.KeyCode.LeftShift) or DRUIS:IsKeyDown(Enum.KeyCode.LeftControl) then
		vertical = -1
	end
	dir = dir + Vector3.new(0, vertical, 0)
	if dir.Magnitude > 0 then
		dir = dir.Unit
	end
	DRState.flyBV.Velocity = dir * DRState.flySpeed
	DRState.flyBG.CFrame = cam.CFrame
end)

bind(DRUIS.JumpRequest, function()
	if DRState.infJump then
		local hum = drHum()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

bind(DRPlayer.CharacterAdded, function()
	task.wait(1)
	pcall(applyMovement)
	if DRState.fly then
		setFly(true)
	end
end)

bind(DRRun.Heartbeat, function()
	local char = drChar()
	if DRState.noclip and char then
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then
				p.CanCollide = false
			end
		end
	end
	if DRState.aimbot then
		local npc = closestNPCOnScreen(DRState.aimFov, DRState.aimPart)
		if npc then
			local part = targetPart(npc, DRState.aimPart)
			local cam = DRWorkspace.CurrentCamera
			if part and cam then
				local goal = CFrame.lookAt(cam.CFrame.Position, part.Position)
				cam.CFrame = cam.CFrame:Lerp(goal, 1 - DRState.aimSmooth)
			end
		end
	end
	if DRState.killAura then
		local npc = closestNPCByDistance(DRState.auraRange)
		if npc then
			pcall(function()
				npc:BreakJoints()
			end)
		end
	end
end)

local function magnetLoop()
	while DRState.itemMagnet and MultiHub.Alive do
		local hrp0 = drHRP()
		if hrp0 then
			pcall(function()
				for _, m in ipairs(itemModels()) do
					local root = itemRoot(m)
					if root then
						local d = (root.Position - hrp0.Position).Magnitude
						if d <= DRState.magnetRange then
							moveItemTo(m, hrp0.CFrame + hrp0.CFrame.LookVector * 3)
						end
					end
				end
			end)
		end
		task.wait(0.2)
	end
end

local function promptLoop()
	while DRState.autoPrompts and MultiHub.Alive do
		for _, p in ipairs(DRWorkspace:GetDescendants()) do
			if p:IsA("ProximityPrompt") and p.Enabled then
				if type(fireproximityprompt) == "function" then
					pcall(fireproximityprompt, p)
				else
					pcall(function()
						p:InputHoldBegin()
						task.wait(0.05)
						p:InputHoldEnd()
					end)
				end
			end
		end
		task.wait(2)
	end
end

local function collectAllItems()
	local hrp0 = drHRP()
	if not hrp0 then
		return 0
	end
	local n = 0
	for _, m in ipairs(itemModels()) do
		if moveItemTo(m, hrp0.CFrame + hrp0.CFrame.LookVector * 3) then
			n = n + 1
		end
	end
	return n
end

G.EstudantXDisconnect = function()
	for _, conn in ipairs(DRConns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(DRConns)
end

MultiHub.RegisterGame({ 100070210717024 }, {
	Name = "Dead Rails OLD",
	GameIds = { 10206111727 },
	Build = function(tab)
		local statusPara

		local function detectionText()
			local parts = {}
			if DRWorkspace:FindFirstChild("RuntimeItems") then
				table.insert(parts, "RuntimeItems")
			end
			if DRWorkspace:FindFirstChild("ObjectModels") then
				table.insert(parts, "ObjectModels")
			end
			if findTrain() then
				table.insert(parts, "Train")
			end
			if DRRemotes.Store then
				table.insert(parts, "Store")
			end
			if DRRemotes.Actionable then
				table.insert(parts, "Actionable")
			end
			if DRRemotes.SwingMelee then
				table.insert(parts, "SwingMelee")
			end
			return #parts > 0 and table.concat(parts, ", ") or "nothing detected yet"
		end

		local function updateStatus()
			statusPara:Set({ Title = "Detection", Content = detectionText() })
		end

		local bonds = tab:AddSection("Bonds", true)
		statusPara = bonds:AddParagraph({ Title = "Detection", Content = detectionText() })
		bonds:AddParagraph({
			Title = "Auto Bond",
			Content = "Teleports to every bond, equips the Sack and stores it",
		})
		bonds:AddToggle({
			Title = "Auto Bond",
			Content = "Collect bonds continuously",
			Default = false,
			Callback = function(v)
				DRState.autoBond = v
				if v then
					task.spawn(bondLoop)
				end
			end,
		})
		bonds:AddButton({
			Title = "Collect Bonds Now",
			Content = "One full pass",
			Callback = function()
				local n, hasSack = collectBondsOnce()
				MultiHub.Notify("Bonds", n .. " bonds collected" .. (hasSack and "" or " (Sack not found)"))
			end,
		})
		bonds:AddButton({
			Title = "Rescan",
			Content = "Reload remotes and detection",
			Callback = function()
				resolveRemotes()
				updateStatus()
				MultiHub.Notify("Rescan", detectionText())
			end,
		})

		local items = tab:AddSection("Items", true)
		items:AddToggle({
			Title = "Item Magnet",
			Content = "Pull nearby items to you",
			Default = false,
			Callback = function(v)
				DRState.itemMagnet = v
				if v then
					task.spawn(magnetLoop)
				end
			end,
		})
		items:AddSlider({
			Title = "Magnet Range",
			Content = "studs",
			Increment = 5,
			Min = 10,
			Max = 150,
			Default = 30,
			Callback = function(v)
				DRState.magnetRange = v
			end,
		})
		items:AddToggle({
			Title = "Auto Prompts",
			Content = "Fire ProximityPrompts automatically",
			Default = false,
			Callback = function(v)
				DRState.autoPrompts = v
				if v then
					task.spawn(promptLoop)
				end
			end,
		})
		items:AddButton({
			Title = "Collect All Items",
			Content = "Bring every item to you",
			Callback = function()
				local n = collectAllItems()
				MultiHub.Notify("Items", n .. " items moved")
			end,
		})

		local train = tab:AddSection("Train", true)
		train:AddParagraph({
			Title = "Bring Items To Train",
			Content = "Moves far items to behind the train",
		})
		train:AddToggle({
			Title = "Auto Bring To Train",
			Content = "Keep pulling items behind the train",
			Default = false,
			Callback = function(v)
				DRState.bringAuto = v
				if v then
					task.spawn(bringLoop)
				end
			end,
		})
		train:AddSlider({
			Title = "Behind Distance",
			Content = "studs behind train",
			Increment = 1,
			Min = 10,
			Max = 120,
			Default = 30,
			Callback = function(v)
				DRState.bringDistance = v
			end,
		})
		train:AddSlider({
			Title = "Height",
			Content = "studs above ground",
			Increment = 1,
			Min = 1,
			Max = 20,
			Default = 3,
			Callback = function(v)
				DRState.bringHeight = v
			end,
		})
		train:AddButton({
			Title = "Bring Items Now",
			Content = "One pass to the train",
			Callback = function()
				local n, found = bringItemsToTrain()
				if found then
					MultiHub.Notify("Train", n .. " items moved behind the train")
				else
					MultiHub.Notify("Train", "Train not found")
				end
			end,
		})

		local spawner = tab:AddSection("Item Spawner (Beta)", true)
		spawner:AddParagraph({
			Title = "Experimental",
			Content = "Tries server duplication with Store/Pickup. May not work on OLD.",
		})
		local itemDropdown
		local function buildOptions()
			local set = {}
			local options = {}
			for _, name in ipairs(KNOWN_ITEMS) do
				if not set[name] then
					set[name] = true
					table.insert(options, name)
				end
			end
			for _, m in ipairs(itemModels()) do
				local n = m.Name:lower()
				if #n > 0 and not set[n] then
					set[n] = true
					table.insert(options, n)
				end
			end
			table.sort(options)
			return options
		end
		itemDropdown = spawner:AddDropdown({
			Title = "Item",
			Content = "select item to spawn",
			Options = buildOptions(),
			Default = { "bond" },
			Callback = function(v)
				if v and v[1] then
					DRState.spawnItem = v[1]
				end
			end,
		})
		spawner:AddButton({
			Title = "Refresh Item List",
			Content = "Reload dropdown options",
			Callback = function()
				local options = buildOptions()
				itemDropdown:Clear()
				for _, name in ipairs(options) do
					itemDropdown:AddOption(name)
				end
				local keep = DRState.spawnItem
				itemDropdown:Set({ keep })
				MultiHub.Notify("Item List", #options .. " items available")
			end,
		})
		spawner:AddToggle({
			Title = "Infinite Spawn",
			Content = "Keep spawning the selected item",
			Default = false,
			Callback = function(v)
				DRState.spawnLoop = v
				if v then
					task.spawn(spawnLoop)
				end
			end,
		})
		spawner:AddButton({
			Title = "Spawn Once",
			Content = "Single duplication attempt",
			Callback = function()
				local fires, found = spawnAttempt(DRState.spawnItem)
				if found then
					MultiHub.Notify("Spawn", "Tried " .. fires .. " calls for " .. DRState.spawnItem)
				else
					MultiHub.Notify("Spawn", "No " .. DRState.spawnItem .. " found in the world")
				end
			end,
		})

		local combat = tab:AddSection("Combat", true)
		combat:AddToggle({
			Title = "Weapon Aura",
			Content = "Spam-attacks with the tool in your hand",
			Default = false,
			Callback = function(v)
				DRState.weaponAura = v
			end,
		})
		combat:AddSlider({
			Title = "Weapon Range",
			Content = "studs",
			Increment = 1,
			Min = 5,
			Max = 60,
			Default = 20,
			Callback = function(v)
				DRState.weaponRange = v
			end,
		})
		combat:AddToggle({
			Title = "Aimbot",
			Content = "Lock camera on closest NPC",
			Default = false,
			Callback = function(v)
				DRState.aimbot = v
			end,
		})
		combat:AddSlider({
			Title = "Aimbot FOV",
			Content = "field of view",
			Increment = 10,
			Min = 40,
			Max = 800,
			Default = 220,
			Callback = function(v)
				DRState.aimFov = v
			end,
		})
		combat:AddSlider({
			Title = "Aimbot Smoothness",
			Content = "%",
			Increment = 1,
			Min = 1,
			Max = 99,
			Default = 35,
			Callback = function(v)
				DRState.aimSmooth = v / 100
			end,
		})
		combat:AddDropdown({
			Title = "Aim Part",
			Content = "target part",
			Options = { "Head", "Torso", "HumanoidRootPart" },
			Default = { "Head" },
			Callback = function(v)
				if v and v[1] then
					DRState.aimPart = v[1]
				end
			end,
		})
		combat:AddToggle({
			Title = "NPC Aura",
			Content = "BreakJoints nearby NPCs",
			Default = false,
			Callback = function(v)
				DRState.killAura = v
			end,
		})
		combat:AddSlider({
			Title = "NPC Aura Range",
			Content = "studs",
			Increment = 1,
			Min = 5,
			Max = 80,
			Default = 15,
			Callback = function(v)
				DRState.auraRange = v
			end,
		})
		combat:AddButton({
			Title = "Kill All NPCs",
			Content = "BreakJoints on every NPC",
			Callback = function()
				local n = killAllNPCs()
				MultiHub.Notify("Combat", n .. " NPCs hit")
			end,
		})

		local visual = tab:AddSection("Visual", true)
		visual:AddToggle({
			Title = "ESP Players",
			Content = "Name, health and distance",
			Default = false,
			Callback = function(v)
				DRState.espPlayers = v
			end,
		})
		visual:AddToggle({
			Title = "ESP NPCs",
			Content = "Zombies and enemies",
			Default = false,
			Callback = function(v)
				DRState.espNpcs = v
			end,
		})
		visual:AddToggle({
			Title = "ESP Items",
			Content = "Items on the ground",
			Default = false,
			Callback = function(v)
				DRState.espItems = v
			end,
		})

		local move = tab:AddSection("Movement", true)
		move:AddToggle({
			Title = "Speed",
			Content = "Extra walkspeed",
			Default = false,
			Callback = function(v)
				DRState.speedOn = v
				applyMovement()
			end,
		})
		move:AddSlider({
			Title = "WalkSpeed",
			Content = "studs/s",
			Increment = 2,
			Min = 16,
			Max = 200,
			Default = 32,
			Callback = function(v)
				DRState.speed = v
				applyMovement()
			end,
		})
		move:AddToggle({
			Title = "Jump Boost",
			Content = "Higher jump",
			Default = false,
			Callback = function(v)
				DRState.jumpOn = v
				applyMovement()
			end,
		})
		move:AddSlider({
			Title = "JumpPower",
			Content = "power",
			Increment = 5,
			Min = 50,
			Max = 300,
			Default = 100,
			Callback = function(v)
				DRState.jump = v
				applyMovement()
			end,
		})
		move:AddToggle({
			Title = "Infinite Jump",
			Content = "Jump in mid-air",
			Default = false,
			Callback = function(v)
				DRState.infJump = v
			end,
		})
		move:AddToggle({
			Title = "Fly",
			Content = "Joystick/WASD to move, camera to steer",
			Default = false,
			Callback = setFly,
		})
		move:AddSlider({
			Title = "Fly Speed",
			Content = "studs/s",
			Increment = 10,
			Min = 50,
			Max = 500,
			Default = 120,
			Callback = function(v)
				DRState.flySpeed = v
			end,
		})
		move:AddButton({
			Title = "Fly Up",
			Content = "Go up while flying",
			Callback = function()
				flyVertical(1)
			end,
		})
		move:AddButton({
			Title = "Fly Down",
			Content = "Go down while flying",
			Callback = function()
				flyVertical(-1)
			end,
		})
		move:AddToggle({
			Title = "Noclip",
			Content = "Walk through walls",
			Default = false,
			Callback = function(v)
				DRState.noclip = v
			end,
		})

		local util = tab:AddSection("Utilities", true)
		local savedPara = util:AddParagraph({ Title = "Saved Position", Content = "None" })
		util:AddButton({
			Title = "Save Position",
			Content = "Store your current spot",
			Callback = function()
				local hrp0 = drHRP()
				if hrp0 then
					DRState.savedPos = hrp0.CFrame
					savedPara:Set({ Title = "Saved Position", Content = "Saved" })
					MultiHub.Notify("Position", "Saved")
				end
			end,
		})
		util:AddButton({
			Title = "Return Position",
			Content = "Teleport back",
			Callback = function()
				local hrp0 = drHRP()
				if hrp0 and DRState.savedPos then
					hrp0.CFrame = DRState.savedPos
					MultiHub.Notify("Position", "Returned")
				else
					MultiHub.Notify("Position", "No saved position")
				end
			end,
		})
		util:AddInput({
			Title = "Player Name",
			Content = "to teleport to",
			Default = "",
			Callback = function(v)
				DRState.tpName = v
			end,
		})
		util:AddButton({
			Title = "Teleport To Player",
			Content = "Uses the name above",
			Callback = function()
				local name = tostring(DRState.tpName or ""):lower()
				for _, plr in ipairs(DRPlayers:GetPlayers()) do
					if plr ~= DRPlayer and plr.Character and plr.Name:lower():find(name, 1, true) then
						local part = plr.Character:FindFirstChild("HumanoidRootPart")
						local hrp0 = drHRP()
						if part and hrp0 then
							hrp0.CFrame = part.CFrame
							MultiHub.Notify("Teleport", "Moved to " .. plr.Name)
						end
						return
					end
				end
				MultiHub.Notify("Teleport", "Player not found")
			end,
		})
		util:AddButton({
			Title = "Respawn",
			Content = "Respawn now",
			Callback = function()
				local hum = drHum()
				if hum then
					hum.Health = 0
				end
			end,
		})
		util:AddButton({
			Title = "Rejoin",
			Content = "Back to the same server",
			Callback = function()
				pcall(function()
					DRTeleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, DRPlayer)
				end)
			end,
		})
	end,
})

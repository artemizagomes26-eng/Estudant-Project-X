local DRPlayers = game:GetService("Players")
local DRPlayer = DRPlayers.LocalPlayer
local DRRun = game:GetService("RunService")
local DRUIS = game:GetService("UserInputService")
local DRWorkspace = workspace
local DRTeleport = game:GetService("TeleportService")
local DRRS = game:GetService("ReplicatedStorage")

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

local DRConns = {}
local function bind(signal, fn)
	local conn = signal:Connect(fn)
	table.insert(DRConns, conn)
	return conn
end

local DRState = {
	speed = 32,
	speedOn = false,
	jump = 100,
	jumpOn = false,
	infJump = false,
	fly = false,
	flySpeed = 60,
	noclip = false,
	aimbot = false,
	aimFov = 220,
	aimSmooth = 0.35,
	aimPart = "Head",
	killAura = false,
	auraRange = 15,
	espPlayers = false,
	espNpcs = false,
	espItems = false,
	itemMagnet = false,
	magnetRange = 30,
	autoPrompts = false,
	autoBond = false,
	tpName = "",
}

local DREsc = { ready = false }
pcall(function()
	local shared = DRRS:FindFirstChild("Shared")
	local universe = shared and shared:FindFirstChild("Universe")
	local ecs = universe and universe:FindFirstChild("ECS")
	local client = DRRS:FindFirstChild("Client")
	local clientUniverse = client and client:FindFirstChild("Universe")
	local replication = clientUniverse and clientUniverse:FindFirstChild("Replication")
	if not (ecs and universe) then
		return
	end
	DREsc.world = require(ecs:FindFirstChild("world"))
	DREsc.components = require(ecs:FindFirstChild("components"))
	DREsc.remotes = require(universe:FindFirstChild("Remotes"))
	local network = universe:FindFirstChild("Network")
	local remoteEvent = network and network:FindFirstChild("RemoteEvent")
	DREsc.event = remoteEvent and remoteEvent:FindFirstChild("Actionable")
	if replication and replication:FindFirstChild("clientReplicator") then
		DREsc.replicator = require(replication:FindFirstChild("clientReplicator"))
	end
	DREsc.ready = DREsc.world ~= nil and DREsc.components ~= nil and DREsc.event ~= nil
end)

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

local function fireAllPrompts()
	local n = 0
	for _, p in ipairs(DRWorkspace:GetDescendants()) do
		if p:IsA("ProximityPrompt") and p.Enabled then
			if type(fireproximityprompt) == "function" then
				if pcall(fireproximityprompt, p) then
					n = n + 1
				end
			else
				pcall(function()
					p:InputHoldBegin()
					task.wait(0.05)
					p:InputHoldEnd()
				end)
				n = n + 1
			end
		end
	end
	return n
end

local function runtimeItems()
	local list = {}
	local folder = DRWorkspace:FindFirstChild("RuntimeItems")
	if folder then
		for _, m in ipairs(folder:GetDescendants()) do
			if m:IsA("Model") and m.PrimaryPart then
				table.insert(list, m)
			end
		end
	end
	return list
end

local function collectAllItems()
	local hrp0 = drHRP()
	if not hrp0 then
		return 0
	end
	local n = 0
	for _, m in ipairs(runtimeItems()) do
		if pcall(function()
			m:PivotTo(hrp0.CFrame + hrp0.CFrame.LookVector * 3)
		end) then
			n = n + 1
		end
	end
	return n
end

local function collectBondsOnce()
	if not DREsc.ready then
		return 0
	end
	local n = 0
	pcall(function()
		local world = DREsc.world
		local comps = DREsc.components
		local clientState = world:get_resource(comps.ClientStateResource)
		local char = clientState and clientState.localCharacter
		if not char then
			return
		end
		if not world:has(char, comps.Sack) then
			world:add(char, comps.Sack)
			world:set(char, comps.Sack, { contents = {}, maxContents = 10 })
		end
		for id = 1, 20000 do
			if world:has(id, comps.Storable) and world:get(id, comps.ObjectId) == "bond" then
				local serverId = DREsc.replicator and DREsc.replicator:get_server_entity(id)
				if serverId and serverId ~= id then
					if DREsc.remotes and DREsc.remotes.Store then
						DREsc.remotes.Store:FireServer(serverId)
					end
					DREsc.event:FireServer(serverId)
					n = n + 1
				end
			end
		end
	end)
	return n
end

local function bondLoop()
	while DRState.autoBond and MultiHub.Alive do
		collectBondsOnce()
		task.wait(1)
	end
end

local function promptLoop()
	while DRState.autoPrompts and MultiHub.Alive do
		fireAllPrompts()
		task.wait(2)
	end
end

local function magnetLoop()
	while DRState.itemMagnet and MultiHub.Alive do
		local hrp0 = drHRP()
		if hrp0 then
			pcall(function()
				for _, m in ipairs(runtimeItems()) do
					if m.PrimaryPart then
						local d = (m.PrimaryPart.Position - hrp0.Position).Magnitude
						if d <= DRState.magnetRange then
							m:PivotTo(hrp0.CFrame + hrp0.CFrame.LookVector * 3)
						end
					end
				end
			end)
		end
		task.wait(0.2)
	end
end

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
		for _, m in ipairs(runtimeItems()) do
			local part = m.PrimaryPart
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
	if DRState.fly and DRState.flyBV then
		local hrp0 = drHRP()
		if hrp0 and DRState.flyBV.Parent ~= hrp0 then
			setFly(true)
		end
		local cam = DRWorkspace.CurrentCamera
		if cam and DRState.flyBV then
			local mv = DRUIS:GetMoveVector()
			local dir = Vector3.new(0, 0, 0)
			if mv.Magnitude > 0 then
				dir = cam.CFrame.LookVector * -mv.Z + cam.CFrame.RightVector * mv.X
			end
			if DRUIS:IsKeyDown(Enum.KeyCode.Space) then
				dir = dir + Vector3.new(0, 1, 0)
			elseif DRUIS:IsKeyDown(Enum.KeyCode.LeftShift) then
				dir = dir + Vector3.new(0, -1, 0)
			end
			if dir.Magnitude > 0 then
				dir = dir.Unit
			end
			DRState.flyBV.Velocity = dir * DRState.flySpeed
			DRState.flyBG.CFrame = cam.CFrame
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
	Build = function(tab)
		local farm = tab:AddSection("Bonds", true)
		farm:AddParagraph({
			Title = "Sistema",
			Content = DREsc.ready and "ECS detectado • auto bond pronto" or "ECS não encontrado • coleta manual apenas",
		})
		farm:AddToggle({
			Title = "Auto Bond",
			Content = "Coleta bonds automaticamente",
			Default = false,
			Callback = function(v)
				DRState.autoBond = v
				if v then
					if not DREsc.ready then
						MultiHub.Notify("Auto Bond", "ECS indisponível neste servidor")
						return
					end
					task.spawn(bondLoop)
				end
			end,
		})
		farm:AddButton({
			Title = "Coletar Bonds Agora",
			Content = "Uma passada completa",
			Callback = function()
				local n = collectBondsOnce()
				MultiHub.Notify("Bonds", n > 0 and (n .. " bonds enviados") or "ECS indisponível")
			end,
		})

		local items = tab:AddSection("Itens", true)
		items:AddToggle({
			Title = "Ímã de Itens",
			Content = "Puxa itens próximos até você",
			Default = false,
			Callback = function(v)
				DRState.itemMagnet = v
				if v then
					task.spawn(magnetLoop)
				end
			end,
		})
		items:AddSlider({
			Title = "Alcance do Ímã",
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
			Content = "Ativa ProximityPrompts sozinho",
			Default = false,
			Callback = function(v)
				DRState.autoPrompts = v
				if v then
					task.spawn(promptLoop)
				end
			end,
		})
		items:AddButton({
			Title = "Coletar Tudo",
			Content = "Traz todos os itens do mapa",
			Callback = function()
				local n = collectAllItems()
				MultiHub.Notify("Itens", n .. " itens trazidos")
			end,
		})

		local combat = tab:AddSection("Combate", true)
		combat:AddToggle({
			Title = "Aimbot",
			Content = "Mira no NPC mais próximo da tela",
			Default = false,
			Callback = function(v)
				DRState.aimbot = v
			end,
		})
		combat:AddSlider({
			Title = "FOV",
			Content = "campo de mira",
			Increment = 10,
			Min = 40,
			Max = 800,
			Default = 220,
			Callback = function(v)
				DRState.aimFov = v
			end,
		})
		combat:AddSlider({
			Title = "Suavidade",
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
			Title = "Parte Alvo",
			Content = "onde mirar",
			Options = { "Head", "Torso", "HumanoidRootPart" },
			Default = { "Head" },
			Callback = function(v)
				if v and v[1] then
					DRState.aimPart = v[1]
				end
			end,
		})
		combat:AddToggle({
			Title = "Kill Aura",
			Content = "Ataca NPCs ao redor",
			Default = false,
			Callback = function(v)
				DRState.killAura = v
			end,
		})
		combat:AddSlider({
			Title = "Raio da Aura",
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
			Title = "Matar Todos",
			Content = "Aplica dano em todos os NPCs próximos",
			Callback = function()
				local n = killAllNPCs()
				MultiHub.Notify("Combate", n .. " NPCs atingidos")
			end,
		})

		local visual = tab:AddSection("Visual", true)
		visual:AddToggle({
			Title = "ESP Jogadores",
			Content = "Nome, vida e distância",
			Default = false,
			Callback = function(v)
				DRState.espPlayers = v
			end,
		})
		visual:AddToggle({
			Title = "ESP NPCs",
			Content = "Zumbis e inimigos",
			Default = false,
			Callback = function(v)
				DRState.espNpcs = v
			end,
		})
		visual:AddToggle({
			Title = "ESP Itens",
			Content = "Itens no chão",
			Default = false,
			Callback = function(v)
				DRState.espItems = v
			end,
		})

		local move = tab:AddSection("Movimento", true)
		move:AddToggle({
			Title = "Speed",
			Content = "Velocidade extra",
			Default = false,
			Callback = function(v)
				DRState.speedOn = v
				applyMovement()
			end,
		})
		move:AddSlider({
			Title = "Velocidade",
			Content = "WalkSpeed",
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
			Content = "Pulo mais alto",
			Default = false,
			Callback = function(v)
				DRState.jumpOn = v
				applyMovement()
			end,
		})
		move:AddSlider({
			Title = "Pulo",
			Content = "JumpPower",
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
			Title = "Pulo Infinito",
			Content = "Pule no ar sem cair",
			Default = false,
			Callback = function(v)
				DRState.infJump = v
			end,
		})
		move:AddToggle({
			Title = "Fly",
			Content = "Voe com o direcional",
			Default = false,
			Callback = setFly,
		})
		move:AddSlider({
			Title = "Velocidade do Fly",
			Content = "studs/s",
			Increment = 5,
			Min = 20,
			Max = 250,
			Default = 60,
			Callback = function(v)
				DRState.flySpeed = v
			end,
		})
		move:AddToggle({
			Title = "Noclip",
			Content = "Atravessa paredes",
			Default = false,
			Callback = function(v)
				DRState.noclip = v
			end,
		})

		local util = tab:AddSection("Utilidades", true)
		local savePara = util:AddParagraph({ Title = "Posição salva", Content = "Nenhuma" })
		util:AddButton({
			Title = "Salvar Posição",
			Content = "Guarda onde você está",
			Callback = function()
				local hrp0 = drHRP()
				if hrp0 then
					DRState.savedPos = hrp0.CFrame
					savePara:Set({ Title = "Posição salva", Content = "Salva com sucesso" })
					MultiHub.Notify("Posição", "Salva")
				end
			end,
		})
		util:AddButton({
			Title = "Voltar Posição",
			Content = "Teleporta de volta",
			Callback = function()
				local hrp0 = drHRP()
				if hrp0 and DRState.savedPos then
					hrp0.CFrame = DRState.savedPos
					MultiHub.Notify("Posição", "Voltou")
				else
					MultiHub.Notify("Posição", "Nenhuma posição salva")
				end
			end,
		})
		util:AddInput({
			Title = "Nome do jogador",
			Content = "para teleportar",
			Default = "",
			Callback = function(v)
				DRState.tpName = v
			end,
		})
		util:AddButton({
			Title = "Teleportar até Jogador",
			Content = "Usa o nome informado",
			Callback = function()
				local name = tostring(DRState.tpName or ""):lower()
				for _, plr in ipairs(DRPlayers:GetPlayers()) do
					if plr ~= DRPlayer and plr.Character and plr.Name:lower():find(name, 1, true) then
						local part = plr.Character:FindFirstChild("HumanoidRootPart")
						local hrp0 = drHRP()
						if part and hrp0 then
							hrp0.CFrame = part.CFrame
							MultiHub.Notify("Teleporte", "Você foi até " .. plr.Name)
						end
						return
					end
				end
				MultiHub.Notify("Teleporte", "Jogador não encontrado")
			end,
		})
		util:AddButton({
			Title = "Respawn",
			Content = "Renascer agora",
			Callback = function()
				local hum = drHum()
				if hum then
					hum.Health = 0
				end
			end,
		})
		util:AddButton({
			Title = "Rejoin",
			Content = "Voltar ao mesmo servidor",
			Callback = function()
				pcall(function()
					DRTeleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, DRPlayer)
				end)
			end,
		})
	end,
})

local G = getgenv()
local MultiHub = {
	Version = "1.0.0",
	Title = "Estudant Project X",
	Alive = true,
	Games = {},
	GameList = {},
}
G.EstudantX = MultiHub

local HPlayers = game:GetService("Players")
local HPlayer = HPlayers.LocalPlayer
local HTeleport = game:GetService("TeleportService")
local HHttp = game:GetService("HttpService")
local HLighting = game:GetService("Lighting")
local HUIS = game:GetService("UserInputService")

local function guiRoot()
	return (gethui and gethui()) or game:GetService("CoreGui")
end

local function cleanupOld()
	if G.EstudantX and G.EstudantX ~= MultiHub then
		G.EstudantX.Alive = false
	end
	if type(G.EstudantXDisconnect) == "function" then
		pcall(G.EstudantXDisconnect)
		G.EstudantXDisconnect = nil
	end
	pcall(function()
		for _, gui in ipairs(guiRoot():GetChildren()) do
			if gui:IsA("ScreenGui") and (gui.Name == "EstudantXScreen" or gui.Name == "EstudantXFloat" or gui.Name == "EstudantXESP") then
				gui:Destroy()
			end
		end
	end)
end
cleanupOld()

pcall(function()
	if Open_Close and Open_Close.Parent then
		Open_Close.Parent.Name = "EstudantXFloat"
	end
end)

local function doRequest(options)
	local fn = (syn and syn.request) or (http and http.request) or http_request or _G.request
	if not fn then
		return nil
	end
	local ok, res = pcall(fn, options)
	if not ok or type(res) ~= "table" then
		return nil
	end
	return res.Body or res.body
end

function MultiHub.HttpGet(url)
	return request({ Url = url, Method = "GET" })
end

function MultiHub.HasHttp()
	local fn = (syn and syn.request) or (http and http.request) or http_request or request
	return type(fn) == "function"
end

function MultiHub.HasHttp()
	local fn = (syn and syn.request) or (http and http.request) or http_request or _G.request
	return type(fn) == "function"
end

function MultiHub.Notify(title, content)
	pcall(function()
		Speed_Library:SetNotification({
			Title = title,
			Description = "Estudant Project X",
			Content = content,
			Time = 0.4,
			Delay = 4,
		})
	end)
end

local function copyText(text)
	local ok = false
	if type(setclipboard) == "function" then
		ok = pcall(setclipboard, tostring(text))
	end
	if not ok and type(toclipboard) == "function" then
		ok = pcall(toclipboard, tostring(text))
	end
	return ok
end

local function rejoin()
	MultiHub.Notify("Server", "Rejoining current server")
	pcall(function()
		HTeleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, HPlayer)
	end)
end

local function serverHop()
	MultiHub.Notify("Server Hop", "Looking for a server...")
	local body = MultiHub.HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?limit=100&sortOrder=Desc")
	if not body then
		MultiHub.Notify("Server Hop", "Your executor blocked HTTP. Use Rejoin.")
		return
	end
	local ok, data = pcall(function()
		return HHttp:JSONDecode(body)
	end)
	if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
		MultiHub.Notify("Server Hop", "Failed to list servers")
		return
	end
	local jobs = {}
	for _, server in ipairs(data.data) do
		if type(server) == "table" and server.id and server.id ~= game.JobId and (server.playing or 0) < (server.maxPlayers or 0) then
			table.insert(jobs, server.id)
		end
	end
	if #jobs == 0 then
		MultiHub.Notify("Server Hop", "No free server found")
		return
	end
	pcall(function()
		HTeleport:TeleportToPlaceInstance(game.PlaceId, jobs[math.random(#jobs)], HPlayer)
	end)
end

local fullbrightOriginal
local function setFullbright(on)
	if on then
		if not fullbrightOriginal then
			fullbrightOriginal = {
				Brightness = HLighting.Brightness,
				Ambient = HLighting.Ambient,
				OutdoorAmbient = HLighting.OutdoorAmbient,
				FogEnd = HLighting.FogEnd,
			}
		end
		HLighting.Brightness = 2
		HLighting.Ambient = Color3.fromRGB(180, 180, 180)
		HLighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
		HLighting.FogEnd = 1000000
	elseif fullbrightOriginal then
		HLighting.Brightness = fullbrightOriginal.Brightness
		HLighting.Ambient = fullbrightOriginal.Ambient
		HLighting.OutdoorAmbient = fullbrightOriginal.OutdoorAmbient
		HLighting.FogEnd = fullbrightOriginal.FogEnd
		fullbrightOriginal = nil
	end
end

local Window = Speed_Library:CreateWindow({
	"Estudant Project X",
	"v" .. MultiHub.Version .. " • Multi Game",
	132,
	UDim2.fromOffset(570, 350),
})

local function findHubGui()
	local root = guiRoot()
	for _, gui in ipairs(root:GetChildren()) do
		if gui:IsA("ScreenGui") and gui:FindFirstChild("DropShadowHolder") then
			return gui
		end
	end
end

local hubGui = findHubGui()
if hubGui then
	hubGui.Name = "EstudantXScreen"
	local holder = hubGui.DropShadowHolder
	local wrapper = Instance.new("Frame")
	wrapper.Name = "EstudantXRoot"
	wrapper.BackgroundTransparency = 1
	wrapper.Size = UDim2.fromScale(1, 1)
	wrapper.Parent = hubGui
	local uiScale = Instance.new("UIScale")
	uiScale.Name = "EstudantXScale"
	uiScale.Parent = wrapper
	holder.Parent = wrapper
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)

	local function computeScale()
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local touch = HUIS.TouchEnabled and not HUIS.KeyboardEnabled
		local baseW, baseH = 570, 350
		local s
		if touch then
			s = math.min(vp.X * 0.94 / baseW, vp.Y * 0.84 / baseH)
		elseif vp.X < 700 then
			s = math.min(vp.X * 0.94 / baseW, 1)
		else
			s = 1
		end
		return math.clamp(s, 0.6, 2.4)
	end

	uiScale.Scale = computeScale()
	task.spawn(function()
		while hubGui.Parent do
			task.wait(1)
			pcall(function()
				uiScale.Scale = computeScale()
			end)
		end
	end)
end

local HomeTab = Window:CreateTab({ Name = "Home" })
local homeStatus = HomeTab:AddSection("Status", true)
local homeGamePara = homeStatus:AddParagraph({ Title = "Detected Game", Content = "Checking..." })
local homeProjectPara = homeStatus:AddParagraph({ Title = "Project", Content = "Estudant Project X • v" .. MultiHub.Version })
local homeList = HomeTab:AddSection("Supported Games", true)
local homeListPara = homeList:AddParagraph({ Title = "List", Content = "Loading..." })
local homeActions = HomeTab:AddSection("Quick Actions", true)
homeActions:AddButton({ Title = "Rejoin", Content = "Back to the same server", Callback = rejoin })
homeActions:AddButton({ Title = "Copy PlaceId", Content = "This game id", Callback = function()
	if copyText(game.PlaceId) then
		MultiHub.Notify("Copied", tostring(game.PlaceId))
	else
		MultiHub.Notify("PlaceId", tostring(game.PlaceId))
	end
end })

local UnivTab = Window:CreateTab({ Name = "Universal" })
local uniServer = UnivTab:AddSection("Server", true)
uniServer:AddButton({ Title = "Rejoin", Content = "Back to the same server", Callback = rejoin })
uniServer:AddButton({ Title = "Server Hop", Content = "Switch servers", Callback = serverHop })
uniServer:AddButton({ Title = "Copy JobId", Content = "Current server id", Callback = function()
	if copyText(game.JobId) then
		MultiHub.Notify("Copied", "JobId copied")
	else
		MultiHub.Notify("JobId", tostring(game.JobId))
	end
end })

local uniVisual = UnivTab:AddSection("Visual", true)
uniVisual:AddToggle({ Title = "Fullbright", Content = "Brighten the map", Default = false, Callback = setFullbright })
uniVisual:AddSlider({ Title = "FPS Cap", Content = "frame limit", Increment = 10, Min = 30, Max = 360, Default = 60, Callback = function(v)
	if type(setfpscap) == "function" then
		pcall(setfpscap, v)
	end
end })

local uniInfo = UnivTab:AddSection("Info", true)
uniInfo:AddParagraph({ Title = "PlaceId", Content = tostring(game.PlaceId) })
uniInfo:AddParagraph({ Title = "GameId", Content = tostring(game.GameId) })
uniInfo:AddParagraph({ Title = "Executor HTTP", Content = MultiHub.HasHttp() and "Available" or "Blocked" })

function MultiHub.CurrentDef()
	local byPlace = MultiHub.Games[tostring(game.PlaceId)]
	if byPlace then
		return byPlace
	end
	return MultiHub.Games["gid:" .. tostring(game.GameId)]
end

function MultiHub.IsCurrent(def)
	local pid = tostring(game.PlaceId)
	for _, id in ipairs(def.PlaceIds or {}) do
		if tostring(id) == pid then
			return true
		end
	end
	local gid = tostring(game.GameId)
	for _, id in ipairs(def.GameIds or {}) do
		if tostring(id) == gid then
			return true
		end
	end
	return false
end

function MultiHub.RefreshHome()
	pcall(function()
		local def = MultiHub.CurrentDef()
		if def then
			homeGamePara:Set({ Title = "Detected Game", Content = def.Name .. " • PlaceId " .. tostring(game.PlaceId) .. " • GameId " .. tostring(game.GameId) })
		else
			homeGamePara:Set({ Title = "Detected Game", Content = "Not registered • PlaceId " .. tostring(game.PlaceId) .. " • GameId " .. tostring(game.GameId) })
		end
		local names = {}
		for _, g in ipairs(MultiHub.GameList) do
			table.insert(names, "• " .. g.Name)
		end
		homeListPara:Set({ Title = "List", Content = #names > 0 and table.concat(names, "\n") or "No games registered yet" })
	end)
end

function MultiHub.RegisterGame(placeIds, def)
	if type(placeIds) == "number" then
		placeIds = { placeIds }
	end
	def = def or {}
	def.Name = def.Name or "Game"
	def.PlaceIds = placeIds
	def.GameIds = def.GameIds or {}
	for _, id in ipairs(placeIds) do
		MultiHub.Games[tostring(id)] = def
	end
	for _, id in ipairs(def.GameIds) do
		MultiHub.Games["gid:" .. tostring(id)] = def
	end
	table.insert(MultiHub.GameList, def)
	if MultiHub.IsCurrent(def) and not def.Tab then
		local tab = Window:CreateTab({ Name = def.Name })
		def.Tab = tab
		if def.Build then
			local ok, err = pcall(def.Build, tab, MultiHub)
			if not ok then
				warn("[EstudantX] " .. def.Name .. ": " .. tostring(err))
				MultiHub.Notify(def.Name, "Error: " .. tostring(err))
			end
		end
	end
	MultiHub.RefreshHome()
	return def
end

MultiHub.RefreshHome()

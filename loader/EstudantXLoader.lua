local G = (getgenv and getgenv()) or _G
local NAME = "Estudant Project X"
local VERSION = "1.0.0"
local RAW_URL = "https://gist.githubusercontent.com/artemizagomes26-eng/005498b83eb44d5524bf9147fba4d521/raw/EstudantX.lua"
local URL = G.EstudantXUrl or RAW_URL

local function pickRequest()
	if type(syn) == "table" and type(syn.request) == "function" then
		return function(options)
			return syn.request(options)
		end, "syn.request"
	end
	if type(http) == "table" and type(http.request) == "function" then
		return function(options)
			return http.request(options)
		end, "http.request"
	end
	if type(http_request) == "function" then
		return function(options)
			return http_request(options)
		end, "http_request"
	end
	if type(request) == "function" then
		return function(options)
			return request(options)
		end, "request"
	end
	return nil, nil
end

local function bodyOf(res)
	if type(res) == "string" then
		return res
	end
	if type(res) == "table" then
		return res.Body or res.body or res.Data or res.data
	end
	return nil
end

local function looksLikeSource(source)
	if type(source) ~= "string" or #source < 200 then
		return false
	end
	if source:find("<!DOCTYPE", 1, true) or source:find("<html", 1, true) then
		return false
	end
	if not source:find("MultiHub", 1, true) then
		return false
	end
	return true
end

local fetch, fetcher = pickRequest()
local source, usedName

if fetch then
	for attempt = 1, 3 do
		local ok, res = pcall(fetch, {
			Url = URL,
			url = URL,
			Method = "GET",
			method = "GET",
			Headers = {
				["User-Agent"] = "EstudantXLoader/" .. VERSION,
				["Accept"] = "text/plain",
			},
		})
		if ok then
			local body = bodyOf(res)
			if looksLikeSource(body) then
				source = body
				usedName = fetcher
				break
			end
		end
		if attempt < 3 then
			task.wait(0.6)
		end
	end
end

if not source and looksLikeSource(G.EstudantXSource) then
	source = G.EstudantXSource
	usedName = "cache"
end

if not source then
	G.EstudantXLoaded = false
	warn(NAME .. ": não consegui baixar o script. Verifique se o executor tem http_request com acesso à internet.")
	if type(setclipboard) == "function" then
		pcall(setclipboard, URL)
	end
	warn(NAME .. ": URL -> " .. URL)
	return
end

G.EstudantXSource = source
G.EstudantXUrl = URL
G.EstudantXForceReload = false

local chunk = loadstring(source)
if not chunk then
	local fn, err = load(source)
	if not fn then
		G.EstudantXLoaded = false
		warn(NAME .. ": erro de sintaxe no script: " .. tostring(err))
		return
	end
	chunk = fn
end

local ok, err = pcall(chunk)
if not ok then
	G.EstudantXLoaded = false
	warn(NAME .. ": erro ao executar: " .. tostring(err))
	return
end

G.EstudantXLoaded = true
print(NAME .. " v" .. VERSION .. " carregado via " .. tostring(usedName) .. " (" .. #source .. " bytes)")

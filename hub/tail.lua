function MultiHub.Finish()
	local about = Window:CreateTab({ Name = "About" })
	local info = about:AddSection("Estudant Project X", true)
	info:AddParagraph({ Title = "Version", Content = MultiHub.Version })
	info:AddParagraph({ Title = "UI", Content = "Speed Hub X 5.0.0" })
	info:AddParagraph({ Title = "Games", Content = "Dead Rails OLD" })
	local games = about:AddSection("Supported Games", true)
	for _, def in ipairs(MultiHub.GameList) do
		local ids = {}
		for _, id in ipairs(def.PlaceIds or {}) do
			table.insert(ids, tostring(id))
		end
		games:AddParagraph({ Title = def.Name, Content = "PlaceId " .. table.concat(ids, ", ") })
	end
	MultiHub.RefreshHome()
	local current = MultiHub.CurrentDef()
	if current then
		MultiHub.Notify("Estudant Project X", "Loaded in " .. current.Name)
	else
		MultiHub.Notify("Estudant Project X", "Not supported yet • PlaceId " .. tostring(game.PlaceId) .. " • GameId " .. tostring(game.GameId))
	end
end

MultiHub.Finish()

function MultiHub.Finish()
	local about = Window:CreateTab({ Name = "Sobre" })
	local info = about:AddSection("Estudant Project X", true)
	info:AddParagraph({ Title = "Versão", Content = MultiHub.Version })
	info:AddParagraph({ Title = "UI", Content = "Speed Hub X 5.0.0" })
	info:AddParagraph({ Title = "Jogos", Content = "Dead Rails OLD" })
	local games = about:AddSection("Jogos suportados", true)
	for _, def in ipairs(MultiHub.GameList) do
		local ids = {}
		for _, id in ipairs(def.PlaceIds or {}) do
			table.insert(ids, tostring(id))
		end
		games:AddParagraph({ Title = def.Name, Content = "PlaceId " .. table.concat(ids, ", ") })
	end
	MultiHub.RefreshHome()
	local current = MultiHub.Games[tostring(game.PlaceId)]
	if current then
		MultiHub.Notify("Estudant Project X", "Carregado em " .. current.Name)
	else
		MultiHub.Notify("Estudant Project X", "Jogo não suportado ainda")
	end
end

MultiHub.Finish()

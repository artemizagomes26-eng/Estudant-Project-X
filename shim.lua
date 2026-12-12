if not getgenv then
	function getgenv()
		return _G
	end
end

if not gethui then
	function gethui()
		return game:GetService("CoreGui")
	end
end

if not cloneref then
	function cloneref(instance)
		return instance
	end
end

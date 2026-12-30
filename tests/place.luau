local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")

assert(#process.args == 2, "Expected binary and XML place paths")
for _, path in process.args do
	local place = roblox.deserializePlace(fs.readFile(path))
	local server = place:GetService("ServerScriptService")
	for name, class in { Game = "Script", Score = "ModuleScript" } do
		local scriptObject = server:FindFirstChild(name)
		assert(scriptObject and scriptObject.ClassName == class, "Missing or wrong class: " .. name)
		local suffix = if class == "Script" then ".server.lua" else ".lua"
		assert(
			scriptObject.Source == fs.readFile("src/" .. name .. suffix),
			"Stale source: " .. name
		)
	end
	assert(#server:GetChildren() == 2, "Unexpected server content")
	print("PASS: " .. path)
end

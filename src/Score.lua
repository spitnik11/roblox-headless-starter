local Score = {}

function Score.collect(collected, token)
	if collected[token] then
		return false
	end
	collected[token] = true
	return true
end

return Score

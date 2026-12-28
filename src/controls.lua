local data = require("src.data")
local movements = require("src.movements")

-- Holding a key to move the paddle is handled in src/movements.lua
function love.keypressed(key)
	if key == "escape" then
		love.event.quit()
	elseif data.state == "start" or (data.state == "over" and data.wait == 0) then
		movements.start_match()
	end
end

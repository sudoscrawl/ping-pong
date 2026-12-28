require("src.controls")
require("src.movements")

local graphics = require("src.graphics")

function love.load()
	graphics.load()
end

function love.draw()
	graphics.draw()
end

require("src.controls")
require("src.movements")

local graphics = require("src.graphics")
local sounds = require("src.sounds")

function love.load()
	graphics.load()
	sounds.load()
end

function love.draw()
	graphics.draw()
end

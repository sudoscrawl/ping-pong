-- Everything drawn on screen. The textures are painted once, when the game opens.
local palette = require("src.palette")
local data = require("src.data")

local graphics = {}

local bounds = data.table
local table_width, table_height = bounds.right - bounds.left, bounds.bottom - bounds.top
local centre_x = (bounds.left + bounds.right) / 2
local images, fonts = {}, {}

local function set_color(color, alpha)
	local r, g, b = love.math.colorFromBytes(color)
	love.graphics.setColor(r, g, b, alpha or 1)
end

-- paint(x, y) returns a palette color, a brightness and an opacity
local function new_texture(width, height, paint)
	local image = love.image.newImageData(width, height)
	image:mapPixel(function(x, y)
		local color, light, alpha = paint(x, y)
		return math.min(1, color[1] / 255 * light),
			math.min(1, color[2] / 255 * light),
			math.min(1, color[3] / 255 * light),
			alpha or 1
	end)
	return love.graphics.newImage(image)
end

local function paint_floor(x, y)
	local plank = math.floor(y / 48)
	local seam = (x + plank * 379) % 620
	if y % 48 < 2 or seam < 2 then
		return palette.floor_gap, 1
	end
	local tone = love.math.noise(plank * 7.3, math.floor((x + plank * 379) / 620) * 3.1)
	local grain = love.math.noise(x * 0.008, y * 0.35, plank)
	return palette.floor, 0.78 + tone * 0.25 + grain * 0.2
end

local function paint_surface(x, y)
	local grain = love.math.noise(x * 0.015, y * 0.6) * 0.07
	local speckle = love.math.random() * 0.05
	local dx, dy = x / table_width - 0.5, y / table_height - 0.5
	return palette.surface, 1.06 + grain + speckle - (dx * dx + dy * dy) * 0.55
end

-- A bat seen from above, with its rubber on the right
local function paint_paddle(x, y)
	local width, height, corner = data.paddle.width, data.paddle.height, 6
	local dx = math.max(math.abs(x + 0.5 - width / 2) - width / 2 + corner, 0)
	local dy = math.max(math.abs(y + 0.5 - height / 2) - height / 2 + corner, 0)
	local alpha = math.max(0, math.min(1, corner + 0.5 - math.sqrt(dx * dx + dy * dy)))
	if x >= 14 then
		return palette.rubber, y % 4 < 2 and 1.08 or 0.92, alpha
	elseif x >= 12 then
		return palette.sponge, 1, alpha
	end
	local ply = x % 4 == 3 and 0.72 or 1
	return palette.wood, ply * (0.88 + love.math.noise(x * 0.9, y * 0.06) * 0.24), alpha
end

local function paint_shadow(x, y)
	local distance = math.sqrt((x - 31.5) ^ 2 + (y - 31.5) ^ 2) / 32
	return { 0, 0, 0 }, 1, math.max(0, 1 - distance) ^ 1.3 * 0.75
end

-- Half the trophy's width at a height, from the rim down to the foot
local function trophy_profile(y)
	if y < 10 then
		return 66
	elseif y < 110 then
		return 60 * math.sqrt(1 - ((y - 10) / 104) ^ 2.6)
	elseif y < 150 then
		return 9 + 5 * math.cos((y - 110) / 40 * 2 * math.pi)
	elseif y < 170 then
		return 14 + (y - 150) * 1.5
	end
	return 54
end

local function paint_trophy(x, y)
	local half = trophy_profile(y)
	local across = (x + 0.5 - 70) / half
	local alpha = math.max(0, math.min(1, half - math.abs(x + 0.5 - 70) + 0.5))
	if y >= 170 then
		return palette.plinth, 1.15 - math.abs(across) * 0.4, alpha
	end
	-- Rounded metal: a bright streak on the left, dark towards both sides
	local light = 1.08 - across * across * 0.55 + math.exp(-((across + 0.4) ^ 2) * 28) * 0.3
	return palette.gold, y < 10 and light * 1.12 or light, alpha
end

function graphics.load()
	images.floor = new_texture(love.graphics.getWidth(), love.graphics.getHeight(), paint_floor)
	images.surface = new_texture(table_width, table_height, paint_surface)
	images.paddle = new_texture(data.paddle.width, data.paddle.height, paint_paddle)
	images.shadow = new_texture(64, 64, paint_shadow)
	images.trophy = new_texture(140, 200, paint_trophy)

	fonts.score = love.graphics.newFont(64)
	fonts.title = love.graphics.newFont(56)
	fonts.prompt = love.graphics.newFont(26)
end

local function print_centred(text, font, x, y)
	love.graphics.setFont(font)
	x = math.floor(x - font:getWidth(text) / 2)
	love.graphics.setColor(0, 0, 0, 0.45)
	love.graphics.print(text, x + 2, y + 3)
	set_color(palette.text)
	love.graphics.print(text, x, y)
end

local function draw_table()
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(images.floor)

	love.graphics.setColor(0, 0, 0, 0.35)
	love.graphics.rectangle("fill", bounds.left + 4, bounds.top + 8, table_width + 6, table_height + 6, 6)
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(images.surface, bounds.left, bounds.top)

	set_color(palette.line, 0.95)
	love.graphics.setLineWidth(6)
	love.graphics.rectangle("line", bounds.left + 3, bounds.top + 3, table_width - 6, table_height - 6)
end

local function draw_net()
	local top, bottom = bounds.top - 10, bounds.bottom + 10
	love.graphics.setColor(0, 0, 0, 0.25)
	love.graphics.rectangle("fill", centre_x + 2, top + 4, 12, bottom - top)

	set_color(palette.net, 0.35)
	love.graphics.rectangle("fill", centre_x - 6, top, 12, bottom - top)
	set_color(palette.net, 0.8)
	love.graphics.setLineWidth(1)
	for y = top, bottom - 12, 12 do
		love.graphics.line(centre_x - 6, y, centre_x + 6, y + 12)
		love.graphics.line(centre_x + 6, y, centre_x - 6, y + 12)
	end
	set_color(palette.line)
	love.graphics.rectangle("fill", centre_x - 7, top, 3, bottom - top)
	love.graphics.rectangle("fill", centre_x + 4, top, 3, bottom - top)
	set_color(palette.floor_gap)
	love.graphics.rectangle("fill", centre_x - 9, top - 4, 18, 8, 3)
	love.graphics.rectangle("fill", centre_x - 9, bottom - 4, 18, 8, 3)
end

local function draw_paddle(x, y, facing)
	local width, height = data.paddle.width, data.paddle.height
	love.graphics.setColor(0, 0, 0, 0.3)
	love.graphics.rectangle("fill", x + 4, y + 6, width, height, 6)
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(images.paddle, x + width / 2, y, 0, facing, 1, width / 2, 0)
end

local function draw_ball()
	local x, y = data.cords.posX.ball, data.cords.posY.ball
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(images.shadow, x + 7, y + 10, 0, 0.55, 0.55, 32, 32)
	set_color(palette.ball)
	love.graphics.circle("fill", x, y, data.radius)
	love.graphics.setColor(0, 0, 0, 0.1)
	love.graphics.setLineWidth(1.5)
	love.graphics.circle("line", x, y, data.radius - 0.75)
end

local function draw_trophy(x, y)
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(images.shadow, x, y + 200, 0, 3, 0.7, 32, 32)
	-- The handles go behind the cup
	for _, side in ipairs({ -1, 1 }) do
		set_color(palette.plinth)
		love.graphics.setLineWidth(13)
		love.graphics.ellipse("line", x + side * 60, y + 46, 26, 30)
		set_color(palette.gold)
		love.graphics.setLineWidth(9)
		love.graphics.ellipse("line", x + side * 60, y + 46, 26, 30)
	end
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(images.trophy, x - 70, y)
end

local function draw_end_screen()
	love.graphics.setColor(0, 0, 0, 0.62)
	love.graphics.rectangle("fill", 0, 0, love.graphics.getDimensions())

	local won = data.scores.player > data.scores.opponent
	if won then
		draw_trophy(centre_x, 170)
	end
	print_centred(won and "You win!" or "So close!", fonts.title, centre_x, won and 400 or 290)
	print_centred(data.scores.player .. "   " .. data.scores.opponent, fonts.score, centre_x, won and 475 or 370)
	print_centred("Press any key to play again", fonts.prompt, centre_x, won and 590 or 490)
end

function graphics.draw()
	draw_table()
	draw_net()
	draw_paddle(data.cords.posX.player, data.cords.posY.player, 1)
	draw_paddle(data.cords.posX.opponent, data.cords.posY.opponent, -1)

	if data.state == "over" then
		draw_end_screen()
		return
	end

	draw_ball()
	print_centred(tostring(data.scores.player), fonts.score, centre_x - 70, 6)
	print_centred(tostring(data.scores.opponent), fonts.score, centre_x + 70, 6)
	if data.state == "start" then
		love.graphics.setColor(0, 0, 0, 0.55)
		love.graphics.rectangle("fill", centre_x - 200, 500, 400, 64, 32)
		print_centred("Press any key to start", fonts.prompt, centre_x, 516)
	end
end

return graphics

-- Plays the rules without a window. Run with: make test
local held = {}
love = {
	math = {
		random = math.random,
	},
	keyboard = {
		isDown = function(...)
			for _, key in ipairs({ ... }) do
				if held[key] then
					return true
				end
			end
			return false
		end,
	},
	event = { quit = function() end },
}
math.randomseed(7)

local played = {}
require("src.sounds").play = function(name)
	played[name] = true
end

local data = require("src.data")
require("src.controls")

local function run(seconds, before_step)
	for _ = 1, math.floor(seconds * 60 + 0.5) do
		if before_step then
			before_step()
		end
		love.update(1 / 60)
	end
end

-- The ball stays still until a key is pressed, and escape is not "any key"
run(2)
love.keypressed("escape")
assert(data.state == "start" and data.cords.posX.ball == 512)
love.keypressed("space")
assert(data.state == "serve")

-- Holding down stops with the whole paddle on the table; both keys cancel out
held.down = true
run(1.8)
assert(data.cords.posY.player == data.table.bottom - data.paddle.height)
held.up = true
run(0.05)
assert(data.cords.posY.player == data.table.bottom - data.paddle.height)
held = {}

-- A miss scores for the opponent and the next serve follows by itself
love.keypressed("space")
data.cords.posY.player = data.table.top
data.state, data.wait = "rally", 0
data.cords.posX.ball, data.cords.posY.ball = 200, 600
data.velocity.SpdX.ball, data.velocity.SpdY.ball = -450, 0
local before = data.scores.opponent
run(1)
assert(data.scores.opponent == before + 1 and data.state == "serve")
assert(data.velocity.SpdX.ball < 0, "the serve heads for whoever lost the point")

-- The final point ends the match, and early keys do not skip the end screen
data.scores.player = data.winning_score - 1
data.state = "rally"
data.cords.posX.ball, data.velocity.SpdX.ball = data.table.right + 29, 450
run(0.1)
assert(data.state == "over" and data.scores.player == data.winning_score)
love.keypressed("space")
assert(data.state == "over")
run(1.1)
love.keypressed("space")
assert(data.state == "serve" and data.scores.player == 0 and data.scores.opponent == 0 and data.played == 0)

-- Someone who gets every ball back always wins, even against the sharpest opponent
local top_boost = 0
for _ = 1, 50 do
	data.state, data.wait = "over", 0
	love.keypressed("space")
	data.played = data.opponent.sharpen_time
	run(600, function()
		if data.state ~= "over" then
			data.cords.posY.player =
				math.max(data.table.top, math.min(data.table.bottom - 100, data.cords.posY.ball - 40))
			top_boost = math.max(
				top_boost,
				math.sqrt(data.velocity.SpdX.ball ^ 2 + data.velocity.SpdY.ball ^ 2) / data.velocity.serve
			)
		end
	end)
	assert(data.state == "over" and data.scores.player == 5 and data.scores.opponent == 0)
end
assert(top_boost <= data.velocity.max_boost + 1e-9)

-- Holding one key for a whole match almost never wins
local parked_wins = 0
for _ = 1, 200 do
	data.state, data.wait = "over", 0
	love.keypressed("space")
	held.down = true
	while data.state ~= "over" do
		run(1)
	end
	if data.scores.player == data.winning_score then
		parked_wins = parked_wins + 1
	end
end
assert(parked_wins <= 10, parked_wins .. " of 200 parked matches won")

for _, name in ipairs({ "paddle", "wall", "point", "win", "loss" }) do
	assert(played[name], name .. " was never played")
end

print("ok")

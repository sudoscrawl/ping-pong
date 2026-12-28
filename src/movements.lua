local data = require("src.data")
local sounds = require("src.sounds")

local movements = {}

local cords, velocity, bounds = data.cords, data.velocity, data.table
local centre_y = (bounds.top + bounds.bottom) / 2
local lowest_paddle = bounds.bottom - data.paddle.height

local function clamp(value, low, high)
	return math.max(low, math.min(high, value))
end

-- Current opponent setting, between its slow and sharp values
local function sharpened(name)
	local progress = math.min(data.played / data.opponent.sharpen_time, 1)
	local slow, sharp = data.opponent.slow[name], data.opponent.sharp[name]
	return slow + (sharp - slow) * progress
end

local function pick_aim_error()
	data.opponent.aim_error = (love.math.random() * 2 - 1) * sharpened("error")
end

-- Where the ball will meet the opponent's paddle, bounces included
local function calculate_final_position()
	local top = bounds.top + data.radius
	local height = bounds.bottom - data.radius - top
	local travel_time = (cords.posX.opponent - data.radius - cords.posX.ball) / velocity.SpdX.ball
	local final_y = (cords.posY.ball - top + velocity.SpdY.ball * travel_time) % (2 * height)
	if final_y > height then
		final_y = 2 * height - final_y
	end
	return top + final_y
end

-- direction is -1 towards the player and 1 towards the opponent
local function prepare_serve(direction)
	data.state = "serve"
	data.wait = 1
	cords.posX.ball = (bounds.left + bounds.right) / 2
	cords.posY.ball = centre_y
	-- A varied angle, so parking the paddle in one spot cannot return every serve
	local slope = velocity.serve_slope
	local angle = math.atan(slope.flat + love.math.random() * (slope.steep - slope.flat))
	velocity.SpdX.ball = velocity.serve * math.cos(angle) * direction
	velocity.SpdY.ball = velocity.serve * math.sin(angle) * (love.math.random(2) == 1 and 1 or -1)
	pick_aim_error()
end

function movements.start_match()
	data.scores.player = 0
	data.scores.opponent = 0
	data.played = 0
	cords.posY.player = centre_y - data.paddle.height / 2
	cords.posY.opponent = cords.posY.player
	prepare_serve(-1)
end

local function score(winner)
	data.scores[winner] = data.scores[winner] + 1
	if data.scores[winner] == data.winning_score then
		data.state = "over"
		data.wait = 1
		sounds.play(winner == "player" and "win" or "loss")
	else
		sounds.play("point")
		prepare_serve(winner == "player" and 1 or -1)
	end
end

local function hits_paddle(side)
	local offset = cords.posY.ball - cords.posY[side]
	return offset >= -data.radius and offset <= data.paddle.height + data.radius
end

-- The top half of a paddle sends the ball up, the bottom half down
local function bounce_off_paddle(side)
	sounds.play("paddle")

	local speed = math.sqrt(velocity.SpdX.ball ^ 2 + velocity.SpdY.ball ^ 2)
	local boost = math.min(velocity.hit_boost, velocity.serve * velocity.max_boost / speed)
	local upwards = cords.posY.ball < cords.posY[side] + data.paddle.height / 2

	velocity.SpdX.ball = -velocity.SpdX.ball * boost
	velocity.SpdY.ball = math.abs(velocity.SpdY.ball) * boost * (upwards and -1 or 1)
end

local function move_ball(dt)
	local previous_x = cords.posX.ball
	cords.posX.ball = previous_x + velocity.SpdX.ball * dt
	cords.posY.ball = cords.posY.ball + velocity.SpdY.ball * dt

	-- Horizontal Wall Collisions
	local top, bottom = bounds.top + data.radius, bounds.bottom - data.radius
	if cords.posY.ball < top or cords.posY.ball > bottom then
		cords.posY.ball = clamp(cords.posY.ball, top, bottom)
		velocity.SpdY.ball = -velocity.SpdY.ball
		sounds.play("wall")
	end

	-- Paddle Collisions: only as the ball crosses the front of a paddle
	local player_front = cords.posX.player + data.paddle.width + data.radius
	local opponent_front = cords.posX.opponent - data.radius
	if previous_x > player_front and cords.posX.ball <= player_front and hits_paddle("player") then
		cords.posX.ball = player_front
		bounce_off_paddle("player")
		pick_aim_error()
	elseif previous_x < opponent_front and cords.posX.ball >= opponent_front and hits_paddle("opponent") then
		cords.posX.ball = opponent_front
		bounce_off_paddle("opponent")
	end

	-- Points: the ball has left the table
	if cords.posX.ball < bounds.left - 30 then
		score("opponent")
	elseif cords.posX.ball > bounds.right + 30 then
		score("player")
	end
end

local function move_player(dt)
	local direction = 0
	if love.keyboard.isDown("up", "w") then
		direction = direction - 1
	end
	if love.keyboard.isDown("down", "s") then
		direction = direction + 1
	end
	cords.posY.player = clamp(cords.posY.player + direction * velocity.SpdY.player * dt, bounds.top, lowest_paddle)
end

local function move_opponent(dt)
	-- Drift back to the centre unless the ball is coming
	local target_y, speed = centre_y, 150
	if data.state == "rally" and velocity.SpdX.ball > 0 then
		-- Once the ball is past the paddle, there is nothing left to chase
		if cords.posX.ball >= cords.posX.opponent - data.radius then
			return
		end
		target_y = calculate_final_position() + data.opponent.aim_error
		speed = sharpened("speed")
	end
	target_y = clamp(target_y - data.paddle.height / 2, bounds.top, lowest_paddle)

	local step = speed * dt
	cords.posY.opponent = cords.posY.opponent + clamp(target_y - cords.posY.opponent, -step, step)
end

function love.update(dt)
	-- A long pause, such as dragging the window, must not fling the ball
	dt = math.min(dt, 1 / 30)
	data.wait = math.max(0, data.wait - dt)

	if data.state == "start" or data.state == "over" then
		return
	end

	move_player(dt)
	move_opponent(dt)

	if data.state == "rally" then
		data.played = data.played + dt
		move_ball(dt)
	elseif data.wait == 0 then
		data.state = "rally"
	end
end

return movements

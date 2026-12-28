local data = {
	-- "start", "serve", "rally" or "over"
	state = "start",
	-- Seconds left before the serve, or before the end screen accepts keys
	wait = 0,
	-- Seconds of rally in this match, which sharpen the opponent
	played = 0,

	table = { left = 48, right = 976, top = 96, bottom = 744 },
	paddle = { width = 20, height = 100 },
	radius = 12,
	winning_score = 5,

	cords = {
		posY = {
			player = 370,
			opponent = 370,
			ball = 420,
		},
		posX = {
			player = 56,
			opponent = 948,
			ball = 512,
		},
	},

	scores = {
		player = 0,
		opponent = 0,
	},

	velocity = {
		SpdX = {
			ball = 0,
		},
		SpdY = {
			ball = 0,
			player = 520,
		},
		serve = 600,
		serve_slope = { flat = 0.25, steep = 0.6 },
		hit_boost = 1.05,
		max_boost = 1.5,
	},

	-- The opponent goes from "slow" to "sharp" over sharpen_time seconds of rally.
	-- error is how far off it may aim. It misses beyond 62 (half a paddle plus the
	-- ball), so keep the sharp error above that or it becomes unbeatable.
	opponent = {
		sharpen_time = 120,
		slow = { speed = 220, error = 110 },
		sharp = { speed = 460, error = 78 },
		aim_error = 0,
	},
}
return data

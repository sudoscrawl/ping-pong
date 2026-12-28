function love.conf(t)
	-- Setting the frame size
	t.window.width = 1024
	t.window.height = 768

	-- Smoothing the edges of round shapes
	t.window.msaa = 4

	-- Naming the game
	t.window.title = "Ping Pong"

	-- Disabling modules
	t.modules.joystick = false
end

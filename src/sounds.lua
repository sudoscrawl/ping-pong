-- Every sound is made here when the game opens, so there are no audio files
local sounds = {}

local rate = 44100
local sources = {}

-- notes are { frequency, start, length }; noise adds the click of a hit
local function new_sound(notes, volume, noise)
	local last = notes[#notes]
	local samples = love.sound.newSoundData(math.floor((last[2] + last[3]) * rate), rate, 16, 1)
	for i = 0, samples:getSampleCount() - 1 do
		local value = 0
		for _, note in ipairs(notes) do
			local time = i / rate - note[2]
			if time >= 0 and time < note[3] then
				local fade = math.min(time * 1000, 1) * (1 - time / note[3]) ^ 3
				local wave = math.sin(2 * math.pi * note[1] * time)
				value = value + (wave + (love.math.random() * 2 - 1) * noise) * fade
			end
		end
		samples:setSample(i, math.max(-1, math.min(1, value * volume)))
	end
	return love.audio.newSource(samples)
end

function sounds.load()
	sources.paddle = new_sound({ { 1150, 0, 0.09 } }, 0.5, 0.5)
	sources.wall = new_sound({ { 480, 0, 0.08 } }, 0.35, 0.15)
	sources.point = new_sound({ { 660, 0, 0.15 }, { 880, 0.1, 0.25 } }, 0.35, 0)
	sources.win = new_sound({ { 523, 0, 0.3 }, { 659, 0.13, 0.3 }, { 784, 0.26, 0.3 }, { 1047, 0.39, 0.9 } }, 0.4, 0)
	sources.loss = new_sound({ { 392, 0, 0.35 }, { 330, 0.2, 0.35 }, { 262, 0.4, 0.7 } }, 0.4, 0)
end

function sounds.play(name)
	sources[name]:stop()
	sources[name]:play()
end

return sounds

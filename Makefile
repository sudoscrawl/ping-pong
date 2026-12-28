run:
	love .

test:
	lua tests/match.lua

format:
	stylua main.lua conf.lua src/
	@echo "Formatted all the files"

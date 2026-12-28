# A full match

Turns the endless-until-you-miss rally into a complete match against the
computer, for my little brother: start, score, win, replay.

## Behavior

- **Start:** the table, both paddles and a still ball, with "Press any key to start".
- **Controls:** hold Up or W to glide up, Down or S to glide down. The paddle
  stops on release. J and K no longer do anything.
- **Serve:** the ball waits 1 second in the centre, then heads for the player. Later
  serves head for whoever lost the last point.
- **Rally:** hitting with the top half of the paddle sends the ball up, the bottom
  half down, as today. Each paddle hit speeds the ball up by 5%, up to 1.5x its
  serve speed. Each serve resets it.
- **Points:** a miss gives the other side 1 point. Both scores stay large at the top,
  e.g. `3   2`. First to 5 wins.
- **Sharpening:** the opponent starts slow and inaccurate, and improves steadily over
  the first 2 minutes of play, whatever the score. It then stays level and still
  misses sometimes. Waiting for a serve doesn't count. Each match starts over.
- **Win:** a gold trophy, "You win!", the final score and "Press any key to play again".
- **Loss:** the same screen without the trophy, saying "So close!".
- **Sounds:** different short sounds for a paddle hit, wall bounce, point, win and loss.
- **Look:** a real table from above: painted green surface with a light grain, white
  edge lines, a net across the middle, wooden paddles with red rubber, and a white
  ball with a soft shadow.

## Edge cases

- Up and Down held together: the paddle stays still.
- Paddle at an edge: it stops with its whole length on the table.
- Keys pressed in the first second of the end screen are ignored, so holding a key
  on the last point doesn't skip the trophy.
- Escape quits from any screen and never counts as "any key".

## Not included

- Difficulty modes, settings or other menu items: he just plays.
- Mouse, two players, music, saved scores: not needed for one good match.

## Done when

- [ ] Opening the game shows the start text, and the ball stays still until a key is pressed.
- [ ] Holding Down glides the paddle to the bottom edge, where all of it stays visible.
- [ ] Missing the ball adds 1 to the opponent's score, and a new serve follows without a key press.
- [ ] Reaching 5 points shows the trophy, and a key press after 1 second starts a match at 0-0.
- [ ] Losing 5 points shows "So close!" and no trophy.
- [ ] A paddle hit, wall bounce, point, win and loss each play a different sound.
- [ ] My brother wins at least 1 of his first 5 matches.

## Assumptions

- First to 5, with no need to lead by 2.
- Sharpening peaks at 2 minutes and resets every match.
- The table is green, and the window keeps its current size.

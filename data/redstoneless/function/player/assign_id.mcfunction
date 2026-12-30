# Redstone-less | player/assign_id
# Context: as a player with no number yet (rl.pid does not match 1..).
# Gives the player the next free number. Numbers start at 1 and are never reused.

# #next holds the last number that was given out. core/load creates it.
scoreboard players add #next rl.pid 1
scoreboard players operation @s rl.pid = #next rl.pid

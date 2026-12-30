# Redstone-less | core/load
# Runs when the data pack loads and on every /reload.
# This function must be safe to run many times.

# rl.init: score 1 means the player's entry in redstoneless:players is ready.
# rl.pid : the player's stable number (storage key in redstoneless:players).
#          A player without a score of 1 or more has no number yet.
scoreboard objectives add rl.init dummy
scoreboard objectives add rl.pid dummy

# redstoneless: trigger objective for /trigger redstoneless (all players).
# core/tick enables it for every player, so it is ready after join and /reload.
scoreboard objectives add redstoneless trigger

# #next rl.pid = last number given to a player. Create it at 0 if missing.
scoreboard players add #next rl.pid 0

# Create the world storage on first load. Never overwrite existing data.
function redstoneless:core/world/init

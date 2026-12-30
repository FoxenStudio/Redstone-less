# Redstone-less | core/tick
# Runs at the start of every tick.

# Per-player state: create the entry for a player that does not have it yet.
# This runs as the player, so every command uses that player's own context.
execute as @a unless score @s rl.init matches 1 run function redstoneless:player/init

# --- Gameplay hooks for Phase 1 and later go below this line. ---
# Keep this order stable:
#   1. player input handling
#   2. connection evaluation
#   3. visualisation

# 1) Player input: /trigger redstoneless
# Enable the trigger for every player each tick, so it is ready after a join
# and after /reload. Then handle players who used it.
scoreboard players enable @a redstoneless
execute as @a[scores={redstoneless=1..}] run function redstoneless:core/trigger

# Redstone-less | player/init
# Context: as the player who needs a player state entry.
# Called from redstoneless:core/tick, once per player.

# 1) Give the player a stable number on first init. The score is stored by the
#    game with the player's UUID, so the number stays the same after a logout.
#    "unless ... matches 1.." is true for a player with no score yet.
execute unless score @s rl.pid matches 1.. run function redstoneless:player/assign_id

# 2) Put that number into the call-local scratch space for the macro function.
#    The scratch value is written again right before every use, so two players
#    can never read each other's value.
execute store result storage redstoneless:tmp player.id int 1 run scoreboard players get @s rl.pid

# 3) Create the player's storage entry with a macro function, because the
#    storage key comes from the player's score.
function redstoneless:player/init_with_id with storage redstoneless:tmp player

# 4) Remove the scratch value when it is no longer needed.
data remove storage redstoneless:tmp player

# 5) Mark the player as ready. No init runs again until the score is reset.
scoreboard players set @s rl.init 1

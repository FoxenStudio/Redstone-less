# Redstone-less | core/trigger
# Context: as the player who ran /trigger redstoneless.
# Runs the main command, then makes the trigger ready for the next use.

scoreboard players set @s redstoneless 0
scoreboard players enable @s redstoneless
function redstoneless:command

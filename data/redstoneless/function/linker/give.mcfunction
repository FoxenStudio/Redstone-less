# Redstone-less | linker/give
# Gives the running player a Redstone-less Linker.
# Context: as the player (called from redstoneless:command) or the console.
#
# The Linker is a Blaze Rod with a custom_data marker. The pack never finds a
# Linker by its name. See docs/LIMITATIONS.md, section 1.

# No player to give the item to (console or command block).
execute unless entity @s[type=player] run tellraw @a [{"text":"[Redstone-less] Run this command as a player: ","color":"gray"},{"text":"/trigger redstoneless","color":"white"}]

# A player can use the command.
execute if entity @s[type=player] run function redstoneless:linker/give_to_player

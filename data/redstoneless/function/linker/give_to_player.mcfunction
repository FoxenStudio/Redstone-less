# Redstone-less | linker/give_to_player
# Context: as a player. Gives one Linker, or says that the player has one.
#
# Check by custom data, not by name. Check the main inventory and the offhand.
# One Linker is enough, so the player never gets a second one by mistake.

execute if items entity @s container.* *[minecraft:custom_data~{redstoneless:{linker:1b}}] run function redstoneless:linker/already_has
execute unless items entity @s container.* *[minecraft:custom_data~{redstoneless:{linker:1b}}] run function redstoneless:linker/check_offhand

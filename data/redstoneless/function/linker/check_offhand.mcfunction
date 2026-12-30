# Redstone-less | linker/check_offhand
# Context: as a player with no Linker in the main inventory.
# Checks the offhand for a Linker. Gives one only when the offhand is empty of Linkers.

execute if items entity @s weapon.offhand *[minecraft:custom_data~{redstoneless:{linker:1b}}] run function redstoneless:linker/already_has
execute unless items entity @s weapon.offhand *[minecraft:custom_data~{redstoneless:{linker:1b}}] run function redstoneless:linker/give_new

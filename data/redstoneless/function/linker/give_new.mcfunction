# Redstone-less | linker/give_new
# Context: as a player with no Linker in the inventory or the offhand.
#
# Item parts:
#   minecraft:blaze_rod                     base item (vanilla has no Linker item ID)
#   minecraft:custom_data                   marker: redstoneless.linker = 1b
#   minecraft:item_name                     display name: Redstone-less Linker (gold, no italic)
#   minecraft:enchantment_glint_override    glint is always on, with no real enchantment
#
# Every test for a Linker reads the custom_data marker, never the item name.

give @s minecraft:blaze_rod[minecraft:custom_data={redstoneless:{linker:1b}},minecraft:item_name={text:"Redstone-less Linker",italic:false,color:"gold"},minecraft:enchantment_glint_override=true] 1

tellraw @s [{"text":"[Redstone-less] You received the ","color":"gray"},{"text":"Redstone-less Linker","color":"gold"},{"text":".","color":"gray"}]

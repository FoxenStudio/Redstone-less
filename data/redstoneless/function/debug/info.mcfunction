# Redstone-less | debug/info
# Prints the state of the data pack infrastructure. For operators.
# Run: /function redstoneless:debug/info

scoreboard objectives add rl.debug dummy

# Read the values into scores. Reset first: "data get" can fail on empty data.
scoreboard players set #schema rl.debug 0
scoreboard players set #next rl.debug 0
scoreboard players set #connections rl.debug 0
scoreboard players set #players rl.debug 0

execute if data storage redstoneless:world schema run execute store result score #schema rl.debug run data get storage redstoneless:world schema
execute if data storage redstoneless:world next_connection_id run execute store result score #next rl.debug run data get storage redstoneless:world next_connection_id
execute if data storage redstoneless:world connections run execute store result score #connections rl.debug run data get storage redstoneless:world connections
execute if data storage redstoneless:players players run execute store result score #players rl.debug run data get storage redstoneless:players players

tellraw @s [{"text":"[Redstone-less] Infrastructure (Phase 0, Linker from Phase 1)","color":"red","bold":true}]
tellraw @s [{"text":"World storage: schema ","color":"gray"},{"score":{"name":"#schema","objective":"rl.debug"},"color":"white"},{"text":", next connection ID ","color":"gray"},{"score":{"name":"#next","objective":"rl.debug"},"color":"white"},{"text":", connections ","color":"gray"},{"score":{"name":"#connections","objective":"rl.debug"},"color":"white"}]
tellraw @s [{"text":"Player states: ","color":"gray"},{"score":{"name":"#players","objective":"rl.debug"},"color":"white"}]
tellraw @s [{"text":"Linker: run /function redstoneless:command as a player, or /trigger redstoneless.","color":"gray"}]

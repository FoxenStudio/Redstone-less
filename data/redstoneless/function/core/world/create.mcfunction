# Redstone-less | core/world/create
# Writes the first version of the world storage. Runs only when it is missing.
#
# World storage layout, schema 1 (storage redstoneless:world):
#   schema             int   layout version, used by the migration chain
#   next_connection_id int   next free connection ID (IDs start at 1)
#   connections        list  connection records (added in Phase 2)
#
# "data merge storage" writes to the root of the storage. In Minecraft 26.4.1
# the target path of "data modify storage" is required, so root writes use merge.
data merge storage redstoneless:world {schema:1, next_connection_id:1, connections:[]}

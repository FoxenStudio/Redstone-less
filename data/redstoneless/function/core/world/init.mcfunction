# Redstone-less | core/world/init
# Makes sure both persistent storages exist. Safe to run many times.

# World data: connections and the ID counter (shared by all players).
# Runs only when the storage has no schema field.
execute unless data storage redstoneless:world schema run function redstoneless:core/world/create

# Player data: root compound {schema, players}. Runs only when it is missing.
execute unless data storage redstoneless:players schema run data merge storage redstoneless:players {schema:1, players:{}}

# --- Schema migrations ---
# The storages have a "schema" field. When a layout changes, add a new function
# for each step and call the steps here, oldest first. Example:
#   execute if data storage redstoneless:world {schema:1} run function redstoneless:core/world/migrate/world_1_to_2

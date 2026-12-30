# Redstone-less | player/init_with_id
# Macro function. Macro source: storage redstoneless:tmp, path player.
#   $(id) = the player's number (int, from score rl.pid)

# Player storage layout, schema 1:
#   storage redstoneless:players        root compound
#     schema  int                       layout version
#     players compound, key = player number
#       selected : 0b, or the current Linker selection (Phase 2)
#       shown    : list of connection IDs this player visualises (Phase 4)
#
# The entry is created once. An existing entry is never overwritten.
$execute unless data storage redstoneless:players players.$(id) run data modify storage redstoneless:players players.$(id) set value {selected:0b, shown:[]}

# Technical limitations

This page lists what a vanilla data pack can and cannot do for Redstone-less, and how the project handles each limit. Nothing here is silently replaced by a different mechanic. If a change to the request is needed, it is written down here first.

## 1. A data pack cannot register new item IDs

There is no `redstoneless:linker` item in the Minecraft item registry. A data pack cannot add one.

**Done in Phase 1:** the Linker is `minecraft:blaze_rod` with these item components:

- `minecraft:custom_data={redstoneless:{linker:1b}}`: the Linker marker.
- `minecraft:item_name={text:"Redstone-less Linker",italic:false,color:"gold"}`: the display name.
- `minecraft:enchantment_glint_override=true`: the always-on glint, with no real enchantment.

Every check of the Linker reads the custom data, not the item name. A normal Blaze Rod has no marker, so it never works as a Linker.

## 2. A data pack cannot register new commands

Minecraft has no data pack feature that adds a new command name. `/redstoneless`, `/redstoneless list` and `/redstoneless remove` cannot exist as real commands.

**Plan:** each command becomes a function entry point or a trigger:

| Requested command | Form | Who can run it | Status |
| --- | --- | --- | --- |
| `/redstoneless` | `/trigger redstoneless` or `/function redstoneless:command` | All players (trigger), operators (function) | Done in Phase 1 |
| `/redstoneless list` | Function and trigger form set in Phase 3 | Same | Not started |
| `/redstoneless remove` | Function and trigger form set in Phase 3 | Same | Not started |

`/trigger redstoneless` needs a scoreboard objective. `core/load` creates the trigger objective `redstoneless`, and `core/tick` enables it for every player, so no setup command is needed. Phase 3 fixes the names for `list` and `remove` and updates the README and this page.

## 3. Particles are not private

Particles are sent to every player near the particle position. Show/Hide state is per player: clicking Show for player A does not change player B's `shown` list. But if player B stands nearby and looks at the same blocks, player B also sees the particles that player A turned on.

**Plan:** each player's `shown` list is separate and their Show/Hide buttons only change their own list. The limit that other players nearby can see the same particles stays, and is documented for players.

## 4. Blocks react only while their chunk is loaded and the tick function runs

The data pack evaluates connections in its tick function. A lever in an unloaded chunk does not send a signal, and a lamp in an unloaded chunk does not update. Vanilla redstone behaves the same way for unloaded chunks. Connections themselves stay in storage and work again when the chunks load.

## 5. The data pack cannot read a right-click directly as "used Linker on block X"

The Linker interaction is built from vanilla triggers, for example the `minecraft:used` statistics criterion (right-click with a Blaze Rod) or the `minecraft:item_used_on_block` advancement trigger, combined with a ray cast or `on_interact` data.

**Limits of these triggers:**
- They fire for a right-click with any Blaze Rod. The data pack must then check the custom data of the held item and ignore normal Blaze Rods.
- The target block is found with a ray cast or an advancement condition, not given by the game directly.
- A block that has its own right-click action (a chest, a door, a lever) may use the click first. The design accounts for this in Phase 2.

## 6. Connection logic is polling, not an event

Vanilla redstone updates are event driven. A data pack checks block states on a tick. Levers, buttons, pressure plates and redstone blocks can be read with `execute if block ... [state]`. Short pulses (for example a stone button, 1 second) are visible to the data pack, but a target may update up to one tick later than with redstone wire.

## 7. Storage limits and safety

- Command storage is saved with the world. It is not shared between worlds.
- All connections are in one list. Each tick can read it, but the design keeps one record per connection and a numeric ID, so lookup and removal stay simple.
- A data pack cannot add a confirmation screen. `/redstoneless remove` uses chat buttons (clickable text) for the process.

## 8. Player numbers use the scoreboard

Player state is keyed by a number in the `rl.pid` score (see `ARCHITECTURE.md` for why a UUID string cannot be used as a key). The game ties a score to the player's UUID, so the number survives logout and restart. If a player changes their Minecraft name, the score is still in the world, but `/scoreboard players get <old name>` no longer finds it, and a connection's `owner` number cannot be turned back into a name. The connection itself keeps working.

## 9. What is not limited

These parts of the request work as described with vanilla data pack features:

- One source to many targets, and many sources to one target (OR logic), with the logic done in the tick function.
- Persistent connections across logouts, server restarts and `/reload`.
- Unique connection IDs, ownership by player number (tied to the player's UUID), and per-player selection and Show/Hide state.
- Player state that does not depend on the creator being online: connections are in world storage, not in the player's data.
- Clickable Show and Hide buttons in chat (`click_event` in text components).

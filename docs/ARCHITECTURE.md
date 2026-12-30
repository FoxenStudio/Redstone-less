# Architecture

This document describes the Redstone-less foundation (Phase 0), the Linker item and command entry point (Phase 1), and the rules that later phases must follow.

## Principles

1. **Multiplayer first.** Every player has their own state. A player's actions never write to another player's data by accident.
2. **Persistent by design.** All long-lived data is in command storage and scoreboards, which are saved in the world.
3. **Idempotent load and init.** `core/load` and `core/world/init` can run any number of times. `player/init` never overwrites an existing entry.
4. **One topic per function.** Small functions with one job are easy to test and change.
5. **No new registered content.** Vanilla commands and data pack features only. No resource pack, no mod.

## Data locations

### World storage: `redstoneless:world`

Shared world data. Written only by the data pack.

| Field | Type | Meaning |
| --- | --- | --- |
| `schema` | int | Storage layout version. Current value: `1`. |
| `next_connection_id` | int | Next free connection ID. IDs start at 1 and are never reused. |
| `connections` | list | Connection records. Added in Phase 2. |

Recommended connection record (Phase 2): `{id, owner, source:{dimension, x, y, z}, target:{dimension, x, y, z}}`. `owner` is the creator's player number (see `rl.pid`). IDs are unique across the world, so every player can refer to a connection by its ID.

### Player storage: `redstoneless:players`

Root compound with a schema field and one compound per player. The key is the player's number.

| Field | Type | Meaning |
| --- | --- | --- |
| `schema` | int | Storage layout version. Current value: `1`. |
| `players.<id>.selected` | byte `0b`, or compound | The player's current Linker selection. `0b` means "nothing selected". Phase 2 fills this. |
| `players.<id>.shown` | list | Connection IDs that this player currently visualises. Phase 4 fills this. |

Example after a player joins:

```snbt
{
  schema: 1,
  players: {
    "1": {
      selected: 0b,
      shown: []
    }
  }
}
```

#### Why a number and not a UUID string

A data pack cannot read a UUID as a string in a command. Entity NBT holds `UUID` as an int array (`[I;a,b,c,d]`), and a macro function would insert that array text into the command, which is not a valid storage key. (Tested on 26.4.1.)

Instead, each player gets a number on first join:

- `rl.pid` is a scoreboard objective. The game stores player scores by UUID, so the number survives logout, server restart and `/reload`.
- `#next rl.pid` holds the last number that was given out. It only goes up.
- The number is the key in `redstoneless:players` → `players.<id>`, and it is the `owner` value in connection records.

Lookup:

| Question | Command |
| --- | --- |
| Which number does player Alice have? | `scoreboard players get Alice rl.pid` |
| Whose number is 3 (among online players)? | Select players with `scores={rl.pid=3}` |

Limit: if a player changes their Minecraft name, `scoreboard players get <old name>` no longer finds the score. The score itself and the storage entry stay intact. This is a vanilla scoreboard behaviour; it is listed in `LIMITATIONS.md`.

### Scratch storage: `redstoneless:tmp`

Short-lived call data. Current use: `player.id`, the number for the `player/init_with_id` macro.

Rules for `redstoneless:tmp`:

- Write the value right before you use it. Never read it after another function or player could have changed it.
- Remove the value when the call is done.
- Never keep game state in `redstoneless:tmp`.

### Scoreboard objectives

| Objective | Purpose |
| --- | --- |
| `rl.init` | Player score `1` = the player's entry in `redstoneless:players` exists. Set by `player/init`, checked by `core/tick`. |
| `rl.pid` | Player score = the player's stable number (storage key). A player with no score yet has no number. `#next` = last number given out. |
| `rl.debug` | Fake-player scores used by `debug/info` only. A diagnostic objective, not persistent state. |
| `redstoneless` | Trigger objective for `/trigger redstoneless`. Any player can set their own score to 1 or more. `core/tick` catches the score, runs the command, resets the score to 0 and enables the trigger again. |

Scoreboard objectives and scores are saved in the world. `core/load` creates the objectives, so a load after a world upgrade or `/reload` restores them.

## Function flow

```
World load / /reload
└── #minecraft:load
    └── redstoneless:core/load              create objectives, create #next rl.pid
        └── redstoneless:core/world/init    ensure storages, run migrations
            └── redstoneless:core/world/create   (only when world storage has no schema)

Every tick
└── #minecraft:tick
    └── redstoneless:core/tick
        ├── as @a[unless rl.init == 1]      player without state
        │   └── redstoneless:player/init            (as the player)
        │       ├── redstoneless:player/assign_id       (when rl.pid is not 1..)
        │       ├── store rl.pid into tmp.player.id
        │       ├── redstoneless:player/init_with_id    (macro, with storage tmp.player)
        │       ├── remove tmp.player
        │       └── set @s rl.init = 1
        ├── 1) player input: enable @a redstoneless (trigger objective)
        │   └── as @a[redstoneless >= 1] -> redstoneless:core/trigger
        │       ├── set @s redstoneless = 0, enable @s redstoneless
        │       └── redstoneless:command
        │           └── redstoneless:linker/give
        ├── 2) connection evaluation          (Phase 2)
        └── 3) visualisation                  (Phase 4)
```

`core/tick` has a fixed hook order for later phases:

1. Player input handling (Linker use, selection).
2. Connection evaluation (set target block states).
3. Visualisation (particles for players with visible connections).

## Command entry point (Phase 1)

A data pack cannot add a `/redstoneless` command (see `LIMITATIONS.md`, section 2). The base command has two forms:

| Form | Who can run it | Path |
| --- | --- | --- |
| `/trigger redstoneless` | All players | `core/tick` → `core/trigger` → `command` → `linker/give` |
| `/function redstoneless:command` | Operators (and the console) | `command` → `linker/give` |

`core/tick` enables the trigger objective for every player on every tick. So `/trigger redstoneless` works after a first join and after `/reload`, without extra setup. `core/trigger` resets the score and enables the trigger again after each use.

Phase 3 adds `list` and `remove` as functions (for example `redstoneless:list` and `redstoneless:remove`) and adds a way to call them from the trigger. The base command stays `redstoneless:command`.

## Linker item (Phase 1)

The Linker is given by `redstoneless:linker/give_new`:

```
give @s minecraft:blaze_rod[minecraft:custom_data={redstoneless:{linker:1b}},minecraft:item_name={text:"Redstone-less Linker",italic:false,color:"gold"},minecraft:enchantment_glint_override=true] 1
```

| Part | Meaning |
| --- | --- |
| `minecraft:blaze_rod` | Base item. Vanilla has no Linker item ID. |
| `minecraft:custom_data={redstoneless:{linker:1b}}` | The Linker marker. This is the only identity test. |
| `minecraft:item_name={text:"Redstone-less Linker",italic:false,color:"gold"}` | Display name. |
| `minecraft:enchantment_glint_override=true` | Always shows the enchantment glint, with no real enchantment. |

The pack checks for a Linker with the item predicate

```
*[minecraft:custom_data~{redstoneless:{linker:1b}}]
```

for example with `execute if items entity @s <slot> *[minecraft:custom_data~{redstoneless:{linker:1b}}]`. A normal Blaze Rod, or a Blaze Rod with a different marker, does not match. The item name is never checked.

Give rules (`linker/give` → `give_to_player`):

- Runs as a player from `command`. If the source is not a player (console, command block), it says how to run the command and stops.
- Checks the main inventory (`container.*`) and then the offhand (`weapon.offhand`). If the player has a Linker in either place, it prints a message and gives nothing.
- Otherwise it gives one Linker and prints a message.

Tested on 26.4.1: the item components, the `custom_data~` item predicate (match and non-match) and the `execute if items` check on a summoned entity with the item in `weapon.mainhand`.

## Rules for later phases

- **Identity checks use data, not names.** A Linker is a Blaze Rod whose `minecraft:custom_data` contains the marker `{redstoneless:{linker:1b}}`. Never check `item_name`. Use the item predicate `*[minecraft:custom_data~{redstoneless:{linker:1b}}]`.
- **Run player functions as the player.** Select the player with `execute as <player> run function ...`. To find that player's storage entry, read `rl.pid` with `scoreboard players get @s rl.pid`, then use a macro function.
- **Test for a missing score with `unless score ... matches 1..`.** The range `..0` does not match an unset score (tested on 26.4.1).
- **Write world data through the ID counter.** Take `next_connection_id`, use it, then add 1. Do not reuse IDs after removal.
- **Add a migration for every storage layout change.** Bump `schema` in `core/world/create` (and in the players init line) and add the migration call in `core/world/init`.
- **Do not put player state in scoreboard fake players named after the player.** Use `redstoneless:players` → `players.<id>` so the data is readable, listable and easy to remove.
- **Storage command syntax on 26.4.1.** `data modify storage <target> <path> ...` requires a path. Use `data merge storage <target> <nbt>` to write the storage root. `execute if data storage <target>` also requires a path, so always test a field (for example `schema`).
- **Macro values must be plain text or numbers.** Strings and numbers work as storage keys. Int arrays (like `UUID`) do not.

## Verification

Phase 0 was checked on a real Minecraft 26.4.1 dedicated server (OpenJDK 25, no client):

- The server loads `file/Redstone-less` with no data pack errors in the log, on first start and on `/reload`.
- `/function redstoneless:debug/info` runs without command errors.
- `core/load` is safe to run more than once: an existing storage is not overwritten.
- `player/init` run as a summoned entity gives the entity a number in `rl.pid` and creates `redstoneless:players` → `players.<id>`. A second call does not overwrite the entry.
- Both storages and the scores are still correct after a server stop and start.

Phase 1 was checked on the same 26.4.1 dedicated server:

- The server loads the Phase 1 pack with no errors, on first start and on `/reload`. The trigger objective `redstoneless` exists after load.
- The Linker item command (`give` / `item replace`) creates a Blaze Rod with all three components: the marker in `custom_data`, `item_name.text` = `Redstone-less Linker` and `enchantment_glint_override` = true.
- `execute if items` with `*[minecraft:custom_data~{redstoneless:{linker:1b}}]` matches the Linker and does not match a different marker. It matches in `weapon.mainhand` and `weapon.offhand`.
- `redstoneless:command`, `linker/give`, `linker/give_to_player`, `linker/already_has`, `linker/give_new` and `core/tick` run without command errors.

Not verified in Phase 0 or Phase 1: a real player client joining (no client in the test environment). So these parts are untested with a real player: `/trigger redstoneless` from a player, `give` to a player, the `container.*` inventory check, and the duplicate-Linker message. The player-init path was tested with a summoned entity that has a UUID, which is the same way the game stores a player.

## Repository layout

| Path | Content |
| --- | --- |
| `pack.mcmeta` | Pack metadata. `min_format` and `max_format` are 129. |
| `data/minecraft/tags/function/` | `load` and `tick` tags. |
| `data/redstoneless/function/command.mcfunction` | Base command entry point (`/redstoneless`). |
| `data/redstoneless/function/core/` | Load, tick, trigger handling and world storage setup. |
| `data/redstoneless/function/linker/` | Linker item: give, duplicate check and messages. |
| `data/redstoneless/function/player/` | Per-player state setup. |
| `data/redstoneless/function/debug/` | Operator diagnostics. |
| `docs/` | Architecture and limitations. |
| `README.md`, `LICENSE`, `.gitignore` | Repository files. Minecraft ignores them. |

# Redstone-less

A Minecraft: Java Edition data pack that connects blocks directly, without redstone dust or redstone wire.

> **Status: early development. Phase 0 (infrastructure) and Phase 1 (Linker item) are complete.**
> The connection system, the list/remove commands and the visualisation are **not implemented yet**.

## What Redstone-less will do

The Linker item works now (Phase 1). All other items in this list are **planned**.

- Connect a lever to a redstone lamp without redstone dust.
- Connect one lever to many lamps.
- Connect many levers to one lamp. The lamp stays ON while at least one lever is ON.
- Keep connections after the player leaves the world and returns.
- Give the player a **Redstone-less Linker** (a Blaze Rod with custom item data, an enchantment glint and a custom name). **Works now.**
- Show a list of connections, with Show and Hide options for each connection.
- Highlight the two blocks of a connection with particles. Each player controls their own highlights.
- Remove connections.

## Requirements

| Item | Value |
| --- | --- |
| Game | Minecraft: Java Edition |
| Target version | 26.4.1 (latest stable release) |
| Data pack format | 129 (`min_format` / `max_format` in `pack.mcmeta`) |
| Dependencies | None. Vanilla commands only. |

The data pack uses `min_format` and `max_format` instead of `pack_format`. Minecraft has required these two fields since 1.21.9 (snapshot 25w31a). The pack accepts only format 129, so it loads cleanly on 26.4.1 and shows as incompatible on other versions.

## Installation

1. Download this repository as a ZIP file, or clone it.
2. Put the folder (the folder that contains `pack.mcmeta`) in the `datapacks` folder of your world:
   - Single player: `.minecraft/saves/<world>/datapacks/`
   - Server: `<server folder>/<world>/datapacks/`
3. Start the world, or run `/reload` if the world is already open.
4. Run `/datapack list` to check that `file/Redstone-less` is enabled.

If you download a ZIP, the ZIP file itself can go in the `datapacks` folder too. It must contain `pack.mcmeta` at its top level.

## What works now (Phases 0 and 1)

### Get the Redstone-less Linker

Any player can use the trigger command:

```
/trigger redstoneless
```

Operators can also run the function entry point:

```
/function redstoneless:command
```

The command gives you one **Redstone-less Linker**. If you already have a Linker in your inventory or offhand, the command says so and does not give a second one.

The Linker is a Blaze Rod with these item components:

| Component | Value |
| --- | --- |
| `minecraft:custom_data` | `{redstoneless:{linker:1b}}` (the marker) |
| `minecraft:item_name` | `Redstone-less Linker` (gold, not italic) |
| `minecraft:enchantment_glint_override` | `true` (always shows the glint, with no real enchantment) |

The pack finds a Linker only by the `custom_data` marker, never by the item name. A normal Blaze Rod has no marker, so it does not work as a Linker. The Linker does nothing on its own yet. Connecting blocks comes in Phase 2.

### Infrastructure

- The data pack loads on Minecraft 26.4.1 without errors.
- `redstoneless:core/load` runs on world load and on `/reload`. It creates the persistent world storage and never overwrites existing data.
- `redstoneless:core/tick` runs every tick. It gives each new player a stable number (objective `rl.pid`) and creates their state entry under `redstoneless:players` → `players.<number>`. It also handles `/trigger redstoneless`.
- An operator diagnostic prints the infrastructure state:

  ```
  /function redstoneless:debug/info
  ```

## Development status

| Phase | Scope | Status |
| --- | --- | --- |
| 0 | Infrastructure: pack structure, load/tick, world storage, player state | Complete |
| 1 | Linker item, glint, command entry point | Complete |
| 2 | Block selection, connection creation, OR logic, persistence | Not started |
| 3 | List, Show/Hide buttons, removal | Not started |
| 4 | Player-specific particle visualisation | Not started |
| 5 | Testing (single player, reload, persistence, multiplayer) | Not started |

## Project structure

```
Redstone-less/
├── pack.mcmeta                                Pack metadata (format 129)
├── README.md
├── LICENSE                                    MIT License
├── .gitignore
├── docs/
│   ├── ARCHITECTURE.md                        Storage layout, function flow, multiplayer rules
│   └── LIMITATIONS.md                         What vanilla data packs can and cannot do here
└── data/
    ├── minecraft/
    │   └── tags/
    │       └── function/
    │           ├── load.json                  Runs redstoneless:core/load on world load
    │           └── tick.json                  Runs redstoneless:core/tick every tick
    └── redstoneless/
        └── function/
            ├── command.mcfunction             Base command entry point (/redstoneless)
            ├── core/
            │   ├── load.mcfunction            Load entry point
            │   ├── tick.mcfunction            Tick entry point
            │   ├── trigger.mcfunction         Handles /trigger redstoneless
            │   └── world/
            │       ├── init.mcfunction        Ensures storages exist, migration hook
            │       └── create.mcfunction      Writes world storage schema 1
            ├── linker/
            │   ├── give.mcfunction            Checks for a player, starts the give
            │   ├── give_to_player.mcfunction  Checks inventory for an existing Linker
            │   ├── check_offhand.mcfunction   Checks the offhand for an existing Linker
            │   ├── already_has.mcfunction     Message when the player has a Linker
            │   └── give_new.mcfunction        Gives the Linker item
            ├── player/
            │   ├── init.mcfunction            Per-player setup, runs as the player
            │   ├── assign_id.mcfunction       Gives a new player the next number
            │   └── init_with_id.mcfunction    Macro: creates players.<id>
            └── debug/
                └── info.mcfunction            Operator diagnostic
```

## Design principles

- **Multiplayer first.** Player state is stored per player, under a stable number tied to the player's UUID. Player functions run in the player's own context (`as @s`). No global temporary values are shared between players.
- **Persistent by design.** Connections live in the world storage (`redstoneless:world`). Player state lives in `redstoneless:players`. Both persist in the world save.
- **Safe to reload.** Load and init functions are idempotent. A schema version field and a migration hook prepare for future storage changes.
- **Small and modular.** One topic per function. Future phases add functions and hook into `core/tick` in a fixed order.

Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Technical limits (summary)

Vanilla data packs cannot do some of the things the design asks for. The project does not hide this. The full list is in [docs/LIMITATIONS.md](docs/LIMITATIONS.md).

- A data pack cannot register new item IDs. The Linker is a normal Blaze Rod with a `minecraft:custom_data` marker, checked by its data, not by its name.
- A data pack cannot register new commands. `/redstoneless` is `/trigger redstoneless` (all players) or `/function redstoneless:command` (operators). The names for `/redstoneless list` and `/redstoneless remove` are set in Phase 3.
- Particles are visible to every player in range. Show/Hide state is per player, but another player nearby can see the particles too.
- Connected blocks must be in loaded chunks to react.

## License

[MIT](LICENSE) © 2026 FoxenStudio

# Redstone-less

A Minecraft: Java Edition data pack that connects blocks directly, without redstone dust or redstone wire.

> **Status: early development. Phase 0 (infrastructure) is complete.**
> The Linker item, the connection system, the commands and the visualisation are **not implemented yet**.
> This repository contains the data pack foundation only. It has no gameplay features yet.

## What Redstone-less will do

All items in this list are **planned**. None of them work in the current version.

- Connect a lever to a redstone lamp without redstone dust.
- Connect one lever to many lamps.
- Connect many levers to one lamp. The lamp stays ON while at least one lever is ON.
- Keep connections after the player leaves the world and returns.
- Give the player a **Redstone-less Linker** (a Blaze Rod with custom item data, an enchantment glint and a custom name).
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

## What works now (Phase 0)

- The data pack loads on Minecraft 26.4.1 without errors.
- `redstoneless:core/load` runs on world load and on `/reload`. It creates the persistent world storage and never overwrites existing data.
- `redstoneless:core/tick` runs every tick. It gives each new player a stable number (objective `rl.pid`) and creates their state entry under `redstoneless:players` → `players.<number>`.
- An operator diagnostic prints the infrastructure state:

  ```
  /function redstoneless:debug/info
  ```

There are no gameplay features yet. Normal Blaze Rods do nothing.

## Development status

| Phase | Scope | Status |
| --- | --- | --- |
| 0 | Infrastructure: pack structure, load/tick, world storage, player state | Complete |
| 1 | Linker item, glint, command entry point | Not started |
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
            ├── core/
            │   ├── load.mcfunction            Load entry point
            │   ├── tick.mcfunction            Tick entry point
            │   └── world/
            │       ├── init.mcfunction        Ensures storages exist, migration hook
            │       └── create.mcfunction      Writes world storage schema 1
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

- A data pack cannot register new item IDs. The Linker will be a normal Blaze Rod with a `minecraft:custom_data` component, checked by its data, not by its name.
- A data pack cannot register new commands. `/redstoneless`, `/redstoneless list` and `/redstoneless remove` will be functions with short names (for example `/function redstoneless:...`) or `/trigger` commands. The exact names are set in Phase 1 and Phase 3.
- Particles are visible to every player in range. Show/Hide state is per player, but another player nearby can see the particles too.
- Connected blocks must be in loaded chunks to react.

## License

[MIT](LICENSE) © 2026 FoxenStudio

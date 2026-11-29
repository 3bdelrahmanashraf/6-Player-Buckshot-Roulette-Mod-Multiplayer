# 6 Player Buckshot Roulette Mod Multiplayer

A mod for **Buckshot Roulette** that adds support for **5 and 6 player modes**, expanding the original 4-player game.

## 🎯 Project Goals

- **5 Player Mode**: Add 1 extra player seat with adjusted turn order, table layout, and item distribution
- **6 Player Mode**: Add 2 extra player seats with adjusted turn order, table layout, and item distribution
- **Preserve Original Gameplay**: Keep all original items, mechanics, and settings
- **New Table Model**: Expanded table with same layout style but additional seating positions
- **Camera Configuration**: Adapt camera system for 5/6 player views
- **Turn System**: Modify turn management for additional players

## 🔧 Technical Analysis

### Game Information
| Property | Value |
|----------|-------|
| **Game** | Buckshot Roulette |
| **Engine** | Godot 4.1.1 |
| **Architecture** | x64 |
| **PCK Format** | Embedded in executable (GDPC v2) |
| **Anti-Cheat** | None |
| **Platform** | Windows (Steam) |

### PCK Extraction Findings
The game's PCK (Packed Container) is embedded in `Buckshot Roulette.exe` at offset **57,826,816** (0x3725E00). The PCK contains:

- **17,000+ files** including:
  - **Scenes** (.tscn): `mp_lobby.tscn`, `menu.tscn`, `death.tscn`, `win.tscn`, `item_*.tscn`
  - **Scripts** (.gd): Game logic, turn management, UI, items
  - **Resources** (.tres): Materials, shaders, configurations
  - **Textures** (.ctex): UI elements, cards, table, items
  - **Fonts** (.font): AveriaSerif, DOTMATRIX, GothicA1, NotoSans, etc.
  - **Audio** (.ogg/.wav): Sound effects, ambient
  - **Shaders** (.rdshader): Visual effects

### Key Scenes Identified
| Scene | Purpose |
|-------|---------|
| `mp_lobby.tscn` | Multiplayer lobby - **primary target for player count** |
| `menu.tscn` | Main menu - needs player count selection UI |
| `death.tscn` | Death screen |
| `win.tscn` | Victory screen |
| `item_*.tscn` | Item definitions (magnifier, beer, handcuffs, etc.) |

## 📁 Repository Structure

```
6-Player-Buckshot-Roulette-Mod-Multiplayer/
├── docs/
│   ├── MODDING_PLAN.md       # Detailed modding plan
│   ├── MODLOG.md             # Development log
│   ├── TECHNICAL_ANALYSIS.md # Game engine & PCK analysis
│   └── SCENE_REFERENCE.md    # Key scenes and scripts reference
├── mod/
│   ├── scenes/
│   │   ├── 5_players/
│   │   │   ├── mp_lobby_5p.tscn
│   │   │   └── table_5p.tscn
│   │   └── 6_players/
│   │       ├── mp_lobby_6p.tscn
│   │       └── table_6p.tscn
│   ├── scripts/
│   │   ├── turn_manager_5p.gd
│   │   ├── turn_manager_6p.gd
│   │   ├── table_layout_5p.gd
│   │   ├── table_layout_6p.gd
│   │   └── camera_config.gd
│   ├── resources/
│   │   ├── table_model_5p.glb
│   │   ├── table_model_6p.glb
│   │   └── ui_player_select.tscn
│   └── mod.pck               # Built mod pack (generated)
├── tools/
│   ├── extract_pck.py        # PCK extraction script
│   ├── parse_pck.py          # PCK parsing utilities
│   └── build_mod.py          # Mod pack builder
├── assets/
│   ├── concepts/             # Concept art for 5/6 player table
│   └── references/           # Original game assets for reference
├── .github/
│   └── workflows/
│       └── build.yml         # CI/CD for mod building
├── MODDING_PLAN.md
├── MODLOG.md
└── LICENSE
```

## 🚀 Getting Started

### Prerequisites
- **Godot 4.1.1** (exact version matching the game)
- **Python 3.8+** (for extraction tools)
- **Buckshot Roulette** installed (Steam version)

### Installation
```bash
# Clone the repository
git clone https://github.com/3bdelrahmanashraf/6-Player-Buckshot-Roulette-Mod-Multiplayer.git
cd 6-Player-Buckshot-Roulette-Mod-Multiplayer

# Extract game PCK (run once)
python tools/extract_pck.py

# Open in Godot 4.1.1
godot --path mod/
```

### Building the Mod
```bash
# Build mod.pck from modified scenes/scripts
python tools/build_mod.py --players 5
python tools/build_mod.py --players 6
```

### Installing the Mod
1. Copy `mod.pck` to your Buckshot Roulette game directory
2. Create `mod.cfg` next to the executable:
   ```ini
   [mod]
   load_pack="res://mod.pck"
   autoload/ModMain="*res://mod/main.gd"
   ```
3. Launch the game - mod will load automatically

## 🎮 Mod Features

### 5 Player Mode
- **Turn Order**: Player 1 → 2 → 3 → 4 → 5 → (repeat)
- **Table Layout**: Pentagon arrangement with dealer at center
- **Items**: Same pool, distributed across 5 players
- **Camera**: Wide angle covering all 5 positions

### 6 Player Mode
- **Turn Order**: Player 1 → 2 → 3 → 4 → 5 → 6 → (repeat)
- **Table Layout**: Hexagon arrangement with dealer at center
- **Items**: Same pool, distributed across 6 players
- **Camera**: Panoramic view with zoom presets

## 🔍 Technical Approach

### PCK Overlay Method
Since the game has no existing mod loader, we use Godot's built-in **PCK overlay** system:
1. Extract original PCK from executable
2. Create modified scenes/scripts for 5/6 player modes
3. Export as `mod.pck` with only changed files
4. Load via `ProjectSettings.load_resource_pack("res://mod.pck")`
5. Resources in mod.pck override originals with same `res://` path

### Key Modifications Needed
| System | Files to Modify | Approach |
|--------|----------------|----------|
| **Player Count** | `mp_lobby.gd`, `menu.gd` | Add 5/6 player options |
| **Turn Manager** | `turn_manager.gd` | Extend for 5/6 players |
| **Table Scene** | `table.tscn` + new models | Replace with 5/6 seat variants |
| **Camera** | `camera.gd` | Add wide/panoramic modes |
| **Item Distribution** | `item_manager.gd` | Adjust for player count |
| **UI** | `player_select.tscn` | New player count selector |

## 📊 Progress Tracking

- [x] Game analysis & engine identification
- [x] PCK extraction from executable
- [x] PCK structure analysis
- [x] Key scene/script identification
- [ ] 5-player table model creation
- [ ] 6-player table model creation
- [ ] Turn manager extension
- [ ] Camera system adaptation
- [ ] UI for player count selection
- [ ] Mod.pck building & testing
- [ ] Showcase video recording

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test in-game
5. Submit a PR

## ⚖️ Legal

This mod is created for educational and personal use purposes only. It does not redistribute any game files - only original mod code and assets. Users must own a legal copy of Buckshot Roulette.

**Tools Used**: Godot 4.1.1, GDRE Tools (gdsdecomp), Python, Universal Modder framework

## 📝 License

MIT License - See LICENSE file for details.

---

*Built with the Universal Modder methodology. See MODLOG.md for detailed development history.*
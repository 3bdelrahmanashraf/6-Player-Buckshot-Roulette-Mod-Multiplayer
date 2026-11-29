# 6 Player Buckshot Roulette Mod Multiplayer

A mod for **Buckshot Roulette** that adds support for **5 and 6 player modes**, expanding the original 4-player game.

---

## 🎯 Project Overview

| Property | Details |
|----------|---------|
| **Game** | Buckshot Roulette (Steam) |
| **Engine** | Godot 4.1.1 (GDPC v2) |
| **Architecture** | x64 Windows, Vulkan |
| **Mod Type** | PCK Overlay (no game file modification) |
| **Anti-Cheat** | None |
| **Repository** | https://github.com/3bdelrahmanashraf/6-Player-Buckshot-Roulette-Mod-Multiplayer |

### Goals
- **5 Player Mode**: Add 1 extra player seat with pentagon table layout, adjusted turn order, camera FOV 90°
- **6 Player Mode**: Add 2 extra player seats with hexagon table layout, adjusted turn order, camera FOV 110°
- **Preserve Original**: All items, mechanics, settings, and 4-player mode intact
- **PCK Overlay**: Clean mod installation - remove mod.pck to restore vanilla

---

## 🔧 Technical Analysis

### Game & PCK Information
```
Executable:     Buckshot Roulette.exe (759.4 MB)
Build ID:       16736575
PCK Offset:     57,826,816 (0x3725E00)
PCK Size:       738,498,656 bytes (704.3 MB)
PCK Version:    GDPC v2 (Godot 4)
File Count:     ~17,000+ (header says 4 - incorrect)
```

### PCK Format (Custom)
```
Header (0x00-0x3F):
  0x00: Magic "GDPC"
  0x04: Version 2 (Godot 4)
  0x08: File count (incorrect)
  0x0C: Reserved
  0x10-0x3F: 56 bytes padding (custom)
  
File Table: Starts at offset 0x3C (60) - NOT standard 0x10
Entry Size: 132 bytes (0x84) per file
  - Path length (uint32) + UTF-8 path (no null)
  - 8-byte alignment padding
  - File offset (uint64), size (uint64)
  - Compressed size (uint32), mode (uint32): 0=none, 1=zstd, 2=zlib
```

### Asset Inventory (~17,000 files)
| Type | Count | Examples |
|------|-------|----------|
| Scenes (.tscn) | ~200 | mp_lobby, menu, table, camera, items |
| Scripts (.gd) | ~150 | turn_manager, item_manager, camera, player |
| Textures (.ctex) | ~500 | UI, cards, table, items |
| Fonts (.font) | ~20 | AveriaSerif, DOTMATRIX, GothicA1, NotoSans |
| Audio (.ogg) | ~100 | SFX, ambient, voice |
| Shaders (.rdshader) | ~30 | Visual effects |
| 3D Models (.glb) | ~10 | Table, items, environment |

---

## 🎮 Mod Design

### Core Modifications

| System | Files to Override | Approach |
|--------|-------------------|----------|
| **Player Count** | `mp_lobby.tscn`, `menu.tscn` | Add 5/6 player options, dynamic slot creation |
| **Turn Manager** | `turn_manager.gd` | Dynamic `player_count`, validation [4,5,6] |
| **Table Layout** | `table.tscn` + models | Pentagon (5P) / Hexagon (6P) variants |
| **Camera** | `camera.gd` | STANDARD(75°) / WIDE(90°) / PANORAMIC(110°) |
| **Item Distribution** | `item_manager.gd` | Scale pool for 5/6 players |
| **UI** | `menu.tscn`, `lobby_ui.gd` | PlayerCountSelector, GridContainer for slots |

### 5-Player Specifications
- **Turn Order**: 1→2→3→4→5→1...
- **Table**: Pentagon, radius 2.5m, dealer center
- **Seat Rotations**: 0°, 72°, 144°, 216°, 288°
- **Camera**: WIDE mode, 90° FOV
- **Camera Positions**: 5 targets at radius 3.5m, height 2.0m
- **Items**: 2 per player = 10 total

### 6-Player Specifications
- **Turn Order**: 1→2→3→4→5→6→1...
- **Table**: Hexagon, radius 2.5m, dealer center
- **Seat Rotations**: 0°, 60°, 120°, 180°, 240°, 300°
- **Camera**: PANORAMIC mode, 110° FOV
- **Camera Positions**: 6 targets at radius 3.5m, height 2.0m
- **Items**: 2 per player = 12 total

---

## 📁 Repository Structure

```
6-Player-Buckshot-Roulette-Mod-Multiplayer/
├── mod/
│   ├── scenes/
│   │   ├── 5_players/
│   │   │   ├── mp_lobby.tscn       # 5 player slots, pentagon layout
│   │   │   ├── table.tscn           # Pentagon table
│   │   │   └── camera.tscn          # 5 camera targets
│   │   └── 6_players/
│   │       ├── mp_lobby.tscn       # 6 player slots, hexagon layout
│   │       ├── table.tscn           # Hexagon table
│   │       └── camera.tscn          # 6 camera targets
│   ├── scripts/
│   │   ├── mod_main.gd              # PCK loader, config, dynamic switching
│   │   ├── turn_manager_5p.gd       # 5-player turn logic
│   │   ├── turn_manager_6p.gd       # 6-player turn logic
│   │   ├── camera_5p.gd             # Wide mode (90° FOV)
│   │   └── camera_6p.gd             # Panoramic mode (110° FOV)
│   ├── resources/
│   │   └── models/
│   │       ├── table_5p.glb         # Pentagon table model
│   │       └── table_6p.glb         # Hexagon table model
│   └── mod.pck                      # Built mod pack (generated)
├── tools/
│   ├── extract_pck.py               # PCK extraction from executable
│   └── build_mod.py                 # Mod.pck builder
├── .github/workflows/
│   └── build.yml                    # CI/CD for automated builds
├── MODLOG.md                        # Development history
├── LICENSE                          # MIT
└── README.md                        # This file
```

---

## 🚀 Getting Started

### Prerequisites
- **Godot 4.1.1** (exact version - PCK format must match)
- **Python 3.8+** (for extraction/build tools)
- **Buckshot Roulette** installed via Steam
- **fal.ai** access (for 3D model generation)

### Installation

```bash
# Clone the repository
git clone https://github.com/3bdelrahmanashraf/6-Player-Buckshot-Roulette-Mod-Multiplayer.git
cd 6-Player-Buckshot-Roulette-Mod-Multiplayer

# Extract game PCK (run once)
python tools/extract_pck.py

# Open in Godot 4.1.1
# File → Import → Select mod/project.godot (create if needed)
```

### PCK Extraction Details

The `extract_pck.py` script:
1. Finds the embedded PCK at offset 57,826,816
2. Extracts `game.pck` (704 MB)
3. Saves to `repo/extracted-pck/game.pck`

```python
# Key extraction logic
pck_start = 57826816  # Found GDPC v2 with file_count ~17000
pck_data = exe_data[pck_start:]
```

---

## 🏗️ Development Phases

### Phase 1: Core Systems (Week 1) ✅ Scripts Created
- [x] `turn_manager_5p.gd` - Dynamic turn order for 5 players
- [x] `turn_manager_6p.gd` - Dynamic turn order for 6 players
- [x] `camera_5p.gd` - Wide mode (90° FOV), 5 targets
- [x] `camera_6p.gd` - Panoramic mode (110° FOV), 6 targets
- [x] `mod_main.gd` - PCK loader, config, player count switching

### Phase 2: Scenes & Assets (Week 2) 🔄 In Progress
- [ ] **3D Table Models** (via fal + render3d):
  ```bash
  # 5-Player Pentagon Table
  um fal model3d "pentagon poker table, 5 player positions, dealer center, green felt, wood trim, realistic, 4k"
  um render3d --preset custom --camera-angle 45 --distance 10 --output table_5p.glb
  
  # 6-Player Hexagon Table
  um fal model3d "hexagon poker table, 6 player positions, dealer center, green felt, wood trim, realistic, 4k"
  um render3d --preset custom --camera-angle 45 --distance 10 --output table_6p.glb
  ```
- [ ] **Scene Variants in Godot 4.1.1**:
  - `table_5p.tscn` - Pentagon layout with 5 Position3D nodes
  - `table_6p.tscn` - Hexagon layout with 6 Position3D nodes
  - `mp_lobby_5p.tscn` - 5 PlayerSlot nodes in GridContainer
  - `mp_lobby_6p.tscn` - 6 PlayerSlot nodes in GridContainer
  - `camera_5p.tscn` / `camera_6p.tscn` - Updated target counts

### Phase 3: Integration (Week 3)
- [ ] Build `mod.pck` with export preset
- [ ] Test PCK overlay loading
- [ ] Verify player count switching works

### Phase 4: Testing & Polish (Week 4)
- [ ] Automated tests (turn order, camera coverage)
- [ ] Manual playtesting all modes
- [ ] Showcase video recording

---

## 🔨 Build Commands

### Build Mod PCK
```bash
# 5-Player Mod
python tools/build_mod.py --players 5

# 6-Player Mod  
python tools/build_mod.py --players 6

# Both
python tools/build_mod.py --players 5 && python tools/build_mod.py --players 6
```

### Build Output
- `build/mod_5p.pck` - 5-player mod pack
- `build/mod_6p.pck` - 6-player mod pack

### Install Mod
```bash
# Copy to game directory
cp build/mod_5p.pck "D:\Buckshot Roulette\mod_5p.pck"
cp build/mod_6p.pck "D:\Buckshot Roulette\mod_6p.pck"

# Create mod.cfg next to executable
echo '[mod]
load_pack="res://mod_5p.pck"
autoload/ModMain="*res://mod/scripts/mod_main.gd"' > "D:\Buckshot Roulette\mod.cfg"
```

---

## 🧪 Testing Checklist

### 5-Player Mode
- [ ] Game starts with 5 players
- [ ] Turn order: 1→2→3→4→5→1...
- [ ] Items distribute to 5 players (2 each = 10)
- [ ] Camera shows all 5 positions (WIDE 90° FOV)
- [ ] Pentagon table has 5 seats + dealer center
- [ ] Win/loss conditions work
- [ ] Save/load preserves 5-player state

### 6-Player Mode
- [ ] Game starts with 6 players
- [ ] Turn order: 1→2→3→4→5→6→1...
- [ ] Items distribute to 6 players (2 each = 12)
- [ ] Camera shows all 6 positions (PANORAMIC 110° FOV)
- [ ] Hexagon table has 6 seats + dealer center
- [ ] Win/loss conditions work
- [ ] Save/load preserves 6-player state

### Compatibility
- [ ] Original 4-player mode still works
- [ ] Mod loads without errors
- [ ] No conflicts with game updates
- [ ] Performance acceptable

---

## 📋 File Mapping (Mod.pck Overrides)

| Original File | 5-Player Override | 6-Player Override |
|---------------|-------------------|-------------------|
| `res://scripts/turn_manager.gd` | `mod/scripts/turn_manager_5p.gd` | `mod/scripts/turn_manager_6p.gd` |
| `res://scripts/camera.gd` | `mod/scripts/camera_5p.gd` | `mod/scripts/camera_6p.gd` |
| `res://scenes/table.tscn` | `mod/scenes/5_players/table.tscn` | `mod/scenes/6_players/table.tscn` |
| `res://scenes/mp_lobby.tscn` | `mod/scenes/5_players/mp_lobby.tscn` | `mod/scenes/6_players/mp_lobby.tscn` |
| `res://scenes/camera.tscn` | `mod/scenes/5_players/camera.tscn` | `mod/scenes/6_players/camera.tscn` |
| `res://models/table.glb` | `mod/models/table_5p.glb` | `mod/models/table_6p.glb` |

---

## 🛠️ Technical Approach: PCK Overlay

### Why PCK Overlay?
1. **No existing mod loader** - Game doesn't use Godot Mod Loader
2. **Minimal changes** - Only override specific scenes/scripts
3. **Safe** - Original game files untouched
4. **Reversible** - Remove mod.pck to restore vanilla

### How It Works
```gdscript
# mod_main.gd (autoload singleton)
extends Node
class_name ModMain

@export var default_player_count: int = 4
var _current_player_count: int = 4
var _mod_pck_loaded: bool = false

func _ready():
    _load_configuration()
    if enable_mod:
        _load_mod_pck()

func _load_mod_pck():
    var mod_paths = ["res://mod_5p.pck", "res://mod_6p.pck", "res://mod.pck"]
    for path in mod_paths:
        var err = ProjectSettings.load_resource_pack(path)
        if err == OK:
            _mod_pck_loaded = true
            _apply_mod_overrides()
            return
    push_error("No mod pack found!")

func _apply_mod_overrides():
    match _current_player_count:
        5:
            ProjectSettings.set_autoload("TurnManager", "*res://mod/scripts/turn_manager.gd")
            ProjectSettings.set_autoload("GameCamera", "*res://mod/scripts/camera.gd")
        6:
            ProjectSettings.set_autoload("TurnManager", "*res://mod/scripts/turn_manager.gd")
            ProjectSettings.set_autoload("GameCamera", "*res://mod/scripts/camera.gd")
        4:
            # Use originals
            pass

func set_player_count(count: int):
    if count in [4, 5, 6]:
        _current_player_count = count
        _save_configuration()
        _apply_mod_overrides()
        OS.restart()  # Required for autoload changes
```

---

## 📦 CI/CD Pipeline

### GitHub Actions (`.github/workflows/build.yml`)
- **Triggers**: Push to main, PR, manual dispatch
- **Steps**:
  1. Checkout repo
  2. Setup Python 3.11
  3. Download Godot 4.1.1
  4. Build 5P and 6P mod packs
  5. Upload artifacts (30-day retention)
  6. Create release on tag push

### Manual Build
```bash
# Requires Godot 4.1.1 at ./godot/Godot_v4.1.1-stable_win64.exe
python tools/build_mod.py --players 5 --godot ./godot/Godot_v4.1.1-stable_win64.exe
python tools/build_mod.py --players 6 --godot ./godot/Godot_v4.1.1-stable_win64.exe
```

---

## ⚖️ Legal & Credits

### License
**MIT License** - See LICENSE file

### Disclaimer
- This mod is for **educational and personal use only**
- **No game files redistributed** - only original mod code/assets
- Users **must own** a legal copy of Buckshot Roulette
- Not affiliated with Mike Klubnika (game creator)

### Tools Used
- **Godot Engine 4.1.1** (MIT)
- **GDRE Tools / gdsdecomp** (MIT)
- **Universal Modder Framework** (MIT)
- **REA** (Reverse Engineering Assistant)
- **fal.ai** for 3D asset generation
- **Python 3.11** (PSF)

---

## 📝 Development Log

See [MODLOG.md](MODLOG.md) for detailed history:
- 2026-11-29: Initial analysis, PCK extraction, repo setup
- PCK located at offset 57,826,816 (custom GDPC v2 format)
- 17,000+ assets catalogued
- Core scripts implemented for 5/6 player modes
- Repository created under 3bdelrahmanashraf

---

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open Pull Request

---

**Repository**: https://github.com/3bdelrahmanashraf/6-Player-Buckshot-Roulette-Mod-Multiplayer
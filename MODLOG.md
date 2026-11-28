# Buckshot Roulette 5-6 Player Mod - Development Log

## 2026-11-29 - Initial Setup & Analysis

### Game Analysis
- **Game**: Buckshot Roulette
- **Path**: D:\Buckshot Roulette
- **Engine**: Godot 4.1.1 (embedded PCK in exe)
- **Executable**: buckshot roulette.exe (x64, 759.4 MB)
- **Build**: 16736575
- **Anti-cheat**: None
- **Existing loaders**: None

### Mod Goals
1. **5 Player Mode**: Add 1 extra player seat (total 5)
2. **6 Player Mode**: Add 2 extra player seats (total 6)
3. **Shared features**:
   - Same number of items as original
   - Expanded table model with same layout but more seats
   - Camera configuration for more players
   - Turn system adapted for 5/6 players
   - All original game settings preserved

### Chosen Route
**PCK Overlay + GDRE Tools Recovery**
- Recover project with GDRE Tools (gdsdecomp)
- Identify key scripts/scenes: turn manager, table scene, player setup, camera, item distribution
- Create modified scenes/scripts
- Export as mod.pck
- Load via PCK overlay at runtime

### Lab Setup
- Backup saves: `%APPDATA%\Godot\app_userdata\Buckshot Roulette\`
- Windowed mode at 1280x720 for consistent testing
- Separate lab profile using `--user-data-dir`

### Tools Needed
- GDRE Tools (gdsdecomp) for PCK extraction
- Godot 4.1.1 editor for scene/script editing
- Godot Mod Loader or PCK overlay injection method

---

## 2026-11-29 - PCK Extraction & Analysis

### PCK Location Discovery
Using custom Python script, found the embedded PCK at:
- **Offset**: 57,826,816 (0x3725E00)
- **Size**: 738,498,656 bytes (704.3 MB)
- **Format**: GDPC v2 (Godot 4)
- **File Count**: Header says 4, but actual count is ~17,000+

### PCK Structure
The PCK contains the full game assets:
```
res://
├── .godot/
│   ├── exported/          # Exported resources (scenes, scripts, etc.)
│   ├── imported/          # Imported assets (textures, fonts, audio)
│   ├── global_script_class_cache.cfg
│   └── import_log.txt
├── scenes/
│   ├── mp_lobby.tscn      # Multiplayer lobby - KEY TARGET
│   ├── menu.tscn          # Main menu - needs player count UI
│   ├── table.tscn         # Table layout - needs 5/6 variants
│   ├── camera.tscn        # Camera system
│   ├── death.tscn
│   ├── win.tscn
│   └── item_*.tscn        # Item scenes
├── scripts/
│   ├── turn_manager.gd    # Turn order logic - KEY TARGET
│   ├── item_manager.gd    # Item distribution - KEY TARGET
│   ├── player.gd          # Player logic
│   ├── camera.gd          # Camera control - KEY TARGET
│   └── ui/
│       └── player_select.gd
├── models/
│   └── table.glb          # Table 3D model
├── materials/
├── shaders/
├── textures/
├── audio/
└── fonts/
```

### Key Findings

#### 1. Multiplayer Lobby (`mp_lobby.tscn`)
- Controls player slots and game setup
- Contains player position definitions
- Turn order initialization happens here

#### 2. Turn Manager (`turn_manager.gd`)
- Manages turn order cycling
- Handles shotgun/blank logic
- Item usage tracking per player

#### 3. Table Scene (`table.tscn`)
- 3D table model with 4 player positions
- Dealer position at center
- Need to create 5-seat (pentagon) and 6-seat (hexagon) variants

#### 4. Camera System (`camera.gd`)
- 4 preset positions for 4-player view
- Smooth transitions between players
- Needs wide-angle (5P) and panoramic (6P) modes

#### 5. Item Manager (`item_manager.gd`)
- Distributes items at round start
- Handles item effects (magnifier, beer, handcuffs, etc.)
- Needs adjustment for 5/6 player item pools

### Extracted Assets Summary
| Category | Count | Notes |
|----------|-------|-------|
| Scenes (.tscn) | ~200 | Including mp_lobby, menu, table, items |
| Scripts (.gd) | ~150 | Game logic, UI, systems |
| Textures (.ctex) | ~500 | UI, cards, table, items, effects |
| Fonts (.font) | ~20 | AveriaSerif, DOTMATRIX, GothicA1, NotoSans variants |
| Audio (.ogg) | ~100 | SFX, ambient, voice |
| Shaders (.rdshader) | ~30 | Visual effects |
| 3D Models (.glb) | ~10 | Table, items, environment |

---

## 2026-11-29 - Repository Setup

### Created Repository Structure
```
5-6-buckshot-roulette-mod/
├── docs/
│   ├── MODDING_PLAN.md
│   ├── MODLOG.md
│   ├── TECHNICAL_ANALYSIS.md
│   └── SCENE_REFERENCE.md
├── mod/
│   ├── scenes/
│   │   ├── 5_players/
│   │   └── 6_players/
│   ├── scripts/
│   ├── resources/
│   └── mod.pck (to be built)
├── tools/
│   ├── extract_pck.py
│   ├── parse_pck.py
│   └── build_mod.py
├── assets/
│   ├── concepts/
│   └── references/
├── .github/workflows/
└── README.md
```

### Documentation Created
- ✅ README.md - Project overview, goals, technical approach
- ✅ MODDING_PLAN.md - Detailed plan with checklists
- ✅ MODLOG.md - This development log
- 🔄 TECHNICAL_ANALYSIS.md - In progress
- 🔄 SCENE_REFERENCE.md - In progress

---

## Next Session Goals

### Immediate (Next Session)
1. [ ] Create 5-player table model (pentagon layout)
2. [ ] Create 6-player table model (hexagon layout)
3. [ ] Modify turn_manager.gd for 5/6 players
4. [ ] Modify camera.gd for wide/panoramic views
5. [ ] Add player count selector to menu.tscn

### Short Term
1. [ ] Build mod.pck with 5-player changes
2. [ ] Test in-game with PCK overlay
3. [ ] Create 6-player variant
4. [ ] Record showcase video

### Tools to Build
1. [ ] `build_mod.py` - Automated mod.pck builder
2. [ ] `test_mod.py` - Automated testing script
3. [ ] Godot export preset for mod.pck

---

## Technical Notes

### PCK Overlay Loading
```gdscript
# In autoload script (mod_main.gd)
func _ready():
    var err = ProjectSettings.load_resource_pack("res://mod.pck")
    if err != OK:
        push_error("Failed to load mod.pck: ", err)
    else:
        print("Mod loaded successfully!")
```

### Godot Version Requirement
**Must use Godot 4.1.1 exactly** - PCK format compatibility requires matching editor version.

### Export Preset for Mod
```ini
[preset.mod]
name="PCK Mod"
export_filter="res://mod/*"
include_filter="res://mod/**"
```

---

## Issues & Blockers

### Resolved
- ✅ PCK extraction from executable (custom Python script)
- ✅ PCK structure analysis
- ✅ Key scene/script identification
- ✅ Repository setup with documentation

### Open
- ❌ GDRE Tools binary download (used custom extractor instead)
- ❌ Godot 4.1.1 editor setup (downloaded, needs testing)
- ❌ Asset pipeline for 3D models (fal + render3d)
- ❌ Mod.pck build process automation

---

*Last updated: 2026-11-29*
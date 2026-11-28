# Technical Analysis - Buckshot Roulette

## Engine & Build Information

| Property | Value |
|----------|-------|
| **Engine** | Godot 4.1.1 (stable) |
| **PCK Version** | GDPC v2 |
| **Architecture** | x64 (Windows) |
| **Graphics API** | Vulkan |
| **Script Language** | GDScript 2.0 |
| **Build ID** | 16736575 |
| **Executable Size** | 759.4 MB (796,325,472 bytes) |
| **PCK Offset** | 57,826,816 (0x3725E00) |
| **PCK Size** | 738,498,656 bytes (704.3 MB) |

## PCK Format Analysis

### Header Structure (at PCK offset 0)
```
Offset  Size  Description
0x00    4     Magic: "GDPC" (0x47 0x44 0x50 0x43)
0x04    4     Version: 2 (Godot 4)
0x08    4     File Count: 4 (INCORRECT - actual ~17,000+)
0x0C    4     Reserved: 1
0x10    8     Unknown: 0x0379519000000000
0x18    56    Padding (zeros)
```

### File Table Location
The file table is **NOT at offset 0x10** as standard Godot 4 PCKs.
- Standard Godot 4: File table at offset 0x10 after header
- This PCK: File table starts at **offset 0x3C (60)**
- The 56 bytes of padding (0x18-0x3F) appear to be a custom addition

### File Entry Format (at offset 0x3C+)
Each file entry appears to be **132 bytes (0x84)**:
```
Offset  Size  Description
0x00    4     Path length (uint32)
0x04    N     Path string (UTF-8, no null terminator)
0x04+N  -     Padding to 8-byte alignment
        8     File offset (uint64, from start of file data section)
        8     File size (uint64)
        4     Compressed size (uint32)
        4     Compression mode (uint32): 0=none, 1=zstd, 2=zlib
        ?     Padding to 132-byte boundary
```

### Compression
- **Mode 0**: Uncompressed (most files)
- **Mode 1**: ZSTD (some larger assets)
- **Mode 2**: Zlib (rare)

### Identified Asset Types

#### Scenes (.tscn) - ~200 files
Key scenes found:
- `res://scenes/mp_lobby.tscn` - Multiplayer lobby
- `res://scenes/menu.tscn` - Main menu
- `res://scenes/table.tscn` - Game table
- `res://scenes/camera.tscn` - Camera system
- `res://scenes/death.tscn` - Death screen
- `res://scenes/win.tscn` - Victory screen
- `res://scenes/items/item_*.tscn` - Individual items

#### Scripts (.gd) - ~150 files
Key scripts:
- `res://scripts/turn_manager.gd` - Turn order logic
- `res://scripts/item_manager.gd` - Item distribution
- `res://scripts/player.gd` - Player state
- `res://scripts/camera.gd` - Camera control
- `res://scripts/ui/player_select.gd` - Player selection UI

#### Resources (.tres) - ~300 files
- Materials, shaders, configurations
- Animation players, audio streams

#### Textures (.ctex) - ~500 files
- Compressed textures (Godot 4 format)
- UI elements, card faces, table surface, item icons

#### Fonts (.font) - ~20 files
- AveriaSerif (Bold, Regular)
- DOTMATRIX (Ver2_2)
- GothicA1 (Medium)
- NotoSans (Regular, Medium, JP, KR, SC, TC variants)
- DotGothic16
- Fake Receipt

#### Audio (.ogg/.wav) - ~100 files
- Sound effects, ambient, voice lines

#### Shaders (.rdshader) - ~30 files
- Visual effects, post-processing

#### 3D Models (.glb) - ~10 files
- Table model, item models, environment

## Scene Analysis

### mp_lobby.tscn (Multiplayer Lobby)
**Purpose**: Player joining, slot management, game configuration
**Key Nodes**:
- Player slots (4 in original)
- Ready/not ready indicators
- Game settings (difficulty, items)
- Start game button
**Modifications Needed**:
- Add 5th/6th player slots
- Update slot positioning for pentagon/hexagon layout
- Adjust ready check for 5/6 players

### menu.tscn (Main Menu)
**Purpose**: Game entry point, mode selection
**Key Nodes**:
- Single player / Multiplayer buttons
- Settings, credits, quit
**Modifications Needed**:
- Add "Player Count" selector (4/5/6)
- Remember selection in config

### table.tscn (Game Table)
**Purpose**: 3D table with player positions
**Current Layout**: Square/rectangular with 4 positions
**Key Nodes**:
- Table mesh (StaticBody3D + CollisionShape3D)
- 4 Player position markers (Position3D)
- Dealer position (center)
- Card/dealer animation points
**Modifications Needed**:
- Create `table_5p.tscn` - Pentagon layout
- Create `table_6p.tscn` - Hexagon layout
- Maintain same visual style, scale appropriately

### camera.tscn (Camera System)
**Purpose**: Smooth camera transitions between players
**Current**: 4 preset positions (one per player)
**Key Nodes**:
- Camera3D with spring arm
- Position3D targets for each player
- Tween/interpolation for smooth movement
**Modifications Needed**:
- Add 5th/6th camera positions
- Wide-angle mode for 5 players
- Panoramic mode for 6 players
- Adjust FOV and distance

## Script Analysis

### turn_manager.gd
**Responsibilities**:
- Track current player turn
- Cycle through players in order
- Handle turn transitions
- Manage shotgun state (live/blank)
- Coordinate with item_manager

**Key Functions**:
```gdscript
func next_turn() -> void
func get_current_player() -> int
func get_turn_order() -> Array[int]
func set_player_count(count: int) -> void
```

**Modifications Needed**:
- Change hardcoded `4` to variable `player_count`
- Update turn cycling logic for 5/6 players
- Ensure backward compatibility with 4 players

### item_manager.gd
**Responsibilities**:
- Item pool management
- Distribution at round start
- Item effect application
- Item usage tracking

**Key Functions**:
```gdscript
func distribute_items(player_count: int) -> void
func use_item(player_id: int, item_id: String) -> void
func get_item_pool() -> Array[Item]
```

**Modifications Needed**:
- Adjust item quantities for 5/6 players
- Ensure fair distribution
- Add new item spawn points on table

### camera.gd
**Responsibilities**:
- Camera position/rotation management
- Smooth transitions between players
- Zoom/FOV control

**Key Functions**:
```gdscript
func move_to_player(player_id: int) -> void
func set_mode(mode: CameraMode) -> void  # STANDARD, WIDE, PANORAMIC
func update_fov(player_count: int) -> void
```

**Modifications Needed**:
- Add WIDE mode (5 players) - ~90° FOV
- Add PANORAMIC mode (6 players) - ~120° FOV
- Dynamic position calculation based on player count

## Modding Approach: PCK Overlay

### Why PCK Overlay?
1. **No existing mod loader** - Game doesn't use Godot Mod Loader
2. **Minimal changes** - Only need to override specific scenes/scripts
3. **Safe** - Original game files untouched
4. **Reversible** - Remove mod.pck to restore vanilla

### How It Works
```gdscript
# mod_main.gd (autoload)
func _ready():
    var err = ProjectSettings.load_resource_pack("res://mod.pck")
    if err == OK:
        print("5-6 Player Mod loaded!")
        # Override autoloads if needed
        # ProjectSettings.set_autoload("TurnManager", "*res://mod/scripts/turn_manager_5p.gd")
```

### Mod.pck Contents
Only modified files:
```
mod.pck
├── scenes/
│   ├── 5_players/
│   │   ├── mp_lobby.tscn
│   │   ├── table.tscn
│   │   └── camera.tscn
│   └── 6_players/
│       ├── mp_lobby.tscn
│       ├── table.tscn
│       └── camera.tscn
├── scripts/
│   ├── turn_manager_5p.gd
│   ├── turn_manager_6p.gd
│   ├── camera_5p.gd
│   ├── camera_6p.gd
│   └── mod_main.gd
└── models/
    ├── table_5p.glb
    └── table_6p.glb
```

### Loading Strategy
1. **Menu selection**: Player chooses 4/5/6 players
2. **Dynamic load**: Load appropriate mod variant
3. **Scene override**: Replace mp_lobby, table, camera
4. **Script override**: Replace turn_manager, camera

## Asset Pipeline

### 3D Model Creation (fal + render3d)
```bash
# Generate concept
um fal model3d "pentagon poker table, 5 player positions, dealer center, green felt, wood trim, realistic, 4k"

# Render from game camera angles
um render3d --preset custom --camera-angle 45 --distance 10 --output table_5p.glb
```

### Texture Work
- Use original textures as base
- Extend table felt texture for new shape
- Maintain same material properties (roughness, normal, AO)

### Animation
- Reuse existing dealer/card animations
- Adjust position keyframes for new player positions

## Testing Strategy

### Automated Tests
```python
# test_mod.py
def test_5_player_turn_order():
    game = launch_game(mod="5_players")
    turns = play_rounds(game, 10)
    assert turns == [1,2,3,4,5,1,2,3,4,5]

def test_6_player_camera():
    game = launch_game(mod="6_players")
    for p in range(1,7):
        game.select_player(p)
        assert camera.covers_player(p)
```

### Manual Testing Checklist
- [ ] 5-player game starts correctly
- [ ] Turn order: 1→2→3→4→5→1...
- [ ] Items distribute to 5 players
- [ ] Camera shows all 5 positions
- [ ] Table has 5 seats
- [ ] Win condition works
- [ ] Save/load works
- [ ] Repeat for 6 players

## Compatibility Considerations

### Game Updates
- Mod only overrides specific files
- If game updates add new scenes, mod unaffected
- If modified scenes change, mod needs update

### Save Games
- Player count stored in save
- Loading 5-player save in vanilla = error (handled gracefully)
- Version tag in save for migration

### Multiplayer
- All players must have same mod version
- Host determines player count
- Sync player count in lobby

---

*Analysis Date: 2026-11-29*
*Analyst: Universal Modder + REA*
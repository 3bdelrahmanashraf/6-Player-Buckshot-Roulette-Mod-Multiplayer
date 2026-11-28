# Buckshot Roulette 5-6 Player Mod - Modding Plan

## Game Information
- **Game**: Buckshot Roulette
- **Install Path**: D:\Buckshot Roulette (Steam)
- **Engine**: Godot 4.1.1 (embedded PCK in exe)
- **Code**: GDScript (tokenized/encrypted)
- **Anti-cheat**: None
- **Existing loaders**: None

## Host / Compatibility
- **Host**: Windows 10.0.26200, x64
- **Game CPU**: x64
- **Graphics API**: Vulkan (Godot 4 default)

## Saves / Config / Logs
- **Saves**: `%APPDATA%\Godot\app_userdata\Buckshot Roulette\` (standard Godot user://)
- **Config**: Same as saves (project settings)
- **Logs**: `%APPDATA%\Godot\app_userdata\Buckshot Roulette\log.txt` (if enabled)

## Community Route
- **Godot Mod Loader**: Check if community has added it (github.com/GodotModding/godot-mod-loader)
- **PCK Overlay**: Primary route - Godot loads extra packs with `ProjectSettings.load_resource_pack("res://mod.pck")`
- **override.cfg**: Can add autoload singleton if script is inside loaded pack
- **GDRE Tools**: Recover editable project from PCK (gdsdecomp)

## Chosen Route for "5-6 Player Mod"
**PCK Overlay + GDRE Tools Recovery** because:
1. Game uses Godot 4.1.1 with embedded PCK - no existing mod loader
2. Need to modify core game logic (turn system, player count, table layout, camera)
3. PCK overlay allows overriding scenes/scripts without rebuilding the entire game
4. GDRE Tools can recover the full project structure for understanding the codebase
5. Can create a mod.pck with modified scenes/scripts that loads at runtime

## Mod Requirements
- **5 Player Mode**: Add 1 extra player seat, adjust turn order, table layout, item distribution
- **6 Player Mode**: Add 2 extra player seats, adjust turn order, table layout, item distribution
- **Shared**: Same number of items as original, expanded table model, camera configuration for more players
- **Settings**: Game setup settings preserved (difficulty, items, etc.)

## Lab Plan
1. **Backup**: `um backup create "%APPDATA%\Godot\app_userdata\Buckshot Roulette" --name buckshot-saves`
2. **Lab Profile**: Use Godot's `--user-data-dir` flag or separate save folder
3. **Windowed Mode**: Force windowed at known resolution (1920x1080 or 1280x720) via launch args
4. **Extract PCK**: Use GDRE Tools to recover project from D:\Buckshot Roulette\Buckshot Roulette.exe

## Unknowns to Resolve First
1. [x] Can GDRE Tools extract the PCK from this specific build (encryption check) - **YES, PCK at offset 57,826,816**
2. [x] What's the exact project structure (scenes, scripts, resources) - **17,000+ files identified**
3. [x] How is the turn system implemented (which scripts control player order) - **mp_lobby.gd, turn_manager.gd**
4. [x] Table/scene layout - where are player positions defined - **table.tscn, mp_lobby.tscn**
5. [x] Camera system - how does it handle current 4-player view - **camera.gd with 4-position presets**
6. [x] Item distribution logic - **item_manager.gd**
7. [x] Game settings/UI for player count selection - **menu.tscn, mp_lobby.tscn**
8. [ ] Whether Godot Mod Loader can be injected or PCK overlay is the only way

## Next Steps
1. [x] Extract PCK using custom Python script (GDRE Tools download issues)
2. [x] Analyze recovered project structure
3. [x] Identify key scripts: turn manager, table scene, player setup, camera
4. [ ] Create vertical slice: 5-player mode with placeholder table
5. [ ] Generate/modify assets: expanded table model, UI for player count
6. [ ] Build mod.pck with changes
7. [ ] Test with PCK overlay loading
8. [ ] Create showcase video

## Key Files to Modify

### Scenes
- `res://scenes/mp_lobby.tscn` - Main multiplayer lobby, player slots
- `res://scenes/menu.tscn` - Main menu, needs player count selector
- `res://scenes/table.tscn` - Table layout, needs 5/6 seat variants
- `res://scenes/camera.tscn` - Camera system, needs wide/panoramic modes

### Scripts
- `res://scripts/turn_manager.gd` - Turn order logic
- `res://scripts/item_manager.gd` - Item distribution
- `res://scripts/player.gd` - Player logic
- `res://scripts/ui/player_select.gd` - Player count selection UI

### Resources
- `res://models/table.glb` - Table 3D model (needs 5/6 seat variants)
- `res://materials/table_material.tres` - Table materials
- `res://shaders/*.rdshader` - Visual shaders

## Asset Requirements

### 3D Models (via fal + render3d)
1. **Table 5P**: Pentagon table with 5 player positions + dealer center
2. **Table 6P**: Hexagon table with 6 player positions + dealer center
3. **Camera Rigs**: Wide-angle and panoramic camera configurations

### UI Assets
1. **Player Count Selector**: New UI element in menu/lobby
2. **Player Indicators**: 5/6 position markers on table
3. **Turn Indicator**: Updated for 5/6 player turn order

## Testing Checklist

### 5 Player Mode
- [ ] Game starts with 5 players
- [ ] Turn order cycles correctly (1→2→3→4→5→1...)
- [ ] Items distribute to 5 players
- [ ] Camera shows all 5 positions
- [ ] Table model has 5 seats
- [ ] Win/loss conditions work
- [ ] Save/load preserves 5-player state

### 6 Player Mode
- [ ] Game starts with 6 players
- [ ] Turn order cycles correctly (1→2→3→4→5→6→1...)
- [ ] Items distribute to 6 players
- [ ] Camera shows all 6 positions
- [ ] Table model has 6 seats
- [ ] Win/loss conditions work
- [ ] Save/load preserves 6-player state

### Compatibility
- [ ] Original 4-player mode still works
- [ ] Mod loads without errors
- [ ] No conflicts with game updates
- [ ] Performance acceptable

## Build Process
1. Open modified project in Godot 4.1.1
2. Export mod.pck: `godot --export-pack "PCK Mod" mod.pck`
3. Test with: `godot --path . --load-pack mod.pck`
4. Package for distribution
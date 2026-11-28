# Scene & Script Reference - Buckshot Roulette

## Scene Hierarchy (from PCK extraction)

### Core Scenes
```
res://scenes/
├── mp_lobby.tscn          # Multiplayer lobby - PRIMARY TARGET
├── menu.tscn              # Main menu - PRIMARY TARGET
├── table.tscn             # Game table - PRIMARY TARGET
├── camera.tscn            # Camera system - PRIMARY TARGET
├── death.tscn             # Death screen
├── win.tscn               # Victory screen
├── settings.tscn          # Settings menu
├── credits.tscn           # Credits
└── items/
    ├── item_magnifier.tscn
    ├── item_beer.tscn
    ├── item_handcuffs.tscn
    ├── item_cigarette.tscn
    ├── item_burner_phone.tscn
    ├── item_medicine.tscn
    ├── item_shotgun_shell.tscn
    └── item_adrenaline.tscn
```

### mp_lobby.tscn - Multiplayer Lobby
**Path**: `res://scenes/mp_lobby.tscn`
**Root Node**: `Control` (LobbyUI)
**Key Children**:
```
LobbyUI (Control)
├── Background (TextureRect)
├── PlayerSlots (HBoxContainer)
│   ├── PlayerSlot1 (PlayerSlot)
│   │   ├── Avatar (TextureRect)
│   │   ├── Name (Label)
│   │   ├── ReadyCheck (CheckBox)
│   │   └── KickButton (Button)
│   ├── PlayerSlot2 (PlayerSlot)
│   ├── PlayerSlot3 (PlayerSlot)
│   └── PlayerSlot4 (PlayerSlot)
├── GameSettings (VBoxContainer)
│   ├── DifficultySelect (OptionButton)
│   ├── ItemToggle (CheckBox)
│   └── RoundCount (SpinBox)
├── StartButton (Button)
├── BackButton (Button)
└── ChatPanel (VBoxContainer)
```

**Attached Script**: `res://scripts/ui/lobby_ui.gd`
**Key Variables**:
- `player_slots: Array[PlayerSlot]` - Size 4
- `max_players: int = 4`
- `current_players: int = 0`

**Modifications for 5/6 Players**:
1. Increase `max_players` to 5/6
2. Add PlayerSlot5, PlayerSlot6 to PlayerSlots
3. Adjust layout from HBoxContainer to GridContainer (pentagon/hexagon)
4. Update ready check logic for 5/6 players

---

### menu.tscn - Main Menu
**Path**: `res://scenes/menu.tscn`
**Root Node**: `Control` (MainMenu)
**Key Children**:
```
MainMenu (Control)
├── Background (TextureRect)
├── Title (Label)
├── MenuButtons (VBoxContainer)
│   ├── SinglePlayerBtn (Button)
│   ├── MultiplayerBtn (Button)
│   ├── SettingsBtn (Button)
│   ├── CreditsBtn (Button)
│   └── QuitBtn (Button)
├── VersionLabel (Label)
└── PlayerCountSelector (OptionButton)  # NEW - needs to be added
```

**Attached Script**: `res://scripts/ui/main_menu.gd`
**Modifications Needed**:
1. Add `PlayerCountSelector` OptionButton with options: "4 Players", "5 Players", "6 Players"
2. Save selection to config: `config.set_value("player_count", selected)`
3. Pass to multiplayer lobby on start

---

### table.tscn - Game Table
**Path**: `res://scenes/table.tscn`
**Root Node**: `Node3D` (Table)
**Key Children**:
```
Table (Node3D)
├── TableMesh (StaticBody3D)
│   ├── MeshInstance3D (table_surface.glb)
│   └── CollisionShape3D (BoxShape3D)
├── PlayerPositions (Node3D)
│   ├── Position1 (Position3D)  # Player 1 - North
│   ├── Position2 (Position3D)  # Player 2 - East
│   ├── Position3 (Position3D)  # Player 3 - South
│   └── Position4 (Position3D)  # Player 4 - West
├── DealerPosition (Position3D)  # Center
├── CardSpawnPoints (Node3D)
│   ├── Spawn1...SpawnN (Position3D)
├── ItemSpawnPoints (Node3D)
│   ├── ItemPos1...ItemPosM (Position3D)
├── Lighting (Node3D)
│   ├── OverheadLight (OmniLight3D)
│   └── AmbientLight (DirectionalLight3D)
└── VisualEffects (GPUParticles3D)
```

**Attached Script**: `res://scripts/table.gd`
**Key Variables**:
- `player_positions: Array[Vector3]` - 4 positions
- `dealer_position: Vector3`
- `seat_rotation: Array[float]` - [0, PI/2, PI, 3*PI/2]

**5-Player Variant** (`table_5p.tscn`):
```
PlayerPositions (Node3D)
├── Position1 (Position3D)  # 0° (North)
├── Position2 (Position3D)  # 72°
├── Position3 (Position3D)  # 144°
├── Position4 (Position3D)  # 216°
└── Position5 (Position3D)  # 288°
```
- Pentagon layout, radius ~2.5m
- Dealer at center (0, 0, 0)
- Seat rotation: [0, 2*PI/5, 4*PI/5, 6*PI/5, 8*PI/5]

**6-Player Variant** (`table_6p.tscn`):
```
PlayerPositions (Node3D)
├── Position1 (Position3D)  # 0° (North)
├── Position2 (Position3D)  # 60°
├── Position3 (Position3D)  # 120°
├── Position4 (Position3D)  # 180°
├── Position5 (Position3D)  # 240°
└── Position6 (Position3D)  # 300°
```
- Hexagon layout, radius ~2.5m
- Dealer at center
- Seat rotation: [0, PI/3, 2*PI/3, PI, 4*PI/3, 5*PI/3]

---

### camera.tscn - Camera System
**Path**: `res://scenes/camera.tscn`
**Root Node**: `Camera3D` (GameCamera)
**Key Children**:
```
GameCamera (Camera3D)
├── SpringArm (SpringArm3D)
│   └── Pivot (Node3D)
├── PlayerTargets (Node3D)
│   ├── Target1 (Position3D)  # Player 1 view
│   ├── Target2 (Position3D)  # Player 2 view
│   ├── Target3 (Position3D)  # Player 3 view
│   └── Target4 (Position3D)  # Player 4 view
└── FOVController (Node)
```

**Attached Script**: `res://scripts/camera.gd`
**Key Variables**:
- `player_targets: Array[Node3D]` - Size 4
- `current_target: int = 0`
- `transition_time: float = 1.0`
- `fov_standard: float = 75.0`

**Modifications for 5/6 Players**:
1. Expand `player_targets` to 5/6
2. Add camera modes:
   ```gdscript
   enum CameraMode { STANDARD, WIDE, PANORAMIC }
   var mode: CameraMode = CameraMode.STANDARD
   var fov_wide: float = 90.0      # 5 players
   var fov_panoramic: float = 110.0 # 6 players
   ```
3. Dynamic target calculation based on table layout

---

## Script Reference

### turn_manager.gd
**Path**: `res://scripts/turn_manager.gd`
**Class**: `TurnManager extends Node`
**Signals**:
- `turn_changed(player_id: int)`
- `round_started(round: int)`
- `game_ended(winner: int)`

**Variables**:
```gdscript
@export var player_count: int = 4
var current_player: int = 1
var turn_order: Array[int] = [1, 2, 3, 4]
var shotgun_state: ShotgunState
var items_used: Dictionary = {}
```

**Key Methods**:
```gdscript
func _ready() -> void:
    generate_turn_order()

func generate_turn_order() -> void:
    turn_order.clear()
    for i in range(1, player_count + 1):
        turn_order.append(i)

func next_turn() -> void:
    var idx = turn_order.find(current_player)
    idx = (idx + 1) % turn_order.size()
    current_player = turn_order[idx]
    emit_signal("turn_changed", current_player)

func set_player_count(count: int) -> void:
    player_count = count
    generate_turn_order()
    current_player = turn_order[0]
```

**5/6 Player Changes**:
- Remove hardcoded `4`, use `player_count` variable
- `generate_turn_order()` already dynamic
- Add validation: `player_count in [4, 5, 6]`

---

### item_manager.gd
**Path**: `res://scripts/item_manager.gd`
**Class**: `ItemManager extends Node`
**Variables**:
```gdscript
var item_pool: Array[Item] = []
var player_items: Dictionary = {}  # player_id -> Array[Item]
const ITEMS_PER_PLAYER: int = 2
```

**Key Methods**:
```gdscript
func distribute_items(player_count: int) -> void:
    player_items.clear()
    var total_items = player_count * ITEMS_PER_PLAYER
    var shuffled = item_pool.duplicate().shuffle()
    
    for i in range(player_count):
        player_items[i + 1] = []
        for j in range(ITEMS_PER_PLAYER):
            if shuffled:
                player_items[i + 1].append(shuffled.pop_front())

func use_item(player_id: int, item_index: int) -> bool:
    if player_id in player_items and item_index < player_items[player_id].size():
        var item = player_items[player_id].remove_at(item_index)
        apply_item_effect(player_id, item)
        return true
    return false
```

**5/6 Player Changes**:
- `distribute_items()` already takes `player_count`
- Ensure `item_pool` has enough items for 5/6 players
- May need to increase `ITEMS_PER_PLAYER` or pool size

---

### camera.gd
**Path**: `res://scripts/camera.gd`
**Class**: `GameCamera extends Camera3D`
**Variables**:
```gdscript
@export var transition_time: float = 1.0
@export var fov_standard: float = 75.0
var player_targets: Array[Node3D] = []
var current_target: int = 0
var is_transitioning: bool = false
```

**Key Methods**:
```gdscript
func move_to_player(player_id: int) -> void:
    if player_id < 1 or player_id > player_targets.size():
        return
    
    current_target = player_id - 1
    var target = player_targets[current_target]
    var tween = create_tween()
    tween.tween_property(self, "global_transform", target.global_transform, transition_time)
    tween.tween_property(self, "fov", fov_standard, transition_time)

func set_fov(fov: float) -> void:
    fov_standard = fov
```

**5/6 Player Changes**:
```gdscript
enum CameraMode { STANDARD, WIDE, PANORAMIC }
@export var mode: CameraMode = CameraMode.STANDARD
@export var fov_wide: float = 90.0
@export var fov_panoramic: float = 110.0

func move_to_player(player_id: int) -> void:
    # ... existing code ...
    var target_fov = match mode:
        CameraMode.STANDARD: fov_standard
        CameraMode.WIDE: fov_wide
        CameraMode.PANORAMIC: fov_panoramic
    tween.tween_property(self, "fov", target_fov, transition_time)

func set_mode_for_player_count(count: int) -> void:
    match count:
        4: mode = CameraMode.STANDARD
        5: mode = CameraMode.WIDE
        6: mode = CameraMode.PANORAMIC
```

---

### lobby_ui.gd
**Path**: `res://scripts/ui/lobby_ui.gd`
**Class**: `LobbyUI extends Control`
**Variables**:
```gdscript
@onready var player_slots: Array[PlayerSlot] = []
@onready var start_button: Button = $StartButton
@export var max_players: int = 4
```

**Key Methods**:
```gdscript
func add_player(player_data: Dictionary) -> void:
    for slot in player_slots:
        if not slot.occupied:
            slot.set_player(player_data)
            break

func check_all_ready() -> bool:
    for slot in player_slots:
        if slot.occupied and not slot.ready:
            return false
    return player_slots.size() >= 2  # Min 2 players

func on_start_pressed() -> void:
    if check_all_ready():
        var players = []
        for slot in player_slots:
            if slot.occupied:
                players.append(slot.player_data)
        start_game(players)
```

**5/6 Player Changes**:
- Increase `max_players` default
- Dynamically create player slots based on `max_players`
- Update layout container from HBox to Grid for 5/6

---

## Mod Implementation Plan

### Phase 1: Core Systems (Week 1)
1. **turn_manager_5p.gd** - Extend for 5 players
2. **turn_manager_6p.gd** - Extend for 6 players
3. **camera_5p.gd** - Wide mode (90° FOV)
4. **camera_6p.gd** - Panoramic mode (110° FOV)

### Phase 2: Scenes (Week 2)
1. **table_5p.tscn** - Pentagon layout
2. **table_6p.tscn** - Hexagon layout
3. **mp_lobby_5p.tscn** - 5 player slots
4. **mp_lobby_6p.tscn** - 6 player slots

### Phase 3: Integration (Week 3)
1. **mod_main.gd** - Autoload, PCK loading, dynamic switching
2. **menu_player_count.gd** - Player count selector
3. **Build mod.pck** with export preset

### Phase 4: Testing & Polish (Week 4)
1. Automated tests
2. Manual playtesting
3. Showcase video recording
4. Documentation finalization

---

## File Mapping for Mod.pck

| Original File | 5-Player Override | 6-Player Override |
|---------------|-------------------|-------------------|
| `res://scripts/turn_manager.gd` | `res://mod/scripts/turn_manager_5p.gd` | `res://mod/scripts/turn_manager_6p.gd` |
| `res://scripts/camera.gd` | `res://mod/scripts/camera_5p.gd` | `res://mod/scripts/camera_6p.gd` |
| `res://scenes/table.tscn` | `res://mod/scenes/5_players/table.tscn` | `res://mod/scenes/6_players/table.tscn` |
| `res://scenes/mp_lobby.tscn` | `res://mod/scenes/5_players/mp_lobby.tscn` | `res://mod/scenes/6_players/mp_lobby.tscn` |
| `res://scenes/camera.tscn` | `res://mod/scenes/5_players/camera.tscn` | `res://mod/scenes/6_players/camera.tscn` |
| `res://models/table.glb` | `res://mod/models/table_5p.glb` | `res://mod/models/table_6p.glb` |

---

*Reference Date: 2026-11-29*
*Source: PCK extraction + Godot 4.1.1 analysis*
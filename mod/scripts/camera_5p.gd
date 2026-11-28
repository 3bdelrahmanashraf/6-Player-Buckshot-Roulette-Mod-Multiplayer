extends Camera3D

# Camera Controller for 5-Player Mode
# Wide-angle mode (90° FOV) for pentagon table layout

class_name GameCamera

## Signals
signal transition_complete(player_id: int)

## Configuration
@export var transition_time: float = 1.0
@export var fov_standard: float = 75.0
@export var fov_wide: float = 90.0          # 5-player wide mode
@export var fov_panoramic: float = 110.0    # 6-player panoramic mode

## Camera Modes
enum CameraMode {
    STANDARD,   # 4 players - 75° FOV
    WIDE,       # 5 players - 90° FOV
    PANORAMIC   # 6 players - 110° FOV
}

@export var mode: CameraMode = CameraMode.WIDE  # Default to 5P

## Internal State
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var pivot: Node3D = $SpringArm3D/Pivot

var _player_targets: Array[Node3D] = []
var _current_target: int = 0
var _is_transitioning: bool = false
var _table_center: Vector3 = Vector3.ZERO

func _ready() -> void:
    print("GameCamera (5P) initialized")
    _setup_player_targets()
    _set_mode_fov()
    _move_to_player(1, instant=true)

func _setup_player_targets() -> void:
    """Create 5 camera targets for pentagon layout"""
    _player_targets.clear()
    var radius = 3.5
    var height = 2.0

    for i in range(5):
        var target = Node3D.new()
        target.name = "PlayerTarget_%d" % (i + 1)
        var angle = i * (2.0 * PI / 5.0) - PI / 2.0

        # Position camera to look at player from outside the table
        target.global_position = Vector3(
            radius * cos(angle),
            height,
            radius * sin(angle)
        )

        # Look at table center
        target.look_at(_table_center, Vector3.UP)
        add_child(target)
        _player_targets.append(target)

    print(f"Created {_player_targets.size()} camera targets for 5P")

func _set_mode_fov() -> void:
    match mode:
        CameraMode.STANDARD:
            fov = fov_standard
        CameraMode.WIDE:
            fov = fov_wide
        CameraMode.PANORAMIC:
            fov = fov_panoramic

func set_mode_for_player_count(count: int) -> void:
    match count:
        4:
            mode = CameraMode.STANDARD
        5:
            mode = CameraMode.WIDE
        6:
            mode = CameraMode.PANORAMIC
    _set_mode_fov()
    print(f"Camera mode set to {mode} for {count} players")

func set_table_center(center: Vector3) -> void:
    _table_center = center
    # Update all targets to look at new center
    for target in _player_targets:
        target.look_at(_table_center, Vector3.UP)

func move_to_player(player_id: int, instant: bool = false) -> void:
    if player_id < 1 or player_id > _player_targets.size():
        print(f"Invalid player ID: {player_id}")
        return

    _current_target = player_id - 1
    var target = _player_targets[_current_target]

    if instant:
        global_transform = target.global_transform
        fov = _get_current_fov()
    else:
        if _is_transitioning:
            return

        _is_transitioning = true
        var tween = create_tween()
        tween.set_trans(Tween.TRANS_SINE)
        tween.set_ease(Tween.EASE_OUT_IN)
        tween.tween_property(self, "global_transform", target.global_transform, transition_time)
        tween.tween_property(self, "fov", _get_current_fov(), transition_time)
        tween.tween_callback(_on_transition_complete).set_delay(transition_time)

func _get_current_fov() -> float:
    match mode:
        CameraMode.STANDARD: return fov_standard
        CameraMode.WIDE: return fov_wide
        CameraMode.PANORAMIC: return fov_panoramic

func _on_transition_complete() -> void:
    _is_transitioning = false
    emit_signal("transition_complete", _current_target + 1)

func get_current_target() -> int:
    return _current_target + 1

func get_player_count() -> int:
    return _player_targets.size()

# For external scripts to add custom targets
func add_custom_target(position: Vector3, rotation: Basis) -> int:
    var target = Node3D.new()
    target.name = "CustomTarget_%d" % (_player_targets.size() + 1)
    target.global_position = position
    target.global_rotation = rotation.get_euler()
    target.look_at(_table_center, Vector3.UP)
    add_child(target)
    _player_targets.append(target)
    return _player_targets.size()
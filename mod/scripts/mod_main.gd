extends Node

# 5-6 Player Mod - Main Entry Point
# This autoload script loads the mod.pck and configures the game for 5/6 players

class_name ModMain

## Signals
signal mod_loaded(player_count: int)
signal player_count_changed(count: int)

## Configuration
@export var default_player_count: int = 4
@export var enable_mod: bool = true

## Internal State
var _current_player_count: int = 4
var _mod_pck_loaded: bool = false
var _original_turn_manager: String = "res://scripts/turn_manager.gd"
var _original_camera: String = "res://scripts/camera.gd"
var _original_table: String = "res://scenes/table.tscn"
var _original_lobby: String = "res://scenes/mp_lobby.tscn"
var _original_camera_scene: String = "res://scenes/camera.tscn"

func _ready() -> void:
    print("=== 5-6 Player Mod Initializing ===")
    _load_configuration()
    if enable_mod:
        _load_mod_pck()
    else:
        print("Mod disabled in configuration")

func _load_configuration() -> void:
    """Load player count from config"""
    var config = ConfigFile.new()
    var err = config.load("user://mod_config.cfg")
    if err == OK and config.has_section_key("mod", "player_count"):
        _current_player_count = config.get_value("mod", "player_count")
        print(f"Loaded player count from config: {_current_player_count}")
    else:
        _current_player_count = default_player_count
        print(f"Using default player count: {_current_player_count}")

func _save_configuration() -> void:
    """Save player count to config"""
    var config = ConfigFile.new()
    config.set_value("mod", "player_count", _current_player_count)
    var err = config.save("user://mod_config.cfg")
    if err != OK:
        print(f"Warning: Failed to save config: {err}")

func _load_mod_pck() -> void:
    """Load the mod.pck file"""
    var mod_paths = [
        "res://mod_5p.pck",
        "res://mod_6p.pck",
        "res://mod.pck"
    ]

    for path in mod_paths:
        var err = ProjectSettings.load_resource_pack(path)
        if err == OK:
            print(f"Successfully loaded mod pack: {path}")
            _mod_pck_loaded = true
            _apply_mod_overrides()
            emit_signal("mod_loaded", _current_player_count)
            return
        else:
            print(f"Failed to load {path}: {err}")

    if not _mod_pck_loaded:
        print("ERROR: No mod pack found! Mod will not work.")
        print("Place mod_5p.pck or mod_6p.pck next to the executable")

func _apply_mod_overrides() -> void:
    """Apply mod overrides based on current player count"""
    if _current_player_count not in [4, 5, 6]:
        print(f"Invalid player count: {_current_player_count}, defaulting to 4")
        _current_player_count = 4

    print(f"Applying mod overrides for {_current_player_count} players")

    # Override autoload scripts
    if _current_player_count == 5:
        ProjectSettings.set_autoload("TurnManager", "*res://mod/scripts/turn_manager.gd")
        ProjectSettings.set_autoload("GameCamera", "*res://mod/scripts/camera.gd")
    elif _current_player_count == 6:
        ProjectSettings.set_autoload("TurnManager", "*res://mod/scripts/turn_manager.gd")
        ProjectSettings.set_autoload("GameCamera", "*res://mod/scripts/camera.gd")
    else:
        # 4 players - use original
        ProjectSettings.set_autoload("TurnManager", _original_turn_manager)
        ProjectSettings.set_autoload("GameCamera", _original_camera)

    # Note: Scene overrides happen when scenes are instantiated
    # The mod.pck contains modified scenes with same paths

func set_player_count(count: int) -> void:
    """Change player count (requires restart to fully apply)"""
    if count not in [4, 5, 6]:
        print(f"Invalid player count: {count}")
        return

    if count == _current_player_count:
        return

    print(f"Changing player count from {_current_player_count} to {count}")
    _current_player_count = count
    _save_configuration()
    _apply_mod_overrides()
    emit_signal("player_count_changed", count)

    # Show restart notice
    _show_restart_dialog()

func _show_restart_dialog() -> void:
    """Show dialog asking user to restart"""
    var dialog = AcceptDialog.new()
    dialog.dialog_text = "Player count changed to %d.\nPlease restart the game for changes to take effect." % _current_player_count
    dialog.ok_button_text = "OK"
    dialog.add_button("Restart Now", true, "restart")
    get_tree().root.add_child(dialog)
    dialog.popup_centered()

    func _on_dialog_confirmed(button: int) -> void:
        if button == 1:  # Restart
            OS.restart()
    dialog.confirmed.connect(_on_dialog_confirmed)

func get_player_count() -> int:
    return _current_player_count

func is_mod_loaded() -> bool:
    return _mod_pck_loaded

# Called from menu when player count selector changes
func on_player_count_selected(count: int) -> void:
    set_player_count(count)
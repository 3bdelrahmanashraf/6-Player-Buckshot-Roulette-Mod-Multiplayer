extends Node

# Turn Manager for 5-Player Mode
# Extends base turn logic for 5 players

class_name TurnManager

## Signals
signal turn_changed(player_id: int)
signal round_started(round: int)
signal game_ended(winner: int)
signal shotgun_state_changed(live: int, blank: int)

## Configuration
@export var player_count: int = 5
@export var starting_live_shells: int = 2
@export var starting_blank_shells: int = 2

## Internal State
var _current_player: int = 1
var _turn_order: Array[int] = []
var _round: int = 1
var _shotgun_live: int = 0
var _shotgun_blank: int = 0
var _items_used: Dictionary = {}
var _player_items: Dictionary = {}
var _is_turn_active: bool = false

func _ready() -> void:
    print("TurnManager (5P) initialized")
    _initialize_game()

func _initialize_game() -> void:
    _generate_turn_order()
    _load_shotgun()
    _distribute_items()
    _current_player = _turn_order[0]
    _is_turn_active = true
    emit_signal("turn_changed", _current_player)
    emit_signal("round_started", _round)

func _generate_turn_order() -> void:
    _turn_order.clear()
    for i in range(1, player_count + 1):
        _turn_order.append(i)
    print(f"Turn order (5P): {_turn_order}")

func _load_shotgun() -> void:
    _shotgun_live = starting_live_shells
    _shotgun_blank = starting_blank_shells
    emit_signal("shotgun_state_changed", _shotgun_live, _shotgun_blank)

func _distribute_items() -> void:
    _player_items.clear()
    # 2 items per player for 5 players = 10 items total
    var items_per_player = 2
    var item_pool = _generate_item_pool()
    item_pool.shuffle()

    for player_id in _turn_order:
        _player_items[player_id] = []
        for _ in range(items_per_player):
            if item_pool.size() > 0:
                _player_items[player_id].append(item_pool.pop_back())

    print(f"Items distributed: {_player_items}")

func _generate_item_pool() -> Array[String]:
    """Generate the item pool for 5 players"""
    # Same items as 4P, just more distributed
    return [
        "magnifier", "magnifier",
        "beer", "beer",
        "handcuffs", "handcuffs",
        "cigarette", "cigarette",
        "burner_phone", "burner_phone",
        "medicine", "medicine",
        "adrenaline", "adrenaline",
        "shotgun_shell", "shotgun_shell"
    ][:player_count * 2]  # 2 items per player

## Public API

func get_current_player() -> int:
    return _current_player

func get_turn_order() -> Array[int]:
    return _turn_order.duplicate()

func get_shotgun_state() -> Dictionary:
    return {"live": _shotgun_live, "blank": _shotgun_blank}

func get_player_items(player_id: int) -> Array[String]:
    return _player_items.get(player_id, []).duplicate()

func use_item(player_id: int, item_index: int) -> bool:
    if player_id not in _player_items:
        return false

    var items = _player_items[player_id]
    if item_index < 0 or item_index >= items.size():
        return false

    var item = items.remove_at(item_index)
    _apply_item_effect(player_id, item)
    _items_used[item] = _items_used.get(item, 0) + 1
    return true

func _apply_item_effect(player_id: int, item: String) -> void:
    match item:
        "magnifier":
            # Reveal next shell - handled by UI
            pass
        "beer":
            # Eject current shell
            _eject_shell()
        "handcuffs":
            # Skip next player's turn
            _skip_next_player()
        "cigarette":
            # Heal 1 HP
            _heal_player(player_id, 1)
        "burner_phone":
            # Reveal random shell
            pass
        "medicine":
            # 50% heal 2, 50% damage 1
            pass
        "adrenaline":
            # Steal item from player
            pass
        "shotgun_shell":
            # Add known shell to shotgun
            pass

func _eject_shell() -> void:
    if _shotgun_live + _shotgun_blank > 0:
        # Randomly eject
        if randi() % 2 == 0 and _shotgun_live > 0:
            _shotgun_live -= 1
        elif _shotgun_blank > 0:
            _shotgun_blank -= 1
        emit_signal("shotgun_state_changed", _shotgun_live, _shotgun_blank)

func _skip_next_player() -> void:
    _next_turn()  # Skip one

func _heal_player(player_id: int, amount: int) -> void:
    # Implemented in player script
    pass

func shoot(target_player: int, is_self: bool) -> bool:
    """Process a shot, return true if live shell"""
    if _shotgun_live + _shotgun_blank == 0:
        _load_shotgun()

    var is_live = false
    if _shotgun_live > 0:
        # Probability based on remaining shells
        var total = _shotgun_live + _shotgun_blank
        is_live = randi() % total < _shotgun_live

    if is_live:
        _shotgun_live -= 1
    else:
        _shotgun_blank -= 1

    emit_signal("shotgun_state_changed", _shotgun_live, _shotgun_blank)

    if is_live:
        _apply_damage(target_player, is_self)

    _next_turn()
    return is_live

func _apply_damage(target: int, is_self: bool) -> void:
    # Damage logic handled by player/health system
    pass

func _next_turn() -> void:
    var idx = _turn_order.find(_current_player)
    idx = (idx + 1) % _turn_order.size()
    _current_player = _turn_order[idx]

    # Check for round end
    if idx == 0:
        _round += 1
        _load_shotgun()
        _distribute_items()
        emit_signal("round_started", _round)

    _is_turn_active = true
    emit_signal("turn_changed", _current_player)

func is_game_over() -> bool:
    # Check if only one player alive
    var alive = 0
    var winner = -1
    for player_id in _turn_order:
        if _is_player_alive(player_id):
            alive += 1
            winner = player_id
    if alive <= 1:
        emit_signal("game_ended", winner)
        return true
    return false

func _is_player_alive(player_id: int) -> bool:
    # Check with health system
    return true  # Placeholder

## 5-Player Specific

func get_player_positions() -> Array[Vector3]:
    """Return 5 player positions for pentagon layout"""
    var positions = []
    var radius = 2.5
    for i in range(5):
        var angle = i * (2.0 * PI / 5.0) - PI / 2.0  # Start at top
        positions.append(Vector3(
            radius * cos(angle),
            0,
            radius * sin(angle)
        ))
    return positions

func get_seat_rotations() -> Array[float]:
    """Return seat rotations for 5 players"""
    var rotations = []
    for i in range(5):
        rotations.append(i * (2.0 * PI / 5.0))
    return rotations
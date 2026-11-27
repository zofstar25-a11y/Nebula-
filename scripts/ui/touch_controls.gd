extends Control

@export var player_path: NodePath = NodePath("../Player")
var player: CharacterBody3D
var pointer_id: int = -1
var origin := Vector2.ZERO
var direction := Vector2.ZERO
var running := false

func _ready() -> void:
    player = get_node_or_null(player_path)
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
    var center := Vector2(110, size.y - 120)
    draw_circle(center, 78.0, Color(0.1, 0.7, 0.9, 0.20))
    draw_arc(center, 78.0, 0.0, TAU, 64, Color(0.5, 0.9, 1.0, 0.8), 3.0)
    draw_circle(center + direction * 48.0, 31.0, Color(0.3, 0.85, 1.0, 0.75))
    draw_circle(Vector2(size.x - 90, size.y - 105), 44.0, Color(0.4, 0.9, 0.7, 0.5))
    draw_circle(Vector2(size.x - 90, size.y - 215), 37.0, Color(1.0, 0.75, 0.3, 0.5))

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < size.x * 0.5 and pointer_id == -1:
                pointer_id = event.index
                origin = Vector2(110, size.y - 120)
                _move_stick(event.position)
            elif event.position.distance_to(Vector2(size.x - 90, size.y - 105)) < 60:
                if player: player.request_jump()
            elif event.position.distance_to(Vector2(size.x - 90, size.y - 215)) < 55:
                running = not running
                if player: player.set_touch_running(running)
        elif event.index == pointer_id:
            pointer_id = -1
            direction = Vector2.ZERO
            if player: player.set_touch_direction(direction)
            queue_redraw()
    elif event is InputEventScreenDrag and event.index == pointer_id:
        _move_stick(event.position)

func _move_stick(pos: Vector2) -> void:
    direction = ((pos - origin) / 65.0).limit_length(1.0)
    if player: player.set_touch_direction(direction)
    queue_redraw()

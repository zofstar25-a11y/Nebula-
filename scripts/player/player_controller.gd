extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var run_speed: float = 7.0
@export var acceleration: float = 12.0
@export var jump_velocity: float = 4.5

var touch_direction: Vector2 = Vector2.ZERO
var touch_running: bool = false
var touch_jump: bool = false

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    if is_on_floor() and (Input.is_action_just_pressed("ui_accept") or touch_jump):
        velocity.y = jump_velocity
    touch_jump = false
    var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if touch_direction.length() > 0.1:
        input_dir = touch_direction
    var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()
    var speed := run_speed if touch_running else walk_speed
    velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
    velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
    if direction.length_squared() > 0.01:
        $Visual.rotation.y = lerp_angle($Visual.rotation.y, atan2(-direction.x, -direction.z), 10.0 * delta)
    move_and_slide()

func set_touch_direction(value: Vector2) -> void:
    touch_direction = value.limit_length(1.0)

func set_touch_running(value: bool) -> void:
    touch_running = value

func request_jump() -> void:
    touch_jump = true

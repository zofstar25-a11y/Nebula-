extends Node3D
# Independent minimal rendering test: does not load the original island.
func _ready() -> void:
    var cam := Camera3D.new()
    cam.position = Vector3(0, 0, 10)
    add_child(cam)
    cam.current = true
    cam.look_at(Vector3.ZERO)
    var ball := MeshInstance3D.new()
    ball.mesh = SphereMesh.new()
    var mat := StandardMaterial3D.new()
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color = Color(1, 0.12, 0.06)
    ball.material_override = mat
    add_child(ball)
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color(0.05, 0.15, 0.25)
    env.environment = e
    add_child(env)
    var ui := CanvasLayer.new()
    add_child(ui)
    var label := Label.new()
    label.text = "NEBULA TEST MINIMAL GODOT : sphere rouge au centre ?"
    label.position = Vector2(16, 60)
    ui.add_child(label)

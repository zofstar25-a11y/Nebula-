extends CanvasLayer
# NEBULA: runtime diagnostics, visible on Android and Web.
var label: Label
var elapsed := 0.0

func _ready() -> void:
    label = Label.new()
    label.name = "IslandDiagnostics"
    label.position = Vector2(12, 12)
    label.add_theme_color_override("font_color", Color(1, 1, 1))
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0))
    label.add_theme_constant_override("shadow_offset_x", 2)
    label.add_theme_constant_override("shadow_offset_y", 2)
    label.add_theme_font_size_override("font_size", 18)
    add_child(label)
    _update_status()

func _process(delta: float) -> void:
    elapsed += delta
    if elapsed > 1.0:
        elapsed = 0.0
        _update_status()

func _update_status() -> void:
    var island := get_parent() as Node3D
    if island == null:
        label.text = "NEBULA: scene racine introuvable"
        return
    var meshes := 0
    var visible_meshes := 0
    for node in island.get_children():
        if node is MeshInstance3D and node.mesh != null:
            meshes += 1
            if node.is_visible_in_tree():
                visible_meshes += 1
    var camera := island.get_node_or_null("PreviewCamera") as Camera3D
    var camera_status := "camera absente"
    if camera != null:
        camera_status = "camera active: %s | pos=%s | regarde=%s" % [str(camera.current), str(camera.global_position), str(-camera.global_transform.basis.z)]
    var probe := island.get_node_or_null("WebGLVisibilityProbe") as MeshInstance3D
    var extra := "probe absent"
    if camera != null and probe != null:
        var center := camera.unproject_position(probe.global_position)
        var behind := camera.is_position_behind(probe.global_position)
        extra = "probe ecran=(%.0f,%.0f) derriere=%s visible=%s | viewport=%s" % [center.x, center.y, str(behind), str(probe.is_visible_in_tree()), str(camera.get_viewport().get_visible_rect().size)]
    label.text = "NEBULA Godot 4.3 | objets 3D: %d visibles: %d | %s\n%s" % [meshes, visible_meshes, camera_status, extra]

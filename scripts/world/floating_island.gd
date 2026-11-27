extends Node3D
# NEBULA - prototype d'ile flottante. Scene independante de l'accueil.
# Le rendu est une base geometrique, pas encore la reproduction du concept art.
@export var island_radius: float = 15.0
@export var island_depth: float = 10.0
@export var segments: int = 48
@export var rings: int = 7

func _ready() -> void:
    _build_island()

func _build_island() -> void:
    var mesh := ArrayMesh.new()
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var colors := PackedColorArray()
    var indices := PackedInt32Array()
    var ring_count := rings + 1
    for ring in range(ring_count):
        var t := float(ring) / float(rings)
        var radius := island_radius * (1.0 - 0.96 * t)
        var y := -island_depth * t * t
        for step in range(segments):
            var angle := TAU * float(step) / float(segments)
            var noise := 1.0 + 0.055 * sin(angle * 7.0 + t * 4.0) + 0.035 * cos(angle * 11.0)
            vertices.append(Vector3(cos(angle) * radius * noise, y, sin(angle) * radius * noise))
            colors.append(Color(0.31, 0.28, 0.39).lerp(Color(0.13, 0.17, 0.24), t))
    for ring in range(rings):
        for step in range(segments):
            var a := ring * segments + step
            var b := ring * segments + (step + 1) % segments
            var c := (ring + 1) * segments + step
            var d := (ring + 1) * segments + (step + 1) % segments
            indices.append_array(PackedInt32Array([a, b, c, b, d, c]))
    # Plateau superieur triangule en eventail
    var center := vertices.size()
    vertices.append(Vector3.ZERO)
    colors.append(Color(0.23, 0.40, 0.36))
    for step in range(segments):
        indices.append_array(PackedInt32Array([center, step, (step + 1) % segments]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_COLOR] = colors
    arrays[Mesh.ARRAY_INDEX] = indices
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    mesh.surface_set_material(0, material)
    var visual := MeshInstance3D.new()
    visual.name = "FloatingIslandVisual"
    visual.mesh = mesh
    add_child(visual)
    # Collision plane stable pour les premiers essais de deplacement
    var ground := StaticBody3D.new()
    ground.name = "WalkablePlateau"
    var collider := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = island_radius * 0.9
    shape.height = 0.5
    collider.shape = shape
    collider.position.y = -0.25
    ground.add_child(collider)
    add_child(ground)

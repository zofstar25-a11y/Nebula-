extends Node3D
# NEBULA - prototype d'ile flottante. Scene independante de l'accueil.
# Le rendu est une base geometrique, pas encore la reproduction du concept art.
@export var island_radius: float = 15.0
@export var island_depth: float = 10.0
@export var segments: int = 48
@export var rings: int = 7

func _ready() -> void:
    _build_island()
    _add_landscape_details()
    var camera := get_node_or_null("PreviewCamera") as Camera3D
    if camera:
        camera.look_at(Vector3(0, -2, 0), Vector3.UP)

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

func _add_landscape_details() -> void:
    # Details simples et reproductibles pour la premiere previsualisation.
    var rng := RandomNumberGenerator.new()
    rng.seed = 27011
    for i in range(22):
        var angle := rng.randf_range(0.0, TAU)
        var distance := rng.randf_range(3.0, island_radius * 0.78)
        var position_3d := Vector3(cos(angle) * distance, 0.0, sin(angle) * distance)
        var trunk := MeshInstance3D.new()
        trunk.name = "TreeTrunk_%02d" % i
        var trunk_mesh := CylinderMesh.new()
        trunk_mesh.top_radius = 0.12
        trunk_mesh.bottom_radius = 0.20
        trunk_mesh.height = 1.8
        trunk.mesh = trunk_mesh
        trunk.position = position_3d + Vector3(0, 0.9, 0)
        var bark := StandardMaterial3D.new()
        bark.albedo_color = Color(0.28, 0.21, 0.29)
        trunk.material_override = bark
        add_child(trunk)
        var crown := MeshInstance3D.new()
        crown.name = "TreeCrown_%02d" % i
        var crown_mesh := SphereMesh.new()
        crown_mesh.radius = rng.randf_range(0.75, 1.25)
        crown_mesh.height = crown_mesh.radius * 2.0
        crown.mesh = crown_mesh
        crown.position = position_3d + Vector3(0, 2.1, 0)
        var leaves := StandardMaterial3D.new()
        leaves.albedo_color = Color(0.16, rng.randf_range(0.35, 0.56), 0.42)
        crown.material_override = leaves
        add_child(crown)
    for i in range(13):
        var angle := TAU * float(i) / 13.0
        var rock := MeshInstance3D.new()
        rock.name = "FloatingRock_%02d" % i
        var rock_mesh := SphereMesh.new()
        rock_mesh.radius = rng.randf_range(0.45, 1.3)
        rock_mesh.height = rock_mesh.radius * 1.7
        rock.mesh = rock_mesh
        rock.position = Vector3(cos(angle) * rng.randf_range(17.0, 23.0), rng.randf_range(-8.0, 2.0), sin(angle) * rng.randf_range(17.0, 23.0))
        var stone := StandardMaterial3D.new()
        stone.albedo_color = Color(0.26, 0.25, 0.37)
        rock.material_override = stone
        add_child(rock)

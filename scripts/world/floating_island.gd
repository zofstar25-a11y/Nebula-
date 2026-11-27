extends Node3D
# NEBULA: second visual prototype, isolated from approved home scene.
@export var island_radius: float = 15.0
@export var island_depth: float = 14.0
@export var segments: int = 64
@export var rings: int = 13

func _ready() -> void:
    _build_island()
    _add_landscape_details()
    var camera := get_node_or_null("PreviewCamera") as Camera3D
    if camera:
        camera.look_at(Vector3(0, -3, 0), Vector3.UP)
    _set_atmosphere()

func _make_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.94
    return material

func _build_island() -> void:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rock := _make_material(Color(0.37, 0.34, 0.43))
    tool.set_material(rock)
    for ring in range(rings):
        var t0 := float(ring) / float(rings)
        var t1 := float(ring + 1) / float(rings)
        for step in range(segments):
            var a0 := TAU * float(step) / float(segments)
            var a1 := TAU * float(step + 1) / float(segments)
            var p0 := _rock_point(t0, a0)
            var p1 := _rock_point(t0, a1)
            var p2 := _rock_point(t1, a0)
            var p3 := _rock_point(t1, a1)
            for v in [p0, p2, p1, p1, p2, p3]:
                tool.add_vertex(v)
    tool.generate_normals()
    var visual := MeshInstance3D.new()
    visual.name = "RuggedRockUnderside"
    visual.mesh = tool.commit()
    add_child(visual)
    var surface := CylinderMesh.new()
    surface.top_radius = island_radius * 0.94
    surface.bottom_radius = island_radius * 0.98
    surface.height = 0.5
    surface.radial_segments = segments
    var meadow := MeshInstance3D.new()
    meadow.name = "GrassPlateau"
    meadow.mesh = surface
    meadow.position.y = 0.12
    meadow.material_override = _make_material(Color(0.20, 0.38, 0.27))
    add_child(meadow)
    var ground := StaticBody3D.new()
    ground.name = "WalkablePlateau"
    var collider := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = island_radius * 0.93
    shape.height = 0.6
    collider.shape = shape
    collider.position.y = 0.05
    ground.add_child(collider)
    add_child(ground)

func _rock_point(t: float, angle: float) -> Vector3:
    var taper := pow(1.0 - t, 1.35)
    var radius := island_radius * (0.035 + 0.965 * taper)
    var ridge := 1.0 + 0.09 * sin(angle * 9.0 + t * 13.0) + 0.07 * cos(angle * 17.0 - t * 8.0)
    var y := -island_depth * t + 0.55 * sin(angle * 12.0 + t * 15.0) * sin(PI * t)
    return Vector3(cos(angle) * radius * ridge, y, sin(angle) * radius * ridge)

func _add_landscape_details() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 27011
    for i in range(28):
        var angle := rng.randf_range(0.0, TAU)
        var distance := rng.randf_range(2.5, island_radius * 0.78)
        var pos := Vector3(cos(angle) * distance, 0.4, sin(angle) * distance)
        var height := rng.randf_range(2.4, 4.8)
        var trunk := MeshInstance3D.new()
        trunk.name = "TreeTrunk_%02d" % i
        var trunk_mesh := CylinderMesh.new()
        trunk_mesh.top_radius = 0.12
        trunk_mesh.bottom_radius = 0.28
        trunk_mesh.height = height
        trunk.mesh = trunk_mesh
        trunk.position = pos + Vector3(0, height * 0.5, 0)
        trunk.material_override = _make_material(Color(0.26, 0.17, 0.13))
        add_child(trunk)
        var foliage := _make_material(Color(0.10 + rng.randf_range(0, 0.08), 0.29 + rng.randf_range(0, 0.17), 0.23))
        for tier in range(3):
            var crown := MeshInstance3D.new()
            crown.name = "TreeFoliage_%02d_%d" % [i, tier]
            var cone := CylinderMesh.new()
            cone.top_radius = 0.0
            cone.bottom_radius = 1.15 + (2 - tier) * 0.26
            cone.height = 1.65
            crown.mesh = cone
            crown.position = pos + Vector3(0, height * (0.52 + 0.19 * tier), 0)
            crown.material_override = foliage
            add_child(crown)
    for i in range(19):
        var angle := TAU * float(i) / 19.0
        var rock := MeshInstance3D.new()
        rock.name = "FloatingRock_%02d" % i
        var rock_mesh := SphereMesh.new()
        rock_mesh.radius = rng.randf_range(0.5, 1.4)
        rock_mesh.height = rng.randf_range(0.7, 2.4)
        rock.mesh = rock_mesh
        rock.scale = Vector3(rng.randf_range(0.65, 1.4), 1, rng.randf_range(0.6, 1.25))
        rock.rotation = Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(0, TAU), rng.randf_range(-0.8, 0.8))
        rock.position = Vector3(cos(angle) * rng.randf_range(18.0, 24.0), rng.randf_range(-9.0, 3.0), sin(angle) * rng.randf_range(18.0, 24.0))
        rock.material_override = _make_material(Color(0.33, 0.30, 0.39))
        add_child(rock)

func _set_atmosphere() -> void:
    var environment := WorldEnvironment.new()
    environment.name = "FantasyAtmosphere"
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.32, 0.48, 0.65)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.61, 0.72, 0.85)
    env.ambient_light_energy = 0.75
    environment.environment = env
    add_child(environment)

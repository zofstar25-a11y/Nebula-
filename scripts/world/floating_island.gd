extends Node3D
# NEBULA: second visual prototype, isolated from approved home scene.
@export var island_radius: float = 84.0
@export var island_depth: float = 23.0
@export var segments: int = 64
@export var rings: int = 18

func _ready() -> void:
    _build_island()
    _add_landscape_details()
    var palace_start := get_child_count()
    _add_crystal_citadel()
    _add_palace_architecture()
    _add_terrace_bridges()
    _add_palace_gothic_details()
    var palace_end := get_child_count()
    var palace_root := Node3D.new()
    palace_root.name = "ExpandedPalace"
    add_child(palace_root)
    var palace_parts: Array[Node3D] = []
    for i in range(palace_start, palace_end):
        var part := get_child(i) as Node3D
        if part != null:
            palace_parts.append(part)
    for part in palace_parts:
        part.reparent(palace_root, false)
    palace_root.scale = Vector3(2.0, 1.0, 2.0)
    _add_crystal_outcrops()
    _add_cloudscape()
    _add_cliff_details()
    _add_ground_details()
    _add_mossy_rock_details()
    _add_cliff_strata()
    _add_cliff_fins()
    _add_deep_roots()
    _add_atlas_underside()
    _add_waterfalls()
    _add_waterfall_spray()
    _add_waterfall_sources()
    _animate_water_surfaces()
    var camera := get_node_or_null("PreviewCamera") as Camera3D
    if camera:
        camera.position = Vector3(0, 8, 32)
        camera.look_at(Vector3(0, -5.0, 0), Vector3.UP)
    _set_atmosphere()
    _orbit_update()

func _make_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.94
    return material

func _build_island() -> void:
    # V3: irregular cliffs, stepped shoulders, deep tapered rocky underside.
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    tool.set_material(_make_material(Color(0.39, 0.34, 0.52)))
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
    visual.name = "MassiveJaggedCliffs"
    visual.mesh = tool.commit()
    add_child(visual)

    # Uneven grassy plateau, with a rim following the cliff silhouette.
    var meadow_tool := SurfaceTool.new()
    meadow_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var grass_material := _make_material(Color(0.32, 0.56, 0.28))
    grass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
    meadow_tool.set_material(grass_material)
    for step in range(segments):
        var a0 := TAU * float(step) / float(segments)
        var a1 := TAU * float(step + 1) / float(segments)
        var edge0 := _rock_point(0.0, a0) + Vector3.UP * 0.08
        var edge1 := _rock_point(0.0, a1) + Vector3.UP * 0.08
        var middle := Vector3(0.0, 0.25, 0.0)
        meadow_tool.add_vertex(middle)
        meadow_tool.add_vertex(edge1)
        meadow_tool.add_vertex(edge0)
        # Reverse-facing triangle too: reliable from above and below.
        meadow_tool.add_vertex(middle)
        meadow_tool.add_vertex(edge0)
        meadow_tool.add_vertex(edge1)
    meadow_tool.generate_normals()
    var meadow := MeshInstance3D.new()
    meadow.name = "IrregularGrassPlateau"
    meadow.mesh = meadow_tool.commit()
    add_child(meadow)

    # Broad, stable collision footprint for eventual player controls.
    var ground := StaticBody3D.new()
    ground.name = "WalkablePlateau"
    var collider := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = island_radius * 0.80
    shape.height = 0.6
    collider.shape = shape
    collider.position.y = -0.10
    ground.add_child(collider)
    add_child(ground)

func _rock_point(t: float, angle: float) -> Vector3:
    # V17: wide stepped stone shoulders, multiple root lobes and a compact tip.
    var upper := 1.0 - 0.36 * smoothstep(0.0, 0.55, t)
    var lower := pow(max(0.0, 1.0 - t), 1.25)
    var shoulder := lerpf(upper, lower, smoothstep(0.44, 0.97, t))
    var lobes := 1.0 + 0.2083814 * sin(angle * 3.0 + 0.7) + 0.10 * cos(angle * 5.0 - 0.4)
    var ridges := 0.10 * sin(angle * 11.0 + t * 3.0) + 0.055 * cos(angle * 19.0 - t * 4.0) + 0.035 * sin(angle * 27.0 + t * 12.0)
    var radius := island_radius * (0.055 * (1.0 - t) + shoulder * (lobes + ridges))
    var y := -island_depth * (t + 0.06 * sin(t * PI)) + 0.95 * sin(angle * 6.0 + t * 8.0) * sin(PI * t) + 0.32 * sin(angle * 15.0 + t * 17.0) * sin(PI * t)
    return Vector3(cos(angle) * radius, y, sin(angle) * radius)

func _add_landscape_details() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 27011
    for i in range(96):
        var angle := rng.randf_range(0.0, TAU)
        var distance := rng.randf_range(17.0, island_radius * 0.85)
        var pos := Vector3(cos(angle) * distance, 0.10, sin(angle) * distance)
        var height := rng.randf_range(2.8, 5.4)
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
        var foliage := _make_material(Color(0.70 + rng.randf_range(0.0, 0.22), 0.17 + rng.randf_range(0.0, 0.18), 0.58 + rng.randf_range(0.0, 0.25)))
        for tier in range(4):
            var crown := MeshInstance3D.new()
            crown.name = "TreeFoliage_%02d_%d" % [i, tier]
            var blossom := SphereMesh.new()
            blossom.radial_segments = 9
            blossom.rings = 5
            blossom.radius = 1.2 - float(tier) * 0.13
            blossom.height = 1.15
            crown.mesh = blossom
            crown.position = pos + Vector3((float(tier % 2) - 0.5) * 0.65, height * (0.65 + 0.09 * tier), (float(tier % 3) - 1.0) * 0.45)
            crown.material_override = foliage
            add_child(crown)
    for i in range(19):
        var angle := TAU * float(i) / 19.0
        var rock := MeshInstance3D.new()
        rock.name = "FloatingRock_%02d" % i
        var rock_mesh := SphereMesh.new()
        rock_mesh.radial_segments = 6
        rock_mesh.rings = 3
        rock_mesh.radius = rng.randf_range(0.5, 1.4)
        rock_mesh.height = rng.randf_range(0.7, 2.4)
        rock.mesh = rock_mesh
        rock.scale = Vector3(rng.randf_range(0.65, 1.4), 1, rng.randf_range(0.6, 1.25))
        rock.rotation = Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(0, TAU), rng.randf_range(-0.8, 0.8))
        rock.position = Vector3(cos(angle) * rng.randf_range(36.0, 44.0), rng.randf_range(-9.0, 3.0), sin(angle) * rng.randf_range(36.0, 44.0))
        rock.material_override = _make_material(Color(0.33, 0.30, 0.39))
        add_child(rock)

func _add_crystal_citadel() -> void:
    # V23: distant luminous spires echo the approved NEBULA illustration.
    var stone := _make_material(Color(0.23, 0.28, 0.51))
    var glow := StandardMaterial3D.new()
    glow.albedo_color = Color(0.24, 0.78, 1.0)
    glow.emission_enabled = true
    glow.emission = Color(0.08, 0.55, 1.0)
    glow.emission_energy_multiplier = 2.8
    for i in range(13):
        var angle := TAU * float(i) / 13.0
        var distance := 2.0 + float(i % 3) * 1.3
        var height := 9.900 + float((i * 7) % 7) * 2.2
        var tower := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.top_radius = 0.24
        mesh.bottom_radius = 0.47
        mesh.height = height
        tower.mesh = mesh
        tower.position = Vector3(cos(angle) * distance, height * 0.5, sin(angle) * distance)
        tower.material_override = stone
        add_child(tower)
        var crystal := MeshInstance3D.new()
        var tip := CylinderMesh.new()
        tip.top_radius = 0.0
        tip.bottom_radius = 0.42
        tip.height = 2.7
        crystal.mesh = tip
        crystal.position = tower.position + Vector3.UP * (height * 0.5 + 0.8)
        crystal.material_override = glow
        add_child(crystal)

func _add_palace_architecture() -> void:
    # NEBULA reference: layered ivory arcades, entrance, side towers and elevated terraces.
    var ivory := _make_material(Color(0.88, 0.78, 0.91))
    var violet := _make_material(Color(0.55, 0.32, 0.81))
    var glow := StandardMaterial3D.new()
    glow.albedo_color = Color(0.18, 0.78, 1.0)
    glow.emission_enabled = true
    glow.emission = Color(0.12, 0.64, 1.0)
    glow.emission_energy_multiplier = 2.6
    for level in range(3):
        var base := MeshInstance3D.new()
        var floor_mesh := CylinderMesh.new()
        floor_mesh.top_radius = 6.0688531 - float(level) * 1.4
        floor_mesh.bottom_radius = 6.0 - float(level) * 1.4
        floor_mesh.height = 0.55
        base.mesh = floor_mesh
        base.position = Vector3(0.0, 0.55 + float(level) * 2.7, 0.0)
        base.material_override = ivory
        add_child(base)
        var pillars := 12 - level * 2
        var radius := 4.8 - float(level) * 1.35
        for j in range(pillars):
            var a := TAU * float(j) / float(pillars)
            var pillar := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.22
            cylinder.bottom_radius = 0.31
            cylinder.height = 2.65
            pillar.mesh = cylinder
            pillar.position = Vector3(cos(a) * radius, 1.95 + float(level) * 2.7, sin(a) * radius)
            pillar.material_override = ivory
            add_child(pillar)
            var window := MeshInstance3D.new()
            var gem := SphereMesh.new()
            gem.radius = 0.17
            gem.height = 0.45
            window.mesh = gem
            window.position = pillar.position + Vector3(0, 0.75, 0)
            window.material_override = glow
            add_child(window)
    for i in range(7):
        var a := TAU * float(i) / 7.0
        var distance := 7.0 + float(i % 2) * 1.2
        var tower := MeshInstance3D.new()
        var body := CylinderMesh.new()
        body.top_radius = 0.53
        body.bottom_radius = 0.78
        body.height = 5.64310016 + float(i % 3) * 1.15
        tower.mesh = body
        tower.position = Vector3(cos(a) * distance, body.height * 0.5, sin(a) * distance)
        tower.material_override = ivory
        add_child(tower)
        var roof := MeshInstance3D.new()
        var spire := CylinderMesh.new()
        spire.top_radius = 0.0
        spire.bottom_radius = 0.84
        spire.height = 3.4
        roof.mesh = spire
        roof.position = tower.position + Vector3.UP * (body.height * 0.5 + 1.3)
        roof.material_override = violet
        add_child(roof)

func _add_terrace_bridges() -> void:
    # Official multi-angle reference: pale stone arcades connecting raised garden terraces.
    var stone := _make_material(Color(0.88, 0.77, 0.90))
    var trim := _make_material(Color(0.54, 0.36, 0.72))
    for side in [-1, 1]:
        var bridge := MeshInstance3D.new()
        var deck := BoxMesh.new()
        deck.size = Vector3(7.2, 0.34, 1.7)
        bridge.mesh = deck
        bridge.position = Vector3(float(side) * 8.1, 1.25, -0.4)
        bridge.material_override = stone
        add_child(bridge)
        for j in range(4):
            var x := float(side) * (5.6 + float(j) * 1.65)
            for z in [-0.7, 0.7]:
                var column := MeshInstance3D.new()
                var shaft := CylinderMesh.new()
                shaft.top_radius = 0.15
                shaft.bottom_radius = 0.19
                shaft.height = 1.9
                column.mesh = shaft
                column.position = Vector3(x, 0.15, z - 0.4)
                column.material_override = stone
                add_child(column)
            var railing := MeshInstance3D.new()
            var rail := BoxMesh.new()
            rail.size = Vector3(0.35, 0.18, 1.9)
            railing.mesh = rail
            railing.position = Vector3(x, 1.65, -0.4)
            railing.material_override = trim
            add_child(railing)

func _add_palace_gothic_details() -> void:
    # Multi-angle reference: vertical ivory tracery, pointed arch portals and violet finials.
    var ivory := _make_material(Color(0.91, 0.82, 0.94))
    var blue := StandardMaterial3D.new()
    blue.albedo_color = Color(0.27, 0.74, 1.0)
    blue.emission_enabled = true
    blue.emission = Color(0.13, 0.57, 0.95)
    blue.emission_energy_multiplier = 1.8
    for level in range(3):
        var count := 12 - level * 2
        var radius := 4.8 - float(level) * 1.35
        for j in range(count):
            var a := TAU * (float(j) + 0.5) / float(count)
            var center := Vector3(cos(a) * radius, 2.0 + float(level) * 2.7, sin(a) * radius)
            var lancet := MeshInstance3D.new()
            var tip := CylinderMesh.new()
            tip.top_radius = 0.0
            tip.bottom_radius = 0.36
            tip.height = 1.35
            lancet.mesh = tip
            lancet.position = center + Vector3.UP * 0.65
            lancet.material_override = ivory
            add_child(lancet)
            var glass := MeshInstance3D.new()
            var pane := SphereMesh.new()
            pane.radius = 0.24
            pane.height = 0.78
            glass.mesh = pane
            glass.position = center + Vector3.UP * 0.04
            glass.material_override = blue
            add_child(glass)
    for j in range(8):
        var a := TAU * float(j) / 8.0
        var spire := MeshInstance3D.new()
        var point := CylinderMesh.new()
        point.top_radius = 0.0
        point.bottom_radius = 0.35
        point.height = 2.6
        spire.mesh = point
        spire.position = Vector3(cos(a) * 2.1, 9.2, sin(a) * 2.1)
        spire.material_override = ivory
        add_child(spire)

func _add_crystal_outcrops() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 27104
    var crystal := StandardMaterial3D.new()
    crystal.albedo_color = Color(0.15, 0.72, 1.0)
    crystal.emission_enabled = true
    crystal.emission = Color(0.03, 0.55, 1.0)
    crystal.emission_energy_multiplier = 2.4
    for i in range(45):
        var a := rng.randf_range(0.0, TAU)
        var depth := rng.randf_range(0.2, 0.9)
        var point := _rock_point(depth, a)
        var shard := MeshInstance3D.new()
        var shape := CylinderMesh.new()
        shape.top_radius = 0.0
        shape.bottom_radius = rng.randf_range(0.15, 0.46)
        shape.height = rng.randf_range(0.65, 2.3)
        shard.mesh = shape
        shard.position = point + Vector3(cos(a) * 0.25, 0.0, sin(a) * 0.25)
        shard.rotation.z = rng.randf_range(-0.5, 0.5)
        shard.material_override = crystal
        add_child(shard)

func _add_cloudscape() -> void:
    # V24: distant cloud layers and secondary floating fragments.
    var rng := RandomNumberGenerator.new()
    rng.seed = 27024
    var mist := StandardMaterial3D.new()
    mist.albedo_color = Color(0.60, 0.49, 0.80, 0.20)
    mist.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mist.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    for i in range(46):
        var cloud := MeshInstance3D.new()
        var puff := SphereMesh.new()
        puff.radial_segments = 12
        puff.rings = 6
        puff.radius = rng.randf_range(3.8, 7.5)
        cloud.mesh = puff
        cloud.scale = Vector3(rng.randf_range(0.85, 1.4), rng.randf_range(0.55, 0.9), rng.randf_range(0.8, 1.4))
        cloud.position = Vector3(rng.randf_range(-55.0, 55.0), rng.randf_range(-25.0, -17.0), rng.randf_range(-38.0, -24.0))
        cloud.material_override = mist
        add_child(cloud)

func _add_cliff_details() -> void:
    # Irregular stone slabs break up the smooth cone silhouette.
    var rng := RandomNumberGenerator.new()
    rng.seed = 27012
    var stone := _make_material(Color(0.35, 0.31, 0.53))
    for i in range(26):
        var angle := rng.randf_range(0.0, TAU)
        var depth := rng.randf_range(0.10, 0.74)
        var anchor := _rock_point(depth, angle)
        var slab := MeshInstance3D.new()
        slab.name = "CliffSlab_%02d" % i
        var prism := SphereMesh.new()
        prism.radial_segments = 5
        prism.rings = 2
        prism.radius = 1.0
        prism.height = 2.0
        slab.mesh = prism
        slab.scale = Vector3(rng.randf_range(0.65, 1.3), rng.randf_range(0.9, 2.1), rng.randf_range(0.35, 0.85))
        slab.position = anchor - Vector3(cos(angle), 0.0, sin(angle)) * 0.38
        slab.rotation = Vector3(rng.randf_range(-0.5, 0.5), -angle, rng.randf_range(-0.4, 0.4))
        slab.material_override = stone
        add_child(slab)
    # Low poly shrubs and varied ground cover for visual depth.
    var foliage := _make_material(Color(0.14, 0.40, 0.30))
    for i in range(220):
        var angle := rng.randf_range(0.0, TAU)
        var distance := rng.randf_range(1.5, island_radius * 0.72)
        var shrub := MeshInstance3D.new()
        shrub.name = "Shrub_%02d" % i
        var bush := SphereMesh.new()
        bush.radius = rng.randf_range(0.18, 0.42)
        bush.height = bush.radius * 1.5
        shrub.mesh = bush
        shrub.position = Vector3(cos(angle) * distance, 0.36, sin(angle) * distance)
        shrub.material_override = foliage
        add_child(shrub)

func _add_ground_details() -> void:
    # V9: small plants and flower patches break up the featureless grass.
    var rng := RandomNumberGenerator.new()
    rng.seed = 27019
    var grasses := [
        _make_material(Color(0.22, 0.47, 0.28)),
        _make_material(Color(0.30, 0.52, 0.32)),
        _make_material(Color(0.16, 0.35, 0.25))
    ]
    var petals := [
        _make_material(Color(1.0, 0.36, 0.78)),
        _make_material(Color(0.48, 0.85, 1.0))
    ]
    for i in range(720):
        var angle := rng.randf_range(0.0, TAU)
        var distance := sqrt(rng.randf()) * island_radius * 0.76
        var plant := MeshInstance3D.new()
        plant.name = "GroundPlant_%03d" % i
        var blade := CylinderMesh.new()
        blade.top_radius = 0.0
        blade.bottom_radius = rng.randf_range(0.07, 0.17)
        blade.height = rng.randf_range(0.28, 0.68)
        plant.mesh = blade
        plant.position = Vector3(cos(angle) * distance, 0.26, sin(angle) * distance)
        plant.rotation.z = rng.randf_range(-0.35, 0.35)
        if i % 9 == 0:
            plant.material_override = petals[i % petals.size()]
        else:
            plant.material_override = grasses[i % grasses.size()]
        add_child(plant)

func _add_mossy_rock_details() -> void:
    # V11: irregular cliff accents with alternating rock and moss tones.
    var rng := RandomNumberGenerator.new()
    rng.seed = 27021
    var stones := [
        _make_material(Color(0.24, 0.29, 0.49)),
        _make_material(Color(0.47, 0.35, 0.60)),
        _make_material(Color(0.27, 0.37, 0.33)),
        _make_material(Color(0.38, 0.39, 0.34))
    ]
    for i in range(78):
        var angle := rng.randf_range(0.0, TAU)
        var depth := rng.randf_range(0.08, 0.76)
        var anchor := _rock_point(depth, angle)
        var chip := MeshInstance3D.new()
        chip.name = "MossyCliffFacet_%03d" % i
        var shape := SphereMesh.new()
        shape.radial_segments = 5
        shape.rings = 2
        shape.radius = 1.0
        shape.height = 1.8
        chip.mesh = shape
        chip.scale = Vector3(rng.randf_range(0.3, 0.7), rng.randf_range(0.45, 1.0), rng.randf_range(0.25, 0.55))
        chip.position = anchor - Vector3(cos(angle), 0.0, sin(angle)) * 0.26
        chip.rotation.y = angle
        chip.material_override = stones[i % stones.size()]
        add_child(chip)

func _add_cliff_strata() -> void:
    # NEBULA: broken stratified cliff ledges and vertical rock seams.
    var rng := RandomNumberGenerator.new()
    rng.seed = 27127
    var layers := [
        _make_material(Color(0.23, 0.23, 0.39)),
        _make_material(Color(0.36, 0.31, 0.51)),
        _make_material(Color(0.44, 0.38, 0.57))
    ]
    for i in range(115):
        var angle := rng.randf_range(0.0, TAU)
        var depth := rng.randf_range(0.05, 0.84)
        var anchor := _rock_point(depth, angle)
        var ledge := MeshInstance3D.new()
        var shape := BoxMesh.new()
        shape.size = Vector3(rng.randf_range(0.65, 1.9), rng.randf_range(0.24, 0.72), rng.randf_range(0.3, 0.8))
        ledge.mesh = shape
        ledge.position = anchor + Vector3(cos(angle) * 0.16, 0.0, sin(angle) * 0.16)
        ledge.rotation.y = -angle
        ledge.rotation.z = rng.randf_range(-0.24, 0.24)
        ledge.material_override = layers[i % layers.size()]
        add_child(ledge)

func _add_cliff_fins() -> void:
    # Reference side/underside views: irregular tapered rocky roots below the rim.
    var rng := RandomNumberGenerator.new()
    rng.seed = 27310
    var tones := [
        _make_material(Color(0.37, 0.32, 0.49)),
        _make_material(Color(0.48, 0.40, 0.56)),
        _make_material(Color(0.30, 0.29, 0.46))
    ]
    for i in range(70):
        var angle := rng.randf_range(0.0, TAU)
        var depth := rng.randf_range(0.28, 0.78)
        var anchor := _rock_point(depth, angle)
        var root := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.top_radius = rng.randf_range(0.42, 1.05)
        mesh.bottom_radius = 0.03
        mesh.height = rng.randf_range(3.0, 7.5)
        mesh.radial_segments = 5
        root.mesh = mesh
        root.position = anchor + Vector3.DOWN * mesh.height * 0.38
        root.rotation.z = rng.randf_range(-0.22, 0.22)
        root.material_override = tones[i % tones.size()]
        add_child(root)

func _add_waterfalls() -> void:
    # V6: ribbon meshes instead of rigid boxes, with taper and sideways drift.
    var water := StandardMaterial3D.new()
    water.albedo_color = Color(0.12, 0.72, 1.0, 0.90)
    water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    water.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    water.cull_mode = BaseMaterial3D.CULL_DISABLED
    var foam := StandardMaterial3D.new()
    foam.albedo_color = Color(0.91, 0.99, 1.0, 0.82)
    foam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    foam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    foam.cull_mode = BaseMaterial3D.CULL_DISABLED
    for i in range(4):
        var angle := 0.55 + float(i) * TAU / 4.0
        var edge := _rock_point(0.0, angle)
        var tangent := Vector3(-sin(angle), 0.0, cos(angle))
        var outward := Vector3(cos(angle), 0.0, sin(angle))
        var tool := SurfaceTool.new()
        tool.begin(Mesh.PRIMITIVE_TRIANGLES)
        tool.set_material(water)
        var steps := 48
        var fall_length := 20.0 + float(i) * 1.2
        for step in range(steps):
            var t0 := float(step) / float(steps)
            var t1 := float(step + 1) / float(steps)
            var p00 := _waterfall_point(edge, outward, tangent, t0, fall_length, -1.0, i)
            var p01 := _waterfall_point(edge, outward, tangent, t0, fall_length, 1.0, i)
            var p10 := _waterfall_point(edge, outward, tangent, t1, fall_length, -1.0, i)
            var p11 := _waterfall_point(edge, outward, tangent, t1, fall_length, 1.0, i)
            var points := [p00, p10, p01, p01, p10, p11]
            var coords := [Vector2(0,t0), Vector2(0,t1), Vector2(1,t0), Vector2(1,t0), Vector2(0,t1), Vector2(1,t1)]
            for k in range(6):
                tool.set_uv(coords[k])
                tool.add_vertex(points[k])
        tool.generate_normals()
        var fall := MeshInstance3D.new()
        fall.name = "WaterfallRibbon_%02d" % i
        fall.mesh = tool.commit()
        add_child(fall)
        # Thin whitewater filaments help the broad ribbon read as flowing water.
        for strand in range(11):
            var filament := SurfaceTool.new()
            filament.begin(Mesh.PRIMITIVE_TRIANGLES)
            filament.set_material(foam)
            var side_center := -0.94 + float(strand) * 0.18
            for step in range(48):
                var t0 := float(step) / 48.0
                var t1 := float(step + 1) / 48.0
                var a := _waterfall_point(edge, outward, tangent, t0, fall_length, side_center, i)
                var b := _waterfall_point(edge, outward, tangent, t0, fall_length, side_center + 0.042, i)
                var c := _waterfall_point(edge, outward, tangent, t1, fall_length, side_center, i)
                var d := _waterfall_point(edge, outward, tangent, t1, fall_length, side_center + 0.042, i)
                for v in [a, c, b, b, c, d]:
                    filament.add_vertex(v + outward * 0.035)
            filament.generate_normals()
            var streak := MeshInstance3D.new()
            streak.name = "WaterfallFoam_%02d_%02d" % [i, strand]
            streak.mesh = filament.commit()
            add_child(streak)

func _add_waterfall_spray() -> void:
    # V12: suspended droplets and mist near the lower ends of the falls.
    var rng := RandomNumberGenerator.new()
    rng.seed = 27022
    var mist := StandardMaterial3D.new()
    mist.albedo_color = Color(0.77, 0.95, 1.0, 0.50)
    mist.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mist.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    for i in range(4):
        var angle := 0.55 + float(i) * TAU / 4.0
        var edge := _rock_point(0.0, angle)
        var outward := Vector3(cos(angle), 0.0, sin(angle))
        var tangent := Vector3(-sin(angle), 0.0, cos(angle))
        var fall_length := 20.0 + float(i) * 1.2
        var base := _waterfall_point(edge, outward, tangent, 0.96, fall_length, 0.0, i)
        for j in range(96):
            var droplet := MeshInstance3D.new()
            droplet.name = "FallSpray_%02d_%02d" % [i, j]
            var mesh := SphereMesh.new()
            mesh.radial_segments = 6
            mesh.rings = 3
            mesh.radius = rng.randf_range(0.09, 0.38)
            mesh.height = mesh.radius * rng.randf_range(1.2, 2.3)
            droplet.mesh = mesh
            droplet.position = base + tangent * rng.randf_range(-2.4, 2.4) + outward * rng.randf_range(-0.5, 1.6) + Vector3.UP * rng.randf_range(-1.2, 1.8)
            droplet.material_override = mist
            add_child(droplet)

func _add_waterfall_sources() -> void:
    # V13: shallow turquoise pools at the top of each waterfall.
    var pool_material := StandardMaterial3D.new()
    pool_material.albedo_color = Color(0.23, 0.68, 0.77, 0.82)
    pool_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    pool_material.roughness = 0.18
    pool_material.cull_mode = BaseMaterial3D.CULL_DISABLED
    var rim_material := _make_material(Color(0.22, 0.41, 0.29))
    for i in range(4):
        var angle := 0.55 + float(i) * TAU / 4.0
        var edge := _rock_point(0.0, angle)
        var inward := Vector3(-cos(angle), 0.0, -sin(angle))
        var source := edge + inward * 1.8 + Vector3.UP * 0.34
        var pool := MeshInstance3D.new()
        pool.name = "WaterfallSourcePool_%02d" % i
        var disc := CylinderMesh.new()
        disc.top_radius = 2.8
        disc.bottom_radius = 2.8
        disc.height = 0.08
        pool.mesh = disc
        pool.position = source
        pool.scale = Vector3(1.35, 1.0, 0.82)
        pool.rotation.y = angle + 0.4
        pool.material_override = pool_material
        add_child(pool)
        for j in range(9):
            var a := TAU * float(j) / 9.0
            var tuft := MeshInstance3D.new()
            tuft.name = "SourceReeds_%02d_%02d" % [i, j]
            var reed := CylinderMesh.new()
            reed.top_radius = 0.0
            reed.bottom_radius = 0.16
            reed.height = 0.65 + 0.12 * sin(float(j) * 2.0)
            tuft.mesh = reed
            tuft.position = source + Vector3(cos(a) * (2.0 + 0.35 * sin(float(j) * 2.1)), 0.3, sin(a) * (1.6 + 0.22 * cos(float(j) * 1.7)))
            tuft.material_override = rim_material
            add_child(tuft)

func _waterfall_point(edge: Vector3, outward: Vector3, tangent: Vector3, t: float, length: float, side: float, index: int) -> Vector3:
    # V21: near-vertical free-falling water, anchored at the cliff lip.
    # A slight outward drift keeps the water in front of the upper rock wall.
    var width := (2.8 - 0.65 * t) + 0.19 * sin(t * 18.0 + float(index))
    var ripple := 0.26627963 * sin(t * 33.0 + float(index) * 1.7 + side * 3.0) + 0.065 * cos(t * 61.0 + side * 7.0)
    var offset := 0.35 + 2.2 * t + 0.19 * sin(t * 13.0 + float(index))
    return edge + Vector3.DOWN * length * t + outward * offset + tangent * (side * width + ripple)

func _set_atmosphere() -> void:
    var environment := WorldEnvironment.new()
    environment.name = "FantasyAtmosphere"
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.035, 0.014, 0.13)
    sky_material.sky_horizon_color = Color(0.31, 0.17, 0.49)
    sky_material.ground_bottom_color = Color(0.09, 0.035, 0.19)
    sky_material.ground_horizon_color = Color(0.34, 0.23, 0.54)
    sky_material.use_debanding = true
    sky.sky_material = sky_material
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.46, 0.42, 0.78)
    env.ambient_light_energy = 1.2
    environment.environment = env
    add_child(environment)

# Independent orbit controls; no geometry changes.
var orbit_yaw: float = 0.0
var orbit_pitch: float = 0.22
var orbit_distance: float = 234.8
var orbit_touches: Dictionary = {}
var orbit_target := Vector3(0, -5, 0)

func _orbit_update() -> void:
    var cam := get_node_or_null("PreviewCamera") as Camera3D
    if cam == null:
        return
    var rotation_basis := Basis(Vector3.UP, orbit_yaw) * Basis(Vector3.RIGHT, -orbit_pitch)
    cam.transform = Transform3D(rotation_basis, orbit_target + rotation_basis.z * orbit_distance)
    cam.h_offset = 0.0
    cam.v_offset = 0.0
    cam.far = 5000.0
    cam.near = 0.05

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            orbit_touches[event.index] = event.position
        else:
            orbit_touches.erase(event.index)
    elif event is InputEventScreenDrag:
        if not orbit_touches.has(event.index):
            return
        var previous: Vector2 = orbit_touches[event.index]
        var delta: Vector2 = event.position - previous
        if orbit_touches.size() == 1:
            orbit_yaw = wrapf(orbit_yaw - delta.x * 0.008, -PI, PI)
            orbit_pitch = wrapf(orbit_pitch + delta.y * 0.008, -PI, PI)
        elif orbit_touches.size() == 2:
            var other := Vector2.ZERO
            for key in orbit_touches:
                if key != event.index:
                    other = orbit_touches[key]
            var old_span := previous - other
            var new_span := event.position - other
            if old_span.length() > 4.0 and new_span.length() > 4.0:
                orbit_distance = clampf(orbit_distance * old_span.length() / new_span.length(), 0.5, 2000.0)
                var cam := get_node_or_null("PreviewCamera") as Camera3D
                if cam != null:
                    var pan_delta := (delta - old_span.normalized() * (new_span.length() - old_span.length())) * 0.5
                    var pan_scale := 2.0 * orbit_distance * tan(deg_to_rad(cam.fov) * 0.5) / maxf(1.0, get_viewport().get_visible_rect().size.y)
                    orbit_target += (-cam.global_transform.basis.x * pan_delta.x + cam.global_transform.basis.y * pan_delta.y) * pan_scale
        orbit_touches[event.index] = event.position
        _orbit_update()

func _add_deep_roots() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 28111
    var stone := _make_material(Color(0.31, 0.25, 0.43))
    var crystal := _make_material(Color(0.08, 0.65, 1.0))
    crystal.emission_enabled = true
    crystal.emission = Color(0.04, 0.45, 0.9)
    crystal.emission_energy_multiplier = 2.0
    for i in range(32):
        var a := TAU * float(i) / 32.0
        var anchor := _rock_point(rng.randf_range(0.48, 0.82), a)
        var root := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.radial_segments = 5
        mesh.top_radius = rng.randf_range(0.8, 2.0)
        mesh.bottom_radius = 0.02
        mesh.height = rng.randf_range(4.0, 9.0)
        root.mesh = mesh
        root.position = anchor + Vector3.DOWN * mesh.height * 0.3
        root.rotation = Vector3(rng.randf_range(-0.25, 0.25), a, rng.randf_range(-0.25, 0.25))
        root.material_override = stone
        add_child(root)
        if i % 3 == 0:
            for j in range(3):
                var gem := MeshInstance3D.new()
                var facet := CylinderMesh.new()
                facet.radial_segments = 6
                facet.top_radius = 0.0
                facet.bottom_radius = 0.35 + float(j) * 0.12
                facet.height = 1.4 + float(j) * 0.55
                gem.mesh = facet
                gem.position = anchor + Vector3(cos(a), -float(j) * 0.5, sin(a)) * 0.8
                gem.rotation.z = float(j - 1) * 0.4
                gem.material_override = crystal
                add_child(gem)

func _animate_water_surfaces() -> void:
    var shader := Shader.new()
    shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled;
void fragment() {
    float flow = UV.y * 19.0 - TIME * 3.0;
    float strands = sin(UV.x * 87.0 + sin(flow * 0.7) * 1.4);
    float waves = sin(flow + UV.x * 12.0);
    float foam = smoothstep(0.42, 0.92, strands * 0.65 + waves * 0.35);
    ALBEDO = mix(vec3(0.035, 0.48, 0.84), vec3(0.85, 0.98, 1.0), foam);
    ALPHA = 0.88;
}"""
    var mat := ShaderMaterial.new()
    mat.shader = shader
    for child in get_children():
        if child is MeshInstance3D and String(child.name).begins_with("WaterfallRibbon_"):
            child.material_override = mat

func _add_atlas_underside() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 90207
    var tones := [Color(0.48,0.39,0.52), Color(0.34,0.29,0.43), Color(0.62,0.49,0.48), Color(0.26,0.24,0.37)]
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var mat := _make_material(Color.WHITE)
    mat.vertex_color_use_as_albedo = true
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    tool.set_material(mat)
    for i in range(84):
        var a := TAU * float(i) / 84.0 + rng.randf_range(-0.035,0.035)
        var t := rng.randf_range(0.12,0.65)
        var anchor := _rock_point(t,a)
        var radial := Vector3(cos(a),0,sin(a))
        var tangent := Vector3(-sin(a),0,cos(a))
        var width := rng.randf_range(2.0,5.8)
        var length := rng.randf_range(10.0,25.0)
        var tip := anchor + Vector3.DOWN * length - radial * rng.randf_range(1.0,7.0)
        var ring: Array[Vector3] = []
        for j in range(6):
            var b := TAU * float(j)/6.0
            ring.append(anchor + (radial*cos(b)+tangent*sin(b))*width*rng.randf_range(0.75,1.2))
        for j in range(6):
            var k := (j+1)%6
            var mid0 := ring[j].lerp(tip,0.40) + radial*0.8
            var mid1 := ring[k].lerp(tip,0.40) + radial*0.8
            for v in [ring[j],ring[k],mid0,mid0,ring[k],mid1,mid0,mid1,tip]:
                tool.set_color(tones[(i+j)%tones.size()])
                tool.add_vertex(v)
    tool.generate_normals()
    var roots := MeshInstance3D.new()
    roots.name = "AtlasFacetedRockRoots"
    roots.mesh = tool.commit()
    add_child(roots)

extends SceneTree

func _initialize() -> void:
    call_deferred("_capture")

func _capture() -> void:
    var scene := load("res://scenes/floating_island_prototype.tscn") as PackedScene
    if scene == null:
        push_error("Island scene missing")
        quit(1)
        return
    var instance := scene.instantiate()
    root.add_child(instance)
    await process_frame
    await process_frame
    await process_frame
    await RenderingServer.frame_post_draw
    var img := root.get_viewport().get_texture().get_image()
    if img == null or img.is_empty():
        push_error("Unable to capture rendered viewport")
        quit(1)
        return
    var result := img.save_png("res://island-preview.png")
    if result != OK:
        push_error("Unable to save PNG: %s" % result)
        quit(1)
        return
    print("ISLAND_PREVIEW_SAVED")
    quit()

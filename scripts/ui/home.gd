extends Control

func _ready() -> void:
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	for child in get_children():
		if child is Button:
			remove_child(child)
			child.queue_free()
	var s: float = minf(size.x / 1648.0, size.y / 928.0)
	var origin: Vector2 = (size - Vector2(1648, 928) * s) / 2.0
	var names = ["Nouvelle Partie", "Continuer", "Réglages", "Histoire / Missions", "Exploration Libre"]
	for i in range(names.size()):
		_target(names[i], Rect2(1175, 273 + i * 92, 438, 82), origin, s)
	var tabs = ["Accueil", "Personnage", "Vaisseau", "Galaxie", "Inventaire", "Améliorations"]
	for i in range(tabs.size()):
		_target(tabs[i], Rect2(273 + i * 189, 790, 175, 105), origin, s)
	_target("Profil", Rect2(1388, 12, 80, 58), origin, s)
	_target("Langue", Rect2(1494, 12, 134, 58), origin, s)

func _target(label: String, area: Rect2, origin: Vector2, scale_factor: float) -> void:
	var b = Button.new()
	b.flat = true
	b.tooltip_text = label
	b.position = origin + area.position * scale_factor
	b.size = area.size * scale_factor
	b.pressed.connect(_activate.bind(label))
	add_child(b)

func _activate(label: String) -> void:
	if label == "Accueil":
		return
	if label == "Nouvelle Partie" or label == "Exploration Libre":
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		return
	var dialog = AcceptDialog.new()
	dialog.title = label
	dialog.dialog_text = "Fonctionnalité en préparation pour cette version alpha."
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

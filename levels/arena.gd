## Серая арена для плейтеста комбата: стены, игрок, два врага, HUD.
## R — рестарт сцены.
extends Node2D

const ARENA := Rect2(40, 40, 560, 280)


func _ready() -> void:
	# фон
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.08, 0.12)
	bg.size = Vector2(640, 360)
	add_child(bg)
	var floor_rect := ColorRect.new()
	floor_rect.color = Color(0.14, 0.13, 0.18)
	floor_rect.position = ARENA.position
	floor_rect.size = ARENA.size
	add_child(floor_rect)

	# стены (StaticBody2D по периметру)
	_wall(Rect2(ARENA.position.x, ARENA.position.y - 12, ARENA.size.x, 12))
	_wall(Rect2(ARENA.position.x, ARENA.end.y, ARENA.size.x, 12))
	_wall(Rect2(ARENA.position.x - 12, ARENA.position.y - 12, 12, ARENA.size.y + 24))
	_wall(Rect2(ARENA.end.x, ARENA.position.y - 12, 12, ARENA.size.y + 24))

	# игрок
	var player := Player.new()
	player.position = Vector2(150, 180)
	add_child(player)

	# камера
	var cam := Camera2D.new()
	cam.zoom = Vector2(1.0, 1.0)
	player.add_child(cam)

	# враги
	for pos: Vector2 in [Vector2(430, 140), Vector2(460, 240)]:
		var enemy := DummyEnemy.new()
		enemy.position = pos
		add_child(enemy)
		enemy.setup(player)

	# HUD
	var hud := Hud.new()
	add_child(hud)
	hud.bind(player)

	Game.player_died.connect(_on_player_died)


func _wall(r: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = r.position + r.size / 2.0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	body.add_child(shape)
	body.collision_layer = 1
	var visual := ColorRect.new()
	visual.color = Color(0.28, 0.26, 0.36)
	visual.size = r.size
	visual.position = -r.size / 2.0
	body.add_child(visual)
	add_child(body)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_R:
		get_tree().reload_current_scene()


func _on_player_died() -> void:
	var label := Label.new()
	label.text = "ВЫ УМЕРЛИ — R для рестарта"
	label.position = Vector2(240, 160)
	label.add_theme_font_size_override("font_size", 16)
	label.modulate = Color(0.7, 0.15, 0.2)
	var layer := CanvasLayer.new()
	layer.add_child(label)
	add_child(layer)

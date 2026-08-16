## Автолоад: hitstop, screen shake, глобальные события.
## Всё общение мира — через сигналы (кооп-закладка).
extends Node

signal enemy_died(enemy: Node2D)
signal player_died

var _hitstop_active := false


## Заморозка на попадании — главный ингредиент «тяжёлых» ударов (гайд 12)
func hitstop(duration := 0.07) -> void:
	if _hitstop_active:
		return
	_hitstop_active = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration * 0.05, true, false, true).timeout
	Engine.time_scale = 1.0
	_hitstop_active = false


func shake(camera: Camera2D, strength := 4.0, duration := 0.2) -> void:
	if camera == null:
		return
	var elapsed := 0.0
	var noise := FastNoiseLite.new()
	noise.seed = 900913
	while elapsed < duration:
		var t := elapsed * 60.0
		var falloff := 1.0 - elapsed / duration
		camera.offset = Vector2(
			noise.get_noise_1d(t) * strength * falloff,
			noise.get_noise_1d(t + 100.0) * strength * falloff
		)
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	camera.offset = Vector2.ZERO

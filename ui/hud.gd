## HUD: HP с «белым хвостом» (отложенный урон — читаемость + драма, гайд 9),
## стамина, подсказка управления.
class_name Hud
extends CanvasLayer

const BAR_W := 180.0
const BAR_H := 10.0

var hp_back: ColorRect
var hp_tail: ColorRect
var hp_fill: ColorRect
var st_back: ColorRect
var st_fill: ColorRect
var _tail_value := 1.0
var _hp_ratio := 1.0


func _ready() -> void:
	hp_back = _bar(Vector2(16, 16), Color(0.06, 0.04, 0.08, 0.9), BAR_W + 2)
	hp_tail = _bar(Vector2(17, 17), Color(0.95, 0.93, 0.9), BAR_W)
	hp_fill = _bar(Vector2(17, 17), Color(0.55, 0.13, 0.2), BAR_W)
	st_back = _bar(Vector2(16, 32), Color(0.06, 0.04, 0.08, 0.9), BAR_W + 2)
	st_fill = _bar(Vector2(17, 33), Color(0.24, 0.48, 0.3), BAR_W)

	var help := Label.new()
	help.text = "WASD движение · SPACE перекат · J лёгкая · L тяжёлая · I парирование"
	help.position = Vector2(16, 340)
	help.add_theme_font_size_override("font_size", 10)
	help.modulate = Color(0.7, 0.68, 0.8, 0.8)
	add_child(help)


func _bar(pos: Vector2, color: Color, width: float) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = Vector2(width, BAR_H if color.a > 0.85 else BAR_H)
	r.size.y = BAR_H - (0.0 if width > BAR_W else 2.0)
	r.color = color
	add_child(r)
	return r


func bind(player: Player) -> void:
	player.health.changed.connect(_on_hp)
	player.stamina.changed.connect(_on_stamina)


func _on_hp(value: float, max_value: float) -> void:
	_hp_ratio = value / max_value
	hp_fill.size.x = BAR_W * _hp_ratio


func _on_stamina(value: float, max_value: float) -> void:
	st_fill.size.x = BAR_W * clampf(value / max_value, 0.0, 1.0)


func _process(delta: float) -> void:
	# белый хвост медленно догоняет реальное HP
	if _tail_value > _hp_ratio:
		_tail_value = maxf(_hp_ratio, _tail_value - delta * 0.35)
	else:
		_tail_value = _hp_ratio
	hp_tail.size.x = BAR_W * _tail_value

extends Control
class_name PixelBar

var fill: ColorRect
var _w := 100
var _h := 10

func setup(w: int, h: int, color: Color) -> void:
	_w = w
	_h = h
	custom_minimum_size = Vector2(w, h)
	size = Vector2(w, h)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.06, 0.09)
	bg.size = Vector2(w, h)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	fill = ColorRect.new()
	fill.color = color
	fill.size = Vector2(w, h)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fill)

func set_value(v: float, mx: float) -> void:
	var r := 0.0 if mx <= 0.0 else clampf(v / mx, 0.0, 1.0)
	fill.size = Vector2(_w * r, _h)

class_name ButtonMeter
extends Control

# The room's buttons on a small linen card: an empty stitched ring for each one still out there, and the button itself,
# in the wardrobe's colour, once it is picked up.

const INK: Color = Color("493a37")
# How far apart the buttons sit, how much card is left past the first and last, and a button's size.
const STEP: float = 55.0
const ENDS: float = 79.0
const BUTTON: float = 40.0

var collected: int = 0
# Standing up in a side rail, the buttons run down rather than across.
var vertical: bool = false
# The first banked buttons are sewn on by a flower. The rest of the collected ones are loose and wobble.
var banked: int = 0
var total: int = 3
var biome: int = 0
var button_colour: Color = Color("e4c77f")
var age: float = 0.0
# Set to 1 when a flower banks buttons, and dies away: the sewn buttons swell for a moment.
var pulse: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	age += delta
	pulse = move_toward(pulse, 0.0, delta * 3.0)
	queue_redraw()


# How long the card is for the room's buttons.
func length() -> float:
	return ENDS + STEP * float(maxi(total, 1) - 1)


func _palette() -> Array[Color]:
	match biome:
		4:
			return [Color("d9e8e4"), Color("648b93"), Color("49727f")]
		5:
			return [Color("f1d7a8"), Color("ae754b"), Color("925745")]
		6:
			return [Color("dfe8c8"), Color("6f8962"), Color("536e54")]
		7:
			return [Color("d8d3e3"), Color("79779d"), Color("605a83")]
		8:
			return [Color("dce8e2"), Color("6d9aa2"), Color("5b7f85")]
		9:
			return [Color("e9e9ec"), Color("91a5ba"), Color("71879f")]
	return [Color("f1e1c8"), Color("a47660"), Color("8d6653")]


func _draw() -> void:
	var colors: Array[Color] = _palette()
	var card: StyleBoxFlat = StyleBoxFlat.new()
	card.bg_color = colors[0]
	card.border_color = colors[1]
	card.set_border_width_all(2)
	card.set_corner_radius_all(26)
	card.shadow_color = Color("45372f", 0.2)
	card.shadow_size = 4
	card.shadow_offset = Vector2(2, 4)
	draw_style_box(card, Rect2(Vector2.ZERO, size))
	for index: int in range(total):
		var along: float = ENDS * 0.5 + float(index) * STEP
		var center: Vector2 = Vector2(size.x * 0.5, along) if vertical else Vector2(along, size.y * 0.5)
		if index >= collected:
			_draw_ring(center, colors[2])
			continue
		var sewn: bool = index < banked
		if not sewn:
			center += Vector2(sin(age * 9.0 + index), cos(age * 7.0 + index * 2.0)) * 1.6
		var wide: float = BUTTON + (sin(pulse * PI) * 10.0 if sewn else 0.0)
		var cell: float = wide * StitchfallWorldView.BUTTON_CELL.size.x / 200.0
		draw_circle(center + Vector2(0, 1.5), wide * 0.5 + 2.5, INK, true, -1.0, true)
		draw_texture_rect_region(StitchfallWorldView.BUTTONS, Rect2(center - Vector2.ONE * cell * 0.5, Vector2.ONE * cell), StitchfallWorldView.BUTTON_CELL, button_colour.lightened(0.1))


func _draw_ring(center: Vector2, thread: Color) -> void:
	for dash: int in range(10):
		var from: float = float(dash) * TAU / 10.0
		draw_arc(center, BUTTON * 0.44, from, from + TAU / 17.0, 6, thread, 2.5, true)

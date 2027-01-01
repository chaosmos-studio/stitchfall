class_name StitchfallRoomName
extends Control

# A room's name over its middle: light thread with a dark rim, readable on any painting. The rim is the same letters
# drawn again around the name rather than a font outline, which takes several times longer to make for every new
# letter and would catch each room's first frames.

const FONT: FontFile = preload("res://assets/fonts/Darn-Display.ttf")
const FONT_SIZE: int = 84
const PAPER: Color = Color("f7edda")
const INK: Color = Color("372926")
const RIM: float = 6.0
const RIM_COPIES: int = 12

var text: String = "":
	set(value):
		text = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var at: Vector2 = Vector2(0, (size.y + FONT.get_ascent(FONT_SIZE) - FONT.get_descent(FONT_SIZE)) * 0.5)
	for copy: int in range(RIM_COPIES):
		var around: Vector2 = Vector2.from_angle(TAU * float(copy) / float(RIM_COPIES)) * RIM
		draw_string(FONT, at + around, text, HORIZONTAL_ALIGNMENT_CENTER, size.x, FONT_SIZE, INK)
	draw_string(FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, size.x, FONT_SIZE, PAPER)

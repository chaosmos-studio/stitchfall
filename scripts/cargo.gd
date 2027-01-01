class_name StitchfallCargo
extends RigidBody2D

const PATCH: Texture2D = preload("res://assets/art/linen_icon_patch.png")
const CLOTH: Color = Color("d8785f")
# The patch's side as drawn, in room units. Its body is 68.
const SIDE: float = 76.0

var gravity_direction: Vector2 = Vector2.DOWN
# Where an unravel puts it back, the way a pin goes back: its start, until a flower saves where it is now.
var start: Vector2 = Vector2.ZERO


func _ready() -> void:
	gravity_scale = 0.0
	mass = 3.0
	linear_damp = 1.5
	angular_damp = 5.0
	lock_rotation = true
	collision_layer = 4
	collision_mask = 3
	var shape: CollisionShape2D = CollisionShape2D.new()
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = Vector2(68, 68)
	shape.shape = box
	add_child(shape)
	can_sleep = false
	queue_redraw()


func reset(gravity: Vector2) -> void:
	position = start
	linear_velocity = Vector2.ZERO
	gravity_direction = gravity
	sleeping = false
	reset_physics_interpolation()


func _physics_process(_delta: float) -> void:
	apply_central_force(gravity_direction * 1050.0 * mass)


# A stuffed square of the same felt as the Home patches, with a button sewn through its middle.
func _draw() -> void:
	var art: Rect2 = Rect2(-SIDE * 0.5 - 4.0, -SIDE * 0.5 - 4.0, SIDE + 8.0, SIDE + 8.0)
	draw_texture_rect(PATCH, Rect2(art.position + Vector2(4, 7), art.size), false, Color(0, 0, 0, 0.26))
	draw_texture_rect(PATCH, art.grow(2.0), false, Color("3f302c"))
	draw_texture_rect(PATCH, art, false, CLOTH)
	draw_circle(Vector2(1, 3), 17.0, Color(0, 0, 0, 0.24), true, -1.0, true)
	draw_texture_rect_region(StitchfallWorldView.BUTTONS, Rect2(-20, -20, 40, 40), StitchfallWorldView.BUTTON_CELL)

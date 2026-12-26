extends Path2D
@export var half_length: float = 13
@export var speed: float = 250
var moving: float = 0
@onready var cart: AnimatableBody2D = $PathFollow2D/Cart
@export var push_speed: float = 90
@onready var follow: PathFollow2D = $PathFollow2D
@onready var ui: CanvasLayer = $CartUI
var player: Node2D = null
var fence_right: float = 31
var fence_left: float = 15
var floor_y: float = -10
var seated: bool = false
var local_x: float = 0

func _ready() -> void:
	ui.hide()
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	var dir = Input.get_axis("move_left", "move_right")
	
	if seated:
		local_x += dir * player.SPEED * delta
		moving = 0
		if local_x >= fence_right and dir > 0:
			moving = speed
		if local_x <= fence_left and dir < 0:
			moving = -speed
		local_x = clamp(local_x, fence_left, fence_right)
		if Input.is_action_just_pressed("jump"):
			get_out()
	else:
		if dir == 0 or sign(dir) != sign(moving):
			moving = 0
		if not player.is_on_floor():
			moving = 0
		if abs(moving) == speed and not cart.get_node("Seat").overlaps_body(player):
			moving = 0
		if abs(moving) == push_speed and not player.is_on_floor():
			moving = 0
		if dir > 0 and cart.get_node("Right2").overlaps_body(player):
			moving = speed
		if dir < 0 and cart.get_node("Left2").overlaps_body(player):
			moving = -speed
		if dir < 0 and cart.get_node("Push Right2").overlaps_body(player):
			moving = -push_speed
		if dir > 0 and cart.get_node("Push Left2").overlaps_body(player):
			moving = push_speed

	if abs(follow.rotation) > 0.2:
		follow.progress += moving * 0.5 * delta
	else:
		follow.progress += moving * delta
	
	var back = curve.sample_baked(follow.progress - half_length)
	var front = curve.sample_baked(follow.progress + half_length)
	follow.rotation = (front - back).angle()
	if seated:
		player.global_position = cart.to_global(Vector2(local_x, floor_y))
		player.rotation = follow.rotation
		
func _on_seat_body_entered(body) -> void:
	if body == player and not seated:
		seated = true
		player.in_cart = true
		local_x = clamp(cart.to_local(player.global_position).x, fence_left, fence_right)
		ui.show()

func _on_seat_body_exited(_body) -> void:
	pass

func get_out() -> void:
	seated = false
	player.in_cart = false
	player.rotation = 0
	player.velocity = Vector2(0, -300)
	ui.hide()

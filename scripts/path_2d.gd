extends Path2D

@export var fence_right: float = 31
@export var fence_left: float = 15

@export var speed: float = 250
var moving: float = 0
@onready var cart: AnimatableBody2D = $PathFollow2D/Cart
@export var push_speed: float = 130
@onready var follow: PathFollow2D = $PathFollow2D
@onready var ui: CanvasLayer = $CartUI
var player: Node2D = null

func _ready() -> void:
	ui.hide()
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	var dir = Input.get_axis("move_left", "move_right")
	if dir == 0 or sign(dir) != sign(moving):
		moving = 0
	if abs(moving) == speed and not cart.get_node("Seat").overlaps_body(player):
		moving = 0    
	#if dir > 0:  #test script to cehck
	if dir > 0 and cart.get_node("Right2").overlaps_body(player):
	#	follow.progress += speed * delta
		moving = speed
	if dir < 0 and cart.get_node("Left2").overlaps_body(player):
	#	follow.progress -= speed * delta
		moving = -speed
	if dir < 0 and cart.get_node("Push Right2").overlaps_body(player):
	#	follow.progress -= push_speed * delta
		moving = -push_speed
	if dir > 0 and cart.get_node("Push Left2").overlaps_body(player):
	#	follow.progress += push_speed * delta		
		moving = push_speed
	print(moving)
	if abs(follow.rotation) > 0.2:
		follow.progress += moving * 0.5 * delta # no idea how, but works
	else:
		follow.progress += moving * delta

	if cart.get_node("Seat").overlaps_body(player) and not Input.is_action_pressed("jump"):
		player.up_direction = Vector2.UP.rotated(follow.rotation)
	else:
		player.up_direction = Vector2.UP
func _on_seat_body_entered(_body) -> void:
	ui.show()
	
func _on_seat_body_exited(_body) -> void:
	ui.hide()	

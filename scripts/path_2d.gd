extends Path2D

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
	if not player.is_on_floor():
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
	
	follow.progress += moving * delta
func _on_seat_body_entered(_body) -> void:
	ui.show()
	
func _on_seat_body_exited(_body) -> void:
	ui.hide()	

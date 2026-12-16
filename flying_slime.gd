extends CharacterBody2D

@export var speed: float = 120
@export var chase_distance: float = 250
@export var stop_distance: float = 400

@onready var ray_cast_down: RayCast2D = $RayCastDown
@onready var ray_cast_2_left: RayCast2D = $RayCast2Left
@onready var ray_cast_2_up: RayCast2D = $RayCast2Up
@onready var ray_cast_2_right: RayCast2D = $RayCast2Right

var player: Node2D
var is_chasing: bool = false
var float_timer: float = 0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	
func _physics_process(delta: float) -> void:
	if player == null:
		return
		
	var distance = global_position.distance_to(player.global_position)

	if distance < chase_distance:
		is_chasing = true
	elif distance > stop_distance:
		is_chasing = false
		
	if is_chasing:
		var direction = global_position.direction_to(player.global_position)
		if ray_cast_2_up.is_colliding():
			direction.y += 1.5
		if ray_cast_down.is_colliding():
			direction.y += -1.5
		if ray_cast_2_left.is_colliding():
			direction.x += 1.5
		if ray_cast_2_right.is_colliding():
			direction.x += -1.5
			
		velocity = direction.normalized() * speed
		
	else:
		float_timer += delta
		velocity = Vector2(0, sin(float_timer * 3.0) * 20)
		
	move_and_slide()
	
	
			
			
			

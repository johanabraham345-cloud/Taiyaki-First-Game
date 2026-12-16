extends CharacterBody2D

@export var speed: float = 100
@export var chase_distance: float = 120
@export var stop_distance: float = 200

@onready var ray_cast_2_down: RayCast2D = $RayCast2Down
@onready var ray_cast_2_left: RayCast2D = $RayCast2Left
@onready var ray_cast_2_up: RayCast2D = $RayCast2Up
@onready var ray_cast_2_right: RayCast2D = $RayCast2Right
@export var player: Node2D
var is_chasing: bool = false
var float_timer: float = 0
	
func _physics_process(delta: float) -> void:
	
	if player != null:
		var distance = global_position.distance_to(player.global_position)

		if distance < chase_distance:
			is_chasing = true
		elif distance > stop_distance:
			is_chasing = false
		
	if is_chasing:
		var direction = global_position.direction_to(player.global_position)

		if ray_cast_2_right.is_colliding() and ray_cast_2_up.is_colliding():
			direction = Vector2(-0.8, 1.2) # so this is the top right stuck
		elif ray_cast_2_left.is_colliding() and ray_cast_2_up.is_colliding():
			direction = Vector2(0.8, 1.2)  # this is top left one
		elif ray_cast_2_right.is_colliding() and ray_cast_2_down.is_colliding():
			direction = Vector2(-0.5, -1.2)  # bottom right stuck one
		elif ray_cast_2_left.is_colliding() and ray_cast_2_down.is_colliding():
			direction = Vector2(0.5, -1.2) # bottom left stuckk
		elif ray_cast_2_right.is_colliding() and ray_cast_2_left.is_colliding():
			direction = Vector2(0, -1.2)  # This is where if the slimee gets stuck between a wall, MOVES UP
		elif ray_cast_2_left.is_colliding() or ray_cast_2_right.is_colliding():
			direction.y = -1.5   # IF condition for the thing above, either right or left
 
 # singlural conditions up down left right

		elif ray_cast_2_up.is_colliding():
			direction.y = 0.8
			direction.x = 1.2 if player.global_position.x > global_position.x else -1.2
		elif ray_cast_2_down.is_colliding():
			direction.y = -1.0

		var target_velocity = direction * speed
		velocity = velocity.lerp(target_velocity, 8.0 * delta)
		
	else:
		float_timer += delta
		velocity = Vector2(0, sin(float_timer * 3.0) * 20)
		
	move_and_slide()
	
	
			

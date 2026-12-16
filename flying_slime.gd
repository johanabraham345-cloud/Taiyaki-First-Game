extends CharacterBody2D

@export var speed: float = 80
@export var chase_distance: float = 120
@export var stop_distance: float = 200

@onready var ray_cast_down: RayCast2D = $RayCastDown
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
			direction = Vector2(0, 1)  # THIS IS WHEN THE PLAYER IS STUCK IN TOP RIGHT CORNER
		if ray_cast_2_left.is_colliding() and ray_cast_2_up.is_colliding():
			direction = Vector2(0, 1)   # THIS IS WHEN THE PLAYER IS STUCK IN TOP LEFT CORNER
		if ray_cast_2_right.is_colliding() and ray_cast_2_left.is_colliding():
			direction = Vector2(0, -1) # this is when is stuck between sm walls
		if ray_cast_2_left.is_colliding() or ray_cast_2_right.is_colliding():
			direction.y = -1.2   #if its getting blocked by a wall
			
	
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
	
	
			
			
			

extends CharacterBody2D
@export var attack: float = 0.5

@export var speed: float = 100
@export var chase_distance: float = 120
@export var stop_distance: float = 200
@export var health: float = 3
@onready var ray_cast_2_down: RayCast2D = $RayCast2Down
@onready var ray_cast_2_left: RayCast2D = $RayCast2Left
@onready var ray_cast_2_up: RayCast2D = $RayCast2Up
@onready var ray_cast_2_right: RayCast2D = $RayCast2Right
var player: Node2D
var is_chasing: bool = false
var float_timer: float = 0
var start_position: Vector2
const COIN = preload("res://scenes/coin.tscn")
func _ready() -> void:
	start_position = global_position
	player = get_tree().get_first_node_in_group("player")
	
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
		
		
		# SO this is the thing what makes it go back to original position if the player is like reallly far away
		# Its the same raycast code pasted again so that the chasing would stop even if it went back
				
	else:
		var dist_to_home = global_position.distance_to(start_position)

		if dist_to_home > 10.0:
			var direction = global_position.direction_to(start_position)

			if ray_cast_2_right.is_colliding() and ray_cast_2_up.is_colliding():
				direction = Vector2(-0.8, 1.2)
			elif ray_cast_2_left.is_colliding() and ray_cast_2_up.is_colliding():
				direction = Vector2(0.8, 1.2)
			elif ray_cast_2_right.is_colliding() and ray_cast_2_down.is_colliding():
				direction = Vector2(-0.5, -1.2)
			elif ray_cast_2_left.is_colliding() and ray_cast_2_down.is_colliding():
				direction = Vector2(0.5, -1.2)
			elif ray_cast_2_right.is_colliding() and ray_cast_2_left.is_colliding():
				direction = Vector2(0, -1.2)
			elif ray_cast_2_left.is_colliding() or ray_cast_2_right.is_colliding():
				direction.y = -1.5
			elif ray_cast_2_up.is_colliding():
				direction.y = 0.8
				direction.x = 1.2 if start_position.x > global_position.x else -1.2
			elif ray_cast_2_down.is_colliding():
				direction.y = -1.0

			velocity = velocity.lerp(direction * speed, 8.0 * delta)
		else:
			float_timer += delta
			var hover = Vector2(0, sin(float_timer * 3.0) * 15.0)
			velocity = velocity.lerp(hover, 8.0 * delta)
	
	
	
	move_and_slide()


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("bullets") and not body.hit_wall:
		health -= body.damage # bullet damage btw
		body.hit_wall = true
		body.gravity_scale = 1
		modulate = Color.RED
		await get_tree().create_timer(0.1).timeout
		modulate = Color.WHITE
		if health <= 0:
			drop_coin()
			queue_free()
			
	elif body.is_in_group("player"):
		while $Hurtbox.overlaps_body(body):
			body.health -= 3.5
			body.modulate = Color.RED
			body.create_tween().tween_property(body,"modulate", Color.WHITE, 0.2)
			print("player health", body.health)
			await get_tree().create_timer(attack).timeout # time between each damage drom enemy

			
			
func take_damage(amount: float) -> void:
	health -= amount
	modulate = Color.RED
	create_tween().tween_property(self,"modulate",Color.WHITE, 0.3)
	print("enemy health", health)
	
	if health <= 0:
		queue_free()

func drop_coin() -> void:
	var coin = COIN.instantiate()
	coin.position = position
	get_parent().add_child.call_deferred(coin)
	coin.drop()

extends Node2D

const SPEED = 60
var direction = 1

@onready var ray_right_down: RayCast2D = $RayRightDown
@onready var ray_left_down: RayCast2D = $RayLeftDown

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if not ray_right_down.is_colliding():
		direction = -1
		animated_sprite_2d.flip_h = true
	if not ray_left_down.is_colliding():
		direction = 1
		animated_sprite_2d.flip_h = false
	position.x += direction * SPEED * delta

extends Node2D

const SPEED = 60
var direction = 1
@export var health: float = 3
@export var attack: float = 0.5
const COIN = preload("res://scenes/coin.tscn")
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

func drop_coin() -> void:
	var coin = COIN.instantiate()
	coin.position = position
	get_parent().add_child.call_deferred(coin)
	coin.drop()	

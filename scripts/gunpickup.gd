
extends Area2D

@export var weapon_scene: PackedScene
@export var gravity_1: float = 600
var velocity: float = 0
var moving: bool = false
@export var pop_speed: float = 200

func _ready() -> void:
	hide()
	set_deferred("monitoring", false)
	
func appear() -> void:
	print("appear")
	show()
	set_deferred("monitoring", true)
	velocity = -pop_speed
	moving = true

func _physics_process(delta: float) -> void:
	if not moving:
		return
	velocity += gravity_1 * delta
	position.y += velocity * delta
	
	
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.equip(weapon_scene)
		print("gun picked up")
		queue_free()
		
	elif moving and velocity > 0:
		moving = false


extends Area2D
@export var gravity_1: float = 600
var moving: bool = false
var velocity: float = 0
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
	
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.get_node("Ammo_Pickup").play() #ik it says ammo, but who cares
		print("health picked up")
		body.heal += 1
		queue_free()
	elif moving and velocity > 0:
		moving = false
		start_blob()
		
func _physics_process(delta: float) -> void:
	if not moving:
		return
	velocity += gravity_1 * delta
	position.y += velocity * delta
	
func start_blob() -> void:
	var tween = create_tween().set_loops()
	tween.tween_property($Sprite2D, "position:y", -3, 0.5)
	tween.tween_property($Sprite2D, "position:y", 0, 0.5)

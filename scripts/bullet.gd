extends RigidBody2D

var damage: float = 1
var hit_wall: bool = false
@export var fly_time: float = 10
func launch(direction: Vector2, speed: float) -> void:
		print("bullet launched with speed: ", speed)
		linear_velocity = direction * speed
	
func _on_body_entered(body: Node) -> void:
	if hit_wall:
		return
	if body.is_in_group("enemy"):
		gravity_scale = 1
		return
	hit_wall = true
	gravity_scale = 1


func _ready() -> void:
	await get_tree().create_timer(fly_time).timeout
	if not hit_wall:
		queue_free()

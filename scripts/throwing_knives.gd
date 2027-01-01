extends RigidBody2D

var damage: float = 4
var hit_wall: bool = false

func throw(direction: Vector2, speed: float) -> void:
	linear_velocity = direction * speed
	angular_velocity = 20

func _on_body_entered(body: Node) -> void:
	if hit_wall:
		return
	if body.is_in_group("enemy"):
		gravity_scale = 1
		return
	hit_wall = true
	gravity_scale = 1

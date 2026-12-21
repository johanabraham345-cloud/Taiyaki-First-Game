extends RigidBody2D

var damage: int = 1
var hit_wall: bool = false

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


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if not hit_wall: # ts only removes bullets that keeps on going
		queue_free()

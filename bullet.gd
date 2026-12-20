extends RigidBody2D

const SPEED: int = 300
var hit_wall: bool = false

func launch(direction: Vector2) -> void:
	linear_velocity = direction * SPEED
	
func _on_body_entered(body: Node) -> void:
	if hit_wall:
		return
	hit_wall = true
	gravity_scale = 1


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if not hit_wall: # ts only removes bullets that keeps on going
		queue_free()

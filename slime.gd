extends Node2D
@export var health: int = 3

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("bullets"):
		health -= 1 # bullet damage btw
		modulate = Color.RED
		await get_tree().create_timer(0.1).timeout
		modulate = Color.WHITE
		if health <= 0:
			queue_free()

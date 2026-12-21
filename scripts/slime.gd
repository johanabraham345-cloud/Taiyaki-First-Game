extends Node2D
@export var health: float = 3
@export var attack: float = 0.5
func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("bullets") and not body.hit_wall:
		health -= body.damage # bullet damage btw
		body.hit_wall = true
		body.gravity_scale = 1
		modulate = Color.RED
		await get_tree().create_timer(0.1).timeout
		modulate = Color.WHITE
		if health <= 0:
			queue_free()
	
	elif body.is_in_group("player"):
		while $Hurtbox.overlaps_body(body):
			body.health -= 3.5
			body.modulate = Color.RED
			body.create_tween().tween_property(body,"modulate", Color.WHITE, 0.2)
			print("player health", body.health)
			await get_tree().create_timer(attack).timeout # time between each damage drom enemy

			

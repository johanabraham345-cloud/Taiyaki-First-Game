extends StaticBody2D
@onready var gate_open: AudioStreamPlayer2D = $gate_open

@export var targets_needed: int = 3
var hits: int = 0

func target_hit() -> void:
	hits += 1
	if hits >= targets_needed:
		$gate_open.play()
		var tween = create_tween()
		tween.tween_property(self, "position:x", position.x - 32, 1)
		
	


func _on_collision_shape_2d_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var tween = create_tween()
		tween.tween_property(self, "position:x", position.x + 32, 1)
		$Close/CollisionShape2D.queue_free()

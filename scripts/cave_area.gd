extends Area2D

@export var darkness: CanvasModulate
@export var cave_color: Color = Color(0.08, 0.08, 0.14) # darkish typa color, found from web

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		create_tween().tween_property(darkness, "color", cave_color, 1)
		


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		create_tween().tween_property(darkness, "color", Color.WHITE, 1)

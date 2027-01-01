extends Area2D

func _ready() -> void:
	hide()
	set_deferred("monitoring", false)
	var tween = create_tween().set_loops()
	tween.tween_property($Sprite2D, "position:y", -3,0.6)
	tween.tween_property($Sprite2D, "position:y", 0, 0.6)



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.has_knife = true
		queue_free()
		
func appear() -> void:
	show()
	set_deferred("monitoring", true)

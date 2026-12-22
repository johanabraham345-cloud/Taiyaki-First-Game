extends Area2D

@export var weapon_scene: PackedScene

func _ready() -> void:
	hide()
	set_deferred("monitoring", false)
	
func appear() -> void:
	print("appear")
	show()
	set_deferred("monitoring", true)
	
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.equip(weapon_scene)
		print("gun picked up")
		queue_free()
		

extends StaticBody2D

@export var item: Area2D
var used: bool = false
	
func _on_hitzone_body_entered(body: Node2D) -> void:
	print(" some touched ")
	if used:
		return
	if not body.is_in_group("player"):
		return

	used = true
	print("hit block ")
	item.appear()

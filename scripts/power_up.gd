extends StaticBody2D

@export var items: Array[Area2D] = []  ## to show many items using single powerup
var used: bool = false
	
func _on_hitzone_body_entered(body: Node2D) -> void:
	print(" some touched ")
	if used:
		return
	if not body.is_in_group("player"):
		return

	used = true
	for item in items:
		if is_instance_valid(item):
			print("hit block ")
			item.appear()

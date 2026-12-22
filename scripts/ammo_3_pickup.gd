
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
		print("ammo type 3 picked up")
		var gun = body.current_gun                 ## THIS IS FOR making sure if we pick up a ammo using a gun, it gets added to ammo unlike the previous version
		if is_instance_valid(gun) and gun.gun_number == 3:
			gun.ammocount += 2
			gun.bullet_ammo_display.refresh_ammo_count(gun.ammocount)
			body.update_ammo_labels()
		else:
			body.ammo_3 += 2
		queue_free()

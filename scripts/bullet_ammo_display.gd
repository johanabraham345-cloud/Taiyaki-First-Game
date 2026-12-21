extends HBoxContainer

@onready var bullet_display: HBoxContainer = $bullet_display
@onready var ammocount: Label = %ammocount

func refresh_bullets(bulletCount):
	for child in bullet_display.get_children():
		var index = child.get_index()
		
		if index < bulletCount:
			child.modulate = Color.WHITE
		else:
			child.modulate = Color.BLACK
			
func refresh_ammo_count(count: int) -> void:
	ammocount.text = str(count)

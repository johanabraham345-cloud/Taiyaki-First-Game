extends StaticBody2D
@onready var gate_open: AudioStreamPlayer2D = $gate_open

@export var targets_needed: int = 3
var hits: int = 0

func target_hit() -> void:
	hits += 1
	if hits >= targets_needed:
		$gate_open.play()
		await $gate_open.finished
		queue_free()
		
	

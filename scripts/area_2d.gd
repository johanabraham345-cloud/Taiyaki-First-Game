extends Area2D

@export var damage_per_tick: float = 0.5
@export var tick: float = 0.5

var timer: float = 0

func _physics_process(delta: float) -> void:
	timer += delta
	if timer < tick:
		return
	timer = 0
	
	for body in get_overlapping_bodies():
		var target = body 
		if not "health" in target:
			target = body.get_parent()
		if not "health" in target:
			continue
			
		target.health -= 0.5
		if target.health <= 0:
			if target.is_in_group("player"):
				get_tree().reload_current_scene()
			else:
				target.queue_free()

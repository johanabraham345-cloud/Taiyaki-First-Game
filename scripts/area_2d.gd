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
		if not target.has_method("take_damage"):
			target = body.get_parent()
		if target.has_method("take_damage"):
			target.take_damage(damage_per_tick)
		
	

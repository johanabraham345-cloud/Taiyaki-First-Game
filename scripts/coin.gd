extends Area2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var pop_speed: float = 200
@export var gravity_1: float = 600
var velocity: float = 0
var moving: bool = false

func drop() -> void:
	velocity = -pop_speed
	moving = true

func _physics_process(delta: float) -> void:
	if not moving:
		return
	velocity  += gravity_1 * delta
	position.y += velocity * delta
		
		
func _on_body_entered(body):
	game_manager.add_point()
	animation_player.play("pickup")
	

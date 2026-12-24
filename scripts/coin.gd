extends Area2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var pop_speed: float = 200
@export var gravity_1: float = 600
var velocity: float = 0
var moving: bool = false

func drop() -> void:
	velocity = -pop_speed
	moving = true
	
func _ready() -> void:
	start_bob()

func _physics_process(delta: float) -> void:
	if not moving:
		return
	velocity  += gravity_1 * delta
	position.y += velocity * delta
		
		
func _on_body_entered(body):
	if body.is_in_group("player"):
		get_tree().current_scene.get_node("Game Manager").add_point()
		animation_player.play("pickup")
	elif moving and velocity > 0:
		moving = false
		start_bob() # for cool looking shi

func start_bob() -> void:
	var tween = create_tween().set_loops()
	tween.tween_property($AnimatedSprite2D, "position:y", -3, 0.5)
	tween.tween_property($AnimatedSprite2D, "position:y", 0, 0.5)

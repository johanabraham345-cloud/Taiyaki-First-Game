extends CharacterBody2D

@onready var timer: Timer = $Timer

const SPEED = 130.0
const JUMP_VELOCITY = -300.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var health: float = 10:
	set(value):
		health = value
		if health <= 0:
			print("You Died")
			Engine.time_scale = 0.5
			$CollisionShape2D.queue_free()
			timer.start()

func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().reload_current_scene()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("move_left", "move_right")
	
	if direction > 0:
		animated_sprite_2d.flip_h = false
	elif direction < 0:
		animated_sprite_2d.flip_h = true
		
	if is_on_floor():
		if direction == 0:
			animated_sprite_2d.play("idle")
		else:
				animated_sprite_2d.play("run")
	else:
		animated_sprite_2d.play("jump")
		
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

var current_gun: Node2D = null

func equip(weapon_scene: PackedScene) -> void:
	if current_gun:
		current_gun.queue_free()
	
	current_gun = weapon_scene.instantiate()
	$AnimatedSprite2D/GunHolder.add_child(current_gun)
	
	
func take_damage(amount: float) -> void:	
	health -= amount
	modulate = Color.RED
	create_tween().tween_property(self,"modulate", Color.WHITE, 0.2)
	print("player health", health)
	if health <= 0:
		get_tree().reload_current_scene()
		return
	

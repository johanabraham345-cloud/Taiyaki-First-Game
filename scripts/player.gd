extends CharacterBody2D

@onready var timer: Timer = $Timer
const SPEED = 130.0
const JUMP_VELOCITY = -300.0

@onready var health_bar: ProgressBar = %health_bar      # BOTTOM LEFT STUFF
@onready var ammo_1_label: Label = %"Ammo 1 Label"  
@onready var ammo_2_label: Label = %"Ammo 2 Label"
@onready var ammo_3_label: Label = %"Ammo 3 Label"
var collected_guns: Array = [] # for gun collections
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var health: float = 10:
	set(value):
		health = value
		if health_bar:
			health_bar.value = health
		if health <= 0:
			print("You Died")
			Engine.time_scale = 0.5
			$CollisionShape2D.queue_free()
			timer.start()

var ammo_1: int = 0:
	set(value):
		ammo_1 = value
		if ammo_1_label:
			ammo_1_label.text = str(ammo_1)
			
var ammo_2: int = 0:
	set(value):
		ammo_2 = value
		if ammo_2_label:
			ammo_2_label.text = str(ammo_2)
			
var ammo_3: int = 0:
	set(value):
		ammo_3 = value
		if ammo_3_label:
			ammo_3_label.text = str(ammo_3)


func _ready() -> void:
	health_bar.max_value = health
	health_bar.value = health
	
	ammo_1_label.text = str(ammo_1)  # this is for showign the starting value
	ammo_2_label.text = str(ammo_2)
	ammo_3_label.text = str(ammo_3)
	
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

	if is_instance_valid(current_gun):
		current_gun.queue_free # to remove the old gun and eqiup next gun
	current_gun = weapon_scene.instantiate()
	
	if current_gun.gun_number == 1:
		current_gun.ammocount += ammo_1
		ammo_1 = 0
	elif current_gun.gun_number == 2:
		current_gun.ammocount += ammo_2
		ammo_2 = 0
	elif current_gun.gun_number == 3:
		current_gun.ammocount += ammo_3
		ammo_3 = 0
	
	$AnimatedSprite2D/GunHolder.add_child(current_gun)
	if not collected_guns.has(current_gun.gun_number):
		collected_guns.append(current_gun.gun_number)
		add_gun_icon(current_gun.get_node("Sprite2D"))
	
func take_damage(amount: float) -> void:	
	health -= amount
	modulate = Color.RED
	create_tween().tween_property(self,"modulate", Color.WHITE, 0.2)
	print("player health", health)
	
func add_gun_icon(sprite: Sprite2D) -> void:
	var icon := AtlasTexture.new()
	icon.atlas = sprite.texture
	icon.region = sprite.region_rect
	
	var rect := TextureRect.new()
	rect.texture = icon
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(48, 16)
	%Gun_collection.add_child(rect)

extends CharacterBody2D
@onready var camera: Camera2D = $Camera2D
var shake_cam: float = 0.0
@onready var timer: Timer = $Timer
const SPEED = 130.0

const KNIFE = preload("res://scenes/throwing_knives.tscn")
var has_knife: bool = false
@export var knife_speed: float = 400
var knife_equipped: bool = false
@onready var knifehold: Sprite2D = $AnimatedSprite2D/GunHolder/Knifehold
var in_cart: bool = false
const JUMP_VELOCITY = -300.0
@onready var armor_bar: ProgressBar = $"CanvasLayer/Main Bar/Health_ammo/ArmorBar"
@onready var health_bar: ProgressBar = %health_bar      # BOTTOM LEFT STUFF
@onready var ammo_1_label: Label = %"Ammo 1 Label"  
@onready var ammo_2_label: Label = %"Ammo 2 Label"
@onready var ammo_3_label: Label = %"Ammo 3 Label"
@onready var health_label: Label = %"Health Label"
@onready var armor_label: Label = %"Armor Label"
@onready var damage_sound: AudioStreamPlayer2D = $damage


var mag_1: int = 0
var mag_2: int = 0  # for saving how many ammo were there when de equiped
var mag_3: int = 0

var armor_strength: float = 0:
	set(value):
		armor_strength = value
		if armor_bar:
			armor_bar.value = armor_strength
			armor_bar.visible = armor_strength > 0
var gun_scene_1: PackedScene
var gun_scene_2: PackedScene
var gun_scene_3: PackedScene
var armor: int = 1:
	set(value):
		armor = value
		if armor_label:
			armor_label.text = str(armor)
			
@export var armor_prot: float = 10
var heal: int = 1:
	set(value):
		heal = value
		if health_label:
			health_label.text = str(heal)
			
@export var heal_amount: float = 5
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@export var health: float = 10:
	set(value):
		var damage = health - value
		if damage > 0 and armor_strength == 0:
			shake(4)
			damage_sound.play()
		if damage > 0 and armor_strength > 0:
			var absorbed = min(damage, armor_strength)
			armor_strength -= absorbed
			value += absorbed
		health = value
		if health_bar:
			health_bar.value = health
		if health <= 0:
			print("You Died")
			Engine.time_scale = 0.5
			$CollisionShape2D.queue_free()
			timer.start()

var ammo_1: int = 0:
	set(value):      # Change here to make sure it shows gun mag ammo asw
		ammo_1 = value
		update_ammo_labels()
			
var ammo_2: int = 0:
	set(value):
		ammo_2 = value
		update_ammo_labels()

			
var ammo_3: int = 0:
	set(value):
		ammo_3 = value
		update_ammo_labels()



func _ready() -> void:
	health_bar.max_value = health
	health_bar.value = health
	update_ammo_labels()  # again to ensure gun mag ammo
	health_label.text = str(heal)
	armor_label.text = str(armor)
	armor_bar.max_value = armor_prot
	#%knife.hide()
func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().reload_current_scene()

func _physics_process(delta: float) -> void:
	update_knife_icon()
	if shake_cam > 0:
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_cam
		shake_cam = move_toward(shake_cam, 0, 30 * delta)
	if Input.is_action_just_pressed("gun_1") and gun_scene_1:
		toggle_gun(1, gun_scene_1)
	if Input.is_action_just_pressed("gun_2") and gun_scene_2:
		toggle_gun(2, gun_scene_2)
	if Input.is_action_just_pressed("gun_3") and gun_scene_3:
		toggle_gun(3, gun_scene_3)
	if Input.is_action_just_pressed("knife") and has_knife:
		toggle_knife()
		#%knife.show()
	if Input.is_action_just_pressed("throw") and knife_equipped:
		throw_knife()
	if knife_equipped:
		knifehold.look_at(get_global_mouse_position())
		knifehold.rotation_degrees = wrap(knifehold.rotation_degrees, 0, 360) # same just like guns
		knifehold.flip_v = knifehold.rotation_degrees > 90 and knifehold.rotation_degrees < 270
	if Input.is_action_just_pressed("heal") and heal > 0:
		heal_player()
		$Heal.play()
		heal -= 1
		print("Healed player, health =", health)
	if Input.is_action_just_pressed("armor") and armor > 0:
		armor_strength = armor_prot
		armor -= 1
	if in_cart:
		velocity = Vector2.ZERO
		var d = Input.get_axis("move_left", "move_right")
		if d != 0:
			animated_sprite_2d.flip_h = d < 0
		animated_sprite_2d.play("run" if d != 0 else "idle")
		return
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("move_left", "move_right")
	if in_cart:
		direction = 0
		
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


func toggle_gun(n: int, scene: PackedScene) -> void:
	if is_instance_valid(current_gun) and current_gun.gun_number == n and current_gun.visible:
		unequip()
	else:
		equip(scene, true)
		
		
func equip(weapon_scene: PackedScene, from_inventory: bool = false) -> void:
	unequip()
	knife_equipped = false
	knifehold.hide()
	#%knife.hide()
	

	current_gun = weapon_scene.instantiate()
	if from_inventory:
		current_gun.ammocount = 0
		current_gun.bulletCount = 0

	if current_gun.gun_number == 1:
		gun_scene_1 = weapon_scene
		current_gun.ammocount += ammo_1
		ammo_1 = 0
		current_gun.bulletCount += mag_1 # THis auto loads the previous saved ammo count 
		mag_1 = 0 # resetting to 0	
		%gun_icon_1.show()
		
	elif current_gun.gun_number == 2:
		gun_scene_2 = weapon_scene
		current_gun.ammocount += ammo_2
		ammo_2 = 0
		current_gun.bulletCount += mag_2
		mag_2 = 0
		%gun_icon_2.show()

	elif current_gun.gun_number == 3:
		gun_scene_3 = weapon_scene
		current_gun.ammocount += ammo_3
		ammo_3 = 0
		current_gun.bulletCount += mag_3
		mag_3 = 0
		%gun_icon_3.show() 
		
	$AnimatedSprite2D/GunHolder.add_child(current_gun)
	update_ammo_labels()
	update_gun_icons()
	
func take_damage(amount: float) -> void:	
	health -= amount
	modulate = Color.RED
	create_tween().tween_property(self,"modulate", Color.WHITE, 0.2)
	print("player health", health)
	

func unequip() -> void:
	if not is_instance_valid(current_gun):
		return
	if current_gun.gun_number == 1:          # THis is to know how many ammo in inventory and in gun after un equiping
		ammo_1 += current_gun.ammocount
		mag_1 = current_gun.bulletCount
	elif current_gun.gun_number == 2:
		ammo_2 += current_gun.ammocount
		mag_2 = current_gun.bulletCount
	elif current_gun.gun_number == 3:
		ammo_3 += current_gun.ammocount
		mag_3 = current_gun.bulletCount
		
	current_gun.queue_free()
	current_gun = null
	update_ammo_labels()
	update_gun_icons()
	
func update_ammo_labels() -> void:
	if not ammo_1_label:
		return
	var total_1 = ammo_1 + mag_1
	var total_2 = ammo_2 + mag_2
	var total_3 = ammo_3 + mag_3
	if is_instance_valid(current_gun):
		var in_gun = current_gun.ammocount + current_gun.bulletCount
		if current_gun.gun_number == 1:
			total_1 += in_gun
		elif current_gun.gun_number == 2: # This is for to make ammo invenotry show entire mag and inventory count
			total_2 += in_gun
		elif current_gun.gun_number == 3:
			total_3 += in_gun
	ammo_1_label.text = str(total_1)
	ammo_2_label.text = str(total_2)
	ammo_3_label.text = str(total_3)
	
func update_gun_icons() -> void:
	var faded = Color(1, 1, 1, 0.4) # Translucentyyy typa color
	var normal = Color(1, 1, 1, 1) # normal typa color
	
	%gun_icon_2.modulate = faded
	%gun_icon_1.modulate = faded
	%gun_icon_3.modulate = faded
	
	if not is_instance_valid(current_gun) or not current_gun.visible:
		return
		
	if current_gun.gun_number == 1:
		%gun_icon_1.modulate = normal
	elif current_gun.gun_number == 2:
		%gun_icon_2.modulate = normal
	elif current_gun.gun_number == 3:
		%gun_icon_3.modulate = normal

func heal_player() -> void:
	health = min(health + heal_amount, health_bar.max_value)

func shake(strength: float) -> void:
	shake_cam = strength

func throw_knife() -> void:
	knife_equipped = false
	knifehold.hide()
	has_knife = false
	var knife = KNIFE.instantiate()
	get_tree().current_scene.add_child(knife)
	knife.global_position = global_position + Vector2(0, -8)
	var dir = (get_global_mouse_position() - knife.global_position).normalized()
	knife.rotation = dir.angle()
	knife.throw(dir, knife_speed)


func toggle_knife() -> void:
	if knife_equipped:
		knife_equipped = false
		knifehold.hide()
		#%knife.hide()
	else:
		unequip()
		knife_equipped = true
		knifehold.show()
		#%knife.show()

func update_knife_icon() -> void:
	if not has_knife:
		%knife.hide()
	else:
		%knife.show()
		if knife_equipped:
			%knife.modulate = Color(1, 1, 1, 1)
		else:
			%knife.modulate = Color(1, 1, 1, 0.4)
		

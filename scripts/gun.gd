extends Node2D

const BULLET = preload("res://scenes/bullet_2.tscn")
const maxBulletCount = 4
@onready var muzzle: Marker2D = $Marker2D
@onready var bullet_ammo_display: HBoxContainer = $CanvasLayer/BulletAmmoDisplay
@onready var gun_reload: AudioStreamPlayer2D = $gun_reload
@onready var gun_shot: AudioStreamPlayer2D = $gun_shot
@export var bullet_scene: PackedScene
var canShoot = true
var bulletCount = maxBulletCount
@export var ammocount = 0
var fire_cooldown: float = 0.75

@export var gun_number: int = 1
# THis specifies the gun ammo type in players

@export var reload_time: float = 2
var is_reloading: bool = false
@export	var bullet_speed: float = 500
@export	var damage: float = 2
func _ready() -> void:
	bullet_ammo_display.refresh_bullets(bulletCount)
	bullet_ammo_display.refresh_ammo_count(ammocount)
	print("gun script works")
	
func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
	
	rotation_degrees = wrap(rotation_degrees, 0, 360)
	if rotation_degrees > 90 and rotation_degrees < 270:
		scale.y = -1
	else:
		scale.y = 1	  	

	#if Input.is_action_just_pressed("shoot") && canShoot:
		#if bulletCount > 0:
		#var bullet_instance = BULLET.instantiate()
		#get_tree().root.add_child(bullet_instance)
		#bullet_instance.global_position = muzzle.global_position
		#bullet_instance.rotation = rotation
			#shoot()
	if Input.is_action_just_pressed("shoot") and canShoot and not is_reloading:
		print("Shoot")
		if bulletCount > 0:
			shoot()
			gun_shot.play()
		elif ammocount > 0:
			_reload()
		else:
			flash_empty() # to make the dispaly flash red
func shoot():
	canShoot = false
	var bullet_instance = BULLET.instantiate()
	get_tree().root.add_child(bullet_instance)
	bullet_instance.global_position = muzzle.global_position
	bullet_instance.global_rotation = muzzle.global_rotation
	bullet_instance.launch(muzzle.global_transform.x, bullet_speed)
	bullet_instance.damage = damage
	bulletCount -= 1
	bullet_ammo_display.refresh_bullets(bulletCount)	
	get_tree().get_first_node_in_group("player").update_ammo_labels()
	
	if bulletCount == 0 and ammocount == 0:
		hide()
		$CanvasLayer.hide()
		set_process(false)
		get_tree().get_first_node_in_group("player").update_gun_icons() # to hide after ammo finished
		return
	
	await get_tree().create_timer(fire_cooldown).timeout
	canShoot = true
	
func _reload():
	
	if is_reloading or ammocount <= 0 or bulletCount == maxBulletCount:
		return
	is_reloading = true
	gun_reload.play()
	await get_tree().create_timer(reload_time).timeout
	var reloadCount = maxBulletCount - bulletCount
	
	if ammocount >= reloadCount:
		bulletCount += reloadCount
		ammocount -= reloadCount
	else:
		bulletCount += ammocount
		ammocount = 0
	bullet_ammo_display.refresh_bullets(bulletCount)
	bullet_ammo_display.refresh_ammo_count(ammocount)
	get_tree().get_first_node_in_group("player").update_ammo_labels()
	is_reloading = false

func flash_empty() -> void:
	bullet_ammo_display.modulate = Color.RED
	for bullet in bullet_ammo_display.bullet_display.get_children():
		bullet.modulate = Color.RED
#	create_tween().tween_property(bullet_ammo_display, "modulate", Color.WHITE, 1)
	await get_tree().create_timer(0.5).timeout
	bullet_ammo_display.modulate = Color.WHITE
	for bullet in bullet_ammo_display.bullet_display.get_children():
		bullet.modulate = Color.BLACK # reverting back to og black color
	

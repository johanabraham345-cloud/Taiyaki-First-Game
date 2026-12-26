extends CharacterBody2D
var start_pos: Vector2
const COIN = preload("res://scenes/coin.tscn")
@export var nav_region: NavigationRegion2D
@export var speed: float = 90
@export var health: float = 8
@export var damage: float = 2
@export var attack: float = 0.5

@export var target_offset: Vector2 = Vector2.ZERO
@export var close_distance: float = 100# this is to make them go for player when close
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
var player: Node2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	start_pos = global_position
	
	
func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var map = nav_agent.get_navigation_map()
	var closest = NavigationServer2D.map_get_closest_point(map, player.global_position)
	var player_inside = NavigationServer2D.region_owns_point(nav_region.get_rid(), player.global_position) and player.global_position.distance_to(closest) < 16

	if player_inside:
		if global_position.distance_to(player.global_position) > close_distance:
			nav_agent.target_position = player.global_position + target_offset
		else:
			nav_agent.target_position = player.global_position
	else:
		nav_agent.target_position = start_pos
		
	if nav_agent.is_navigation_finished():
		velocity = Vector2.ZERO
	else:
		var next_point = nav_agent.get_next_path_position()
		velocity = global_position.direction_to(next_point) * speed
	move_and_slide()
	
func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("bullets") and not body.hit_wall:
		body.hit_wall = true
		body.gravity_scale = 1
		take_damage(body.damage)
	elif body.is_in_group("player"):
		while $Hurtbox.overlaps_body(body):
			body.health -= damage
			body.modulate = Color.RED
			body.create_tween().tween_property(body, "modulate", Color.WHITE, 0.2)
			await get_tree().create_timer(attack).timeout # time between attacks
			
			
			
			
func take_damage(amount: float) -> void:
	health -= amount
	modulate = Color.RED
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.2)
	if health <= 0:
		drop_coin()
		drop_coin()
		queue_free()

func drop_coin() -> void:
	var coin = COIN.instantiate()
	coin.position = position
	get_parent().add_child.call_deferred(coin)
	coin.drop()

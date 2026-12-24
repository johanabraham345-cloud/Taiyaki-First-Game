extends CharacterBody2D

const COIN = preload("res://scenes/coin.tscn")

@export var speed: float = 80
@export var health: float = 8
@export var damage: float = 2
@export var attack: float = 0.5

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
var player: Node2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	nav_agent.target_position = player.global_position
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
		queue_free()

func drop_coin() -> void:
	var coin = COIN.instantiate()
	coin.position = position
	get_parent().add_child.call_deferred(coin)
	coin.drop()

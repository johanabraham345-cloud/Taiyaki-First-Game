extends RigidBody2D
@export var damage: float = 4
var hit_wall: bool = false

func _ready() -> void:
	$PointLight2D.hide()
	
func throw(direction: Vector2, speed: float) -> void:
	linear_velocity = direction * speed
	
func _physics_process(delta: float) -> void:
	if hit_wall and $Area2D.has_overlapping_bodies():
		get_tree().get_first_node_in_group("player").has_knife = true
		queue_free()
	if hit_wall and not $PointLight2D.visible:
			flicker()
func _on_body_entered(body: Node) -> void:
	if hit_wall:
		return
	if body.is_in_group("enemy"):
		gravity_scale = 1
		return
	hit_wall = true
	gravity_scale = 1

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if not hit_wall and state.get_contact_count() == 0:
		state.transform = Transform2D(state.linear_velocity.angle(), state.transform.origin)
func flicker() -> void:
	$PointLight2D.show()
	var t = create_tween().set_loops()
	t.tween_property($PointLight2D, "energy", 0.3, 0.2)
	t.tween_property($PointLight2D, "energy", 0.8, 0.2)
